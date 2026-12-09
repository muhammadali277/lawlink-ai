import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';

import 'package:lawlink/features/auth/presentation/widgets/auth_layout.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_header.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_primary_button.dart';

class LoginScreen extends ConsumerStatefulWidget {

  const LoginScreen({
    super.key,
  });

  @override
  ConsumerState<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends ConsumerState<LoginScreen> {

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final formKey =
      GlobalKey<FormState>();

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

                try {
                  await ref.read(authRepositoryProvider).signIn(
                        email: emailController.text.trim(),
                        password: passwordController.text.trim(),
                      );
                  // The router redirects to the right home page on success.
                } on AppException catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.red.shade600,
                        content: Text(e.message),
                      ),
                    );
                  }
                } finally {
                  if (mounted) setState(() => loading = false);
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

                  onPressed: () => context.push(AppRoutes.signup),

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