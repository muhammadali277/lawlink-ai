import 'package:supabase_flutter/supabase_flutter.dart';

class AdminService {
  final supabase = Supabase.instance.client;

  // =========================
  // GET ALL LAWYERS
  // =========================

  Future<List<Map<String, dynamic>>>
      getLawyers() async {
    final data = await supabase
        .from('lawyers')
        .select()
        .order(
          'created_at',
          ascending: false,
        );

    return List<Map<String, dynamic>>
        .from(data);
  }

  // =========================
  // VERIFY LAWYER
  // =========================

  Future<void> verifyLawyer(
    String lawyerId,
  ) async {
    await supabase
        .from('lawyers')
        .update({
          'verification_status':
              'verified',

          'rejection_reason':
              null,
        })
        .eq('id', lawyerId);
  }

  // =========================
  // REJECT LAWYER
  // =========================

  Future<void> rejectLawyer(
    String lawyerId,
    String reason,
  ) async {
    await supabase
        .from('lawyers')
        .update({
          'verification_status':
              'rejected',

          'rejection_reason':
              reason,
        })
        .eq('id', lawyerId);
  }
}