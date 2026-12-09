import 'package:flutter/material.dart';

class ClientSectionHeader
    extends StatelessWidget {

  final String title;

  final String subtitle;

  const ClientSectionHeader({

    super.key,

    required this.title,

    required this.subtitle,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment
              .start,

      children: [

        Text(

          title,

          style:
              const TextStyle(

            fontSize: 24,

            fontWeight:
                FontWeight.bold,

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

          subtitle,

          style: TextStyle(

            color:
                Colors.grey[600],

            fontSize: 14,
          ),
        ),
      ],
    );
  }
}