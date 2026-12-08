import 'package:flutter/material.dart';

class ProfileHeaderCard
    extends StatelessWidget {

  final String? imageUrl;

  final String name;

  final String email;

  final String role;

  final VoidCallback onEdit;

  const ProfileHeaderCard({

    super.key,

    required this.imageUrl,

    required this.name,

    required this.email,

    required this.role,

    required this.onEdit,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Container(

      width: double.infinity,

      padding:
          const EdgeInsets.only(

        top: 70,

        left: 24,

        right: 24,

        bottom: 34,
      ),

      decoration:
          const BoxDecoration(

        gradient:
            LinearGradient(

          colors: [

            Color(0xFF0F172A),

            Color(0xFF1E3A8A),
          ],

          begin:
              Alignment.topLeft,

          end:
              Alignment.bottomRight,
        ),

        borderRadius:
            BorderRadius.only(

          bottomLeft:
              Radius.circular(36),

          bottomRight:
              Radius.circular(36),
        ),
      ),

      child: Column(

        children: [

          Stack(

            children: [

              CircleAvatar(

                radius: 58,

                backgroundColor:
                    Colors.white,

                backgroundImage:
                    imageUrl != null &&
                            imageUrl!
                                .isNotEmpty
                        ? NetworkImage(
                            imageUrl!,
                          )
                        : null,

                child:
                    imageUrl == null ||
                            imageUrl!
                                .isEmpty
                        ? const Icon(

                            Icons.person,

                            size: 60,

                            color: Color(
                              0xFF1E3A8A,
                            ),
                          )
                        : null,
              ),

                if (role.toLowerCase() ==
                'lawyer')

            Positioned(

                bottom: 2,

                right: 2,

                child: Container(

                padding:
                    const EdgeInsets
                        .all(6),

                decoration:
                    const BoxDecoration(

                    color:
                        Colors.white,

                    shape:
                        BoxShape.circle,
                ),

                child: const Icon(

                    Icons.verified,

                    color:
                        Colors.blue,

                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          Text(

            name,

            style:
                const TextStyle(

              color: Colors.white,

              fontSize: 28,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(

            email,

            style:
                const TextStyle(

              color:
                  Colors.white70,

              fontSize: 15,
            ),
          ),

          const SizedBox(
            height: 14,
          ),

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
                0.14,
              ),

              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),

            child: Text(

              role.toUpperCase(),

              style:
                  const TextStyle(

                color: Colors.white,

                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}