import 'dart:ui';

import 'package:flutter/material.dart';

class AuthLayout extends StatelessWidget {

  final Widget child;

  const AuthLayout({

    super.key,

    required this.child,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final size =
        MediaQuery.of(context).size;

    final isMobile =
        size.width < 900;

    return Scaffold(

      backgroundColor:
          const Color(
        0xFF081120,
      ),

      body: Stack(

        children: [

          // =========================
          // BACKGROUND
          // =========================

          Positioned.fill(

            child: Container(

              decoration:
                  const BoxDecoration(

                gradient:
                    LinearGradient(

                  begin:
                      Alignment.topLeft,

                  end:
                      Alignment.bottomRight,

                  colors: [

                    Color(
                      0xFF081120,
                    ),

                    Color(
                      0xFF0F172A,
                    ),

                    Color(
                      0xFF172554,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // =========================
          // TOP GLOW
          // =========================

          Positioned(

            top: -120,

            left: -80,

            child: Container(

              width: 320,

              height: 320,

              decoration:
                  BoxDecoration(

                shape:
                    BoxShape.circle,

                color:
                    const Color(
                  0xFF2563EB,
                ).withOpacity(
                  0.18,
                ),
              ),

              child: BackdropFilter(

                filter:
                    ImageFilter.blur(

                  sigmaX: 28,

                  sigmaY: 28,
                ),

                child:
                    const SizedBox(),
              ),
            ),
          ),

          // =========================
          // BOTTOM GLOW
          // =========================

          Positioned(

            bottom: -160,

            right: -100,

            child: Container(

              width: 380,

              height: 380,

              decoration:
                  BoxDecoration(

                shape:
                    BoxShape.circle,

                color:
                    const Color(
                  0xFF1D4ED8,
                ).withOpacity(
                  0.16,
                ),
              ),

              child: BackdropFilter(

                filter:
                    ImageFilter.blur(

                  sigmaX: 32,

                  sigmaY: 32,
                ),

                child:
                    const SizedBox(),
              ),
            ),
          ),

          // =========================
          // GOLD ACCENT
          // =========================

          Positioned(

            top: 120,

            right: 120,

            child: Container(

              width: 180,

              height: 180,

              decoration:
                  BoxDecoration(

                shape:
                    BoxShape.circle,

                color:
                    const Color(
                  0xFFD4A017,
                ).withOpacity(
                  0.05,
                ),
              ),

              child: BackdropFilter(

                filter:
                    ImageFilter.blur(

                  sigmaX: 22,

                  sigmaY: 22,
                ),

                child:
                    const SizedBox(),
              ),
            ),
          ),

          SafeArea(

            child: isMobile

                // =========================
                // MOBILE
                // =========================

                ? SingleChildScrollView(

                    physics:
                        const BouncingScrollPhysics(),

                    padding:
                        const EdgeInsets.symmetric(

                      horizontal: 22,

                      vertical: 24,
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        // =========================
                        // BRAND
                        // =========================

                        Row(

                          children: [

                            Container(

                              width: 64,

                              height: 64,

                              decoration:
                                  BoxDecoration(

                                gradient:
                                    const LinearGradient(

                                  colors: [

                                    Color(
                                      0xFF2563EB,
                                    ),

                                    Color(
                                      0xFF1D4ED8,
                                    ),
                                  ],
                                ),

                                borderRadius:
                                    BorderRadius.circular(
                                  22,
                                ),

                                boxShadow: [

                                  BoxShadow(

                                    color:
                                        const Color(
                                      0xFF2563EB,
                                    ).withOpacity(
                                      0.4,
                                    ),

                                    blurRadius:
                                        24,

                                    offset:
                                        const Offset(
                                      0,
                                      10,
                                    ),
                                  ),
                                ],
                              ),

                              child:
                                  const Icon(

                                Icons
                                    .gavel_rounded,

                                color:
                                    Colors.white,

                                size: 30,
                              ),
                            ),

                            const SizedBox(
                              width: 16,
                            ),

                            const Text(

                              'LawLink',

                              style: TextStyle(

                                fontSize: 32,

                                fontWeight:
                                    FontWeight.bold,

                                letterSpacing:
                                    -1,

                                color:
                                    Colors.white,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 42,
                        ),

                        // =========================
                        // HERO
                        // =========================

                        const Text(

                          'Find The Right Lawyer With Confidence',

                          style: TextStyle(

                            fontSize: 46,

                            height: 1.02,

                            fontWeight:
                                FontWeight.w800,

                            letterSpacing:
                                -2.2,

                            color:
                                Colors.white,
                          ),
                        ),

                        const SizedBox(
                          height: 40,
                        ),

                        // =========================
                        // AUTH CARD
                        // =========================

                        ClipRRect(

                          borderRadius:
                              BorderRadius.circular(
                            36,
                          ),

                          child: BackdropFilter(

                            filter:
                                ImageFilter.blur(

                              sigmaX: 10,

                              sigmaY: 10,
                            ),

                            child: Container(

                              width:
                                  double.infinity,

                              padding:
                                  const EdgeInsets.all(
                                28,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    Colors.white
                                        .withOpacity(
                                  0.08,
                                ),

                                borderRadius:
                                    BorderRadius.circular(
                                  36,
                                ),

                                border: Border.all(

                                  color:
                                      Colors.white
                                          .withOpacity(
                                    0.10,
                                  ),
                                ),

                                boxShadow: [

                                  BoxShadow(

                                    color:
                                        Colors.black
                                            .withOpacity(
                                      0.22,
                                    ),

                                    blurRadius:
                                        18,

                                    offset:
                                        const Offset(
                                      0,
                                      20,
                                    ),
                                  ),
                                ],
                              ),

                              child: child,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )

                // =========================
                // DESKTOP
                // =========================

                : Padding(

                    padding:
                        const EdgeInsets.all(
                      34,
                    ),

                    child: Row(

                      children: [

                        // =========================
                        // LEFT SIDE
                        // =========================

                        Expanded(

                          flex: 6,

                          child: Padding(

                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 30,
                            ),

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                // =========================
                                // LOGO
                                // =========================

                                Row(

                                  children: [

                                    Container(

                                      width: 74,

                                      height: 74,

                                      decoration:
                                          BoxDecoration(

                                        gradient:
                                            const LinearGradient(

                                          colors: [

                                            Color(
                                              0xFF2563EB,
                                            ),

                                            Color(
                                              0xFF1D4ED8,
                                            ),
                                          ],
                                        ),

                                        borderRadius:
                                            BorderRadius.circular(
                                          26,
                                        ),

                                        boxShadow: [

                                          BoxShadow(

                                            color:
                                                const Color(
                                              0xFF2563EB,
                                            ).withOpacity(
                                              0.4,
                                            ),

                                            blurRadius:
                                                28,

                                            offset:
                                                const Offset(
                                              0,
                                              14,
                                            ),
                                          ),
                                        ],
                                      ),

                                      child:
                                          const Icon(

                                        Icons
                                            .gavel_rounded,

                                        size: 36,

                                        color:
                                            Colors.white,
                                      ),
                                    ),

                                    const SizedBox(
                                      width: 20,
                                    ),

                                    const Text(

                                      'LawLink',

                                      style: TextStyle(

                                        fontSize: 42,

                                        fontWeight:
                                            FontWeight.bold,

                                        letterSpacing:
                                            -1.5,

                                        color:
                                            Colors.white,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                        height: 120,
                                        ),

                                // =========================
                                // HERO CONTENT
                                // =========================

                                const Text(

                                  'Find The Right Lawyer With Confidence',

                                  style: TextStyle(

                                    fontSize: 82,

                                    height: 0.95,

                                    fontWeight:
                                        FontWeight.w800,

                                    letterSpacing:
                                        -4,

                                    color:
                                        Colors.white,
                                  ),
                                ),

                                const SizedBox(
                                  height: 70,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // =========================
                        // RIGHT SIDE
                        // =========================

                        Expanded(

                          flex: 5,

                          child: Center(

                            child: ClipRRect(

                              borderRadius:
                                  BorderRadius.circular(
                                40,
                              ),

                              child: BackdropFilter(

                                filter:
                                    ImageFilter.blur(

                                  sigmaX: 12,

                                  sigmaY: 12,
                                ),

                                child: Container(

                                  constraints:
                                      const BoxConstraints(
                                    maxWidth: 560,
                                  ),

                                  padding:
                                      const EdgeInsets.all(
                                    44,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        Colors.white
                                            .withOpacity(
                                      0.08,
                                    ),

                                    borderRadius:
                                        BorderRadius.circular(
                                      40,
                                    ),

                                    border: Border.all(

                                      color:
                                          Colors.white
                                              .withOpacity(
                                        0.10,
                                      ),
                                    ),

                                    boxShadow: [

                                      BoxShadow(

                                        color:
                                            Colors.black
                                                .withOpacity(
                                          0.28,
                                        ),

                                        blurRadius:
                                            24,

                                        offset:
                                            const Offset(
                                          0,
                                          30,
                                        ),
                                      ),
                                    ],
                                  ),

                                  child:
                                      SingleChildScrollView(

                                    physics:
                                        const BouncingScrollPhysics(),

                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}