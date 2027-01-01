import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';

/// App-bar title of a chat: the other party's avatar and name.
class ChatHeaderTitle extends StatelessWidget {
  const ChatHeaderTitle({
    super.key,
    required this.name,
    required this.heroTag,
    this.imageUrl,
  });

  final String name;
  final String? imageUrl;

  /// Matches the avatar in the chat list for a smooth transition.
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Hero(
          tag: heroTag,
          child: Semantics(
            label: 'Profile photo of $name',
            image: true,
            child: AppAvatar(
              imageUrl: imageUrl,
              name: name,
              radius: 22,
              backgroundColor: AppTheme.primarySoft,
              foregroundColor: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppTheme.ink,
            ),
          ),
        ),
      ],
    );
  }
}
