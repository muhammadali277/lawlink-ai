import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lawlink/core/logging/app_logger.dart';

const _log = AppLogger('ProfileService');

class ProfileService {
  final supabase = Supabase.instance.client;

  // =========================
  // PICK IMAGE
  // =========================

  Future<XFile?> pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    return picked;
  }

  // =========================
  // UPLOAD PROFILE IMAGE
  // =========================

  Future<String?> uploadProfileImage(
    XFile file,
  ) async {
    try {
      final user =
          supabase.auth.currentUser;

      if (user == null) return null;

      // READ IMAGE BYTES
      final Uint8List bytes =
          await file.readAsBytes();

      // FILE NAME
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${basename(file.name)}';

      final path =
          'profiles/${user.id}/$fileName';

      // UPLOAD TO STORAGE
      await supabase.storage
          .from('profile-images')
          .uploadBinary(
            path,
            bytes,
            fileOptions:
                const FileOptions(
              upsert: true,
            ),
          );

      // PUBLIC URL
      final imageUrl = supabase.storage
          .from('profile-images')
          .getPublicUrl(path);

      return imageUrl;
    } catch (e) {
      _log.warning('Image upload error', e);

      return null;
    }
  }

  // =========================
  // UPDATE PROFILE
  // =========================

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String bio,
    String? profileImage,
  }) async {
    final user =
        supabase.auth.currentUser;

    if (user == null) return;

    // =========================
    // UPDATE PROFILES TABLE
    // =========================

    await supabase
        .from('profiles')
        .update({
          'name': name,
          'phone': phone,
          'address': address,
          'bio': bio,
          'profile_image':
              profileImage,
        })
        .eq('id', user.id);

    // Lawyer rows and appointment display names/images are kept in sync
    // by the profiles_propagate_changes database trigger.
  }
}