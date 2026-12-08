import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/log.dart';
import 'notification_service.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // =========================
  // ROLE BASED SIGN UP
  // =========================

  /// Creates the auth user. Everything else (profile row, lawyer row,
  /// practising courts) is created atomically by the `handle_new_user`
  /// database trigger from the metadata below. The server — not the client —
  /// decides the final role: only 'client' or 'lawyer' can be self-selected.
  ///
  /// If email confirmation is enabled, no session is returned; the user must
  /// confirm their email and then sign in.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String? city,
    String? specialty,
    String? fee,
    String? subSpecialties,
    String? experienceYears,
    String? licenseNumber,
    List<String>? courtIds,
  }) async {
    try {
      final isLawyer = role == 'lawyer';

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'role': isLawyer ? 'lawyer' : 'client',
          if (isLawyer) ...{
            'city': city ?? '',
            'specialty': specialty ?? 'General',
            'sub_specialties': subSpecialties ?? '',
            'experience_years': experienceYears ?? '0',
            'fee': fee ?? '0',
            'license_number': licenseNumber ?? '',
            'court_ids': courtIds ?? const <String>[],
          },
        },
      );

      if (response.user == null) {
        return 'Sign-up failed. Please try again.';
      }

      // Only possible when a session exists (email confirmation disabled).
      if (response.session != null) {
        await NotificationService.instance.saveToken();
      }

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e, st) {
      logDebug('Sign-up failed', e, st);
      return 'Something went wrong. Please try again.';
    }
  }

  // =========================
  // LOGIN
  // =========================

  Future<String?> login(String email, String password) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // =========================
      // SAVE FCM TOKEN
      // =========================

      await NotificationService.instance.saveToken();

      return null;
    } on AuthException catch (e) {
      // Supabase auth messages are user-safe ("Invalid login credentials").
      return e.message;
    } catch (e, st) {
      // Never surface raw database / network errors to the user.
      logDebug('Auth request failed', e, st);
      return 'Something went wrong. Please try again.';
    }
  }

  // =========================
  // LOGOUT
  // =========================

  Future<void> logout() async {
    // Unregister this device first, while the session still passes RLS.
    await NotificationService.instance.removeToken();
    await supabase.auth.signOut();
  }
}