import 'package:flutter/material.dart';

class SlotTimeChip
    extends StatelessWidget {

  final String time;

  final bool isSelected;

  final VoidCallback onTap;

  const SlotTimeChip({

    super.key,

    required this.time,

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
          milliseconds: 180,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        decoration: BoxDecoration(

          color:
              isSelected
                  ? const Color(
                      0xFF1E3A8A,
                    )
                  : Colors.white,

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          border: Border.all(

            color:
                isSelected
                    ? const Color(
                        0xFF1E3A8A,
                      )
                    : Colors.grey.shade300,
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

        child: Center(

          child: Text(

            time,

            style: TextStyle(

              color:
                  isSelected
                      ? Colors.white
                      : Colors.black87,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}