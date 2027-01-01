/// Field rules of the signup form. Each returns an error message, or null
/// when the value is valid. Plain Dart, so the UI and the form notifier share
/// exactly the same rules and they are unit-tested.
abstract final class SignupValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _letter = RegExp(r'[A-Za-z]');
  static final _digit = RegExp(r'\d');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Name is required';
    if (v.length > 80) return 'Name is too long';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_email.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  /// Mirrors the Supabase Auth password policy (8+ chars, letters + digits).
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!_letter.hasMatch(v) || !_digit.hasMatch(v)) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  static String? city(String? value) =>
      (value?.trim() ?? '').isEmpty ? 'City is required' : null;

  static String? experienceYears(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Experience is required';
    final years = int.tryParse(v);
    if (years == null || years < 0 || years > 70) {
      return 'Enter years of experience (0–70)';
    }
    return null;
  }

  static String? fee(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Consultation fee is required';
    final fee = int.tryParse(v);
    if (fee == null || fee < 0) return 'Enter the fee in whole rupees';
    return null;
  }

  static String? licenseNumber(String? value) =>
      (value?.trim() ?? '').isEmpty ? 'License number is required' : null;
}
