import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/lawyers/domain/court_model.dart';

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

  /// Fetches the courts a lawyer already practices in (for the profile
  /// screen). Uses PostgREST's embedded-resource syntax to do the join in one
  /// query instead of two.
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
