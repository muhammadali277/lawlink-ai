import 'package:flutter/material.dart';

class AppointmentStatusChip
    extends StatelessWidget {

  final String status;

  const AppointmentStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {

    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {

      case 'approved':
        bgColor =
            const Color(0xFFDCFCE7);

        textColor =
            Colors.green;
        break;

      case 'rejected':
        bgColor =
            const Color(0xFFFEE2E2);

        textColor =
            Colors.red;
        break;

      default:
        bgColor =
            const Color(0xFFFEF3C7);

        textColor =
            Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: bgColor,

        borderRadius:
            BorderRadius.circular(50),
      ),

      child: Text(
        status.toUpperCase(),

        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}