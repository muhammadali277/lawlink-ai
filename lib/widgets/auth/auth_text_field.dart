import 'dart:ui';

import 'package:flutter/material.dart';

class AuthTextField extends StatefulWidget {

  final TextEditingController
      controller;

  final String hintText;

  final IconData prefixIcon;

  final bool obscureText;

  final TextInputType?
      keyboardType;

  final String? Function(String?)?
      validator;

  const AuthTextField({

    super.key,

    required this.controller,

    required this.hintText,

    required this.prefixIcon,

    this.obscureText = false,

    this.keyboardType,

    this.validator,
  });

  @override
  State<AuthTextField>
      createState() =>
          _AuthTextFieldState();
}

class _AuthTextFieldState
    extends State<AuthTextField> {

  late bool obscure;

  bool isFocused = false;

  @override
  void initState() {

    super.initState();

    obscure =
        widget.obscureText;
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Focus(

      onFocusChange: (value) {

        setState(() {

          isFocused = value;
        });
      },

      child: AnimatedContainer(

        duration:
            const Duration(
          milliseconds: 220,
        ),

        decoration:
            BoxDecoration(

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          boxShadow: [

            // =========================
            // FOCUS GLOW
            // =========================

            if (isFocused)

              BoxShadow(

                color:
                    const Color(
                  0xFF2563EB,
                ).withOpacity(
                  0.18,
                ),

                blurRadius: 30,

                spreadRadius: 1,

                offset:
                    const Offset(
                  0,
                  10,
                ),
              ),

            // =========================
            // DEPTH
            // =========================

            BoxShadow(

              color:
                  Colors.black
                      .withOpacity(
                0.12,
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

        child: ClipRRect(

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          child: BackdropFilter(

            filter:
                ImageFilter.blur(

              sigmaX: 18,

              sigmaY: 18,
            ),

            child: Container(

              decoration:
                  BoxDecoration(

                color:
                    const Color(
                0xFF020617,
                ).withOpacity(
                0.82,
                ),

                borderRadius:
                    BorderRadius.circular(
                  24,
                ),

                border: Border.all(

                  color: isFocused

                      ? const Color(
                          0xFF3B82F6,
                        )

                      : Colors.white
                          .withOpacity(
                          0.08,
                        ),

                  width:
                      isFocused
                          ? 1.4
                          : 1,
                ),
              ),

              child: TextFormField(

                controller:
                    widget.controller,

                obscureText:
                    obscure,

                keyboardType:
                    widget.keyboardType,

                validator:
                    widget.validator,

                style:
                    const TextStyle(

                    color:
                        const Color(
                     0xFFCBD5E1,
                    ),

                  fontSize: 16,

                  fontWeight:
                      FontWeight.w500,
                ),

                cursorColor:
                    const Color(
                0xFFCBD5E1,
                ),

                 decoration:
                    InputDecoration(
                  hintText:
                      widget.hintText,

                  filled: true,

                  fillColor:
                      Colors.transparent,

                  hintStyle:
                      const TextStyle(
                    color: Color(
                      0xFF94A3B8,
                    ),
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w400,
                  ),

                  border:
                      InputBorder.none,

                  contentPadding:
                      const EdgeInsets.symmetric(

                    horizontal: 22,

                    vertical: 24,
                  ),

                  // =========================
                  // PREFIX ICON
                  // =========================

                  prefixIcon:
                      Padding(

                    padding:
                        const EdgeInsets.only(
                      left: 18,
                      right: 12,
                    ),

                    child: Icon(

                      widget
                          .prefixIcon,

                      color: isFocused

                          ? Colors.white

                          : const Color(
                              0xFF94A3B8,
                            ),

                      size: 24,
                    ),
                  ),

                  prefixIconConstraints:
                      const BoxConstraints(

                    minWidth: 60,
                  ),

                  // =========================
                  // PASSWORD TOGGLE
                  // =========================

                  suffixIcon:
                      widget.obscureText

                          ? IconButton(

                              onPressed: () {

                                setState(() {

                                  obscure =
                                      !obscure;
                                });
                              },

                              icon: Icon(

                                obscure

                                    ? Icons
                                        .visibility_off_outlined

                                    : Icons
                                        .visibility_outlined,

                                color:
                                    const Color(
                                  0xFF94A3B8,
                                ),
                              ),
                            )

                          : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}