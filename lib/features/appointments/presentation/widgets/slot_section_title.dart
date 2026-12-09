import 'package:flutter/material.dart';

class SlotSectionTitle
    extends StatelessWidget {

  final String title;

  final String subtitle;

  const SlotSectionTitle({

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
          CrossAxisAlignment.start,

      children: [

        Text(

          title,

          style: const TextStyle(

            fontSize: 20,

            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 4,
        ),

        Text(

          subtitle,

          style: TextStyle(

            color:
                Colors.grey[700],

            height: 1.4,
          ),
        ),
      ],
    );
  }
}