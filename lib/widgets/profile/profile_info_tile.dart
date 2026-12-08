import 'package:flutter/material.dart';

class ProfileInfoTile
    extends StatelessWidget {

  final IconData icon;

  final String title;

  final String value;

  const ProfileInfoTile({

    super.key,

    required this.icon,

    required this.title,

    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),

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
                  const Color(
                0xFF1E3A8A,
              ).withOpacity(
                0.1,
              ),

              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),

            child: Icon(

              icon,

              color:
                  const Color(
                0xFF1E3A8A,
              ),
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(

                  title,

                  style: TextStyle(

                    color:
                        Colors.grey[600],

                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 5,
                ),

                Text(

                  value,

                  style:
                      const TextStyle(

                    fontSize: 16,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}