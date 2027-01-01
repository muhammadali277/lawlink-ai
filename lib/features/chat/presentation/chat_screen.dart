import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';
import 'package:lawlink/features/chat/presentation/providers/chat_providers.dart';
import 'package:lawlink/features/chat/presentation/widgets/chat_header_title.dart';
import 'package:lawlink/features/chat/presentation/widgets/chat_input_bar.dart';
import 'package:lawlink/features/chat/presentation/widgets/load_earlier_messages.dart';
import 'package:lawlink/features/chat/presentation/widgets/message_bubble.dart';
import 'package:lawlink/shared/widgets/app_back_button.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

/// `/chats/:conversationId` — one conversation, loaded by id.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(currentUserIdProvider);
    final async = ref.watch(conversationSummaryProvider(conversationId));

    return async.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: AppException.from(e).message,
          onRetry: () =>
              ref.invalidate(conversationSummaryProvider(conversationId)),
        ),
      ),
      data: (ConversationSummary? summary) {
        if (summary == null || myId == null) {
          return const NotFoundPage(
            title: 'Conversation not found',
            message: "This chat doesn't exist or isn't one of yours.",
          );
        }
        return _ChatThread(summary: summary, myId: myId);
      },
    );
  }
}

class _ChatThread extends ConsumerStatefulWidget {
  const _ChatThread({required this.summary, required this.myId});

  final ConversationSummary summary;
  final String myId;

  @override
  ConsumerState<_ChatThread> createState() => _ChatThreadState();
}

class _ChatThreadState extends ConsumerState<_ChatThread> {
  // Created once, not per message per rebuild.
  static final _timeFormat = DateFormat('hh:mm a');

  final _scroll = ScrollController();

  /// Newest incoming message already marked as seen, so the server is only
  /// called when something new arrives.
  String? _lastMarkedMessageId;
  bool _initialScrollDone = false;

  ChatRepository get _chat => ref.read(chatRepositoryProvider);
  String get _conversationId => widget.summary.id;
  String get _otherUserId => widget.summary.otherPartyId(widget.myId);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animated) {
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  /// Prepends the previous page while keeping the visible messages in place.
  Future<void> _loadOlder() async {
    final before = _scroll.hasClients ? _scroll.position.maxScrollExtent : 0.0;
    await ref
        .read(conversationMessagesProvider(_conversationId).notifier)
        .loadOlder();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      final added = position.maxScrollExtent - before;
      if (added > 0) position.jumpTo(position.pixels + added);
    });
  }

  /// Marks incoming messages as seen after the frame (never during build).
  void _markSeenIfNeeded(List<ChatMessage> messages) {
    final incoming = messages.where((m) => m.receiverId == widget.myId);
    if (incoming.isEmpty) return;
    final newest = incoming.last;
    if (newest.id == _lastMarkedMessageId || !incoming.any((m) => !m.isSeen)) {
      return;
    }
    _lastMarkedMessageId = newest.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chat.markConversationSeen(
        conversationId: _conversationId,
        myId: widget.myId,
      );
    });
  }

  Future<bool> _send(String text) async {
    _scrollToBottom();
    try {
      await _chat.sendMessage(
        conversationId: _conversationId,
        senderId: widget.myId,
        receiverId: _otherUserId,
        text: text,
      );
      _scrollToBottom();
      return true;
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final iAmClient = summary.isClient(widget.myId);
    final provider = conversationMessagesProvider(_conversationId);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: AppTheme.background,
        titleSpacing: 0,
        leading: AppBackButton(
          fallbackLocation: iAmClient
              ? AppRoutes.client(ClientTab.chats)
              : AppRoutes.lawyer(LawyerTab.chats),
        ),
        title: ChatHeaderTitle(
          name: summary.otherPartyName(widget.myId),
          imageUrl: summary.otherPartyImage(widget.myId),
          heroTag: 'chat_$_otherUserId',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncValueView<Paginated<ChatMessage>>(
              value: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              data: (page) => _buildMessages(page),
            ),
          ),
          ChatInputBar(onSend: _send),
        ],
      ),
    );
  }

  Widget _buildMessages(Paginated<ChatMessage> page) {
    final messages = page.items;
    _markSeenIfNeeded(messages);

    if (!_initialScrollDone && messages.isNotEmpty) {
      _initialScrollDone = true;
      _scrollToBottom(animated: false);
    }
    if (messages.isEmpty) {
      return const Center(child: Text('No messages yet. Say hello!'));
    }

    // Row 0 is "load earlier messages" while older pages exist.
    final headerRows = page.hasMore || page.loadMoreError != null ? 1 : 0;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: messages.length + headerRows,
      itemBuilder: (context, index) {
        if (index < headerRows) {
          return LoadEarlierMessages(page: page, onPressed: _loadOlder);
        }
        final message = messages[index - headerRows];
        return MessageBubble(
          key: ValueKey(message.id),
          message: message,
          isMe: message.senderId == widget.myId,
          time: _timeFormat.format(message.createdAt),
        );
      },
    );
  }
}
