import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/core/supabase/realtime_changes.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';

const _log = AppLogger('ChatProviders');

/// The chat list, loaded in one query from `conversation_summaries`.
final conversationSummariesProvider = StreamProvider<List<ConversationSummary>>(
  (ref) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return Stream.value(const []);
    return ref.watch(chatRepositoryProvider).watchConversationSummaries(userId);
  },
);

/// Unread messages for the tab badge, derived from the chat list that is
/// already loaded — no extra realtime subscription or query.
final unreadMessageCountProvider = Provider<int>((ref) {
  final summaries = ref.watch(conversationSummariesProvider).value ?? const [];
  return summaries.fold(0, (sum, c) => sum + c.unreadCount);
});

/// Header data of one conversation (`/chats/:conversationId`): who the
/// other party is. Null when the id is unknown or not the caller's.
final conversationSummaryProvider = FutureProvider.autoDispose
    .family<ConversationSummary?, String>(
      (ref, id) =>
          ref.watch(chatRepositoryProvider).fetchConversationSummary(id),
    );

/// Messages of one conversation, oldest → newest, newest page first.
/// Auto-disposed when the chat closes (which also closes its channel).
final conversationMessagesProvider = AsyncNotifierProvider.autoDispose
    .family<ConversationMessagesNotifier, Paginated<ChatMessage>, String>(
      ConversationMessagesNotifier.new,
    );

class ConversationMessagesNotifier
    extends AsyncNotifier<Paginated<ChatMessage>> {
  ConversationMessagesNotifier(this.conversationId);

  final String conversationId;

  @override
  Future<Paginated<ChatMessage>> build() async {
    final repo = ref.watch(chatRepositoryProvider);

    final subscription = repo
        .watchMessageChanges(conversationId)
        .listen(
          _applyChange,
          onError: (Object e, StackTrace st) =>
              _log.warning('Realtime error', e, st),
        );
    ref.onDispose(subscription.cancel);

    final latest = await repo.fetchMessagesPage(conversationId);
    return Paginated.firstPage(latest, pageSize: kMessagePageSize);
  }

  /// Loads the page of messages before the oldest one shown.
  Future<void> loadOlder() async {
    final current = state.value;
    if (current == null || !current.canLoadMore || current.isEmpty) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final older = await ref
          .read(chatRepositoryProvider)
          .fetchMessagesPage(
            conversationId,
            before: current.items.first.createdAt,
          );
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          items: mergeById(older, latest.items, (m) => m.id),
          hasMore: older.length >= kMessagePageSize,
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

  void _applyChange(RowChange<ChatMessage> change) {
    final current = state.value;
    if (current == null) return;
    final items = switch (change.type) {
      RowChangeType.insert => mergeById(current.items, [
        change.record!,
      ], (m) => m.id),
      RowChangeType.update => [
        for (final m in current.items)
          m.id == change.record!.id ? change.record! : m,
      ],
      RowChangeType.delete =>
        current.items.where((m) => m.id != change.deletedId).toList(),
    };
    state = AsyncData(current.copyWith(items: items));
  }
}
