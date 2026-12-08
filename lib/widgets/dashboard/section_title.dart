import 'package:flutter/material.dart';

class SectionTitle
    extends StatelessWidget {

  final String title;

  final String? actionText;

  final VoidCallback? onTap;

  const SectionTitle({

    super.key,

    required this.title,

    this.actionText,

    this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Row(

      children: [

        Expanded(

          child: Text(

            title,

            style: const TextStyle(

              fontSize: 20,

              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),

        if (actionText != null)

          GestureDetector(

            onTap: onTap,

            child: Text(

              actionText!,

              style: const TextStyle(

                color:
                    Color(
                  0xFF2563EB,
                ),

                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}