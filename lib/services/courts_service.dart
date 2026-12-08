import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/court_model.dart';

class CourtsService {
  final _client = Supabase.instance.client;

  /// Loads every active court once. Even covering all of Pakistan this
  /// table is small (low thousands of rows at most), so it's cheaper to
  /// fetch it once on the signup screen and filter/group client-side
  /// than to round-trip the network for every dropdown change.
  Future<List<CourtModel>> fetchAllCourts() async {
    final response = await _client
        .from('pakistan_courts')
        .select()
        .eq('is_active', true)
        .order('province')
        .order('city')
        .order('court_name');

    return (response as List)
        .map((row) => CourtModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Saves every selected court for a lawyer in one round trip via the
  /// `add_lawyer_courts` SQL function (see pakistan_courts_schema_fix.sql).
  /// Runs with the caller's own permissions, so the existing
  /// "Lawyer can insert own courts" RLS policy still applies.
  Future<void> saveLawyerCourts({
    required String lawyerId,
    required List<String> courtIds,
  }) async {
    if (courtIds.isEmpty) return;

    await _client.rpc('add_lawyer_courts', params: {
      'p_lawyer_id': lawyerId,
      'p_court_ids': courtIds,
    });
  }

  /// Fetches the courts a lawyer already practices in — for Phase 4.5
  /// (profile screen). Uses PostgREST's embedded-resource syntax to do
  /// the join in one query instead of two.
  Future<List<CourtModel>> fetchCourtsForLawyer(String lawyerId) async {
    final response = await _client
        .from('lawyer_courts')
        .select('pakistan_courts(*)')
        .eq('lawyer_id', lawyerId);

    return (response as List)
        .map((row) => CourtModel.fromMap(
              row['pakistan_courts'] as Map<String, dynamic>,
            ))
        .toList();
  }
}