import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/notifications/domain/app_notification.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(supabaseClientProvider)),
);

/// The in-app notification inbox. Notifications are created server-side by
/// the `notify` Edge Function; users can only read and mark them.
class NotificationRepository {
  NotificationRepository(this._client);

  final SupabaseClient _client;

  Stream<List<AppNotification>> watchNotifications(String userId) => _client
      .from('notifications')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .map((rows) => rows.map(AppNotification.fromMap).toList())
      .handleError((Object e, StackTrace st) => throw AppException.from(e, st));

  Stream<int> watchUnreadCount(String userId) =>
      watchNotifications(userId).map((list) => list.where((n) => !n.isRead).length);

  Future<void> markAsRead(String notificationId) async {
    try {
      await _client.from('notifications').update({'is_read': true}).eq('id', notificationId);
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }

  /// One request instead of one per notification.
  Future<void> markAllAsRead(String userId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
