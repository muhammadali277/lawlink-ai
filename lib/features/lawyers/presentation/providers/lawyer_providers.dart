import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

/// Directory of verified lawyers for clients.
final verifiedLawyersProvider = FutureProvider<List<Lawyer>>(
  (ref) => ref.watch(lawyerRepositoryProvider).fetchVerifiedLawyers(),
);

/// The signed-in lawyer's own professional profile (verification status…).
final currentLawyerProvider = FutureProvider<Lawyer?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  return ref.watch(lawyerRepositoryProvider).fetchLawyer(userId);
});

/// Pakistan courts reference data (public; used on signup).
final courtsProvider = FutureProvider<List<Court>>(
  (ref) => ref.watch(lawyerRepositoryProvider).fetchAllCourts(),
);
