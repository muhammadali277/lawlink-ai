import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/domain/signup_validators.dart';
import 'package:lawlink/features/auth/presentation/providers/signup_form_provider.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_dropdown.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:lawlink/features/auth/presentation/widgets/practising_courts_picker.dart';
import 'package:lawlink/features/auth/presentation/widgets/signup_section.dart';

/// Text controllers of the lawyer-only signup fields.
class LawyerSignupControllers {
  final city = TextEditingController();
  final experience = TextEditingController();
  final fee = TextEditingController();
  final subSpecialties = TextEditingController();
  final license = TextEditingController();

  void dispose() {
    for (final c in [city, experience, fee, subSpecialties, license]) {
      c.dispose();
    }
  }
}

/// The four lawyer sections: professional info, expertise, courts and
/// verification.
class LawyerSignupFields extends ConsumerWidget {
  const LawyerSignupFields({super.key, required this.controllers});

  final LawyerSignupControllers controllers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialty = ref.watch(signupFormProvider.select((s) => s.specialty));
    const gap = SizedBox(height: 22);
    const sectionGap = SizedBox(height: 34);

    return Column(
      children: [
        sectionGap,
        SignupSection(
          title: 'Professional Information',
          subtitle: 'Public details clients will see on your profile.',
          child: Column(
            children: [
              AuthTextField(
                controller: controllers.city,
                hintText: 'City',
                prefixIcon: Icons.location_city_outlined,
                validator: SignupValidators.city,
              ),
              gap,
              AuthTextField(
                controller: controllers.experience,
                hintText: 'Experience (Years)',
                prefixIcon: Icons.workspace_premium_outlined,
                keyboardType: TextInputType.number,
                validator: SignupValidators.experienceYears,
              ),
              gap,
              AuthTextField(
                controller: controllers.fee,
                hintText: 'Consultation Fee (PKR)',
                prefixIcon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: SignupValidators.fee,
              ),
            ],
          ),
        ),
        sectionGap,
        SignupSection(
          title: 'Legal Expertise',
          subtitle: 'Define your legal specialization and expertise.',
          child: Column(
            children: [
              AuthDropdown<String>(
                hint: 'Main Specialty',
                value: specialty,
                items: SignupFormNotifier.specialties,
                icon: Icons.gavel_rounded,
                onChanged: ref.read(signupFormProvider.notifier).setSpecialty,
              ),
              gap,
              AuthTextField(
                controller: controllers.subSpecialties,
                hintText: 'Sub Specialties',
                prefixIcon: Icons.balance_outlined,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Example: Bail, FIR, Cyber Crime',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.onPrimary.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ],
          ),
        ),
        sectionGap,
        const SignupSection(
          title: 'Practicing Courts',
          subtitle:
              'Add every court where you currently practice. '
              'You can add more than one.',
          child: PractisingCourtsPicker(),
        ),
        sectionGap,
        SignupSection(
          title: 'Verification',
          subtitle: 'Professional verification credentials.',
          child: AuthTextField(
            controller: controllers.license,
            hintText: 'License Number',
            prefixIcon: Icons.verified_user_outlined,
            validator: SignupValidators.licenseNumber,
          ),
        ),
      ],
    );
  }
}
