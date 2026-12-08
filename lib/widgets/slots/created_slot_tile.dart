import 'package:flutter/material.dart';

class CreatedSlotTile
    extends StatelessWidget {

  final String date;

  final String time;

  final bool isBooked;

  final bool isExpired;

  final String? clientName;

  final VoidCallback onDelete;

  const CreatedSlotTile({

    super.key,

    required this.date,

    required this.time,

    required this.isBooked,

    required this.isExpired,

    required this.clientName,

    required this.onDelete,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    Color statusColor;

    String statusText;

    IconData statusIcon;

    if (isExpired) {

      statusColor =
          Colors.grey;

      statusText =
          'Expired';

      statusIcon =
          Icons.history;

    } else if (isBooked) {

      statusColor =
          Colors.red;

      statusText =
          'Booked';

      statusIcon =
          Icons.lock_clock;

    } else {

      statusColor =
          const Color(
        0xFF1E3A8A,
      );

      statusText =
          'Available';

      statusIcon =
          Icons.schedule;
    }

    return Opacity(

      opacity:
          isExpired ? 0.72 : 1,

      child: Container(

        margin:
            const EdgeInsets.only(
          bottom: 12,
        ),

        padding:
            const EdgeInsets.all(
          16,
        ),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            20,
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withOpacity(
                0.04,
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

            // =====================
            // ICON
            // =====================

            Container(

              padding:
                  const EdgeInsets.all(
                12,
              ),

              decoration: BoxDecoration(

                color:
                    statusColor
                        .withOpacity(
                  0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              child: Icon(

                statusIcon,

                color:
                    statusColor,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            // =====================
            // SLOT INFO
            // =====================

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(

                    time,

                    style:
                        const TextStyle(

                      fontSize: 16,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(

                    date,

                    style: TextStyle(

                      color:
                          Colors.grey[700],
                    ),
                  ),

                  // =====================
                  // CLIENT NAME
                  // =====================

                  if (clientName != null)

                    Padding(

                      padding:
                          const EdgeInsets.only(
                        top: 6,
                      ),

                      child: Text(

                        'Booked by $clientName',

                        style: TextStyle(

                          color:
                              Colors.grey[700],

                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // =====================
            // STATUS
            // =====================

            Container(

              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),

              decoration: BoxDecoration(

                color:
                    statusColor
                        .withOpacity(
                  0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),

              child: Text(

                statusText,

                style: TextStyle(

                  color:
                      statusColor,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            // =====================
            // DELETE
            // =====================

            IconButton(

              onPressed:
                  onDelete,

              icon: const Icon(
                Icons.delete_outline,
              ),

              color:
                  Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}