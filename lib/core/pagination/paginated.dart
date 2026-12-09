import 'package:flutter/foundation.dart';

/// Default page size for lists loaded incrementally.
const int kPageSize = 20;

/// Immutable state of an incrementally-loaded list.
///
/// The first page is the `AsyncValue` loading/error state of the provider;
/// subsequent pages are tracked here so the list stays visible while more
/// items load (or fail to load).
@immutable
class Paginated<T> {
  const Paginated({
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// Builds the state for a freshly fetched first page.
  factory Paginated.firstPage(List<T> items, {int pageSize = kPageSize}) =>
      Paginated(items: items, hasMore: items.length >= pageSize);

  final List<T> items;

  /// Whether another page may exist on the server.
  final bool hasMore;
  final bool isLoadingMore;

  /// Error of the last "load more" attempt (the list itself stays usable).
  final Object? loadMoreError;

  bool get isEmpty => items.isEmpty;

  /// True when a "load more" request may be started now.
  bool get canLoadMore => hasMore && !isLoadingMore;

  Paginated<T> copyWith({
    List<T>? items,
    bool? hasMore,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearError = false,
  }) =>
      Paginated<T>(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
      );
}

/// Concatenates [first] and [second], keeping the first occurrence of each id
/// (pages can overlap when rows are inserted between requests).
List<T> mergeById<T>(Iterable<T> first, Iterable<T> second, String Function(T) idOf) {
  final seen = <String>{};
  return [
    for (final item in [...first, ...second])
      if (seen.add(idOf(item))) item,
  ];
}
