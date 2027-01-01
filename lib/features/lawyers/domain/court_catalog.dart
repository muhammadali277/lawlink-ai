import 'package:lawlink/features/lawyers/domain/court.dart';

/// Helpers for the province → city → court pickers. Pure functions over the
/// courts reference list, so they are easy to test and cheap to call.
abstract final class CourtCatalog {
  /// Distinct provinces, sorted.
  static List<String> provinces(Iterable<Court> courts) =>
      courts.map((c) => c.province).toSet().toList()..sort();

  /// Distinct cities in [province], sorted. Empty when no province.
  static List<String> cities(Iterable<Court> courts, String? province) {
    if (province == null) return const [];
    return courts
        .where((c) => c.province == province)
        .map((c) => c.city)
        .toSet()
        .toList()
      ..sort();
  }

  /// Courts in [city] of [province], in list order. Empty until both are set.
  static List<Court> courtsIn(
    Iterable<Court> courts, {
    required String? province,
    required String? city,
  }) {
    if (province == null || city == null) return const [];
    return courts
        .where((c) => c.province == province && c.city == city)
        .toList();
  }
}
