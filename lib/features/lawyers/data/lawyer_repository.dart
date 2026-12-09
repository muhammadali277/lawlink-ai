import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_filters.dart';

final lawyerRepositoryProvider = Provider<LawyerRepository>(
  (ref) => LawyerRepository(ref.watch(supabaseClientProvider)),
);

/// Lawyer directory, lawyer profiles and the Pakistan courts reference data.
class LawyerRepository {
  LawyerRepository(this._client);

  final SupabaseClient _client;

  /// One page of the directory shown to clients, filtered server-side.
  /// Ordered by name then id so offsets are stable between pages.
  Future<List<Lawyer>> fetchVerifiedLawyersPage({
    int offset = 0,
    int limit = kPageSize,
    LawyerFilters filters = const LawyerFilters(),
  }) =>
      _guard(() async {
        var query = _client
            .from('lawyers')
            .select()
            .eq('verification_status', VerificationStatus.verified);
        if (filters.city != null) query = query.eq('city', filters.city!);
        if (filters.specialty != null) query = query.eq('specialty', filters.specialty!);
        final term = filters.searchTerm;
        if (term != null) {
          query = query.or('name.ilike.%$term%,specialty.ilike.%$term%,city.ilike.%$term%');
        }
        final rows = await query
            .order('name', ascending: true)
            .order('id', ascending: true)
            .range(offset, offset + limit - 1);
        return rows.map(Lawyer.fromMap).toList();
      });

  /// A single lawyer, or null if not visible / not found.
  Future<Lawyer?> fetchLawyer(String id) => _guard(() async {
        final row = await _client.from('lawyers').select().eq('id', id).maybeSingle();
        return row == null ? null : Lawyer.fromMap(row);
      });

  /// Every active court, sorted for the signup pickers. The table is small,
  /// so it is loaded once and filtered client-side.
  Future<List<Court>> fetchAllCourts() => _guard(() async {
        final rows = await _client
            .from('pakistan_courts')
            .select()
            .eq('is_active', true)
            .order('province')
            .order('city')
            .order('court_name');
        return rows.map(Court.fromMap).toList();
      });

  /// Courts a lawyer practises in (single query via an embedded join).
  Future<List<Court>> fetchCourtsForLawyer(String lawyerId) => _guard(() async {
        final rows = await _client
            .from('lawyer_courts')
            .select('pakistan_courts(*)')
            .eq('lawyer_id', lawyerId);
        return rows
            .map((row) => Court.fromMap(row['pakistan_courts'] as Map<String, dynamic>))
            .toList();
      });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
