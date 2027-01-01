/// Identifier helpers shared by the router and repositories.
library;

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// True for a canonical UUID (every primary key in the database is one).
///
/// Route parameters are checked with this before any query runs, so a
/// mistyped or tampered URL shows "not found" instead of a database error.
bool isUuid(String? value) => value != null && _uuid.hasMatch(value);
