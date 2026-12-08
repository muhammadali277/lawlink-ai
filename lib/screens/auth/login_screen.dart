import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

import '../../widgets/auth/auth_layout.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth/auth_text_field.dart';
import '../../widgets/auth/auth_primary_button.dart';

import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {

  const LoginScreen({
    super.key,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final formKey =
      GlobalKey<FormState>();

  final AuthService authService =
      AuthService();

  bool loading = false;

  @override
  void dispose() {

    emailController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return AuthLayout(

      child: Form(

        key: formKey,

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // =========================
            // HEADER
            // =========================

            const AuthHeader(

              title:
                  'Welcome Back',

              subtitle:
                  'Login to continue using LawLink',
            ),

            // =========================
            // EMAIL
            // =========================

            AuthTextField(

              controller:
                  emailController,

              hintText:
                  'Enter your email',

              prefixIcon:
                  Icons.email_outlined,

              keyboardType:
                  TextInputType.emailAddress,

              validator: (value) {

                if (value == null ||
                    value.trim().isEmpty) {

                  return 'Email is required';
                }

                if (!value.contains('@')) {

                  return 'Enter a valid email';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 22,
            ),

            // =========================
            // PASSWORD
            // =========================

            AuthTextField(

              controller:
                  passwordController,

              hintText:
                  'Enter your password',

              prefixIcon:
                  Icons.lock_outline_rounded,

              obscureText: true,

              validator: (value) {

                if (value == null ||
                    value.isEmpty) {

                  return 'Password is required';
                }

                if (value.length < 6) {

                  return 'Password must be at least 6 characters';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =========================
            // FORGOT PASSWORD
            // =========================

            Align(

              alignment:
                  Alignment.centerRight,

              child: TextButton(

                onPressed: () {

                  // TODO:
                  // FORGOT PASSWORD FLOW
                },

                style:
                    TextButton.styleFrom(

                  padding:
                      EdgeInsets.zero,

                  foregroundColor:
                      const Color(
                    0xFF1E3A8A,
                  ),
                ),

                child: const Text(

                  'Forgot Password?',

                  style: TextStyle(

                    fontSize: 14,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            // =========================
            // LOGIN BUTTON
            // =========================

            AuthPrimaryButton(

              text: 'Login',

              isLoading:
                  loading,

              onPressed: () async {

                FocusScope.of(
                  context,
                ).unfocus();

                if (!formKey
                    .currentState!
                    .validate()) {

                  return;
                }

                setState(() {

                  loading = true;
                });

                final error =
                    await authService
                        .login(

                  emailController.text
                      .trim(),

                  passwordController
                      .text
                      .trim(),
                );

                if (mounted) {

                  setState(() {

                    loading = false;
                  });
                }

                if (error != null &&
                    mounted) {

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(

                    SnackBar(

                      behavior:
                          SnackBarBehavior
                              .floating,

                      backgroundColor:
                          Colors.red.shade600,

                      content: Text(
                        error,
                      ),
                    ),
                  );
                }
              },
            ),

            const SizedBox(
              height: 34,
            ),

            // =========================
            // SIGNUP REDIRECT
            // =========================

            Row(

              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [

                const Text(

                  "Don't have an account?",

                  style: TextStyle(

                    color:
                        Color(
                      0xFF64748B,
                    ),

                    fontSize: 15,
                  ),
                ),

                TextButton(

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            const SignupScreen(),
                      ),
                    );
                  },

                  style:
                      TextButton.styleFrom(

                    foregroundColor:
                        const Color(
                      0xFF1E3A8A,
                    ),
                  ),

                  child: const Text(

                    'Create Account',

                    style: TextStyle(

                      fontSize: 15,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}