class Lawyer {
  final String id;
  final String name;
  final String city;
  final String specialty;

  // NEW
  final String subSpecialties;
  final String courtType;
  final String licenseNumber;
  final int experienceYears;

  final int fee;
  final String verificationStatus;
  final String? rejectionReason;
  final String? profileImage;

  

  Lawyer({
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
    this.rejectionReason,
    this.profileImage,

  });

  factory Lawyer.fromMap(Map<String, dynamic> map) {
    return Lawyer(
      id: map['id'] ?? '',

      name: map['name'] ?? '',

      city: map['city'] ?? '',

      specialty: map['specialty'] ?? '',

      // NEW
      subSpecialties:
          map['sub_specialties'] ?? '',

      courtType:
          map['court_type'] ?? '',

      licenseNumber:
          map['license_number'] ?? '',

      experienceYears:
          map['experience_years'] ?? 0,

      fee: map['fee'] ?? 0,

      verificationStatus:
        map['verification_status'] ??
            'pending',

     rejectionReason:
        map['rejection_reason'],

      profileImage:
          map['profile_image'],
      
    );
  }
}