import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';

/// One chat message: right-aligned in primary colour for the signed-in user,
/// left-aligned on white for the other party.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.time,
  });

  final ChatMessage message;
  final bool isMe;

  /// Already formatted, e.g. `09:30 AM`.
  final String time;

  @override
  Widget build(BuildContext context) {
    final available = MediaQuery.sizeOf(context).width * 0.74;
    final maxWidth = available > 560 ? 560.0 : available;
    final secondary = isMe
        ? AppTheme.onPrimary.withValues(alpha: 0.75)
        : AppTheme.muted;
    final seenLabel = message.isSeen ? 'seen' : 'sent';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        container: true,
        label:
            '${isMe ? 'You' : 'They'} said: ${message.content}. $time'
            '${isMe ? ', $seenLabel' : ''}',
        excludeSemantics: true,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: isMe ? AppTheme.primary : AppTheme.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(24),
              topRight: const Radius.circular(24),
              bottomLeft: Radius.circular(isMe ? 24 : 6),
              bottomRight: Radius.circular(isMe ? 6 : 24),
            ),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.content,
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.45,
                  color: isMe ? AppTheme.onPrimary : AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(time, style: TextStyle(fontSize: 11, color: secondary)),
                  if (isMe) ...[
                    const SizedBox(width: 6),
                    Icon(
                      message.isSeen ? Icons.done_all : Icons.done,
                      size: 16,
                      color: message.isSeen ? AppTheme.primarySoft : secondary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
