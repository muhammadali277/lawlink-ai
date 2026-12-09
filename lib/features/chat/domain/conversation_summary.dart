import 'package:lawlink/core/utils/json_parsing.dart';

/// One row of the `conversation_summaries` view: a conversation with both
/// parties' display data and the caller's unread count, in a single query.
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.clientId,
    required this.lawyerId,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.clientName,
    required this.lawyerName,
    required this.unreadCount,
    required this.isSeen,
    this.lastSenderId,
    this.clientImage,
    this.lawyerImage,
  });

  final String id;
  final String clientId;
  final String lawyerId;
  final String lastMessage;
  final String? lastSenderId;
  final DateTime lastMessageTime;
  final String clientName;
  final String? clientImage;
  final String lawyerName;
  final String? lawyerImage;
  final int unreadCount;

  /// Whether the most recent message has been seen by its receiver.
  final bool isSeen;

  bool isClient(String myId) => clientId == myId;

  String otherPartyId(String myId) => isClient(myId) ? lawyerId : clientId;

  String otherPartyName(String myId) =>
      isClient(myId) ? lawyerName : clientName;

  String? otherPartyImage(String myId) =>
      isClient(myId) ? lawyerImage : clientImage;

  bool lastMessageIsMine(String myId) => lastSenderId == myId;

  factory ConversationSummary.fromMap(Map<String, dynamic> map) {
    final client = (map['client'] as Map?)?.cast<String, dynamic>() ?? const {};
    final lawyer = (map['lawyer'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ConversationSummary(
      id: map['id'] as String,
      clientId: map['client_id'] as String,
      lawyerId: map['lawyer_id'] as String,
      lastMessage: nonEmptyString(map['last_message']) ?? 'No messages yet',
      lastSenderId: map['last_sender_id'] as String?,
      lastMessageTime: parseDateTimeOr(map['last_message_time']),
      clientName: nonEmptyString(client['name']) ?? 'Client',
      clientImage: nonEmptyString(client['profile_image']),
      lawyerName: nonEmptyString(lawyer['name']) ?? 'Lawyer',
      lawyerImage: nonEmptyString(lawyer['profile_image']),
      unreadCount: parseInt(map['unread_count']),
      isSeen: (map['is_seen'] as bool?) ?? false,
    );
  }
}
