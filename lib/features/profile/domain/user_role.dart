/// Roles are assigned server-side (see the `handle_new_user` trigger).
enum UserRole {
  client,
  lawyer,
  admin;

  static UserRole fromString(String? value) => switch (value) {
        'lawyer' => UserRole.lawyer,
        'admin' => UserRole.admin,
        _ => UserRole.client,
      };
}
