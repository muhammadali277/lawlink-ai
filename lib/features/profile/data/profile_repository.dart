import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/profile/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  /// Returns null when the user has no profile row (e.g. a broken signup).
  Future<UserProfile?> fetchProfile(String userId) async {
    try {
      final row = await _client.from('profiles').select().eq('id', userId).maybeSingle();
      return row == null ? null : UserProfile.fromMap(row);
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
