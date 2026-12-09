import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/profile/data/profile_service.dart';

class EditProfileScreen
    extends StatefulWidget {
  const EditProfileScreen({
    super.key,
  });

  @override
  State<EditProfileScreen>
      createState() =>
          _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  final ProfileService service =
      ProfileService();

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
  void initState() {
    super.initState();

    loadProfile();
  }

  Future<void> loadProfile() async {
    final user =
        Supabase.instance.client.auth
            .currentUser;

    if (user == null) return;

    final data =
        await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

    nameController.text =
        data['name'] ?? '';

    phoneController.text =
        data['phone'] ?? '';

    addressController.text =
        data['address'] ?? '';

    bioController.text =
        data['bio'] ?? '';

    imageUrl =
        data['profile_image'];

    if (mounted) {
      setState(() {});
    }
  }

  // =========================
  // PICK IMAGE
  // =========================

  Future<void> pickImage() async {
    final image =
        await service.pickImage();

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
    setState(() {
      loading = true;
    });

    String? uploadedImage =
        imageUrl;

    // UPLOAD NEW IMAGE
    if (selectedImage != null) {
      uploadedImage =
          await service
              .uploadProfileImage(
        selectedImage!,
      );
    }

    // UPDATE PROFILE
    await service.updateProfile(
      name:
          nameController.text.trim(),
      phone:
          phoneController.text.trim(),
      address:
          addressController.text
              .trim(),
      bio:
          bioController.text.trim(),
      profileImage:
          uploadedImage,
    );

    if (mounted) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Profile Updated Successfully",
          ),
        ),
      );

      Navigator.pop(context, true);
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
                              ? NetworkImage(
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