/// Everything the signup form collects. Sent to Supabase Auth as user
/// metadata; the `handle_new_user` trigger turns it into rows.
class SignUpRequest {
  const SignUpRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.isLawyer,
    this.city,
    this.specialty,
    this.subSpecialties,
    this.experienceYears,
    this.fee,
    this.licenseNumber,
    this.courtIds = const [],
  });

  final String name;
  final String email;
  final String password;
  final bool isLawyer;
  final String? city;
  final String? specialty;
  final String? subSpecialties;
  final String? experienceYears;
  final String? fee;
  final String? licenseNumber;
  final List<String> courtIds;

  Map<String, dynamic> toMetadata() => {
        'name': name,
        'role': isLawyer ? 'lawyer' : 'client',
        if (isLawyer) ...{
          'city': city ?? '',
          'specialty': specialty ?? 'General',
          'sub_specialties': subSpecialties ?? '',
          'experience_years': experienceYears ?? '0',
          'fee': fee ?? '0',
          'license_number': licenseNumber ?? '',
          'court_ids': courtIds,
        },
      };
}

enum SignUpOutcome {
  /// A session was created (email confirmation is off).
  signedIn,

  /// The user must confirm their email before signing in.
  confirmationRequired,
}
