import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/auth/domain/signup_validators.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';

const _unset = Object();

/// Text the user typed in the signup form (held by the widget's
/// controllers, handed over on submit).
@immutable
class SignupDetails {
  const SignupDetails({
    required this.name,
    required this.email,
    required this.password,
    this.city = '',
    this.experienceYears = '',
    this.fee = '',
    this.subSpecialties = '',
    this.licenseNumber = '',
  });

  final String name;
  final String email;
  final String password;
  final String city;
  final String experienceYears;
  final String fee;
  final String subSpecialties;
  final String licenseNumber;
}

/// Choices made in the signup form, plus submission state.
@immutable
class SignupFormState {
  const SignupFormState({
    this.isLawyer = false,
    this.specialty = SignupFormNotifier.defaultSpecialty,
    this.province,
    this.courtCity,
    this.courtToAdd,
    this.selectedCourts = const [],
    this.isSubmitting = false,
  });

  final bool isLawyer;
  final String specialty;

  // Practising-courts picker.
  final String? province;
  final String? courtCity;
  final Court? courtToAdd;
  final List<Court> selectedCourts;

  final bool isSubmitting;

  SignupFormState copyWith({
    bool? isLawyer,
    String? specialty,
    Object? province = _unset,
    Object? courtCity = _unset,
    Object? courtToAdd = _unset,
    List<Court>? selectedCourts,
    bool? isSubmitting,
  }) => SignupFormState(
    isLawyer: isLawyer ?? this.isLawyer,
    specialty: specialty ?? this.specialty,
    province: identical(province, _unset) ? this.province : province as String?,
    courtCity: identical(courtCity, _unset)
        ? this.courtCity
        : courtCity as String?,
    courtToAdd: identical(courtToAdd, _unset)
        ? this.courtToAdd
        : courtToAdd as Court?,
    selectedCourts: selectedCourts ?? this.selectedCourts,
    isSubmitting: isSubmitting ?? this.isSubmitting,
  );
}

final signupFormProvider =
    NotifierProvider.autoDispose<SignupFormNotifier, SignupFormState>(
      SignupFormNotifier.new,
    );

/// Signup form logic: role, specialty, courts picker, validation and submit.
class SignupFormNotifier extends Notifier<SignupFormState> {
  static const defaultSpecialty = 'Criminal Law';
  static const specialties = [
    'Criminal Law',
    'Family Law',
    'Corporate Law',
    'Civil Law',
  ];

  @override
  SignupFormState build() => const SignupFormState();

  void setLawyer(bool isLawyer) => state = state.copyWith(isLawyer: isLawyer);

  void setSpecialty(String? specialty) {
    if (specialty == null || !specialties.contains(specialty)) return;
    state = state.copyWith(specialty: specialty);
  }

  /// Changing the province clears the city and court below it.
  void selectProvince(String? province) => state = state.copyWith(
    province: province,
    courtCity: null,
    courtToAdd: null,
  );

  void selectCourtCity(String? city) =>
      state = state.copyWith(courtCity: city, courtToAdd: null);

  void selectCourt(Court? court) => state = state.copyWith(courtToAdd: court);

  /// Adds the picked court once (duplicates are ignored).
  void addSelectedCourt() {
    final court = state.courtToAdd;
    if (court == null) return;
    final already = state.selectedCourts.any((c) => c.id == court.id);
    state = state.copyWith(
      selectedCourts: already ? null : [...state.selectedCourts, court],
      courtToAdd: null,
    );
  }

  void removeCourt(Court court) => state = state.copyWith(
    selectedCourts: [
      for (final c in state.selectedCourts)
        if (c.id != court.id) c,
    ],
  );

  /// First problem with [details] for the current role, or null.
  /// The form shows field errors itself; this is the last line of defence
  /// and covers what fields cannot (the courts list).
  String? validate(SignupDetails details) {
    final common = [
      SignupValidators.name(details.name),
      SignupValidators.email(details.email),
      SignupValidators.password(details.password),
    ];
    final lawyer = state.isLawyer
        ? [
            SignupValidators.city(details.city),
            SignupValidators.experienceYears(details.experienceYears),
            SignupValidators.fee(details.fee),
            SignupValidators.licenseNumber(details.licenseNumber),
            if (state.selectedCourts.isEmpty)
              'Please add at least one court you practice in',
          ]
        : const <String?>[];
    return [...common, ...lawyer].whereType<String>().firstOrNull;
  }

  /// Creates the account. Throws [AppException] (validation or server).
  Future<SignUpOutcome> submit(SignupDetails details) async {
    if (state.isSubmitting) {
      throw const ValidationException('Your account is already being created.');
    }
    final problem = validate(details);
    if (problem != null) throw ValidationException(problem);

    final s = state;
    final request = SignUpRequest(
      name: details.name.trim(),
      email: details.email.trim(),
      password: details.password.trim(),
      isLawyer: s.isLawyer,
      city: details.city.trim(),
      specialty: s.specialty,
      fee: details.fee.trim(),
      subSpecialties: details.subSpecialties.trim(),
      experienceYears: details.experienceYears.trim(),
      licenseNumber: details.licenseNumber.trim(),
      courtIds: s.isLawyer
          ? [for (final c in s.selectedCourts) c.id]
          : const [],
    );

    state = s.copyWith(isSubmitting: true);
    try {
      return await ref.read(authRepositoryProvider).signUp(request);
    } catch (e, st) {
      throw AppException.from(e, st);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }
}
