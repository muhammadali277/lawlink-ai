import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';

/// The chat list, loaded in one query from `conversation_summaries`.
final conversationSummariesProvider = StreamProvider<List<ConversationSummary>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(chatRepositoryProvider).watchConversationSummaries(userId);
});

/// Unread messages addressed to the signed-in user (tab badge).
final unreadMessageCountProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(0);
  return ref.watch(chatRepositoryProvider).watchUnreadCount(userId);
});

/// Messages of one conversation. Auto-disposed when the chat closes, which
/// also closes its realtime channel.
final conversationMessagesProvider =
    StreamProvider.autoDispose.family<List<ChatMessage>, String>(
  (ref, conversationId) => ref.watch(chatRepositoryProvider).watchMessages(conversationId),
);
