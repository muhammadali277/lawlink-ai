import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';

import 'package:lawlink/shared/widgets/section_title.dart';
import 'package:lawlink/shared/widgets/empty_state.dart';

import 'package:lawlink/features/appointments/presentation/widgets/lawyer_appointment_card.dart';
import 'package:lawlink/features/appointments/presentation/widgets/appointment_overview_tile.dart';

import 'package:lawlink/shared/widgets/dashboard_scaffold.dart';

class LawyerAppointmentsScreen
    extends ConsumerStatefulWidget {

  const LawyerAppointmentsScreen({
    super.key,
  });

  @override
  ConsumerState<LawyerAppointmentsScreen>
      createState() =>
          _LawyerAppointmentsScreenState();
}

class _LawyerAppointmentsScreenState
    extends ConsumerState<
        LawyerAppointmentsScreen> {

  String selectedFilter = 'all';

  /// Approve/reject via the repository; shows server messages such as
  /// "Cannot change an appointment from approved to approved."
  Future<void> _setStatus(Appointment appt, String status) async {
    try {
      await ref
          .read(appointmentRepositoryProvider)
          .setStatus(appointmentId: appt.id, status: status);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return DashboardScaffold(

      title: 'Appointments',

      currentRoute: 'appointments',

      role: 'lawyer',

      child: AsyncValueView<List<Appointment>>(

        value: ref.watch(lawyerAppointmentsProvider),

        onRetry: () => ref.invalidate(lawyerAppointmentsProvider),

        data: (allAppointments) {

          // Already sorted newest-first by the repository.
          var appointments = allAppointments;

          // =====================
          // OVERVIEW COUNTS
          // =====================

          final totalPending =
              appointments
                  .where(
                    (e) =>
                        e.status ==
                        AppointmentStatus.pending,
                  )
                  .length;

          final totalApproved =
              appointments
                  .where(
                    (e) =>
                        e.status ==
                        AppointmentStatus.approved,
                  )
                  .length;

          final totalRejected =
              appointments
                  .where(
                    (e) =>
                        e.status ==
                        AppointmentStatus.rejected,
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
                          e.status ==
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

                            await _setStatus(appt, AppointmentStatus.approved);

                          },

                          onReject:
                              () async {

                            await _setStatus(appt, AppointmentStatus.rejected);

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