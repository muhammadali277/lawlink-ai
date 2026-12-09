import 'package:flutter/foundation.dart';

/// Filters for the lawyer directory. `null` means "any".
@immutable
class LawyerFilters {
  const LawyerFilters({this.city, this.specialty, this.query = ''});

  final String? city;
  final String? specialty;
  final String query;

  /// Search text safe to embed in a PostgREST `or=(…ilike…)` filter:
  /// characters with special meaning there are stripped. Null when empty.
  String? get searchTerm {
    final cleaned = query.replaceAll(RegExp(r'[,()%*\\.:"]'), ' ').trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  LawyerFilters copyWith({
    String? Function()? city,
    String? Function()? specialty,
    String? query,
  }) =>
      LawyerFilters(
        city: city != null ? city() : this.city,
        specialty: specialty != null ? specialty() : this.specialty,
        query: query ?? this.query,
      );

  @override
  bool operator ==(Object other) =>
      other is LawyerFilters &&
      other.city == city &&
      other.specialty == specialty &&
      other.query == query;

  @override
  int get hashCode => Object.hash(city, specialty, query);
}
