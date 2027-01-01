import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(supabaseClientProvider)),
);

/// Admin-only operations. Authorisation is enforced by RLS (`is_admin()`)
/// and the lawyers_protect_columns trigger, not by this class.
class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  Future<List<Lawyer>> fetchAllLawyers() => _guard(() async {
    final rows = await _client
        .from('lawyers')
        .select()
        .order('created_at', ascending: false);
    return rows.map(Lawyer.fromMap).toList();
  });

  /// Any lawyer by id (admins can read every row), or null if missing.
  Future<Lawyer?> fetchLawyer(String lawyerId) => _guard(() async {
    final row = await _client
        .from('lawyers')
        .select()
        .eq('id', lawyerId)
        .maybeSingle();
    return row == null ? null : Lawyer.fromMap(row);
  });

  /// verified_at / verified_by are stamped by the database trigger.
  Future<void> verifyLawyer(String lawyerId) => _guard(() async {
    await _client
        .from('lawyers')
        .update({
          'verification_status': VerificationStatus.verified,
          'rejection_reason': null,
        })
        .eq('id', lawyerId);
  });

  Future<void> rejectLawyer(String lawyerId, String reason) => _guard(() async {
    await _client
        .from('lawyers')
        .update({
          'verification_status': VerificationStatus.rejected,
          'rejection_reason': reason,
        })
        .eq('id', lawyerId);
  });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
