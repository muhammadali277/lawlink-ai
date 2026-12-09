import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/profile/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

/// Reads and updates `public.profiles` and the user's avatar in Storage.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  static const _avatarBucket = 'profile-images';

  /// Returns null when the user has no profile row (e.g. a broken signup).
  Future<UserProfile?> fetchProfile(String userId) => _guard(() async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : UserProfile.fromMap(row);
  });

  /// Updates the caller's own profile. The lawyer row and the name/photo
  /// copies on appointments are synced by the `profiles_propagate_changes`
  /// trigger; `role` and `email` are protected server-side.
  Future<void> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String address,
    required String bio,
    String? profileImage,
  }) => _guard(() async {
    await _client
        .from('profiles')
        .update({
          'name': name,
          'phone': phone,
          'address': address,
          'bio': bio,
          'profile_image': profileImage,
        })
        .eq('id', userId);
  });

  /// Uploads an avatar to `profile-images/profiles/<userId>/…` (the only
  /// folder Storage policies let the user write) and returns its public URL.
  Future<String> uploadAvatar({required String userId, required XFile file}) =>
      _guard(() async {
        final bytes = await file.readAsBytes();
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.name)}';
        final path = 'profiles/$userId/$fileName';

        await _client.storage
            .from(_avatarBucket)
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                upsert: true,
                // The bucket only accepts image MIME types.
                contentType: file.mimeType ?? _mimeFromName(file.name),
              ),
            );
        return _client.storage.from(_avatarBucket).getPublicUrl(path);
      });

  static String _mimeFromName(String name) =>
      switch (p.extension(name).toLowerCase()) {
        '.png' => 'image/png',
        '.webp' => 'image/webp',
        '.gif' => 'image/gif',
        '.heic' => 'image/heic',
        _ => 'image/jpeg',
      };

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
