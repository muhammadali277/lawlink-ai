import 'package:lawlink/core/utils/json_parsing.dart';

/// Values of `lawyers.verification_status`.
abstract final class VerificationStatus {
  static const pending = 'pending';
  static const verified = 'verified';
  static const rejected = 'rejected';
}

/// Typed row of `public.lawyers`.
class Lawyer {
  const Lawyer({
    required this.id,
    required this.name,
    required this.city,
    required this.specialty,
    required this.subSpecialties,
    required this.courtType,
    required this.licenseNumber,
    required this.experienceYears,
    required this.fee,
    required this.verificationStatus,
    this.email,
    this.phone,
    this.bio,
    this.rejectionReason,
    this.profileImage,
  });

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? bio;
  final String city;
  final String specialty;
  final String subSpecialties;

  /// Legacy free-text court type; practising courts live in `lawyer_courts`.
  final String courtType;
  final String licenseNumber;
  final int experienceYears;
  final int fee;

  /// One of [VerificationStatus].
  final String verificationStatus;
  final String? rejectionReason;
  final String? profileImage;

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  factory Lawyer.fromMap(Map<String, dynamic> map) => Lawyer(
        id: map['id'] as String,
        name: nonEmptyString(map['name']) ?? 'Lawyer',
        email: nonEmptyString(map['email']),
        phone: nonEmptyString(map['phone']),
        bio: nonEmptyString(map['bio']),
        city: (map['city'] as String?) ?? '',
        specialty: (map['specialty'] as String?) ?? '',
        subSpecialties: (map['sub_specialties'] as String?) ?? '',
        courtType: (map['court_type'] as String?) ?? '',
        licenseNumber: (map['license_number'] as String?) ?? '',
        experienceYears: parseInt(map['experience_years']),
        fee: parseInt(map['fee']),
        verificationStatus:
            (map['verification_status'] as String?) ?? VerificationStatus.pending,
        rejectionReason: nonEmptyString(map['rejection_reason']),
        profileImage: nonEmptyString(map['profile_image']),
      );
}
