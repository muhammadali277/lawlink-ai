import 'package:flutter/material.dart';

import '../appointments/appointment_status_chip.dart';

class RecentAppointmentCard
    extends StatelessWidget {

  final Map<String, dynamic>
      appointment;

  const RecentAppointmentCard({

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

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),

      padding:
          const EdgeInsets.all(
        16,
      ),

      decoration: BoxDecoration(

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
              0.04,
            ),

            blurRadius: 14,

            offset:
                const Offset(
              0,
              6,
            ),
          ),
        ],
      ),

      child: Row(

        children: [

          CircleAvatar(

            radius: 24,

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

                    fontWeight:
                        FontWeight.bold,

                    fontSize: 16,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(

                  appointment[
                          'appointment_date']
                      .toString()
                      .split('T')[0],

                  style: TextStyle(
                    color:
                        Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),

          AppointmentStatusChip(
            status:
                appointment['status'],
          ),
        ],
      ),
    );
  }
}