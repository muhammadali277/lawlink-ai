import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/notifications/domain/notification_model.dart';

class AppNotificationService {

  final supabase =
      Supabase.instance.client;

  // =========================
  // STREAM NOTIFICATIONS
  // =========================

  Stream<List<AppNotification>>
      streamNotifications() {

    final user =
        supabase.auth.currentUser;

    if (user == null) {

      return Stream.value([]);
    }

    return supabase

        .from('notifications')

        .stream(
          primaryKey: ['id'],
        )

        .eq(
          'user_id',
          user.id,
        )

        .order(
          'created_at',
          ascending: false,
        )

        .map(
          (data) => data
              .map(
                (e) =>
                    AppNotification
                        .fromMap(e),
              )
              .toList(),
        );
  }

  // =========================
  // MARK AS READ
  // =========================

  Future<void> markAsRead(
    String notificationId,
  ) async {

    await supabase
        .from('notifications')
        .update({
      'is_read': true,
    }).eq(
          'id',
          notificationId,
        );
  }

  // =========================
  // UNREAD COUNT
  // =========================

  Stream<int> unreadCount() {

    final user =
        supabase.auth.currentUser;

    if (user == null) {

      return Stream.value(0);
    }

    return supabase

        .from('notifications')

        .stream(
          primaryKey: ['id'],
        )

        .eq(
          'user_id',
          user.id,
        )

        .map(
          (data) => data
              .where(
                (e) =>
                    e['is_read'] ==
                    false,
              )
              .length,
        );
  }

  // Notifications are created server-side only (the `notify` Edge Function),
  // so a user can never write notifications into someone else's inbox.
}
