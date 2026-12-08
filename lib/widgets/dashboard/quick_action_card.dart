import 'package:flutter/material.dart';

class QuickActionCard
    extends StatelessWidget {

  final String title;

  final IconData icon;

  final Color color;

  final VoidCallback onTap;

  const QuickActionCard({

    super.key,

    required this.title,

    required this.icon,

    required this.color,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Expanded(

      child: GestureDetector(

        onTap: onTap,

        child: Container(

          padding:
              const EdgeInsets.all(
            18,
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

                blurRadius: 14,

                offset:
                    const Offset(
                  0,
                  6,
                ),
              ),
            ],
          ),

          child: Column(

            children: [

              Container(

                padding:
                    const EdgeInsets
                        .all(
                  14,
                ),

                decoration:
                    BoxDecoration(

                  color:
                      color.withOpacity(
                    0.12,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),

                child: Icon(
                  icon,
                  color: color,
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              Text(

                title,

                textAlign:
                    TextAlign.center,

                style:
                    const TextStyle(

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}