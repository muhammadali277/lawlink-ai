import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/supabase/realtime_changes.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/presentation/providers/chat_providers.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/features/notifications/data/notification_repository.dart';
import 'package:lawlink/features/notifications/presentation/providers/notification_providers.dart';

import '../support/fakes.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 1, 12);

  group('NotificationsNotifier', () {
    late FakeNotificationRepository repo;
    late ProviderContainer container;

    setUp(() {
      // 45 notifications, newest first, one minute apart.
      repo = FakeNotificationRepository([
        for (var i = 0; i < 45; i++)
          notification('n$i', t0.subtract(Duration(minutes: i))),
      ], unread: 7);
      container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          notificationRepositoryProvider.overrideWithValue(repo),
        ],
      );
      container.listen(notificationsProvider, (_, __) {});
    });
    tearDown(() async {
      container.dispose();
      await repo.dispose();
    });

    test('loads the first page and reports more available', () async {
      final page = await container.read(notificationsProvider.future);
      expect(page.items, hasLength(20));
      expect(page.hasMore, isTrue);
      expect(repo.requestedCursors, [null]);
    });

    test(
      'loadMore uses the last item as a keyset cursor and stops at the end',
      () async {
        await container.read(notificationsProvider.future);
        final notifier = container.read(notificationsProvider.notifier);

        await notifier.loadMore();
        var page = container.read(notificationsProvider).value!;
        expect(page.items, hasLength(40));
        expect(
          repo.requestedCursors.last,
          t0.subtract(const Duration(minutes: 19)),
        );

        await notifier.loadMore();
        page = container.read(notificationsProvider).value!;
        expect(page.items, hasLength(45));
        expect(page.hasMore, isFalse);

        // Exhausted: no further request.
        await notifier.loadMore();
        expect(repo.requestedCursors, hasLength(3));
      },
    );

    test('concurrent loadMore calls only fetch once', () async {
      await container.read(notificationsProvider.future);
      final notifier = container.read(notificationsProvider.notifier);
      await Future.wait([
        notifier.loadMore(),
        notifier.loadMore(),
        notifier.loadMore(),
      ]);
      expect(repo.requestedCursors, hasLength(2)); // first page + one loadMore
    });

    test(
      'realtime inserts are prepended (deduplicated) and updates replace in place',
      () async {
        await container.read(notificationsProvider.future);
        final fresh = notification('new', t0.add(const Duration(minutes: 1)));

        repo.changes.add(RowChange.insert(fresh));
        repo.changes.add(RowChange.insert(fresh)); // duplicate delivery
        await pump();
        var items = container.read(notificationsProvider).value!.items;
        expect(items.first.id, 'new');
        expect(items.where((n) => n.id == 'new'), hasLength(1));

        repo.changes.add(RowChange.update(notification('n0', t0, read: true)));
        await pump();
        items = container.read(notificationsProvider).value!.items;
        expect(items.firstWhere((n) => n.id == 'n0').isRead, isTrue);
        expect(items, hasLength(21));
      },
    );

    test('unread badge uses the server count, not just loaded items', () async {
      container.listen(unreadNotificationCountProvider, (_, __) {});
      final count = await container.read(
        unreadNotificationCountProvider.future,
      );
      expect(count, 7);
    });
  });

  group('LawyerDirectoryNotifier', () {
    test(
      'pages by offset and resets to the first page when filters change',
      () async {
        final repo = FakeLawyerRepository(30);
        final container = ProviderContainer(
          overrides: [lawyerRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        container.listen(lawyerDirectoryProvider, (_, __) {});

        var page = await container.read(lawyerDirectoryProvider.future);
        expect(page.items, hasLength(20));
        expect(page.hasMore, isTrue);

        await container.read(lawyerDirectoryProvider.notifier).loadMore();
        page = container.read(lawyerDirectoryProvider).value!;
        expect(page.items, hasLength(30));
        expect(page.hasMore, isFalse);
        expect(repo.calls.map((c) => c.offset), [0, 20]);

        container.read(lawyerFiltersProvider.notifier).setCity('Lahore');
        page = await container.read(lawyerDirectoryProvider.future);
        expect(repo.calls.last.offset, 0);
        expect(repo.calls.last.filters.city, 'Lahore');
        expect(page.items, hasLength(20));
      },
    );

    test('"All" clears a filter', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(lawyerFiltersProvider.notifier)
        ..setCity('Karachi');
      expect(container.read(lawyerFiltersProvider).city, 'Karachi');
      notifier.setCity('All');
      expect(container.read(lawyerFiltersProvider).city, isNull);
    });
  });

  group('ConversationMessagesNotifier', () {
    late FakeChatRepository repo;
    late ProviderContainer container;

    setUp(() {
      // 40 messages, oldest first.
      repo = FakeChatRepository([
        for (var i = 0; i < 40; i++)
          message('m$i', t0.add(Duration(minutes: i))),
      ]);
      container = ProviderContainer(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
      );
      container.listen(conversationMessagesProvider('conv'), (_, __) {});
    });
    tearDown(() async {
      container.dispose();
      await repo.dispose();
    });

    test(
      'first page is the newest messages, displayed oldest → newest',
      () async {
        final page = await container.read(
          conversationMessagesProvider('conv').future,
        );
        expect(page.items, hasLength(kMessagePageSize));
        expect(page.items.first.id, 'm10');
        expect(page.items.last.id, 'm39');
        expect(page.hasMore, isTrue);
      },
    );

    test(
      'loadOlder prepends the previous page using the oldest message as cursor',
      () async {
        await container.read(conversationMessagesProvider('conv').future);
        await container
            .read(conversationMessagesProvider('conv').notifier)
            .loadOlder();

        final page = container
            .read(conversationMessagesProvider('conv'))
            .value!;
        expect(page.items, hasLength(40));
        expect(page.items.first.id, 'm0');
        expect(page.hasMore, isFalse);
        expect(repo.requestedCursors.last, t0.add(const Duration(minutes: 10)));
      },
    );

    test('new realtime messages are appended at the bottom', () async {
      await container.read(conversationMessagesProvider('conv').future);
      repo.changes.add(
        RowChange.insert(message('m40', t0.add(const Duration(minutes: 40)))),
      );
      await pump();
      expect(
        container
            .read(conversationMessagesProvider('conv'))
            .value!
            .items
            .last
            .id,
        'm40',
      );
    });
  });
}
