import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';

import 'package:lawlink/features/chat/presentation/chat_screen.dart';
import 'package:lawlink/features/profile/presentation/profile_screen.dart';
import 'package:lawlink/features/notifications/presentation/notification_screen.dart';

import 'package:lawlink/features/appointments/presentation/manage_slots_screen.dart';

import 'package:lawlink/features/dashboard/presentation/widgets/quick_action_card.dart';

import 'package:lawlink/features/appointments/presentation/lawyer_appointments_screen.dart';


import 'package:lawlink/features/notifications/presentation/widgets/notification_badge_icon.dart';

import 'package:lawlink/shared/widgets/navigation/app_drawer.dart';

class LawyerDashboard extends ConsumerStatefulWidget {
  const LawyerDashboard({super.key});

  @override
  ConsumerState<LawyerDashboard> createState() =>
      _LawyerDashboardState();
}

class _LawyerDashboardState
    extends ConsumerState<LawyerDashboard> {

  // =========================
  // GREETING
  // =========================

  String getGreeting() {

    final hour =
        DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    }

    if (hour < 17) {
      return 'Good Afternoon';
    }

    return 'Good Evening';
  }

  // =========================
  // PREMIUM HEADER
  // =========================

  Widget buildPremiumHeader({
    required BuildContext context,
    required Lawyer? lawyer,
    required int totalAppointments,
    required int pendingCount,
    required int approvedCount,
  }) {

    final profileImage =
        lawyer?.profileImage;

    final lawyerName =
        lawyer?.name ??
            'Advocate';

    return Container(

      width: double.infinity,

      padding:
          const EdgeInsets.fromLTRB(
        22,
        26,
        22,
        34,
      ),

      decoration:
          const BoxDecoration(

        gradient:
            LinearGradient(

          colors: [

            Color(0xFF0F172A),

            Color(0xFF1E3A8A),
          ],

          begin:
              Alignment.topLeft,

          end:
              Alignment.bottomRight,
        ),

        borderRadius:
            BorderRadius.only(

          bottomLeft:
              Radius.circular(34),

          bottomRight:
              Radius.circular(34),
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Row(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              
              GestureDetector(

                  onTap: () {

                    Scaffold.maybeOf(context)
                        ?.openDrawer();
                  },

                  child: Container(

                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(

                      color:
                          Colors.white.withValues(alpha: 0.10),

                      borderRadius:
                          BorderRadius.circular(18),

                      border: Border.all(

                        color:
                            Colors.white.withValues(alpha: 0.08,),
                      ),
                    ),

                    child: const Icon(

                      Icons.menu_rounded,

                      color: Colors.white,

                      size: 24,
                    ),
                  ),
                ),

                const SizedBox(
                  width: 16,
                ),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(

                      getGreeting(),

                      style:
                          const TextStyle(

                        color:
                            Colors.white70,

                        fontSize: 15,

                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Text(

                      'Advocate $lawyerName',

                      style:
                          const TextStyle(

                        color:
                            Colors.white,

                        fontSize: 30,

                        fontWeight:
                            FontWeight.bold,

                        height: 1.1,
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    const Text(

                      'Manage your consultations and legal practice efficiently.',

                      style:
                          TextStyle(

                        color:
                            Colors.white70,

                        fontSize: 15,

                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width: 16,
              ),

              Column(

                children: [

                  Container(

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white
                              .withValues(alpha: 0.10,),

                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),

                      border: Border.all(

                        color:
                            Colors.white
                                .withValues(alpha: 0.08,),
                      ),
                    ),

                    child:
                        NotificationBadgeIcon(

                      onTap: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder:
                                (_) =>
                                    const NotificationScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  GestureDetector(

                    onTap: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  const ProfileScreen(),
                        ),
                      );
                    },

                    child: CircleAvatar(

                      radius: 24,

                      backgroundColor:
                          Colors.white
                              .withValues(alpha: 0.18,),

                      backgroundImage:
                          profileImage !=
                                  null
                              ? NetworkImage(
                                  profileImage,
                                )
                              : null,

                      child:
                          profileImage ==
                                  null
                              ? Text(

                                  lawyerName[0]
                                      .toUpperCase(),

                                  style:
                                      const TextStyle(

                                    color:
                                        Colors.white,

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                )
                              : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {

    return Expanded(

      child: Container(

        padding:
            const EdgeInsets.all(18),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(24),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withValues(alpha: 0.05),

              blurRadius: 14,

              offset:
                  const Offset(0, 8),
            ),
          ],
        ),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Container(

              padding:
                  const EdgeInsets.all(10),

              decoration: BoxDecoration(

                color:
                    color.withValues(alpha: 0.12),

                borderRadius:
                    BorderRadius.circular(16),
              ),

              child: Icon(
                icon,
                color: color,
              ),
            ),

            const SizedBox(height: 16),

            Text(

              value,

              style: const TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(

              title,

              style: TextStyle(
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildVerificationBanner({
    required String status,
    String? rejectionReason,
  }) {

    Color bgColor;
    Color textColor;
    IconData icon;
    String title;
    String subtitle;

    switch (status) {

      case 'verified':

        bgColor =
            Colors.green.withValues(alpha: 0.12);

        textColor = Colors.green;

        icon = Icons.verified_rounded;

        title = "Verified Lawyer";

        subtitle =
            "Your profile is visible to clients.";

        break;

      case 'rejected':

        bgColor =
            Colors.red.withValues(alpha: 0.12);

        textColor = Colors.red;

        icon = Icons.cancel_rounded;

        title = "Verification Rejected";

        subtitle = rejectionReason != null &&
                rejectionReason.trim().isNotEmpty
            ? rejectionReason
            : "Admin rejected your verification request.";

        break;

      default:

        bgColor =
            Colors.orange.withValues(alpha: 0.12);

        textColor = Colors.orange;

        icon = Icons.pending_actions;

        title = "Verification Pending";

        subtitle =
            "Your lawyer account is under review.";
    }

    return Container(

      width: double.infinity,

      margin: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        0,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: bgColor,

        borderRadius:
            BorderRadius.circular(22),
      ),

      child: Row(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Container(

            padding:
                const EdgeInsets.all(12),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(16),
            ),

            child: Icon(
              icon,
              color: textColor,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: TextStyle(

                    color: textColor,

                    fontSize: 18,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(

                  subtitle,

                  style: TextStyle(

                    color:
                        textColor.withValues(alpha: 0.9),

                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final lawyerAsync = ref.watch(currentLawyerProvider);
    final appointmentsAsync = ref.watch(lawyerAppointmentsProvider);

    return Scaffold(

      drawer: const AppDrawer(
        currentRoute: 'dashboard',
        role: 'lawyer',
      ),

      backgroundColor:
          const Color(0xFFF4F7FB),

      body: SafeArea(

        child: AsyncValueView<Lawyer?>(

          value: lawyerAsync,

          onRetry: () => ref.invalidate(currentLawyerProvider),

          data: (lawyer) {

            final verificationStatus =
                lawyer?.verificationStatus ??
                    VerificationStatus.pending;

            final rejectionReason =
                lawyer?.rejectionReason;

            return AsyncValueView<List<Appointment>>(

              value: appointmentsAsync,

              onRetry: () => ref.invalidate(lawyerAppointmentsProvider),

              data: (list) {

                final pendingCount =
                    list
                        .where(
                          (e) =>
                              e.status ==
                              AppointmentStatus.pending,
                        )
                        .length;

                final approvedCount =
                    list
                        .where(
                          (e) =>
                              e.status ==
                              AppointmentStatus.approved,
                        )
                        .length;

                return SingleChildScrollView(

                  child: Column(

                    children: [

                      buildPremiumHeader(

                        context: context,

                        lawyer:
                            lawyer,

                        totalAppointments:
                            list.length,

                        pendingCount:
                            pendingCount,

                        approvedCount:
                            approvedCount,
                      ),

                      buildVerificationBanner(

                        status:
                            verificationStatus,

                        rejectionReason:
                            rejectionReason,
                      ),

                      const SizedBox(
                        height: 24,
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            const Text(
                              "Quick Actions",

                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 18,
                            ),

                            Row(
                              children: [

                                QuickActionCard(
                                  title: 'Appointments',

                                  icon: Icons.calendar_month,

                                  color: const Color(
                                    0xFF2563EB,
                                  ),

                                  onTap: () {

                                    Navigator.push(
                                      context,

                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const LawyerAppointmentsScreen(),
                                      ),
                                    );
                                  },
                                ),

                                const SizedBox(
                                  width: 14,
                                ),

                                QuickActionCard(
                                  title: 'Manage Slots',

                                  icon: Icons.schedule,

                                  color: Colors.orange,

                                  onTap: () {

                                    Navigator.push(
                                      context,

                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ManageSlotsScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      Padding(

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            Row(

                              children: [

                                const Text(

                                  "Today's Schedule",

                                  style: TextStyle(

                                    fontSize: 22,

                                    fontWeight:
                                        FontWeight.bold,

                                    color:
                                        Color(
                                      0xFF0F172A,
                                    ),
                                  ),
                                ),

                                const Spacer(),

                                Container(

                                  padding:
                                      const EdgeInsets.symmetric(

                                    horizontal: 12,

                                    vertical: 6,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        const Color(
                                      0xFFDBEAFE,
                                    ),

                                    borderRadius:
                                        BorderRadius.circular(
                                      30,
                                    ),
                                  ),

                                  child: Text(

                                    '${list.where((e) {

                                      try {

                                        final appointmentDate =
                                            DateTime.parse(
                                          e.appointmentDate,
                                        ).toLocal();

                                        final today =
                                            DateTime.now();

                                        return appointmentDate.year ==
                                                    today.year &&
                                                appointmentDate.month ==
                                                    today.month &&
                                                appointmentDate.day ==
                                                    today.day &&
                                                e.status ==
                              AppointmentStatus.approved;

                                      } catch (e) {

                                        return false;
                                      }
                                    }).length} Today',

                                    style:
                                        const TextStyle(

                                      color:
                                          Color(
                                        0xFF1E3A8A,
                                      ),

                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            Builder(
                              builder: (context) {

                                final todayAppointments =
                                    list.where((e) {

                                  try {

                                    final appointmentDate =
                                        DateTime.parse(
                                      e.appointmentDate,
                                    ).toLocal();

                                    final today =
                                        DateTime.now();

                                    return appointmentDate.year ==
                                                today.year &&
                                            appointmentDate.month ==
                                                today.month &&
                                            appointmentDate.day ==
                                                today.day &&
                                            e.status ==
                              AppointmentStatus.approved;

                                  } catch (e) {

                                    return false;
                                  }
                                }).toList();

                                if (todayAppointments
                                    .isEmpty) {

                                  return Container(

                                    width: double.infinity,

                                    padding:
                                        const EdgeInsets.all(
                                      28,
                                    ),

                                    decoration:
                                        BoxDecoration(

                                      color: Colors.white,

                                      borderRadius:
                                          BorderRadius.circular(
                                        28,
                                      ),

                                      boxShadow: [

                                        BoxShadow(

                                          color:
                                              Colors.black
                                                  .withValues(alpha: 0.04,),

                                          blurRadius: 16,

                                          offset:
                                              const Offset(
                                            0,
                                            8,
                                          ),
                                        ),
                                      ],
                                    ),

                                    child: Column(

                                      children: [

                                        Container(

                                          width: 72,

                                          height: 72,

                                          decoration:
                                              BoxDecoration(

                                            color:
                                                const Color(
                                              0xFFDBEAFE,
                                            ),

                                            borderRadius:
                                                BorderRadius.circular(
                                              24,
                                            ),
                                          ),

                                          child: const Icon(

                                            Icons
                                                .calendar_month_outlined,

                                            size: 34,

                                            color:
                                                Color(
                                              0xFF1E3A8A,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 20,
                                        ),

                                        const Text(

                                          "No Consultations Today",

                                          style: TextStyle(

                                            fontSize: 20,

                                            fontWeight:
                                                FontWeight.bold,

                                            color:
                                                Color(
                                              0xFF0F172A,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 10,
                                        ),

                                        Text(

                                          "Your approved appointments for today will appear here.",

                                          textAlign:
                                              TextAlign.center,

                                          style: TextStyle(

                                            color:
                                                Colors.grey
                                                    .shade600,

                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return Column(

                                  children:
                                      todayAppointments
                                          .take(4)
                                          .map(
                                    (appt) {

                                      final clientName =
                                          appt.clientName;

                                      final meetingType =
                                          appt.meetingType;

                                      final slotTime =
                                          appt.slotTime;

                                      final clientImage =
                                          appt.clientProfileImage;

                                      return Container(

                                        margin:
                                            const EdgeInsets.only(
                                          bottom: 16,
                                        ),

                                        padding:
                                            const EdgeInsets.all(
                                          18,
                                        ),

                                        decoration:
                                            BoxDecoration(

                                          color:
                                              Colors.white,

                                          borderRadius:
                                              BorderRadius.circular(
                                            28,
                                          ),

                                          boxShadow: [

                                            BoxShadow(

                                              color:
                                                  Colors.black
                                                      .withValues(alpha: 0.04,),

                                              blurRadius:
                                                  16,

                                              offset:
                                                  const Offset(
                                                0,
                                                8,
                                              ),
                                            ),
                                          ],
                                        ),

                                        child: Row(

                                          children: [

                                            CircleAvatar(

                                              radius: 30,

                                              backgroundColor:
                                                  const Color(
                                                0xFFDBEAFE,
                                              ),

                                              backgroundImage:
                                                  clientImage !=
                                                              null &&
                                                          clientImage
                                                              .toString()
                                                              .isNotEmpty

                                                      ? NetworkImage(
                                                          clientImage,
                                                        )

                                                      : null,

                                              child:
                                                  clientImage ==
                                                              null ||
                                                          clientImage
                                                              .toString()
                                                              .isEmpty

                                                      ? Text(

                                                          clientName[0]
                                                              .toUpperCase(),

                                                          style:
                                                              const TextStyle(

                                                            color:
                                                                Color(
                                                              0xFF1E3A8A,
                                                            ),

                                                            fontWeight:
                                                                FontWeight.bold,

                                                            fontSize: 22,
                                                          ),
                                                        )

                                                      : null,
                                            ),

                                            const SizedBox(
                                              width: 16,
                                            ),

                                            Expanded(

                                              child: Column(

                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,

                                                children: [

                                                  Text(

                                                    clientName,

                                                    style:
                                                        const TextStyle(

                                                      fontSize: 18,

                                                      fontWeight:
                                                          FontWeight
                                                              .bold,

                                                      color:
                                                          Color(
                                                        0xFF0F172A,
                                                      ),
                                                    ),
                                                  ),

                                                  const SizedBox(
                                                    height: 8,
                                                  ),

                                                  Row(

                                                    children: [

                                                      const Icon(

                                                        Icons
                                                            .schedule,

                                                        size: 16,

                                                        color:
                                                            Color(
                                                          0xFF64748B,
                                                        ),
                                                      ),

                                                      const SizedBox(
                                                        width: 6,
                                                      ),

                                                      Text(

                                                        slotTime,

                                                        style:
                                                            TextStyle(

                                                          color:
                                                              Colors
                                                                  .grey
                                                                  .shade700,
                                                        ),
                                                      ),

                                                      const SizedBox(
                                                        width: 16,
                                                      ),

                                                      Container(

                                                        padding:
                                                            const EdgeInsets.symmetric(

                                                          horizontal:
                                                              10,

                                                          vertical:
                                                              4,
                                                        ),

                                                        decoration:
                                                            BoxDecoration(

                                                          color:
                                                              const Color(
                                                            0xFFDBEAFE,
                                                          ),

                                                          borderRadius:
                                                              BorderRadius.circular(
                                                            20,
                                                          ),
                                                        ),

                                                        child: Text(

                                                          meetingType
                                                              .toUpperCase(),

                                                          style:
                                                              const TextStyle(

                                                            color:
                                                                Color(
                                                              0xFF1E3A8A,
                                                            ),

                                                            fontWeight:
                                                                FontWeight.w600,

                                                            fontSize:
                                                                11,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            GestureDetector(

                                              onTap: () {

                                                Navigator.push(

                                                  context,

                                                  MaterialPageRoute(

                                                    builder: (_) =>
                                                        ChatScreen(

                                                      lawyerId:
                                                          appt.clientId,
                                                    ),
                                                  ),
                                                );
                                              },

                                              child: Container(

                                                padding:
                                                    const EdgeInsets.all(
                                                  12,
                                                ),

                                                decoration:
                                                    BoxDecoration(

                                                  color:
                                                      const Color(
                                                    0xFFDBEAFE,
                                                  ),

                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    18,
                                                  ),
                                                ),

                                                child: const Icon(

                                                  Icons
                                                      .chat_bubble_outline,

                                                  color:
                                                      Color(
                                                    0xFF1E3A8A,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ).toList(),
                                );
                              },
                            ),

                            const SizedBox(
                              height: 100,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
