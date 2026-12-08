import 'package:flutter/material.dart';

class DrawerHeaderWidget extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  final String? profileImage;

  const DrawerHeaderWidget({
    super.key,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(
        20,
        28,
        20,
        24,
      ),

      decoration: const BoxDecoration(

        gradient: LinearGradient(

          colors: [

            Color(0xFF0F172A),

            Color(0xFF1E3A8A),
          ],

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          CircleAvatar(

            radius: 34,

            backgroundColor:
                Colors.white.withOpacity(0.18),

            backgroundImage:
                profileImage != null &&
                        profileImage!.isNotEmpty
                    ? NetworkImage(profileImage!)
                    : null,

            child:
                profileImage == null ||
                        profileImage!.isEmpty

                    ? Text(

                        name.isNotEmpty
                            ? name[0].toUpperCase()
                            : 'U',

                        style: const TextStyle(

                          color: Colors.white,

                          fontSize: 28,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      )

                    : null,
          ),

          const SizedBox(
            height: 18,
          ),

          Text(

            name,

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(

              color: Colors.white,

              fontSize: 22,

              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(

            email,

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style: TextStyle(

              color:
                  Colors.white.withOpacity(0.78),

              fontSize: 14,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          Container(

            padding:
                const EdgeInsets.symmetric(

              horizontal: 14,
              vertical: 7,
            ),

            decoration: BoxDecoration(

              color:
                  Colors.white.withOpacity(0.14),

              borderRadius:
                  BorderRadius.circular(30),

              border: Border.all(

                color:
                    Colors.white.withOpacity(
                  0.10,
                ),
              ),
            ),

            child: Text(

              role.toUpperCase(),

              style: const TextStyle(

                color: Colors.white,

                fontSize: 11,

                letterSpacing: 1,

                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}