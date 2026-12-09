import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/core/supabase/realtime_changes.dart';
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

  /// Newest-first page using a keyset cursor: pass the `createdAt` of the
  /// last item already loaded as [before]. Unlike offsets, keyset pages stay
  /// correct while new notifications keep arriving at the top.
  Future<List<AppNotification>> fetchPage(
    String userId, {
    DateTime? before,
    int limit = kPageSize,
  }) =>
      _guard(() async {
        var query = _client.from('notifications').select().eq('user_id', userId);
        if (before != null) {
          query = query.lt('created_at', before.toUtc().toIso8601String());
        }
        final rows = await query.order('created_at', ascending: false).limit(limit);
        return rows.map(AppNotification.fromMap).toList();
      });

  /// Exact unread count without downloading rows (HEAD-style count query).
  Future<int> countUnread(String userId) => _guard(() async {
        final response = await _client
            .from('notifications')
            .select('id')
            .eq('user_id', userId)
            .eq('is_read', false)
            .count(CountOption.exact);
        return response.count;
      });

  /// Inserts/updates/deletes as they happen (no initial snapshot).
  Stream<RowChange<AppNotification>> watchChanges(String userId) => watchRowChanges(
        _client,
        table: 'notifications',
        column: 'user_id',
        value: userId,
        fromMap: AppNotification.fromMap,
      );

  Future<void> markAsRead(String notificationId) => _guard(() async {
        await _client.from('notifications').update({'is_read': true}).eq('id', notificationId);
      });

  /// One request instead of one per notification.
  Future<void> markAllAsRead(String userId) => _guard(() async {
        await _client
            .from('notifications')
            .update({'is_read': true})
            .eq('user_id', userId)
            .eq('is_read', false);
      });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
