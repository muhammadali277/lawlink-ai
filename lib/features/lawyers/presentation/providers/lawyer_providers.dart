import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_filters.dart';

/// Current directory filters (city / specialty / search text).
final lawyerFiltersProvider =
    NotifierProvider<LawyerFiltersNotifier, LawyerFilters>(
      LawyerFiltersNotifier.new,
    );

class LawyerFiltersNotifier extends Notifier<LawyerFilters> {
  @override
  LawyerFilters build() => const LawyerFilters();

  /// `null` (or "All") clears the city filter.
  void setCity(String? city) =>
      state = state.copyWith(city: () => _normalize(city));

  void setSpecialty(String? specialty) =>
      state = state.copyWith(specialty: () => _normalize(specialty));

  void setQuery(String query) => state = state.copyWith(query: query.trim());

  static String? _normalize(String? value) =>
      (value == null || value == 'All') ? null : value;
}

/// Verified lawyers matching [lawyerFiltersProvider], loaded page by page.
/// Changing a filter automatically restarts from the first page.
final lawyerDirectoryProvider =
    AsyncNotifierProvider<LawyerDirectoryNotifier, Paginated<Lawyer>>(
      LawyerDirectoryNotifier.new,
    );

class LawyerDirectoryNotifier extends AsyncNotifier<Paginated<Lawyer>> {
  @override
  Future<Paginated<Lawyer>> build() async {
    final filters = ref.watch(lawyerFiltersProvider);
    final page = await ref
        .watch(lawyerRepositoryProvider)
        .fetchVerifiedLawyersPage(filters: filters);
    return Paginated.firstPage(page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.canLoadMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final page = await ref
          .read(lawyerRepositoryProvider)
          .fetchVerifiedLawyersPage(
            offset: current.items.length,
            filters: ref.read(lawyerFiltersProvider),
          );
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          items: mergeById(current.items, page, (l) => l.id),
          hasMore: page.length >= kPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: AppException.from(e, st),
        ),
      );
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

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

/// One lawyer's profile by id, for `/lawyers/:id` and the booking page.
/// Null when the id does not exist or RLS hides it from the caller.
final lawyerProfileProvider = FutureProvider.autoDispose
    .family<Lawyer?, String>(
      (ref, lawyerId) =>
          ref.watch(lawyerRepositoryProvider).fetchLawyer(lawyerId),
    );

/// Courts a lawyer practises in (profile page and admin review).
final lawyerCourtsProvider = FutureProvider.autoDispose
    .family<List<Court>, String>(
      (ref, lawyerId) =>
          ref.watch(lawyerRepositoryProvider).fetchCourtsForLawyer(lawyerId),
    );
