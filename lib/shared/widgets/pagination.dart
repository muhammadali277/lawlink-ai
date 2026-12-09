import 'package:flutter/material.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/pagination/paginated.dart';

/// Calls [onLoadMore] when the primary vertical scrollable is within
/// [threshold] pixels of its end. Nested horizontal lists are ignored.
/// The notifiers guard against duplicate requests, so firing often is safe.
class LoadMoreScrollListener extends StatelessWidget {
  const LoadMoreScrollListener({
    required this.child,
    required this.onLoadMore,
    this.threshold = 400,
    this.reverse = false,
    super.key,
  });

  final Widget child;
  final VoidCallback onLoadMore;
  final double threshold;

  /// When true, triggers near the *start* (e.g. older chat messages on top).
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (notification.depth == 0 && metrics.axis == Axis.vertical) {
          final remaining = reverse
              ? metrics.extentBefore
              : metrics.extentAfter;
          if (remaining < threshold) onLoadMore();
        }
        return false;
      },
      child: child,
    );
  }
}

/// Footer/header for a paginated list: spinner while loading the next page,
/// a retry button if it failed, nothing otherwise.
class PaginationStatus<T> extends StatelessWidget {
  const PaginationStatus({
    required this.page,
    required this.onRetry,
    super.key,
  });

  final Paginated<T> page;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (page.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }
    final error = page.loadMoreError;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text('${AppException.from(error).message} Tap to retry.'),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
