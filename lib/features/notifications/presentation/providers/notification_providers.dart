import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/core/supabase/realtime_changes.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/notifications/data/notification_repository.dart';
import 'package:lawlink/features/notifications/domain/app_notification.dart';

const _log = AppLogger('NotificationsNotifier');

/// Paginated inbox (newest first) kept live by realtime changes.
final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, Paginated<AppNotification>>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends AsyncNotifier<Paginated<AppNotification>> {
  @override
  Future<Paginated<AppNotification>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const Paginated();

    final repo = ref.watch(notificationRepositoryProvider);

    // Subscribe BEFORE fetching so nothing inserted in between is missed.
    final subscription = repo
        .watchChanges(userId)
        .listen(
          _applyChange,
          onError: (Object e, StackTrace st) =>
              _log.warning('Realtime error', e, st),
        );
    ref.onDispose(subscription.cancel);

    return Paginated.firstPage(await repo.fetchPage(userId));
  }

  /// Loads the next (older) page. Safe to call repeatedly while scrolling.
  Future<void> loadMore() async {
    final current = state.value;
    final userId = ref.read(currentUserIdProvider);
    if (current == null ||
        userId == null ||
        !current.canLoadMore ||
        current.isEmpty)
      return;

    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final page = await ref
          .read(notificationRepositoryProvider)
          .fetchPage(userId, before: current.items.last.createdAt);
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          items: mergeById(latest.items, page, (n) => n.id),
          hasMore: page.length >= kPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncData(
        (state.value ?? current).copyWith(
          isLoadingMore: false,
          loadMoreError: AppException.from(e, st),
        ),
      );
    }
  }

  /// Pull-to-refresh: reloads the first page.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  void _applyChange(RowChange<AppNotification> change) {
    final current = state.value;
    if (current == null) return;
    final items = switch (change.type) {
      RowChangeType.insert => mergeById(
        [change.record!],
        current.items,
        (n) => n.id,
      ),
      RowChangeType.update => [
        for (final n in current.items)
          n.id == change.record!.id ? change.record! : n,
      ],
      RowChangeType.delete =>
        current.items.where((n) => n.id != change.deletedId).toList(),
    };
    state = AsyncData(current.copyWith(items: items));
  }
}

/// Exact unread count for the badge. Re-queried (cheap HEAD count) whenever
/// the loaded inbox changes, so it stays correct even for unread items on
/// pages that have not been loaded yet.
final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return 0;
  ref.watch(notificationsProvider.select((s) => s.value?.items));
  return ref.watch(notificationRepositoryProvider).countUnread(userId);
});
