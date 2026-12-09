import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/appointments/data/appointment_service.dart';

import 'package:lawlink/shared/widgets/section_title.dart';
import 'package:lawlink/shared/widgets/empty_state.dart';

import 'package:lawlink/features/appointments/presentation/widgets/lawyer_appointment_card.dart';
import 'package:lawlink/features/appointments/presentation/widgets/appointment_overview_tile.dart';

import 'package:lawlink/shared/widgets/dashboard_scaffold.dart';

class LawyerAppointmentsScreen
    extends StatefulWidget {

  const LawyerAppointmentsScreen({
    super.key,
  });

  @override
  State<LawyerAppointmentsScreen>
      createState() =>
          _LawyerAppointmentsScreenState();
}

class _LawyerAppointmentsScreenState
    extends State<
        LawyerAppointmentsScreen> {

  final AppointmentService service =
      AppointmentService();

  String selectedFilter = 'all';

  @override
  Widget build(
    BuildContext context,
  ) {

    final user =
        Supabase.instance.client
            .auth.currentUser;

    if (user == null) {

      return const Scaffold(

        body: Center(
          child:
              Text('User not logged in'),
        ),
      );
    }

    return DashboardScaffold(

      title: 'Appointments',

      currentRoute: 'appointments',

      role: 'lawyer',

      child: StreamBuilder<
          List<Map<String, dynamic>>>(

        stream:
            service.streamLawyerAppointments(
          user.id,
        ),

        builder:
            (context, snapshot) {

          if (!snapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          List<Map<String, dynamic>>
              appointments =
              snapshot.data!;

          appointments.sort((a, b) {

            return DateTime.parse(
              b['created_at'],
            ).toLocal().compareTo(
              DateTime.parse(
                a['created_at'],
              ).toLocal(),
            );
          });

          // =====================
          // OVERVIEW COUNTS
          // =====================

          final totalPending =
              appointments
                  .where(
                    (e) =>
                        e['status'] ==
                        'pending',
                  )
                  .length;

          final totalApproved =
              appointments
                  .where(
                    (e) =>
                        e['status'] ==
                        'approved',
                  )
                  .length;

          final totalRejected =
              appointments
                  .where(
                    (e) =>
                        e['status'] ==
                        'rejected',
                  )
                  .length;

          // =====================
          // FILTERS
          // =====================

          if (selectedFilter !=
              'all') {

            appointments =
                appointments
                    .where(
                      (e) =>
                          e['status'] ==
                          selectedFilter,
                    )
                    .toList();
          }

          return SingleChildScrollView(

            padding:
                const EdgeInsets.all(
              18,
            ),

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                // =====================
                // FILTER CHIPS
                // =====================

                SizedBox(

                  height: 42,

                  child: ListView(

                    scrollDirection:
                        Axis.horizontal,

                    children: [

                      buildFilterChip(
                        'all',
                        'All',
                      ),

                      buildFilterChip(
                        'pending',
                        'Pending',
                      ),

                      buildFilterChip(
                        'approved',
                        'Approved',
                      ),

                      buildFilterChip(
                        'rejected',
                        'Rejected',
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 24,
                ),

                // =====================
                // OVERVIEW STRIP
                // =====================

                Row(
                  children: [

                    AppointmentOverviewTile(

                      title:
                          'Pending',

                      count:
                          totalPending
                              .toString(),

                      color:
                          Colors.orange,
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    AppointmentOverviewTile(

                      title:
                          'Approved',

                      count:
                          totalApproved
                              .toString(),

                      color:
                          Colors.green,
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    AppointmentOverviewTile(

                      title:
                          'Rejected',

                      count:
                          totalRejected
                              .toString(),

                      color:
                          Colors.red,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 28,
                ),

                // =====================
                // SECTION TITLE
                // =====================

                SectionTitle(
                  title:
                      '${appointments.length} Appointments',
                ),

                const SizedBox(
                  height: 18,
                ),

                // =====================
                // EMPTY STATE
                // =====================

                if (appointments
                    .isEmpty)

                  const EmptyState(

                    icon:
                        Icons
                            .calendar_month_outlined,

                    title:
                        'No appointments found',

                    subtitle:
                        'Appointments will appear here.',
                  )

                else

                  Column(

                    children:
                        appointments.map(
                      (appt) {

                        return LawyerAppointmentCard(

                          appointment:
                              appt,

                          onAccept:
                              () async {

                            await service
                                .updateAppointmentStatus(

                              appt['id'],

                              appt['slot_id'],

                              'approved',
                            );

                          },

                          onReject:
                              () async {

                            await service
                                .updateAppointmentStatus(

                              appt['id'],

                              appt['slot_id'],

                              'rejected',
                            );

                          },
                        );
                      },
                    ).toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =====================
  // FILTER CHIP
  // =====================

  Widget buildFilterChip(
    String value,
    String label,
  ) {

    final isSelected =
        selectedFilter == value;

    return Padding(

      padding:
          const EdgeInsets.only(
        right: 10,
      ),

      child: GestureDetector(

        onTap: () {

          setState(() {

            selectedFilter =
                value;
          });
        },

        child: Container(

          padding:
              const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 10,
          ),

          decoration: BoxDecoration(

            color:
                isSelected

                    ? const Color(
                        0xFF1E3A8A,
                      )

                    : Colors.white,

            borderRadius:
                BorderRadius.circular(
              50,
            ),

            border: Border.all(

              color:
                  isSelected

                      ? const Color(
                          0xFF1E3A8A,
                        )

                      : Colors.grey
                          .withValues(alpha: 0.15,),
            ),

            boxShadow: [

              if (isSelected)

                BoxShadow(

                  color:
                      const Color(
                        0xFF1E3A8A,
                      ).withValues(alpha: 0.18,),

                  blurRadius: 12,

                  offset:
                      const Offset(
                    0,
                    4,
                  ),
                ),
            ],
          ),

          child: Text(

            label,

            style: TextStyle(

              color:
                  isSelected
                      ? Colors.white
                      : const Color(
                          0xFF475569,
                        ),

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}