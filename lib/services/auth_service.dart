import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/log.dart';
import 'notification_service.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // =========================
  // ROLE BASED SIGN UP
  // =========================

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
    String? courtType,
    String? licenseNumber,
    List<String>? courtIds,
  }) async {
    try {
      // =========================
      // AUTH SIGNUP
      // =========================

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        return "Signup failed";
      }

      // =========================
      // PROFILE INSERT
      // =========================

      await supabase.from('profiles').insert({
        'id': user.id,
        'name': name,
        'email': email,
        'role': role,
      });

      // =========================
      // LAWYER INSERT
      // =========================

      if (role == 'lawyer') {
        await supabase.from('lawyers').insert({
          'id': user.id,
          'name': name,
          'email': email,
          'city': city?.trim().isNotEmpty == true ? city : 'Unknown',
          'specialty': specialty ?? 'General',
          'sub_specialties': subSpecialties ?? '',

          // court_type is being phased out in favor of the
          // lawyer_courts table (Phase 4). Only set it if it's
          // explicitly passed in — don't fake a default like the
          // old 'HC' fallback did, since that would misrepresent
          // every new lawyer's actual courts.
          'court_type': courtType,

          'license_number': licenseNumber ?? '',
          'experience_years': int.tryParse(experienceYears ?? '0') ?? 0,
          'fee': int.tryParse(fee ?? '0') ?? 0,

          // VERIFICATION
          'verification_status': 'pending',
          'rejection_reason': null,
        });

        // =========================
        // SAVE PRACTICING COURTS
        // =========================

        if (courtIds != null && courtIds.isNotEmpty) {
          try {
            await supabase.rpc('add_lawyer_courts', params: {
              'p_lawyer_id': user.id,
              'p_court_ids': courtIds,
            });
          } catch (e) {
            // Don't fail the whole signup over this — the account
            // and lawyer profile already exist at this point. The
            // lawyer can re-add courts from their profile screen if
            // this silently failed (e.g. a network blip).
            debugPrint('Failed to save lawyer courts: $e');
          }
        }
      }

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