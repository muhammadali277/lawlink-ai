import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../core/app_keys.dart';
import '../core/log.dart';

/// Cross-platform (web / Android / iOS) push-notification setup.
///
/// Responsibilities:
///  * ask for permission,
///  * register this device's FCM token against the signed-in user,
///  * keep the token fresh (onTokenRefresh),
///  * remove the token on logout so a shared device stops receiving pushes,
///  * show foreground messages as a snackbar.
///
/// Uses only `firebase_messaging` APIs — no `dart:html` — so it compiles on
/// every platform.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  bool _listenersAttached = false;
  StreamSubscription<String>? _tokenRefreshSub;

  SupabaseClient get _supabase => Supabase.instance.client;

  // =========================
  // PUBLIC API
  // =========================

  /// Call once after Firebase + Supabase are initialised.
  Future<void> initialize() async {
    if (!await _isSupported()) {
      logDebug('Push notifications are not supported on this platform/browser');
      return;
    }

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (!_isGranted(settings.authorizationStatus)) {
      logDebug('Notification permission not granted');
      return;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    _attachListeners();
    await saveToken();
  }

  /// Stores this device's token for the current user. Safe to call often
  /// (after login/signup); it is an idempotent upsert.
  Future<void> saveToken() async {
    try {
      if (_supabase.auth.currentUser == null) return;
      if (!await _isSupported()) return;

      final settings = await _messaging.getNotificationSettings();
      if (!_isGranted(settings.authorizationStatus)) return;

      final token = await _getToken();
      if (token == null) return;

      await _upsertToken(token);
    } catch (e, st) {
      logDebug('Saving FCM token failed', e, st);
    }
  }

  /// Unregisters this device. Call BEFORE signing out (needs the session to
  /// pass row-level security).
  Future<void> removeToken() async {
    try {
      if (!await _isSupported()) return;
      final token = await _getToken();
      if (token != null && _supabase.auth.currentUser != null) {
        await _supabase.from('device_tokens').delete().eq('fcm_token', token);
      }
      await _messaging.deleteToken();
    } catch (e, st) {
      logDebug('Removing FCM token failed', e, st);
    }
  }

  // =========================
  // INTERNALS
  // =========================

  Future<bool> _isSupported() async {
    try {
      return await _messaging.isSupported();
    } catch (_) {
      return false;
    }
  }

  bool _isGranted(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  String get _platform {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'other';
    }
  }

  Future<String?> _getToken() async {
    if (kIsWeb) {
      return _messaging.getToken(
        vapidKey: Env.fcmVapidKey.isEmpty ? null : Env.fcmVapidKey,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // On iOS an APNs token must exist before an FCM token can be issued.
      final apnsToken = await _messaging.getAPNSToken();
      if (apnsToken == null) return null;
    }
    return _messaging.getToken();
  }

  Future<void> _upsertToken(String token) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    // RPC (not a plain upsert) so a token previously registered by another
    // account on this device is re-assigned instead of failing RLS.
    await _supabase.rpc(
      'register_device_token',
      params: {'p_token': token, 'p_platform': _platform},
    );
  }

  void _attachListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;

    _tokenRefreshSub = _messaging.onTokenRefresh.listen(
      (token) => _upsertToken(token).catchError(
        (Object e) => logDebug('Token refresh upsert failed', e),
      ),
    );

    FirebaseMessaging.onMessage.listen(_showForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      // Deep-linking to the related chat/appointment arrives with the router
      // refactor (Phase 2/4). For now we just log the payload type.
      logDebug('Notification opened: ${message.data['type']}');
    });
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title == null && body == null) return;

    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E3A8A),
        content: Text(
          [title, body].whereType<String>().join('\n'),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  /// For tests / hot-restart hygiene.
  @visibleForTesting
  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _listenersAttached = false;
  }
}
