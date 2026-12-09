import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/profile/data/profile_repository.dart';
import 'package:lawlink/features/profile/domain/user_profile.dart';

/// Raw Supabase auth events (sign-in, sign-out, token refresh…).
final authStateChangesProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// The signed-in user's id, or null. Only changes when the *user* changes —
/// hourly token refreshes do not cause dependants to rebuild.
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(authRepositoryProvider).currentUser?.id;
});

/// The signed-in user's profile (role, name, avatar…). Null when signed out
/// or when the profile row is missing.
final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfile(userId);
});
