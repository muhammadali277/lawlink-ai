import 'dart:ui';

import 'package:flutter/material.dart';

class AuthPrimaryButton
    extends StatefulWidget {

  final String text;

  final VoidCallback?
      onPressed;

  final bool isLoading;

  const AuthPrimaryButton({

    super.key,

    required this.text,

    required this.onPressed,

    this.isLoading = false,
  });

  @override
  State<AuthPrimaryButton>
      createState() =>
          _AuthPrimaryButtonState();
}

class _AuthPrimaryButtonState
    extends State<AuthPrimaryButton> {

  bool isHovering = false;

  bool isPressed = false;

  @override
  Widget build(
    BuildContext context,
  ) {

    final isDisabled =
        widget.onPressed == null ||
            widget.isLoading;

    return MouseRegion(

      onEnter: (_) {

        setState(() {

          isHovering = true;
        });
      },

      onExit: (_) {

        setState(() {

          isHovering = false;

          isPressed = false;
        });
      },

      child: GestureDetector(

        onTapDown: (_) {

          setState(() {

            isPressed = true;
          });
        },

        onTapUp: (_) {

          setState(() {

            isPressed = false;
          });
        },

        onTapCancel: () {

          setState(() {

            isPressed = false;
          });
        },

        child: AnimatedContainer(

          duration:
              const Duration(
            milliseconds: 180,
          ),

          curve:
              Curves.easeOut,

          transform:
              Matrix4.identity()

                ..scale(

                  isPressed
                      ? 0.985
                      : 1.0,
                ),

          width: double.infinity,

          height: 64,

          decoration:
              BoxDecoration(

            borderRadius:
                BorderRadius.circular(
              24,
            ),

            boxShadow: [

              // =========================
              // BLUE GLOW
              // =========================

              if (!isDisabled)

                BoxShadow(

                  color:
                      const Color(
                    0xFF2563EB,
                  ).withOpacity(

                    isHovering
                        ? 0.38
                        : 0.26,
                  ),

                  blurRadius:

                      isHovering
                          ? 38
                          : 28,

                  spreadRadius:
                      1,

                  offset:
                      const Offset(
                    0,
                    14,
                  ),
                ),

              // =========================
              // DEPTH SHADOW
              // =========================

              BoxShadow(

                color:
                    Colors.black
                        .withOpacity(
                  0.28,
                ),

                blurRadius: 26,

                offset:
                    const Offset(
                  0,
                  14,
                ),
              ),
            ],
          ),

          child: ClipRRect(

            borderRadius:
                BorderRadius.circular(
              24,
            ),

            child: BackdropFilter(

              filter:
                  ImageFilter.blur(

                sigmaX: 16,

                sigmaY: 16,
              ),

              child: Material(

                color:
                    Colors.transparent,

                child: InkWell(

                  borderRadius:
                      BorderRadius.circular(
                    24,
                  ),

                  onTap:
                      isDisabled
                          ? null
                          : widget
                              .onPressed,

                  child: Ink(

                    decoration:
                        BoxDecoration(

                      borderRadius:
                          BorderRadius.circular(
                        24,
                      ),

                      gradient:
                          isDisabled

                              ? LinearGradient(

                                  colors: [

                                    Colors.grey
                                        .shade700,

                                    Colors.grey
                                        .shade800,
                                  ],
                                )

                              : LinearGradient(

                                  begin:
                                      Alignment
                                          .topLeft,

                                  end:
                                      Alignment
                                          .bottomRight,

                                  colors: [

                                    const Color(
                                      0xFF3B82F6,
                                    ),

                                    const Color(
                                      0xFF2563EB,
                                    ),

                                    const Color(
                                      0xFF1D4ED8,
                                    ),
                                  ],
                                ),

                      border: Border.all(

                        color:
                            Colors.white
                                .withOpacity(
                          0.10,
                        ),
                      ),
                    ),

                    child: Center(

                      child:
                          AnimatedSwitcher(

                        duration:
                            const Duration(
                          milliseconds:
                              220,
                        ),

                        child:
                            widget.isLoading

                                // =========================
                                // LOADING
                                // =========================

                                ? SizedBox(

                                    key:
                                        const ValueKey(
                                      'loading',
                                    ),

                                    width: 24,

                                    height: 24,

                                    child:
                                        CircularProgressIndicator(

                                      strokeWidth:
                                          2.4,

                                      valueColor:
                                          AlwaysStoppedAnimation(
                                        Colors.white
                                            .withOpacity(
                                          0.95,
                                        ),
                                      ),
                                    ),
                                  )

                                // =========================
                                // TEXT
                                // =========================

                                : Row(

                                    key:
                                        const ValueKey(
                                      'text',
                                    ),

                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,

                                    children: [

                                      Text(

                                        widget
                                            .text,

                                        style:
                                            const TextStyle(

                                          color:
                                              Colors.white,

                                          fontSize:
                                              17,

                                          fontWeight:
                                              FontWeight
                                                  .w700,

                                          letterSpacing:
                                              -0.2,
                                        ),
                                      ),

                                      const SizedBox(
                                        width:
                                            10,
                                      ),

                                      Icon(

                                        Icons
                                            .arrow_forward_rounded,

                                        size:
                                            20,

                                        color:
                                            Colors.white
                                                .withOpacity(
                                          0.95,
                                        ),
                                      ),
                                    ],
                                  ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}