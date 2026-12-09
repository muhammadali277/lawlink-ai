import 'package:lawlink/core/utils/json_parsing.dart';

class AppNotification {

  final String id;

  final String title;

  final String body;

  final String type;

  final bool isRead;

  final String? relatedId;

  final DateTime createdAt;

  AppNotification({

    required this.id,

    required this.title,

    required this.body,

    required this.type,

    required this.isRead,

    required this.relatedId,

    required this.createdAt,
  });

  factory AppNotification.fromMap(
    Map<String, dynamic> map,
  ) {

    return AppNotification(

      id: map['id'],

      title: map['title'],

      body: map['body'],

      type: map['type'] ?? 'general',

      isRead:
          map['is_read'] ?? false,

      relatedId:
          map['related_id'],

      createdAt: parseDateTimeOr(map['created_at']),
    );
  }
}