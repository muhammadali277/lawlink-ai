import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';

import 'package:lawlink/features/chat/data/chat_service.dart';

import 'package:lawlink/features/lawyers/presentation/home_screen.dart';

import 'package:lawlink/features/appointments/presentation/my_appointments_screen.dart';

import 'package:lawlink/features/chat/presentation/chat_list_screen.dart';

import 'package:lawlink/features/profile/presentation/profile_screen.dart';

class ClientMainScreen
    extends StatefulWidget {

  final int initialIndex;

  const ClientMainScreen({

    super.key,

    this.initialIndex = 0,
  });

  @override
  State<ClientMainScreen>
      createState() =>
          _ClientMainScreenState();
}

class _ClientMainScreenState
    extends State<
        ClientMainScreen> {

  late int currentIndex;

  final chatService =
      ChatService();

  late final List<Widget>
      screens = [

    const HomeScreen(),

    const MyAppointmentsScreen(),

    const ChatListScreen(),

    const ProfileScreen(),
  ];

  @override
  void initState() {

    super.initState();

    currentIndex =
        widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant ClientMainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The URL (/…/:tab) changed, e.g. via the drawer or browser back button.
    if (widget.initialIndex != oldWidget.initialIndex) {
      currentIndex = widget.initialIndex; // build() always follows didUpdateWidget
    }
  }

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

      // =========================
      // BOTTOM NAV
      // =========================

      bottomNavigationBar:
          Padding(

        padding:
            const EdgeInsets.all(
          12,
        ),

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
              context.go(AppRoutes.client(ClientTab.values[index]));
            },

            destinations: [

              // =====================
              // HOME
              // =====================

              const NavigationDestination(

                icon: Icon(
                  Icons.home_outlined,
                ),

                selectedIcon:
                    Icon(
                  Icons.home,
                ),

                label: "Home",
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