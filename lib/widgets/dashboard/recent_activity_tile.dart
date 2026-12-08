import 'package:flutter/material.dart';

import '../appointments/appointment_status_chip.dart';

class RecentActivityTile
    extends StatelessWidget {

  final Map<String, dynamic>
      appointment;

  const RecentActivityTile({

    super.key,

    required this.appointment,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final clientImage =
        appointment[
            'client_profile_image'];

    final clientName =
        appointment[
                'client_name'] ??
            'Client';

    final meetingType =
        appointment[
                'meeting_type'] ??
            'Consultation';

    final appointmentDate =
        appointment[
                'appointment_date'] ??
            '';

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black
                    .withOpacity(
              0.035,
            ),

            blurRadius: 10,

            offset:
                const Offset(
              0,
              5,
            ),
          ),
        ],
      ),

      child: Row(

        children: [

          CircleAvatar(

            radius: 22,

            backgroundColor:
                Colors.grey.shade200,

            backgroundImage:
                clientImage != null
                    ? NetworkImage(
                        clientImage,
                      )
                    : null,

            child:
                clientImage == null
                    ? Text(
                        clientName[0]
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

                  clientName,

                  style:
                      const TextStyle(

                    fontWeight:
                        FontWeight.w600,

                    fontSize: 15,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(

                  '$meetingType • $appointmentDate',

                  style: TextStyle(

                    color:
                        Colors.grey[700],

                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          AppointmentStatusChip(
            status:
                appointment[
                    'status'],
          ),
        ],
      ),
    );
  }
}