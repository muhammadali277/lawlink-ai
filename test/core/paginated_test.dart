import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/pagination/paginated.dart';

void main() {
  test('firstPage: hasMore only when the page is full', () {
    expect(Paginated.firstPage(List.filled(20, 1)).hasMore, isTrue);
    expect(Paginated.firstPage(List.filled(19, 1)).hasMore, isFalse);
    expect(Paginated.firstPage([1, 2], pageSize: 2).hasMore, isTrue);
  });

  test('canLoadMore is false while loading or when exhausted', () {
    const idle = Paginated<int>(items: [1], hasMore: true);
    expect(idle.canLoadMore, isTrue);
    expect(idle.copyWith(isLoadingMore: true).canLoadMore, isFalse);
    expect(idle.copyWith(hasMore: false).canLoadMore, isFalse);
  });

  test('copyWith keeps or clears the load-more error', () {
    final failed = const Paginated<int>().copyWith(loadMoreError: 'boom');
    expect(failed.copyWith(isLoadingMore: true).loadMoreError, 'boom');
    expect(failed.copyWith(clearError: true).loadMoreError, isNull);
  });

  test('mergeById keeps order and drops duplicates from overlapping pages', () {
    final merged = mergeById(['a', 'b', 'c'], ['c', 'd'], (s) => s);
    expect(merged, ['a', 'b', 'c', 'd']);
  });
}
