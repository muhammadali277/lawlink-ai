import 'package:flutter/material.dart';

import 'package:lawlink/features/lawyers/domain/lawyer_model.dart';

class LawyerDiscoveryCard
    extends StatelessWidget {

  final Lawyer lawyer;

  final VoidCallback onTap;

  const LawyerDiscoveryCard({

    super.key,

    required this.lawyer,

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
          bottom: 18,
        ),

        padding:
            const EdgeInsets.all(
          20,
        ),

        decoration:
            BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            28,
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withValues(alpha: 0.04,),

              blurRadius: 18,

              offset:
                  const Offset(
                0,
                8,
              ),
            ),
          ],
        ),

        child: Row(

          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [

            // =====================
            // AVATAR
            // =====================

            Stack(

              children: [

                CircleAvatar(

                  radius: 34,

                  backgroundColor:
                      Colors.grey
                          .shade200,

                  backgroundImage:
                      lawyer.profileImage !=
                              null
                          ? NetworkImage(
                              lawyer.profileImage!,
                            )
                          : null,

                  child:
                      lawyer.profileImage ==
                              null
                          ? Text(

                              lawyer.name[0]
                                  .toUpperCase(),

                              style:
                                  const TextStyle(

                                fontSize: 24,

                                fontWeight:
                                    FontWeight
                                        .bold,

                                color:
                                    Color(
                                  0xFF1E3A8A,
                                ),
                              ),
                            )
                          : null,
                ),

                if (lawyer
                        .verificationStatus ==
                    'verified')

                  Positioned(

                    right: 0,

                    bottom: 0,

                    child: Container(

                      padding:
                          const EdgeInsets
                              .all(5),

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

                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(
              width: 18,
            ),

            // =====================
            // DETAILS
            // =====================

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(

                    lawyer.name,

                    style:
                        const TextStyle(

                      fontSize: 19,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          Color(
                        0xFF0F172A,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(

                    lawyer.specialty,

                    style:
                        TextStyle(

                      color:
                          Colors.grey[700],

                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Row(

                    children: [

                      Icon(

                        Icons.location_on,

                        size: 16,

                        color:
                            Colors.grey[600],
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Text(

                        lawyer.city,

                        style:
                            TextStyle(

                          color:
                              Colors.grey[700],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  Row(

                    children: [

                      Container(

                        padding:
                            const EdgeInsets.symmetric(

                          horizontal: 14,

                          vertical: 8,
                        ),

                        decoration:
                            BoxDecoration(

                          color:
                              const Color(
                            0xFFDBEAFE,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            30,
                          ),
                        ),

                        child: Text(

                          "Rs ${lawyer.fee}",

                          style:
                              const TextStyle(

                            color:
                                Color(
                              0xFF1E3A8A,
                            ),

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),

                      const Spacer(),

                      const Icon(

                        Icons.arrow_forward_ios,

                        size: 18,

                        color:
                            Color(
                          0xFF94A3B8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}