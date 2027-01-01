import 'package:flutter/material.dart';

import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/shared/widgets/pagination.dart';

/// Header row of a chat thread: loads the previous page of messages.
class LoadEarlierMessages extends StatelessWidget {
  const LoadEarlierMessages({
    super.key,
    required this.page,
    required this.onPressed,
  });

  final Paginated<ChatMessage> page;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (page.isLoadingMore || page.loadMoreError != null) {
      return PaginationStatus(page: page, onRetry: onPressed);
    }
    return Center(
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.history),
        label: const Text('Load earlier messages'),
      ),
    );
  }
}
