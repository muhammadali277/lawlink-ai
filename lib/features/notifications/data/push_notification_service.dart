import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/config/env.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/navigation/app_keys.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService(
    ref.watch(supabaseClientProvider),
    FirebaseMessaging.instance,
  );
  ref.onDispose(service.dispose);
  return service;
});

const _log = AppLogger('Push');

/// Cross-platform (web / Android / iOS) push notifications via FCM.
///
///  * asks for permission,
///  * registers this device's token for the signed-in user (RPC),
///  * keeps the token fresh and removes it on logout,
///  * shows foreground messages as a snackbar.
///
/// Uses only `firebase_messaging` APIs (no `dart:html`), so it compiles for
/// every platform. Every public method is safe to call on unsupported
/// platforms — it simply does nothing.
class PushNotificationService {
  PushNotificationService(this._client, this._messaging);

  final SupabaseClient _client;
  final FirebaseMessaging _messaging;

  bool? _supported;
  bool _listenersAttached = false;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  // =========================
  // PUBLIC API
  // =========================

  /// Call once at startup (after Firebase + Supabase are initialised).
  Future<void> initialize() async {
    if (!await isSupported()) return;

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    _log.info('Permission: ${settings.authorizationStatus.name}');
    if (!_isGranted(settings.authorizationStatus)) return;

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

  /// Whether FCM can work in this environment. The result is cached.
  Future<bool> isSupported() async {
    if (_supported != null) return _supported!;
    try {
      _supported = await _messaging.isSupported();
    } catch (e, st) {
      _log.warning('FCM support check threw', e, st);
      _supported = false;
    }
    if (_supported == false) {
      _log.info(
        kIsWeb
            ? 'FCM reports this browser context as unsupported. Web push needs a '
                  'secure context (https or localhost) with Service Worker, Push API '
                  'and Notification support. If this happens only under '
                  '`flutter run -d chrome`, test with `flutter run -d web-server '
                  '--web-port 3000` and open http://localhost:3000 in your normal Chrome.'
            : 'FCM is not supported on this platform.',
      );
    }
    return _supported!;
  }

  /// Registers this device for the current user. Idempotent; safe to call
  /// after every login.
  Future<void> saveToken() async {
    try {
      if (_client.auth.currentUser == null) return;
      if (!await isSupported()) return;

      final settings = await _messaging.getNotificationSettings();
      if (!_isGranted(settings.authorizationStatus)) return;

      final token = await _getToken();
      if (token != null) await _registerToken(token);
    } catch (e, st) {
      _log.warning('Saving FCM token failed', e, st);
    }
  }

  /// Unregisters this device. Call BEFORE signing out (RLS needs the session).
  Future<void> removeToken() async {
    try {
      if (!await isSupported()) return;
      final token = await _getToken();
      if (token != null && _client.auth.currentUser != null) {
        await _client.from('device_tokens').delete().eq('fcm_token', token);
      }
      await _messaging.deleteToken();
    } catch (e, st) {
      _log.warning('Removing FCM token failed', e, st);
    }
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    _listenersAttached = false;
  }

  // =========================
  // INTERNALS
  // =========================

  bool _isGranted(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  String get _platform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'other',
    };
  }

  Future<String?> _getToken() async {
    if (kIsWeb) {
      return _messaging.getToken(
        vapidKey: Env.fcmVapidKey.isEmpty ? null : Env.fcmVapidKey,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS needs an APNs token before FCM can issue one.
      if (await _messaging.getAPNSToken() == null) return null;
    }
    return _messaging.getToken();
  }

  Future<void> _registerToken(String token) async {
    if (_client.auth.currentUser == null) return;
    // RPC (not a plain upsert) so a token previously registered by another
    // account on this device is re-assigned instead of failing RLS.
    await _client.rpc(
      'register_device_token',
      params: {'p_token': token, 'p_platform': _platform},
    );
  }

  void _attachListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;

    _subscriptions
      ..add(
        _messaging.onTokenRefresh.listen((token) {
          _registerToken(token).catchError(
            (Object e, StackTrace st) =>
                _log.warning('Token refresh failed', e, st),
          );
        }),
      )
      ..add(FirebaseMessaging.onMessage.listen(_showForegroundMessage))
      ..add(
        FirebaseMessaging.onMessageOpenedApp.listen((message) {
          // Deep-linking into the related chat/appointment is added with the
          // router in a later step; the payload carries `type` + ids.
          _log.info('Notification opened: ${message.data['type']}');
        }),
      );
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title =
        message.notification?.title ?? message.data['title'] as String?;
    final body = message.notification?.body ?? message.data['body'] as String?;
    if (title == null && body == null) return;

    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text([title, body].whereType<String>().join('\n')),
      ),
    );
  }
}
