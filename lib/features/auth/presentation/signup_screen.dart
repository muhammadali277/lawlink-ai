import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/auth/domain/signup_validators.dart';
import 'package:lawlink/features/auth/presentation/providers/signup_form_provider.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_header.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_layout.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_role_selector.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:lawlink/features/auth/presentation/widgets/lawyer_signup_fields.dart';
import 'package:lawlink/features/auth/presentation/widgets/signup_section.dart';

/// `/signup` — client or lawyer registration.
///
/// Text lives in controllers here; role, specialty, courts, validation and
/// submission live in [SignupFormNotifier].
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _lawyer = LawyerSignupControllers();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _lawyer.dispose();
    super.dispose();
  }

  /// Works both when Signup was pushed from Login and when /signup was
  /// opened directly (web deep link).
  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppTheme.danger : null,
        content: Text(message),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    try {
      final outcome = await ref
          .read(signupFormProvider.notifier)
          .submit(
            SignupDetails(
              name: _name.text,
              email: _email.text,
              password: _password.text,
              city: _lawyer.city.text,
              experienceYears: _lawyer.experience.text,
              fee: _lawyer.fee.text,
              subSpecialties: _lawyer.subSpecialties.text,
              licenseNumber: _lawyer.license.text,
            ),
          );
      if (!mounted) return;
      final needsConfirmation = outcome == SignUpOutcome.confirmationRequired;
      _showMessage(
        needsConfirmation
            ? 'Account created! Check your inbox to confirm your email, '
                  'then sign in.'
            : 'Account created successfully',
      );
      // When signed in, the router moves to the home page by itself.
      if (needsConfirmation) _backToLogin();
    } on AppException catch (e) {
      if (mounted) _showMessage(e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLawyer = ref.watch(signupFormProvider.select((s) => s.isLawyer));
    final isSubmitting = ref.watch(
      signupFormProvider.select((s) => s.isSubmitting),
    );
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return AuthLayout(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthHeader(
              title: 'Create Account',
              subtitle:
                  'Join Pakistan’s modern legal-tech platform and connect '
                  'with trusted legal professionals.',
            ),
            AuthRoleSelector(
              selectedRole: isLawyer ? 'lawyer' : 'client',
              onChanged: (role) => ref
                  .read(signupFormProvider.notifier)
                  .setLawyer(role == 'lawyer'),
            ),
            const SizedBox(height: 42),
            SignupSection(
              title: 'Basic Information',
              subtitle: 'Your personal account information.',
              child: Column(
                children: [
                  AuthTextField(
                    controller: _name,
                    hintText: 'Full Name',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: SignupValidators.name,
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: _email,
                    hintText: 'Email Address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: SignupValidators.email,
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: _password,
                    hintText: 'Create Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: SignupValidators.password,
                  ),
                ],
              ),
            ),
            if (isLawyer) LawyerSignupFields(controllers: _lawyer),
            const SizedBox(height: 46),
            AuthPrimaryButton(
              text: 'Create Account',
              isLoading: isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: 30),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: TextStyle(
                      color: AppTheme.onPrimary.withValues(alpha: 0.6),
                      fontSize: isMobile ? 14 : 15,
                    ),
                  ),
                  TextButton(
                    onPressed: _backToLogin,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.onPrimary,
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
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
