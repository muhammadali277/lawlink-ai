import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/notifications/data/push_notification_service.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(pushNotificationServiceProvider),
  ),
);

const _log = AppLogger('AuthRepository');

/// All authentication goes through here. Widgets never touch
/// `supabase.auth` directly.
class AuthRepository {
  AuthRepository(this._client, this._push);

  final SupabaseClient _client;
  final PushNotificationService _push;

  Stream<AuthState> authStateChanges() => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e, st) {
      _log.warning('Sign-in failed', e, st);
      throw AppException.from(e, st);
    }
    unawaited(_push.saveToken());
  }

  /// Profile, lawyer row and courts are created by the `handle_new_user`
  /// database trigger from [SignUpRequest.toMetadata].
  Future<SignUpOutcome> signUp(SignUpRequest request) async {
    final AuthResponse response;
    try {
      response = await _client.auth.signUp(
        email: request.email,
        password: request.password,
        data: request.toMetadata(),
      );
    } catch (e, st) {
      _log.warning('Sign-up failed', e, st);
      throw AppException.from(e, st);
    }

    if (response.user == null) {
      throw const AuthenticationException('Sign-up failed. Please try again.');
    }
    if (response.session == null) return SignUpOutcome.confirmationRequired;

    unawaited(_push.saveToken());
    return SignUpOutcome.signedIn;
  }

  /// Unregisters this device from push first (needs the session for RLS),
  /// then signs out. The router redirects to /login automatically.
  Future<void> signOut() async {
    await _push.removeToken();
    try {
      await _client.auth.signOut();
    } catch (e, st) {
      _log.warning('Sign-out failed', e, st);
      throw AppException.from(e, st);
    }
  }
}
