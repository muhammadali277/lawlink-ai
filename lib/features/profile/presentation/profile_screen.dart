import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';

import 'package:lawlink/features/profile/presentation/edit_profile_screen.dart';

import 'package:lawlink/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:lawlink/features/profile/presentation/widgets/profile_action_tile.dart';

class ProfileScreen
    extends ConsumerStatefulWidget {

  const ProfileScreen({
    super.key,
  });

  @override
  ConsumerState<ProfileScreen>
      createState() =>
          _ProfileScreenState();
}

class _ProfileScreenState
    extends ConsumerState<ProfileScreen> {

  // The profile is read reactively from currentProfileProvider in build().
  // No fetching in initState: this screen lives inside the shell's
  // IndexedStack, so initState runs while the shell is still building, and
  // refreshing a provider at that moment throws "setState() or
  // markNeedsBuild() called during build".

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

      // The router sends signed-out users to /login.
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final profileAsync = ref.watch(currentProfileProvider);
    final userData = profileAsync.value?.toMap();

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      body:
          userData == null

              ? profileAsync.hasError
                  ? _ProfileLoadError(
                      message: AppException.from(profileAsync.error!).message,
                      onRetry: () => ref.invalidate(currentProfileProvider),
                    )
                  : const Center(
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
                            userData[
                                'profile_image'],

                        name:
                            userData[
                                    'name'] ??
                                'User',

                        email: userData['email'] ?? '',

                        role:
                            userData[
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

                                // Runs in a tap callback (not during build), so
                                // invalidating here is safe. Every widget watching
                                // the profile (drawer, header…) refreshes.
                                if (updated == true && mounted) {
                                  ref.invalidate(currentProfileProvider);
                                  // Lawyer rows are synced by a DB trigger.
                                  ref.invalidate(currentLawyerProvider);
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

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
