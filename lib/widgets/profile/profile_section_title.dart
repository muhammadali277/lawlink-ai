import 'package:flutter/material.dart';

class ProfileSectionTitle
    extends StatelessWidget {

  final String title;

  const ProfileSectionTitle({

    super.key,

    required this.title,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Padding(

      padding:
          const EdgeInsets.only(
        bottom: 14,
      ),

      child: Text(

        title,

        style: const TextStyle(

          fontSize: 20,

          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }
}