import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/profile/data/profile_repository.dart';

class EditProfileScreen
    extends ConsumerStatefulWidget {
  const EditProfileScreen({
    super.key,
  });

  @override
  ConsumerState<EditProfileScreen>
      createState() =>
          _EditProfileScreenState();
}

class _EditProfileScreenState
    extends ConsumerState<EditProfileScreen> {
  ProfileRepository get _profiles => ref.read(profileRepositoryProvider);

  final nameController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final addressController =
      TextEditingController();

  final bioController =
      TextEditingController();

  bool loading = false;

  String? imageUrl;

  XFile? selectedImage;

  Uint8List? imageBytes;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    loadProfile();
  }

  /// Pre-fills the form from the already-loaded current profile (no extra
  /// request; the router guarantees it is loaded on this screen).
  Future<void> loadProfile() async {
    final profile = ref.read(currentProfileProvider).value;
    if (profile == null) return;

    nameController.text = profile.name;
    phoneController.text = profile.phone ?? '';
    addressController.text = profile.address ?? '';
    bioController.text = profile.bio ?? '';
    imageUrl = profile.profileImage;

    if (mounted) setState(() {});
  }

  // =========================
  // PICK IMAGE
  // =========================

  Future<void> pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      final bytes =
          await image.readAsBytes();

      setState(() {
        selectedImage = image;
        imageBytes = bytes;
      });
    }
  }

  // =========================
  // SAVE PROFILE
  // =========================

  Future<void> saveProfile() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    setState(() => loading = true);

    try {
      var uploadedImage = imageUrl;
      if (selectedImage != null) {
        uploadedImage = await _profiles.uploadAvatar(userId: userId, file: selectedImage!);
      }

      await _profiles.updateProfile(
        userId: userId,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        bio: bioController.text.trim(),
        profileImage: uploadedImage,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile Updated Successfully')),
      );
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F7FB),

      appBar: AppBar(
        title:
            const Text("Edit Profile"),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),

        child: Column(
          children: [
            // =====================
            // PROFILE IMAGE
            // =====================

            Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor:
                      Colors.grey[300],

                  backgroundImage:
                      imageBytes != null
                          ? MemoryImage(
                              imageBytes!,
                            )
                          : imageUrl !=
                                  null
                              ? CachedNetworkImageProvider(
                                  imageUrl!,
                                )
                              : null,

                  child:
                      imageBytes ==
                                  null &&
                              imageUrl ==
                                  null
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color:
                                  Colors.white,
                            )
                          : null,
                ),

                Positioned(
                  bottom: 0,
                  right: 0,

                  child:
                      GestureDetector(
                    onTap: pickImage,

                    child: Container(
                      padding:
                          const EdgeInsets
                              .all(10),

                      decoration:
                          const BoxDecoration(
                        color: Color(
                          0xFF2563EB,
                        ),
                        shape:
                            BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.camera_alt,
                        color:
                            Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            buildInput(
              controller:
                  nameController,
              hint: "Full Name",
              icon: Icons.person,
            ),

            const SizedBox(height: 16),

            buildInput(
              controller:
                  phoneController,
              hint: "Phone",
              icon: Icons.phone,
            ),

            const SizedBox(height: 16),

            buildInput(
              controller:
                  addressController,
              hint: "Address",
              icon:
                  Icons.location_on,
            ),

            const SizedBox(height: 16),

            buildInput(
              controller:
                  bioController,
              hint: "Bio",
              icon:
                  Icons.description,
              maxLines: 4,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 56,

              child: ElevatedButton(
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xFF2563EB,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),
                  ),
                ),

                onPressed:
                    loading
                        ? null
                        : saveProfile,

                child:
                    loading
                        ? const CircularProgressIndicator(
                            color:
                                Colors.white,
                          )
                        : const Text(
                            "Save Changes",
                            style:
                                TextStyle(
                              color:
                                  Colors.white,
                              fontSize:
                                  16,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // INPUT FIELD
  // =========================

  Widget buildInput({
    required TextEditingController
        controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,

      decoration: InputDecoration(
        hintText: hint,

        prefixIcon: Icon(icon),

        filled: true,

        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    );
  }
}