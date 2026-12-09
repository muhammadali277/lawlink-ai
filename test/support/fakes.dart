import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/supabase/realtime_changes.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_filters.dart';
import 'package:lawlink/features/notifications/data/notification_repository.dart';
import 'package:lawlink/features/notifications/data/notify_service.dart';
import 'package:lawlink/features/notifications/domain/app_notification.dart';

/// Never used for network calls; only satisfies repository constructors.
final unusedSupabaseClient = SupabaseClient(
  'http://localhost:54321',
  'test-anon-key',
);

AppNotification notification(
  String id,
  DateTime createdAt, {
  bool read = false,
}) => AppNotification.fromMap({
  'id': id,
  'title': 'Title $id',
  'body': 'Body',
  'is_read': read,
  'created_at': createdAt.toUtc().toIso8601String(),
});

ChatMessage message(String id, DateTime createdAt) => ChatMessage.fromMap({
  'id': id,
  'conversation_id': 'conv',
  'sender_id': 'a',
  'receiver_id': 'b',
  'content': 'msg $id',
  'created_at': createdAt.toUtc().toIso8601String(),
});

Lawyer lawyer(String id) => Lawyer.fromMap({'id': id, 'name': 'Lawyer $id'});

/// Serves pages from an in-memory list, newest first, keyed by `before`.
class FakeNotificationRepository extends NotificationRepository {
  FakeNotificationRepository(this.all, {this.unread = 0})
    : super(unusedSupabaseClient);

  final List<AppNotification> all; // newest first
  int unread;
  final changes = StreamController<RowChange<AppNotification>>.broadcast();
  final requestedCursors = <DateTime?>[];
  int countQueries = 0;

  @override
  Future<List<AppNotification>> fetchPage(
    String userId, {
    DateTime? before,
    int limit = 20,
  }) async {
    // The real repositories send `before.toUtc()`; record the same instant.
    requestedCursors.add(before?.toUtc());
    return all
        .where((n) => before == null || n.createdAt.isBefore(before))
        .take(limit)
        .toList();
  }

  @override
  Future<int> countUnread(String userId) async {
    countQueries++;
    return unread;
  }

  @override
  Stream<RowChange<AppNotification>> watchChanges(String userId) =>
      changes.stream;

  Future<void> dispose() => changes.close();
}

class FakeLawyerRepository extends LawyerRepository {
  FakeLawyerRepository(this.total) : super(unusedSupabaseClient);

  final int total;
  final calls = <({int offset, LawyerFilters filters})>[];

  @override
  Future<List<Lawyer>> fetchVerifiedLawyersPage({
    int offset = 0,
    int limit = 20,
    LawyerFilters filters = const LawyerFilters(),
  }) async {
    calls.add((offset: offset, filters: filters));
    final end = offset + limit > total ? total : offset + limit;
    return [for (var i = offset; i < end; i++) lawyer('l$i')];
  }
}

/// Holds messages oldest → newest; pages are taken from the end.
class FakeChatRepository extends ChatRepository {
  FakeChatRepository(this.all)
    : super(unusedSupabaseClient, NotifyService(unusedSupabaseClient));

  final List<ChatMessage> all; // oldest → newest
  final changes = StreamController<RowChange<ChatMessage>>.broadcast();

  Future<void> dispose() => changes.close();
  final requestedCursors = <DateTime?>[];

  @override
  Future<List<ChatMessage>> fetchMessagesPage(
    String conversationId, {
    DateTime? before,
    int limit = kMessagePageSize,
  }) async {
    // The real repositories send `before.toUtc()`; record the same instant.
    requestedCursors.add(before?.toUtc());
    final older = all
        .where((m) => before == null || m.createdAt.isBefore(before))
        .toList();
    final start = older.length > limit ? older.length - limit : 0;
    return older.sublist(start);
  }

  @override
  Stream<RowChange<ChatMessage>> watchMessageChanges(String conversationId) =>
      changes.stream;
}

/// Lets realtime events and async state updates settle.
Future<void> pump() => Future<void>.delayed(Duration.zero);
