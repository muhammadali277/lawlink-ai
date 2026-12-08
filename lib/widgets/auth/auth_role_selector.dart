import 'dart:ui';

import 'package:flutter/material.dart';

class AuthRoleSelector
    extends StatelessWidget {

  final String selectedRole;

  final Function(String)
      onChanged;

  const AuthRoleSelector({

    super.key,

    required this.selectedRole,

    required this.onChanged,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return ClipRRect(

      borderRadius:
          BorderRadius.circular(
        28,
      ),

      child: BackdropFilter(

        filter:
            ImageFilter.blur(

          sigmaX: 20,

          sigmaY: 20,
        ),

        child: Container(

          padding:
              const EdgeInsets.all(
            8,
          ),

          decoration:
              BoxDecoration(

            color:
                Colors.white
                    .withOpacity(
              0.04,
            ),

            borderRadius:
                BorderRadius.circular(
              28,
            ),

            border: Border.all(

              color:
                  Colors.white
                      .withOpacity(
                0.08,
              ),
            ),

            boxShadow: [

              BoxShadow(

                color:
                    Colors.black
                        .withOpacity(
                  0.16,
                ),

                blurRadius: 24,

                offset:
                    const Offset(
                  0,
                  12,
                ),
              ),
            ],
          ),

          child: Row(

            children: [

              // =========================
              // CLIENT
              // =========================

              Expanded(

                child: _RoleItem(

                  title:
                      'Client',

                  subtitle:
                      'Find Lawyers',

                  icon:
                      Icons.person_outline_rounded,

                  isSelected:
                      selectedRole ==
                          'client',

                  onTap: () {

                    onChanged(
                      'client',
                    );
                  },
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              // =========================
              // LAWYER
              // =========================

              Expanded(

                child: _RoleItem(

                  title:
                      'Lawyer',

                  subtitle:
                      'Offer Services',

                  icon:
                      Icons.gavel_rounded,

                  isSelected:
                      selectedRole ==
                          'lawyer',

                  onTap: () {

                    onChanged(
                      'lawyer',
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================
// ROLE ITEM
// =========================

class _RoleItem
    extends StatefulWidget {

  final String title;

  final String subtitle;

  final IconData icon;

  final bool isSelected;

  final VoidCallback onTap;

  const _RoleItem({

    required this.title,

    required this.subtitle,

    required this.icon,

    required this.isSelected,

    required this.onTap,
  });

  @override
  State<_RoleItem>
      createState() =>
          _RoleItemState();
}

class _RoleItemState
    extends State<_RoleItem> {

  bool isHovering = false;

  @override
  Widget build(
    BuildContext context,
  ) {

    return MouseRegion(

      onEnter: (_) {

        setState(() {

          isHovering = true;
        });
      },

      onExit: (_) {

        setState(() {

          isHovering = false;
        });
      },

      child: GestureDetector(

        onTap: widget.onTap,

        child: AnimatedContainer(

          duration:
              const Duration(
            milliseconds: 220,
          ),

          curve:
              Curves.easeOut,

          padding:
              const EdgeInsets.symmetric(

            horizontal: 18,

            vertical: 18,
          ),

          decoration:
              BoxDecoration(

            borderRadius:
                BorderRadius.circular(
              22,
            ),

            gradient:
                widget.isSelected

                    ? const LinearGradient(

                        begin:
                            Alignment.topLeft,

                        end:
                            Alignment.bottomRight,

                        colors: [

                          Color(
                            0xFF2563EB,
                          ),

                          Color(
                            0xFF1D4ED8,
                          ),
                        ],
                      )

                    : null,

            color:
                widget.isSelected

                    ? null

                    : isHovering

                        ? Colors.white
                            .withOpacity(
                            0.04,
                          )

                        : Colors
                            .transparent,

            border: Border.all(

              color:
                  widget.isSelected

                      ? Colors.white
                          .withOpacity(
                          0.10,
                        )

                      : Colors.white
                          .withOpacity(
                          0.05,
                        ),
            ),

            boxShadow:

                widget.isSelected

                    ? [

                        BoxShadow(

                          color:
                              const Color(
                            0xFF2563EB,
                          ).withOpacity(
                            0.28,
                          ),

                          blurRadius:
                              28,

                          offset:
                              const Offset(
                            0,
                            14,
                          ),
                        ),
                      ]

                    : [],
          ),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [

              // =========================
              // ICON
              // =========================

              AnimatedContainer(

                duration:
                    const Duration(
                  milliseconds: 220,
                ),

                width: 52,

                height: 52,

                decoration:
                    BoxDecoration(

                  shape:
                      BoxShape.circle,

                  color:
                      widget.isSelected

                          ? Colors.white
                              .withOpacity(
                              0.18,
                            )

                          : Colors.white
                              .withOpacity(
                              0.05,
                            ),

                  border: Border.all(

                    color:
                        Colors.white
                            .withOpacity(
                      0.08,
                    ),
                  ),
                ),

                child: Icon(

                  widget.icon,

                  size: 26,

                  color:
                      widget.isSelected

                          ? Colors.white

                          : const Color(
                              0xFFCBD5E1,
                            ),
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // =========================
              // TITLE
              // =========================

              Text(

                widget.title,

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.w700,

                  letterSpacing:
                      -0.4,

                  color:
                      widget.isSelected

                          ? Colors.white

                          : const Color(
                              0xFFF8FAFC,
                            ),
                ),
              ),

              const SizedBox(
                height: 6,
              ),

              // =========================
              // SUBTITLE
              // =========================

              Text(

                widget.subtitle,

                style: TextStyle(

                  fontSize: 13,

                  height: 1.5,

                  color:
                      widget.isSelected

                          ? Colors.white
                              .withOpacity(
                              0.80,
                            )

                          : const Color(
                              0xFF94A3B8,
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}