/// Small helpers for turning loosely-typed Supabase rows into typed models.
library;

String? nonEmptyString(Object? value) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? null : text;
}

DateTime parseDateTimeOr(Object? value, {DateTime? fallback}) =>
    DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
    fallback ??
    DateTime.fromMillisecondsSinceEpoch(0);

int parseInt(Object? value, {int fallback = 0}) => switch (value) {
      final int v => v,
      final num v => v.toInt(),
      final String v => int.tryParse(v) ?? fallback,
      _ => fallback,
    };

/// `YYYY-MM-DD` for a calendar date (no timezone shift).
String toDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
