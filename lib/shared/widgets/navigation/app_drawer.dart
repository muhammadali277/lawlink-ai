import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/shared/widgets/navigation/drawer_header.dart';
import 'package:lawlink/shared/widgets/navigation/drawer_section_title.dart';
import 'package:lawlink/shared/widgets/navigation/drawer_tile.dart';

class AppDrawer extends ConsumerWidget {

  final String currentRoute;

  final String role;

  const AppDrawer({

    super.key,

    required this.currentRoute,

    required this.role,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild only when the profile itself changes, not on loading flags.
    final profile = ref.watch(currentProfileProvider.select((p) => p.value));
    final data = profile?.toMap();

        final name =
            data?['name'] ??
                'User';

        final profileImage =
            data?[
                'profile_image'];

        final email =
            profile?.email ?? '';

        return Drawer(

          backgroundColor:
              Colors.white,

          child: SafeArea(

            child: Column(

              children: [

                // =========================
                // HEADER
                // =========================

                DrawerHeaderWidget(

                  name: name,

                  email: email,

                  role: role,

                  profileImage:
                      profileImage,
                ),

                // =========================
                // BODY
                // =========================

                Expanded(

                  child:
                      SingleChildScrollView(

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        // =====================
                        // MAIN
                        // =====================

                        const DrawerSectionTitle(
                          title: 'Main',
                        ),

                        // =========================
                        // LAWYER MENU
                        // =========================

                        if (role ==
                            'lawyer') ...[

                          DrawerTile(

                            title:
                                'Dashboard',

                            icon: Icons
                                .dashboard_rounded,

                            isActive:
                                currentRoute ==
                                    'dashboard',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              if (currentRoute !=
                                  'dashboard') {

                                context.go(AppRoutes.lawyer(LawyerTab.dashboard));
                              }
                            },
                          ),

                          DrawerTile(

                            title:
                                'Appointments',

                            icon: Icons
                                .calendar_month_rounded,

                            isActive:
                                currentRoute ==
                                    'appointments',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              if (currentRoute !=
                                  'appointments') {

                                context.go(AppRoutes.lawyer(LawyerTab.appointments));
                              }
                            },
                          ),

                          DrawerTile(

                            title:
                                'Manage Slots',

                            icon: Icons
                                .schedule_rounded,

                            isActive:
                                currentRoute ==
                                    'slots',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              if (currentRoute !=
                                  'slots') {

                                context.push(AppRoutes.lawyerSlots);
                              }
                            },
                          ),
                        ],

                        // =========================
                        // CLIENT MENU
                        // =========================

                        if (role ==
                            'client') ...[

                          DrawerTile(

                            title:
                                'Dashboard',

                            icon: Icons
                                .dashboard_rounded,

                            isActive:
                                currentRoute ==
                                    'dashboard',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              context.go(AppRoutes.client(ClientTab.home));
                            },
                          ),

                          DrawerTile(

                            title:
                                'Find Lawyers',

                            icon: Icons
                                .search_rounded,

                            isActive:
                                currentRoute ==
                                    'find_lawyers',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              context.go(AppRoutes.client(ClientTab.home));
                            },
                          ),

                          DrawerTile(

                            title:
                                'Appointments',

                            icon: Icons
                                .calendar_month_rounded,

                            isActive:
                                currentRoute ==
                                    'appointments',

                            onTap: () {

                              Navigator.pop(
                                context,
                              );

                              context.go(AppRoutes.client(ClientTab.appointments));
                            },
                          ),
                        ],

                        // =========================
                        // COMMON MENU
                        // =========================

                        DrawerTile(

                          title:
                              'Messages',

                          icon: Icons
                              .chat_bubble_outline_rounded,

                          isActive:
                              currentRoute ==
                                  'messages',

                          onTap: () {

                            Navigator.pop(
                              context,
                            );

                            if (role ==
                                'client') {

                              context.go(AppRoutes.client(ClientTab.chats));

                            } else {

                              context.go(AppRoutes.lawyer(LawyerTab.chats));
                            }
                          },
                        ),

                        DrawerTile(

                          title:
                              'Notifications',

                          icon: Icons
                              .notifications_none_rounded,

                          isActive:
                              currentRoute ==
                                  'notifications',

                          onTap: () {

                            Navigator.pop(
                              context,
                            );

                            context.push(AppRoutes.notifications);
                          },
                        ),

                        // =====================
                        // ACCOUNT
                        // =====================

                        const DrawerSectionTitle(
                          title: 'Account',
                        ),

                        DrawerTile(

                          title:
                              'Profile',

                          icon: Icons
                              .person_outline_rounded,

                          isActive:
                              currentRoute ==
                                  'profile',

                          onTap: () {

                            Navigator.pop(
                              context,
                            );

                            if (role ==
                                'client') {

                              context.go(AppRoutes.client(ClientTab.profile));

                            } else {

                              context.go(AppRoutes.lawyer(LawyerTab.profile));
                            }
                          },
                        ),

                        DrawerTile(

                          title:
                              'Logout',

                          icon: Icons
                              .logout_rounded,

                          activeColor:
                              Colors.red,

                        onTap: () async {
                          // Read before awaiting: the drawer is disposed once it closes.
                          final auth = ref.read(authRepositoryProvider);


                          Navigator.pop(
                            context,
                          );

                          final shouldLogout =
                              await showDialog<bool>(

                            context: context,

                            builder: (context) {

                              return AlertDialog(

                                shape:
                                    RoundedRectangleBorder(

                                  borderRadius:
                                      BorderRadius.circular(
                                    24,
                                  ),
                                ),

                                title: const Text(
                                  'Logout',
                                ),

                                content: const Text(
                                  'Are you sure you want to logout?',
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
                                      'Cancel',
                                    ),
                                  ),

                                  ElevatedButton(

                                    style:
                                        ElevatedButton.styleFrom(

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
                                      'Logout',
                                    ),
                                  ),
                                ],
                              );
                            },
                          );

                          if (shouldLogout ==
                              true) {

                            await auth.signOut(); // router redirects to /login
                          }
                        },
                      ),

                        const SizedBox(
                          height: 24,
                        ),
                      ],
                    ),
                  ),
                ),

                // =========================
                // FOOTER
                // =========================

                Padding(

                  padding:
                      const EdgeInsets.only(
                    bottom: 18,
                  ),

                  child: Text(

                    'LawLink v1.0.0',

                    style: TextStyle(

                      color: Colors
                          .grey
                          .shade500,

                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
  }
}
