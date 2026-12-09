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
