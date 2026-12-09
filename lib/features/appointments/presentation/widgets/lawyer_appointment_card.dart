import 'package:flutter/material.dart';
import 'package:lawlink/features/appointments/presentation/widgets/appointment_status_chip.dart';
import 'package:lawlink/features/appointments/presentation/widgets/appointment_info_row.dart';
import 'package:lawlink/features/meeting_notes/presentation/meeting_notes_screen.dart';

class LawyerAppointmentCard
    extends StatelessWidget {

  final Map<String, dynamic>
      appointment;

  final VoidCallback?
      onAccept;

  final VoidCallback?
      onReject;

  const LawyerAppointmentCard({

    super.key,

    required this.appointment,

    this.onAccept,

    this.onReject,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final clientImage =
        appointment[
            'client_profile_image'];

    final status =
        appointment['status'];

    final hasNotes =
        appointment['notes'] !=
                null &&
            appointment['notes']
                .toString()
                .trim()
                .isNotEmpty;

    final meetingType =
        appointment[
                'meeting_type'] ??
            'online';

    return GestureDetector(

      onTap: () {

        showModalBottomSheet(

          context: context,

          isScrollControlled:
              true,

          backgroundColor:
              Colors.transparent,

          builder: (context) {

            return buildDetailsSheet(
              context,
            );
          },
        );
      },

      child: Container(

        margin:
            const EdgeInsets.only(
          bottom: 18,
        ),

        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withValues(alpha: 0.04,),

              blurRadius: 14,

              offset:
                  const Offset(
                0,
                6,
              ),
            ),
          ],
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
              children: [

                CircleAvatar(

                  radius: 28,

                  backgroundColor:
                      Colors.grey
                          .shade200,

                  backgroundImage:
                      clientImage !=
                              null
                          ? NetworkImage(
                              clientImage,
                            )
                          : null,

                  child:
                      clientImage ==
                              null
                          ? Text(
                              (appointment['client_name'] ??
                                      'C')[0]
                                  .toUpperCase(),
                            )
                          : null,
                ),

                const SizedBox(
                  width: 14,
                ),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      Text(

                        appointment[
                                'client_name'] ??
                            'Client',

                        style:
                            const TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(

                        appointment[
                                'client_email'] ??
                            '',

                        style: TextStyle(
                          color:
                              Colors.grey[
                                  700],
                        ),
                      ),
                    ],
                  ),
                ),

                AppointmentStatusChip(
                  status: status,
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            // =====================
            // INFO
            // =====================

            AppointmentInfoRow(

              icon:
                  Icons.calendar_today,

              value:
                  appointment[
                          'appointment_date']
                      .toString()
                      .split('T')[0],
            ),

            const SizedBox(
              height: 12,
            ),

            AppointmentInfoRow(

              icon:
                  Icons.access_time,

              value:
                  appointment[
                          'slot_time'] ??
                      '',
            ),

            const SizedBox(
              height: 16,
            ),

            Wrap(

              spacing: 10,

              runSpacing: 10,

              children: [

                buildInfoChip(

                  icon:
                      meetingType ==
                              'online'

                          ? Icons
                              .videocam_rounded

                          : Icons
                              .location_city_rounded,

                  label:
                      meetingType ==
                              'online'

                          ? 'Online Consultation'

                          : 'In Office',
                ),

                if (hasNotes)

                  buildInfoChip(

                    icon:
                        Icons
                            .notes_rounded,

                    label:
                        'Client Notes',
                  ),
              ],
            ),

            // =====================
            // ACTIONS
            // =====================

            if (status == 'pending')

              Padding(

                padding:
                    const EdgeInsets.only(
                  top: 24,
                ),

                child: Row(

                  children: [

                    Expanded(

                      child:
                          ElevatedButton(

                        style:
                            ElevatedButton.styleFrom(

                          backgroundColor:
                              Colors.green,

                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 14,
                          ),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),
                        ),

                        onPressed:
                            onAccept,

                        child:
                            const Text(

                          'Accept',

                          style: TextStyle(
                            color:
                                Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 14,
                    ),

                    Expanded(

                      child:
                          ElevatedButton(

                        style:
                            ElevatedButton.styleFrom(

                          backgroundColor:
                              Colors.red,

                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 14,
                          ),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),
                        ),

                        onPressed:
                            onReject,

                        child:
                            const Text(

                          'Reject',

                          style: TextStyle(
                            color:
                                Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =====================
  // INFO CHIP
  // =====================

  Widget buildInfoChip({

    required IconData icon,

    required String label,
  }) {

    return Container(

      padding:
          const EdgeInsets.symmetric(

        horizontal: 14,

        vertical: 10,
      ),

      decoration: BoxDecoration(

        color:
            const Color(
          0xFFF8FAFC,
        ),

        borderRadius:
            BorderRadius.circular(
          16,
        ),
      ),

      child: Row(

        mainAxisSize:
            MainAxisSize.min,

        children: [

          Icon(

            icon,

            size: 18,

            color:
                const Color(
              0xFF1E3A8A,
            ),
          ),

          const SizedBox(
            width: 8,
          ),

          Text(

            label,

            style:
                const TextStyle(

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =====================
  // DETAILS SHEET
  // =====================

  Widget buildDetailsSheet(
    BuildContext context,
  ) {

    final hasNotes =
        appointment['notes'] !=
                null &&
            appointment['notes']
                .toString()
                .trim()
                .isNotEmpty;

    return Container(

      padding:
          const EdgeInsets.all(
        24,
      ),

      decoration:
          const BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.vertical(

          top:
              Radius.circular(
            32,
          ),
        ),
      ),

      child: SingleChildScrollView(

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          mainAxisSize:
              MainAxisSize.min,

          children: [

            Center(

              child: Container(

                width: 54,

                height: 5,

                decoration:
                    BoxDecoration(

                  color:
                      Colors.grey
                          .shade300,

                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            const Text(

              'Appointment Details',

              style: TextStyle(

                fontSize: 26,

                fontWeight:
                    FontWeight.bold,

                color:
                    Color(
                  0xFF1E3A8A,
                ),
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            AppointmentInfoRow(

              icon:
                  Icons.person,

              value:
                  appointment[
                          'client_name'] ??
                      '',
            ),

            const SizedBox(
              height: 14,
            ),

            AppointmentInfoRow(

              icon:
                  Icons.email,

              value:
                  appointment[
                          'client_email'] ??
                      '',
            ),

            const SizedBox(
              height: 14,
            ),

            AppointmentInfoRow(

              icon:
                  Icons.calendar_today,

              value:
                  appointment[
                          'appointment_date']
                      .toString()
                      .split('T')[0],
            ),

            const SizedBox(
              height: 14,
            ),

            AppointmentInfoRow(

              icon:
                  Icons.access_time,

              value:
                  appointment[
                          'slot_time'] ??
                      '',
            ),

            if (hasNotes) ...[

              const SizedBox(
                height: 28,
              ),

              const Text(

                'Client Notes',

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              Container(

                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(
                  18,
                ),

                decoration:
                    BoxDecoration(

                  color:
                      const Color(
                    0xFFF8FAFC,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),

                child: Text(

                  appointment['notes'],

                  style:
                      const TextStyle(

                    height: 1.5,

                    fontSize: 15,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),

            if (appointment['status'] == 'approved') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.note_alt_outlined),
                  label: const Text("Meeting Notes"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MeetingNotesScreen(
                          appointmentId: appointment['id'],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}