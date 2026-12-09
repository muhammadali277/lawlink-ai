import 'package:flutter/material.dart';

class DrawerSectionTitle extends StatelessWidget {
  final String title;

  const DrawerSectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.fromLTRB(
        20,
        22,
        20,
        10,
      ),

      child: Text(

        title.toUpperCase(),

        style: TextStyle(

          fontSize: 12,

          fontWeight: FontWeight.w700,

          letterSpacing: 1.2,

          color: Colors.grey.shade500,
        ),
      ),
    );
  }
}