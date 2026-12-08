import 'package:flutter/material.dart';

class AuthHeader extends StatelessWidget {

  final String title;

  final String subtitle;

  const AuthHeader({

    super.key,

    required this.title,

    required this.subtitle,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final isMobile =
        MediaQuery.of(context)
                .size
                .width <
            700;

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        // =========================
        // TOP LABEL
        // =========================

        Container(

          padding:
              const EdgeInsets.symmetric(

            horizontal: 14,

            vertical: 8,
          ),

          decoration:
              BoxDecoration(

            color:
                Colors.white
                    .withOpacity(
              0.05,
            ),

            borderRadius:
                BorderRadius.circular(
              100,
            ),

            border: Border.all(

              color:
                  Colors.white
                      .withOpacity(
                0.08,
              ),
            ),
          ),

          child: Row(

            mainAxisSize:
                MainAxisSize.min,

            children: [

              Container(

                width: 8,

                height: 8,

                decoration:
                    const BoxDecoration(

                  shape:
                      BoxShape.circle,

                  color:
                      Color(
                    0xFFD4A017,
                  ),
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              const Text(

                'Secure Legal Platform',

                style: TextStyle(

                  color:
                      Color(
                    0xFFCBD5E1,
                  ),

                  fontSize: 12,

                  fontWeight:
                      FontWeight.w600,

                  letterSpacing:
                      0.3,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(
          height: 28,
        ),

        // =========================
        // TITLE
        // =========================

        Text(

          title,

          style: TextStyle(

            fontSize:
                isMobile
                    ? 34
                    : 42,

            height: 1.02,

            letterSpacing:
                -1.8,

            fontWeight:
                FontWeight.w800,

            color:
                Colors.white,
          ),
        ),

        const SizedBox(
          height: 18,
        ),

        // =========================
        // SUBTITLE
        // =========================

        Container(

          constraints:
              const BoxConstraints(
            maxWidth: 520,
          ),

          child: Text(

            subtitle,

            style: const TextStyle(

              fontSize: 16,

              height: 1.8,

              letterSpacing:
                  0.1,

              fontWeight:
                  FontWeight.w400,

              color:
                  Color(
                0xFF94A3B8,
              ),
            ),
          ),
        ),

        const SizedBox(
          height: 36,
        ),
      ],
    );
  }
}