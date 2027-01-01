import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';

/// Opens the chat between the signed-in user and [otherUserId], creating the
/// conversation on first contact, then navigates to `/chats/:conversationId`.
///
/// Call from tap handlers only (never from `build`).
Future<void> openChatWith(
  BuildContext context,
  WidgetRef ref, {
  required String otherUserId,
}) async {
  final me = ref.read(currentProfileProvider).value;
  if (me == null) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final conversationId = await ref
        .read(chatRepositoryProvider)
        .getOrCreateConversation(
          clientId: me.isLawyer ? otherUserId : me.id,
          lawyerId: me.isLawyer ? me.id : otherUserId,
        );
    if (!context.mounted) return;
    await context.push(AppRoutes.chat(conversationId));
  } on AppException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}
