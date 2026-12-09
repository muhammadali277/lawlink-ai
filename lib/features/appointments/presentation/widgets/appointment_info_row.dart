import 'package:flutter/material.dart';

class AppointmentInfoRow
    extends StatelessWidget {

  final IconData icon;

  final String value;

  const AppointmentInfoRow({
    super.key,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Row(

      children: [

        Icon(
          icon,

          size: 18,

          color: Colors.grey,
        ),

        const SizedBox(
          width: 10,
        ),

        Expanded(

          child: Text(

            value,

            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}