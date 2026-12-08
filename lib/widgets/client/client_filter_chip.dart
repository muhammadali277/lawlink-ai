import 'package:flutter/material.dart';

class ClientFilterChip
    extends StatelessWidget {

  final String label;

  final bool isSelected;

  final VoidCallback onTap;

  const ClientFilterChip({

    super.key,

    required this.label,

    required this.isSelected,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return GestureDetector(

      onTap: onTap,

      child: AnimatedContainer(

        duration:
            const Duration(
          milliseconds: 220,
        ),

        margin:
            const EdgeInsets.only(
          right: 10,
        ),

        padding:
            const EdgeInsets.symmetric(

          horizontal: 18,

          vertical: 12,
        ),

        decoration:
            BoxDecoration(

          color:
              isSelected

                  ? const Color(
                      0xFF1E3A8A,
                    )

                  : Colors.white,

          borderRadius:
              BorderRadius.circular(
            40,
          ),

          border: Border.all(

            color:
                isSelected

                    ? const Color(
                        0xFF1E3A8A,
                      )

                    : Colors.grey
                        .withOpacity(
                      0.12,
                    ),
          ),

          boxShadow: [

            if (isSelected)

              BoxShadow(

                color:
                    const Color(
                      0xFF1E3A8A,
                    ).withOpacity(
                      0.16,
                    ),

                blurRadius: 12,

                offset:
                    const Offset(
                  0,
                  4,
                ),
              ),
          ],
        ),

        child: Text(

          label,

          style: TextStyle(

            color:
                isSelected

                    ? Colors.white

                    : const Color(
                        0xFF475569,
                      ),

            fontWeight:
                FontWeight.w600,
          ),
        ),
      ),
    );
  }
}