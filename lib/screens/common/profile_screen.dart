import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';

import '../../services/role_service.dart';

import 'edit_profile_screen.dart';

import '../../widgets/profile/profile_header_card.dart';
import '../../widgets/profile/profile_action_tile.dart';

class ProfileScreen
    extends StatefulWidget {

  const ProfileScreen({
    super.key,
  });

  @override
  State<ProfileScreen>
      createState() =>
          _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  final RoleService roleService =
      RoleService();

  Map<String, dynamic>? userData;

  @override
  void initState() {

    super.initState();

    loadUser();
  }

  Future<void> loadUser() async {

    final data =
        await roleService
            .getUserData();

    if (mounted) {

      setState(() {

        userData = data;
      });
    }
  }

  // =========================
  // LOGOUT
  // =========================

  Future<void> logout() async {

    final confirm =
        await showDialog<bool>(

      context: context,

      builder: (context) {

        return AlertDialog(

          shape:
              RoundedRectangleBorder(

            borderRadius:
                BorderRadius.circular(
              22,
            ),
          ),

          title: const Text(
            "Logout",
          ),

          content: const Text(
            "Are you sure you want to logout?",
          ),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.pop(
                  context,
                  false,
                );
              },

              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton(

              style:
                  ElevatedButton
                      .styleFrom(

                 backgroundColor:
                                   const Color(
                                       0xFF1E3A8A,
                                      ),
              ),

              onPressed: () {

                Navigator.pop(
                  context,
                  true,
                );
              },

              child: const Text(
                "Logout",
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {

      await AuthService().logout();

      if (mounted) {

        Navigator.of(context)
            .popUntil(

          (route) =>
              route.isFirst,
        );
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final user =
        Supabase.instance.client
            .auth.currentUser;

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      body:
          userData == null

              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )

              : SingleChildScrollView(

                  child: Column(

                    children: [

                      // =====================
                      // HEADER
                      // =====================

                      ProfileHeaderCard(

                        imageUrl:
                            userData![
                                'profile_image'],

                        name:
                            userData![
                                    'name'] ??
                                'User',

                        email:
                            user
                                    ?.email ??
                                '',

                        role:
                            userData![
                                    'role'] ??
                                'user',

                        onEdit: () {},
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      // =====================
                      // ACTIONS
                      // =====================

                      Padding(

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                        ),

                        child: Column(

                          children: [

                            // EDIT PROFILE

                            ProfileActionTile(

                              icon:
                                  Icons.edit,

                              title:
                                  'Edit Profile',

                              iconColor:
                                  const Color(
                                0xFF1E3A8A,
                              ),

                              onTap:
                                  () async {

                                final updated =
                                    await Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder:
                                        (_) =>
                                            const EditProfileScreen(),
                                  ),
                                );

                                if (updated ==
                                    true) {

                                  loadUser();
                                }
                              },
                            ),

                            // PERSONAL INFO

                            ProfileActionTile(

                              icon:
                                  Icons.person_outline,

                              title:
                                  'Personal Information',

                              iconColor:
                                  const Color(
                                0xFF1E3A8A,
                              ),

                              onTap: () {

                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(

                                  const SnackBar(

                                    content: Text(
                                      'Coming Soon',
                                    ),
                                  ),
                                );
                              },
                            ),

                            // HELP & SUPPORT

                            ProfileActionTile(

                              icon:
                                  Icons.help_outline,

                              title:
                                  'Help & Support',

                              iconColor:
                                  Colors.orange,

                              onTap: () {

                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(

                                  const SnackBar(

                                    content: Text(
                                      'Coming Soon',
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(
                              height: 12,
                            ),

                            // LOGOUT

                            ProfileActionTile(

                              icon:
                                  Icons.logout,

                              title:
                                  'Logout',

                              iconColor:
                                  Colors.red,

                              onTap:
                                  logout,
                            ),

                            const SizedBox(
                              height: 40,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}