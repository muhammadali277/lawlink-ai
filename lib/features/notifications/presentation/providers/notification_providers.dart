import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/notifications/data/notification_repository.dart';
import 'package:lawlink/features/notifications/domain/app_notification.dart';

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
});

/// Derived from [notificationsProvider], so it shares the same realtime
/// subscription instead of opening a second one.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? const [];
  return list.where((n) => !n.isRead).length;
});
