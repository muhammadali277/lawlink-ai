import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';

import '../../theme/app_theme.dart';
import '../common/chat_screen.dart';
import 'client_meeting_notes_screen.dart';

class MyAppointmentsScreen
    extends StatefulWidget {

  const MyAppointmentsScreen({
    super.key,
  });

  @override
  State<MyAppointmentsScreen>
      createState() =>
          _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState
    extends State<
        MyAppointmentsScreen>
    with
        SingleTickerProviderStateMixin {

  final AppointmentService
      service =
      AppointmentService();

  late TabController
      tabController;

  @override
  void initState() {

    super.initState();

    tabController =
        TabController(

      length: 3,

      vsync: this,
    );
  }

  // =========================
  // STATUS COLOR
  // =========================

  Color getStatusColor(
    String status,
  ) {

    switch (status) {

      case 'approved':

        return const Color(
          0xFF16A34A,
        );

      case 'rejected':

        return const Color(
          0xFFDC2626,
        );

      default:

        return const Color(
          0xFF1E3A8A,
        );
    }
  }

  // =========================
  // FILTER
  // =========================

  List<Appointment> filterList(

    List<Appointment> list,

    String status,
  ) {

    if (status == 'all') {
      return list;
    }

    return list
        .where(
          (a) =>
              a.status ==
              status,
        )
        .toList();
  }

  // =========================
  // FORMAT DATE
  // =========================

  String formatDate(
    String rawDate,
  ) {

    try {

      final date =
          DateTime.parse(
        rawDate,
      ).toLocal();

      return DateFormat(
        'MMM dd, yyyy',
      ).format(date);

    } catch (e) {

      return rawDate;
    }
  }

  // =========================
  // BUILD LIST
  // =========================

  Widget buildList(
    List<Appointment> list,
  ) {

    if (list.isEmpty) {

      return Center(

        child: Column(

          mainAxisAlignment:
              MainAxisAlignment
                  .center,

          children: [

            Icon(

              Icons
                  .calendar_month_rounded,

              size: 84,

              color:
                  Colors.grey
                      .shade400,
            ),

            const SizedBox(
              height: 18,
            ),

            Text(

              "No Appointments Found",

              style: TextStyle(

                fontSize: 20,

                fontWeight:
                    FontWeight
                        .bold,

                color:
                    Colors.grey
                        .shade700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(

              "Your appointments will appear here.",

              style: TextStyle(

                color:
                    Colors.grey
                        .shade600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(

      padding:
          const EdgeInsets.all(
        18,
      ),

      itemCount:
          list.length,

      itemBuilder:
          (
        context,
        index,
      ) {

        final appt =
            list[index];

        final statusColor =
            getStatusColor(
          appt.status,
        );

        return Container(

          margin:
              const EdgeInsets.only(
            bottom: 18,
          ),

          decoration:
              BoxDecoration(

            color: Colors.white,

            borderRadius:
                BorderRadius.circular(
              30,
            ),

            boxShadow: [

              BoxShadow(

                color:
                    Colors.black
                        .withOpacity(
                  0.04,
                ),

                blurRadius: 18,

                offset:
                    const Offset(
                  0,
                  8,
                ),
              ),
            ],
          ),

          child: Padding(

            padding:
                const EdgeInsets.all(
              22,
            ),

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                // =====================
                // TOP
                // =====================

                Row(

                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    CircleAvatar(

                      radius: 32,

                      backgroundColor:
                          AppTheme
                              .primary
                              .withOpacity(
                        0.10,
                      ),

                      backgroundImage:
                          appt.lawyerImage !=
                                      null &&
                                  appt
                                      .lawyerImage!
                                      .isNotEmpty

                              ? NetworkImage(
                                  appt
                                      .lawyerImage!,
                                )

                              : null,

                      child:
                          appt.lawyerImage ==
                                      null ||
                                  appt
                                      .lawyerImage!
                                      .isEmpty

                              ? Text(

                                  appt
                                      .lawyerName[0]
                                      .toUpperCase(),

                                  style:
                                      const TextStyle(

                                    color:
                                        AppTheme
                                            .primary,

                                    fontWeight:
                                        FontWeight
                                            .bold,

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

                            appt
                                .lawyerName,

                            style:
                                const TextStyle(

                              fontSize: 20,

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
                            height: 6,
                          ),

                          Text(

                            formatDate(
                              appt.date,
                            ),

                            style:
                                TextStyle(

                              color:
                                  Colors
                                      .grey
                                      .shade600,

                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 22,
                ),

                // =====================
                // STATUS
                // =====================

                Container(

                  padding:
                      const EdgeInsets.symmetric(

                    horizontal: 18,

                    vertical: 10,
                  ),

                  decoration:
                      BoxDecoration(

                    color:
                        statusColor
                            .withOpacity(
                      0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),

                  child: Text(

                    appt.status
                        .toUpperCase(),

                    style: TextStyle(

                      color:
                          statusColor,

                      fontWeight:
                          FontWeight.bold,

                      letterSpacing:
                          0.8,
                    ),
                  ),
                ),

                // =====================
                // CHAT BUTTON
                // =====================

                if (appt.status ==
                    'approved') ...[

                  const SizedBox(
                    height: 18,
                  ),

                  SizedBox(

                    width:
                        double.infinity,

                    child:
                        OutlinedButton.icon(

                      style:
                          OutlinedButton.styleFrom(

                        side:
                            const BorderSide(

                          color:
                              AppTheme
                                  .primary,
                        ),

                        shape:
                            RoundedRectangleBorder(

                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),

                      onPressed: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) =>
                                ChatScreen(

                              lawyerId:
                                  appt
                                      .lawyerId,
                            ),
                          ),
                        );
                      },

                      icon: const Icon(

                        Icons
                            .chat_bubble_outline,

                        color:
                            AppTheme
                                .primary,
                      ),

                      label: const Text(

                        'Chat with Lawyer',

                        style: TextStyle(

                          color:
                              AppTheme
                                  .primary,

                          fontWeight:
                              FontWeight
                                  .w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppTheme.primary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClientMeetingNotesScreen(
                              appointmentId: appt.id,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notes,
                        color: AppTheme.primary,
                      ),
                      label: const Text(
                        "View Meeting Notes",
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {

    tabController.dispose();

    super.dispose();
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

      appBar: AppBar(

        elevation: 0,

        scrolledUnderElevation:
            0,

        backgroundColor:
            const Color(
          0xFFF4F7FB,
        ),

        foregroundColor:
            const Color(
          0xFF1E3A8A,
        ),

        titleSpacing: 20,

        title: const Text(

          "Appointments",

          style: TextStyle(

            fontSize: 28,

            fontWeight:
                FontWeight.bold,

            color:
                Color(
              0xFF1E3A8A,
            ),
          ),
        ),

        bottom: PreferredSize(

          preferredSize:
              const Size.fromHeight(
            82,
          ),

          child: Padding(

            padding:
                const EdgeInsets.symmetric(

              horizontal: 18,

              vertical: 12,
            ),

            child: Container(

              height: 56,

              decoration:
                  BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  22,
                ),

                boxShadow: [

                  BoxShadow(

                    color:
                        Colors.black
                            .withOpacity(
                      0.03,
                    ),

                    blurRadius: 10,

                    offset:
                        const Offset(
                      0,
                      4,
                    ),
                  ),
                ],
              ),

              child: TabBar(

                controller:
                    tabController,

                dividerColor:
                    Colors.transparent,

                indicator:
                    BoxDecoration(

                  color:
                      const Color(
                    0xFF1E3A8A,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),

                  boxShadow: [

                    BoxShadow(

                      color:
                          const Color(
                            0xFF1E3A8A,
                          ).withOpacity(
                        0.16,
                      ),

                      blurRadius:
                          12,

                      offset:
                          const Offset(
                        0,
                        4,
                      ),
                    ),
                  ],
                ),

                labelColor:
                    Colors.white,

                unselectedLabelColor:
                    const Color(
                  0xFF64748B,
                ),

                labelStyle:
                    const TextStyle(

                  fontWeight:
                      FontWeight.w600,

                  fontSize: 14,
                ),

                tabs: const [

                  Tab(
                    text:
                        "Pending",
                  ),

                  Tab(
                    text:
                        "Approved",
                  ),

                  Tab(
                    text:
                        "All",
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body:
          StreamBuilder<
              List<Appointment>>(
        stream:
            service
                .streamUserAppointments(),

        builder:
            (
          context,
          snapshot,
        ) {

          if (!snapshot
              .hasData) {

            return const Center(

              child:
                  CircularProgressIndicator(),
            );
          }

          final list =
              snapshot.data!;

          return TabBarView(

            controller:
                tabController,

            children: [

              buildList(

                filterList(
                  list,
                  'pending',
                ),
              ),

              buildList(

                filterList(
                  list,
                  'approved',
                ),
              ),

              buildList(

                filterList(
                  list,
                  'all',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}