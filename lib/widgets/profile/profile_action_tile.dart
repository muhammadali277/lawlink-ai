import 'package:flutter/material.dart';

class ProfileActionTile
    extends StatelessWidget {

  final IconData icon;

  final String title;

  final Color iconColor;

  final VoidCallback onTap;

  const ProfileActionTile({

    super.key,

    required this.icon,

    required this.title,

    required this.iconColor,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return GestureDetector(

      onTap: onTap,

      child: Container(

        margin:
            const EdgeInsets.only(
          bottom: 16,
        ),

        padding:
            const EdgeInsets.symmetric(

          horizontal: 18,

          vertical: 18,
        ),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            22,
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withOpacity(
                0.04,
              ),

              blurRadius: 12,

              offset:
                  const Offset(
                0,
                5,
              ),
            ),
          ],
        ),

        child: Row(

          children: [

            Container(

              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(

                color:
                    iconColor
                        .withOpacity(
                  0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              child: Icon(

                icon,

                color:
                    iconColor,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            Expanded(

              child: Text(

                title,

                style:
                    const TextStyle(

                  fontSize: 16,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

            Icon(

              Icons.arrow_forward_ios,

              size: 18,

              color:
                  Colors.grey[500],
            ),
          ],
        ),
      ),
    );
  }
}