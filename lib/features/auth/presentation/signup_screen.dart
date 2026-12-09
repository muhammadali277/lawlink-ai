import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/lawyers/data/courts_service.dart';
import 'package:lawlink/features/lawyers/domain/court_model.dart';

import 'package:lawlink/features/auth/presentation/widgets/auth_header.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_layout.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_role_selector.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_text_field.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  // =========================
  // CONTROLLERS
  // =========================

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final cityController = TextEditingController();
  final feeController = TextEditingController();
  final licenseController = TextEditingController();
  final subSpecialtiesController = TextEditingController();
  final experienceController = TextEditingController();

  // =========================
  // SERVICES
  // =========================

  final CourtsService courtsService = CourtsService();

  // =========================
  // FORM
  // =========================

  final formKey = GlobalKey<FormState>();

  bool loading = false;
  String selectedRole = 'client';
  String selectedSpecialty = 'Criminal Law';

  final specialties = [
    'Criminal Law',
    'Family Law',
    'Corporate Law',
    'Civil Law',
  ];

  // =========================
  // PRACTICING COURTS
  // =========================

  List<CourtModel> allCourts = [];
  bool loadingCourts = false;
  String? courtsLoadError;

  String? selectedProvince;
  String? selectedCourtCity;
  CourtModel? courtToAdd;
  List<CourtModel> selectedCourts = [];

  List<String> get _provinces {
    final set = allCourts.map((c) => c.province).toSet().toList();
    set.sort();
    return set;
  }

  List<String> get _citiesForProvince {
    if (selectedProvince == null) return [];
    final set = allCourts
        .where((c) => c.province == selectedProvince)
        .map((c) => c.city)
        .toSet()
        .toList();
    set.sort();
    return set;
  }

  List<CourtModel> get _courtsForCity {
    if (selectedProvince == null || selectedCourtCity == null) return [];
    return allCourts
        .where((c) =>
            c.province == selectedProvince && c.city == selectedCourtCity)
        .toList();
  }

  Future<void> _loadCourtsIfNeeded() async {
    if (allCourts.isNotEmpty || loadingCourts) return;

    setState(() {
      loadingCourts = true;
      courtsLoadError = null;
    });

    try {
      final courts = await courtsService.fetchAllCourts();
      if (!mounted) return;
      setState(() {
        allCourts = courts;
        loadingCourts = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadingCourts = false;
        courtsLoadError = 'Could not load the courts list. Tap to retry.';
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    cityController.dispose();
    feeController.dispose();
    licenseController.dispose();
    subSpecialtiesController.dispose();
    experienceController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return AuthLayout(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // HEADER
            // =========================

            const AuthHeader(
              title: 'Create Account',
              subtitle:
                  'Join Pakistan’s modern legal-tech platform and connect with trusted legal professionals.',
            ),

            // =========================
            // ROLE SELECTOR
            // =========================

            AuthRoleSelector(
              selectedRole: selectedRole,
              onChanged: (role) {
                setState(() {
                  selectedRole = role;
                });
                if (role == 'lawyer') {
                  _loadCourtsIfNeeded();
                }
              },
            ),

            const SizedBox(height: 42),

            // =========================
            // BASIC INFO SECTION
            // =========================

            _buildSection(
              title: 'Basic Information',
              subtitle: 'Your personal account information.',
              child: Column(
                children: [
                  AuthTextField(
                    controller: nameController,
                    hintText: 'Full Name',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: emailController,
                    hintText: 'Email Address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!value.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: passwordController,
                    hintText: 'Create Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      // Mirrors the server-side Supabase Auth password policy.
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
                          !RegExp(r'\d').hasMatch(value)) {
                        return 'Use both letters and numbers';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            // =========================
            // LAWYER FLOW
            // =========================

            if (selectedRole == 'lawyer') ...[
              const SizedBox(height: 34),

              // =========================
              // PROFESSIONAL INFO
              // =========================

              _buildSection(
                title: 'Professional Information',
                subtitle: 'Public details clients will see on your profile.',
                child: Column(
                  children: [
                    AuthTextField(
                      controller: cityController,
                      hintText: 'City',
                      prefixIcon: Icons.location_city_outlined,
                    ),
                    const SizedBox(height: 22),
                    AuthTextField(
                      controller: experienceController,
                      hintText: 'Experience (Years)',
                      prefixIcon: Icons.workspace_premium_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 22),
                    AuthTextField(
                      controller: feeController,
                      hintText: 'Consultation Fee',
                      prefixIcon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 34),

              // =========================
              // LEGAL EXPERTISE
              // =========================

              _buildSection(
                title: 'Legal Expertise',
                subtitle: 'Define your legal specialization and expertise.',
                child: Column(
                  children: [
                    _buildDropdown<String>(
                      title: 'Main Specialty',
                      value: selectedSpecialty,
                      items: specialties,
                      icon: Icons.gavel_rounded,
                      onChanged: (value) {
                        setState(() {
                          selectedSpecialty = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 22),
                    AuthTextField(
                      controller: subSpecialtiesController,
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
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 34),

              // =========================
              // PRACTICING COURTS
              // =========================

              _buildSection(
                title: 'Practicing Courts',
                subtitle:
                    'Add every court where you currently practice. You can add more than one.',
                child: Column(
                  children: [
                    _buildDropdown<String>(
                      title: 'Province',
                      value: selectedProvince,
                      items: _provinces,
                      icon: Icons.map_outlined,
                      onChanged: allCourts.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                selectedProvince = value;
                                selectedCourtCity = null;
                                courtToAdd = null;
                              });
                            },
                    ),
                    const SizedBox(height: 22),
                    _buildDropdown<String>(
                      title: 'City',
                      value: selectedCourtCity,
                      items: _citiesForProvince,
                      icon: Icons.location_city_outlined,
                      onChanged: selectedProvince == null
                          ? null
                          : (value) {
                              setState(() {
                                selectedCourtCity = value;
                                courtToAdd = null;
                              });
                            },
                    ),
                    const SizedBox(height: 22),
                    _buildDropdown<CourtModel>(
                      title: 'Court',
                      value: courtToAdd,
                      items: _courtsForCity,
                      icon: Icons.account_balance_outlined,
                      labelBuilder: (court) => court.courtName,
                      onChanged: selectedCourtCity == null
                          ? null
                          : (value) {
                              setState(() {
                                courtToAdd = value;
                              });
                            },
                    ),
                    const SizedBox(height: 16),

                    if (loadingCourts)
                      const Padding(
                        padding: EdgeInsets.only(top: 4, bottom: 4),
                        child: Center(
                          child: SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        ),
                      ),

                    if (courtsLoadError != null)
                      GestureDetector(
                        onTap: _loadCourtsIfNeeded,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: Text(
                            courtsLoadError!,
                            style: TextStyle(
                              color: Colors.red.shade300,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: courtToAdd == null
                            ? null
                            : () {
                                setState(() {
                                  if (!selectedCourts
                                      .any((c) => c.id == courtToAdd!.id)) {
                                    selectedCourts.add(courtToAdd!);
                                  }
                                  courtToAdd = null;
                                });
                              },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: const Text('Add Court'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF3B82F6),
                        ),
                      ),
                    ),

                    if (selectedCourts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: selectedCourts.map((court) {
                            return Chip(
                              label: Text(
                                '${court.courtName} · ${court.city}',
                              ),
                              backgroundColor: const Color(0xFF0F172A),
                              labelStyle: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 13,
                              ),
                              deleteIconColor: Colors.white54,
                              onDeleted: () {
                                setState(() {
                                  selectedCourts
                                      .removeWhere((c) => c.id == court.id);
                                });
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 34),

              // =========================
              // VERIFICATION
              // =========================

              _buildSection(
                title: 'Verification',
                subtitle: 'Professional verification credentials.',
                child: Column(
                  children: [
                    AuthTextField(
                      controller: licenseController,
                      hintText: 'License Number',
                      prefixIcon: Icons.verified_user_outlined,
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 46),

            // =========================
            // CTA
            // =========================

            AuthPrimaryButton(
              text: 'Create Account',
              isLoading: loading,
              onPressed: () async {
                FocusScope.of(context).unfocus();

                if (!formKey.currentState!.validate()) {
                  return;
                }

                if (selectedRole == 'lawyer' && selectedCourts.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.red.shade600,
                      content: const Text(
                        'Please add at least one court you practice in',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  loading = true;
                });

                final isLawyer = selectedRole == 'lawyer';
                try {
                  final outcome = await ref.read(authRepositoryProvider).signUp(
                        SignUpRequest(
                          name: nameController.text.trim(),
                          email: emailController.text.trim(),
                          password: passwordController.text.trim(),
                          isLawyer: isLawyer,
                          city: cityController.text.trim(),
                          specialty: selectedSpecialty,
                          fee: feeController.text.trim(),
                          subSpecialties: subSpecialtiesController.text.trim(),
                          experienceYears: experienceController.text.trim(),
                          licenseNumber: licenseController.text.trim(),
                          courtIds: isLawyer
                              ? selectedCourts.map((c) => c.id).toList()
                              : const [],
                        ),
                      );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        outcome == SignUpOutcome.confirmationRequired
                            ? 'Account created! Check your inbox to confirm your email, then sign in.'
                            : 'Account created successfully',
                      ),
                    ),
                  );
                  // When signed in, the router moves to the home page by itself.
                  if (outcome == SignUpOutcome.confirmationRequired) _backToLogin();
                } on AppException catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.red.shade600,
                      content: Text(e.message),
                    ),
                  );
                } finally {
                  if (mounted) setState(() => loading = false);
                }
              },
            ),

            const SizedBox(height: 30),

            // =========================
            // LOGIN REDIRECT
            // =========================

            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: isMobile ? 14 : 15,
                    ),
                  ),
                  TextButton(
                    onPressed: _backToLogin,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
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

  // =========================
  // PREMIUM SECTION
  // =========================

  Widget _buildSection({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: Colors.white.withValues(alpha: 0.52),
            ),
          ),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }

  // =========================
  // PREMIUM DROPDOWN (generic — used for province/city/specialty
  // as well as the CourtModel dropdown)
  // =========================

  Widget _buildDropdown<T>({
    required String title,
    required T? value,
    required List<T> items,
    required IconData icon,
    required void Function(T?)? onChanged,
    String Function(T)? labelBuilder,
  }) {
    final label = labelBuilder ?? (T item) => item.toString();
    final enabled = onChanged != null;

    // Guard against a stale selection that's no longer in the list
    // (e.g. province changed after a city was already picked).
    final T? safeValue = (value != null && items.contains(value)) ? value : null;

    // Lives outside the builder so focus survives StatefulBuilder rebuilds
    // (it used to be re-declared as false on every build — dead code).
    bool isFocused = false;

    return StatefulBuilder(
      builder: (context, setState) {

        return Focus(
          onFocusChange: (focused) {
            setState(() {
              isFocused = focused;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                if (isFocused)
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.18),
                    blurRadius: 30,
                    spreadRadius: 1,
                    offset: const Offset(0, 10),
                  ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Opacity(
                  opacity: enabled ? 1 : 0.45,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF020617).withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isFocused
                            ? const Color(0xFF3B82F6)
                            : Colors.white.withValues(alpha: 0.08),
                        width: isFocused ? 1.4 : 1,
                      ),
                    ),
                    child: DropdownButtonFormField<T>(
                      value: safeValue,
                      onChanged: enabled ? onChanged : null,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF020617),
                      icon: const Padding(
                        padding: EdgeInsets.only(right: 14),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF94A3B8),
                          size: 26,
                        ),
                      ),
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.transparent,
                        hintText: title,
                        hintStyle: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 24,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 18, right: 12),
                          child: Icon(
                            icon,
                            color: isFocused
                                ? Colors.white
                                : const Color(0xFF94A3B8),
                            size: 24,
                          ),
                        ),
                        prefixIconConstraints:
                            const BoxConstraints(minWidth: 60),
                      ),
                      selectedItemBuilder: (context) {
                        return items.map((item) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              label(item),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList();
                      },
                      items: items.map((item) {
                        return DropdownMenuItem<T>(
                          value: item,
                          child: Text(
                            label(item),
                            style: const TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}