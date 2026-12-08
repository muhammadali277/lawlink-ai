import 'package:flutter/material.dart';

class AppointmentOverviewTile
    extends StatelessWidget {

  final String title;

  final String count;

  final Color color;

  const AppointmentOverviewTile({

    super.key,

    required this.title,

    required this.count,

    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Expanded(

      child: Container(

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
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

        child: Column(

          children: [

            Text(

              count,

              style: TextStyle(

                fontSize: 24,

                fontWeight:
                    FontWeight.bold,

                color: color,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(

              title,

              style: TextStyle(

                color:
                    Colors.grey[700],

                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}