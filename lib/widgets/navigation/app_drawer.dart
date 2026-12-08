import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';

import '../../screens/common/profile_screen.dart';
import '../../screens/common/notification_screen.dart';
import '../../screens/common/chat_list_screen.dart';

import '../../screens/lawyer/lawyer_dashboard.dart';
import '../../screens/lawyer/lawyer_appointments_screen.dart';
import '../../screens/lawyer/manage_slots_screen.dart';

import '../../screens/client/client_main_screen.dart';

import 'drawer_header.dart';
import 'drawer_tile.dart';
import 'drawer_section_title.dart';

class AppDrawer extends StatelessWidget {

  final String currentRoute;

  final String role;

  const AppDrawer({

    super.key,

    required this.currentRoute,

    required this.role,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final user =
        Supabase.instance.client
            .auth.currentUser;

    if (user == null) {

      return const Drawer(

        child: Center(

          child: Text(
            'User not logged in',
          ),
        ),
      );
    }

    return FutureBuilder(

      future: Supabase.instance.client

          .from('profiles')

          .select()

          .eq(
            'id',
            user.id,
          )

          .maybeSingle(),

      builder:
          (context, snapshot) {

        final data =
            snapshot.data
                as Map<String,
                    dynamic>?;

        final name =
            data?['name'] ??
                'User';

        final profileImage =
            data?[
                'profile_image'];

        final email =
            user.email ?? '';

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

                                Navigator.pushReplacement(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        const LawyerDashboard(),
                                  ),
                                );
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

                                Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        const LawyerAppointmentsScreen(),
                                  ),
                                );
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

                                Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        const ManageSlotsScreen(),
                                  ),
                                );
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

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ClientMainScreen(
                                    initialIndex:
                                        0,
                                  ),
                                ),
                              );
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

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ClientMainScreen(
                                    initialIndex:
                                        0,
                                  ),
                                ),
                              );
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

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ClientMainScreen(
                                    initialIndex:
                                        1,
                                  ),
                                ),
                              );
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

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ClientMainScreen(
                                    initialIndex:
                                        2,
                                  ),
                                ),
                              );

                            } else {

                              Navigator.push(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ChatListScreen(),
                                ),
                              );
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

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>
                                    const NotificationScreen(),
                              ),
                            );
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

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ClientMainScreen(
                                    initialIndex:
                                        3,
                                  ),
                                ),
                              );

                            } else {

                              Navigator.push(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const ProfileScreen(),
                                ),
                              );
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

                            await AuthService().logout();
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
      },
    );
  }
}