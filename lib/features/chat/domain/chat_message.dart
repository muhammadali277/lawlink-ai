import 'package:lawlink/core/utils/json_parsing.dart';

/// Typed row of `public.messages`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.isSeen,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String receiverId;
  final String content;
  final bool isSeen;
  final DateTime createdAt;

  /// Longest message the composer accepts.
  static const maxLength = 2000;

  /// Why [draft] cannot be sent, or null when it can. Blank drafts are not
  /// errors: the composer simply ignores them.
  static String? validateDraft(String draft) => draft.trim().length > maxLength
      ? 'Messages can be at most $maxLength characters.'
      : null;

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: map['id'] as String,
    conversationId: map['conversation_id'] as String,
    senderId: map['sender_id'] as String,
    receiverId: map['receiver_id'] as String,
    content: (map['content'] as String?) ?? '',
    isSeen: (map['is_seen'] as bool?) ?? false,
    createdAt: parseDateTimeOr(map['created_at']),
  );
}
