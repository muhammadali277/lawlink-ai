import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';

import 'package:lawlink/features/chat/data/chat_service.dart';

import 'package:lawlink/features/chat/presentation/chat_list_screen.dart';

import 'package:lawlink/features/profile/presentation/profile_screen.dart';

import 'package:lawlink/features/dashboard/presentation/lawyer_dashboard.dart';

import 'package:lawlink/features/appointments/presentation/lawyer_appointments_screen.dart';

class LawyerMainScreen
    extends StatefulWidget {

  const LawyerMainScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  State<LawyerMainScreen>
      createState() =>
          _LawyerMainScreenState();
}

class _LawyerMainScreenState
    extends State<
        LawyerMainScreen> {

  late int currentIndex = widget.initialIndex;

  @override
  void didUpdateWidget(covariant LawyerMainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The URL (/…/:tab) changed, e.g. via the drawer or browser back button.
    if (widget.initialIndex != oldWidget.initialIndex) {
      currentIndex = widget.initialIndex; // build() always follows didUpdateWidget
    }
  }

  final chatService =
      ChatService();

  final screens = [

    const LawyerDashboard(),

    const LawyerAppointmentsScreen(),

    const ChatListScreen(),

    const ProfileScreen(),
  ];

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      body: IndexedStack(

        index: currentIndex,

        children: screens,
      ),

      bottomNavigationBar:
          Padding(

        padding:
            const EdgeInsets.all(12),

        child: ClipRRect(

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          child: NavigationBar(

            height: 72,

            selectedIndex:
                currentIndex,

            backgroundColor:
                Colors.white,

            indicatorColor:
                const Color(
              0xFFDBEAFE,
            ),

            labelBehavior:
                NavigationDestinationLabelBehavior
                    .alwaysShow,

            onDestinationSelected: (index) {
              setState(() => currentIndex = index);
              // Keep the URL in sync so refresh/back/deep links work on web.
              context.go(AppRoutes.lawyer(LawyerTab.values[index]));
            },

            destinations: [

              // =====================
              // DASHBOARD
              // =====================

              const NavigationDestination(

                icon: Icon(
                  Icons.dashboard_outlined,
                ),

                selectedIcon:
                    Icon(
                  Icons.dashboard,
                ),

                label: "Dashboard",
              ),

              // =====================
              // APPOINTMENTS
              // =====================

              const NavigationDestination(

                icon: Icon(
                  Icons.calendar_month_outlined,
                ),

                selectedIcon:
                    Icon(
                  Icons.calendar_month,
                ),

                label:
                    "Appointments",
              ),

              // =====================
              // CHATS
              // =====================

              NavigationDestination(

                icon:
                    StreamBuilder<int>(

                  stream:
                      chatService
                          .streamTotalUnreadCount(),

                  builder:
                      (
                    context,
                    snapshot,
                  ) {

                    final unread =
                        snapshot.data ?? 0;

                    return Stack(

                      clipBehavior:
                          Clip.none,

                      children: [

                        const Icon(
                          Icons.chat_bubble_outline,
                        ),

                        if (unread > 0)

                          Positioned(

                            right: -6,

                            top: -6,

                            child:
                                Container(

                              padding:
                                  const EdgeInsets.all(
                                5,
                              ),

                              constraints:
                                  const BoxConstraints(

                                minWidth: 20,

                                minHeight: 20,
                              ),

                              decoration:
                                  const BoxDecoration(

                                color:
                                    Colors.red,

                                shape:
                                    BoxShape.circle,
                              ),

                              child: Center(

                                child: Text(

                                  unread > 99
                                      ? '99+'
                                      : unread
                                          .toString(),

                                  style:
                                      const TextStyle(

                                    color:
                                        Colors.white,

                                    fontSize:
                                        10,

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                selectedIcon:
                    StreamBuilder<int>(

                  stream:
                      chatService
                          .streamTotalUnreadCount(),

                  builder:
                      (
                    context,
                    snapshot,
                  ) {

                    final unread =
                        snapshot.data ?? 0;

                    return Stack(

                      clipBehavior:
                          Clip.none,

                      children: [

                        const Icon(
                          Icons.chat,
                        ),

                        if (unread > 0)

                          Positioned(

                            right: -6,

                            top: -6,

                            child:
                                Container(

                              padding:
                                  const EdgeInsets.all(
                                5,
                              ),

                              constraints:
                                  const BoxConstraints(

                                minWidth: 20,

                                minHeight: 20,
                              ),

                              decoration:
                                  const BoxDecoration(

                                color:
                                    Colors.red,

                                shape:
                                    BoxShape.circle,
                              ),

                              child: Center(

                                child: Text(

                                  unread > 99
                                      ? '99+'
                                      : unread
                                          .toString(),

                                  style:
                                      const TextStyle(

                                    color:
                                        Colors.white,

                                    fontSize:
                                        10,

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                label: "Chats",
              ),

              // =====================
              // PROFILE
              // =====================

              const NavigationDestination(

                icon: Icon(
                  Icons.person_outline,
                ),

                selectedIcon:
                    Icon(
                  Icons.person,
                ),

                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}