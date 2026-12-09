import 'package:lawlink/features/profile/domain/user_role.dart';

/// Typed view of a row in `public.profiles`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.address,
    this.bio,
    this.profileImage,
  });

  final String id;
  final String name;
  final UserRole role;
  final String? email;
  final String? phone;
  final String? address;
  final String? bio;
  final String? profileImage;

  bool get isLawyer => role == UserRole.lawyer;
  bool get isAdmin => role == UserRole.admin;

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as String,
        name: (map['name'] as String?) ?? '',
        role: UserRole.fromString(map['role'] as String?),
        email: map['email'] as String?,
        phone: map['phone'] as String?,
        address: map['address'] as String?,
        bio: map['bio'] as String?,
        profileImage: map['profile_image'] as String?,
      );

  /// Legacy screens still read profile data as a map; this keeps them working
  /// until they are migrated to the typed model.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'role': role.name,
        'email': email,
        'phone': phone,
        'address': address,
        'bio': bio,
        'profile_image': profileImage,
      };
}
