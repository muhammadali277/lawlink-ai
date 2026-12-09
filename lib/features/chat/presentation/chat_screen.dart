import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/presentation/providers/chat_providers.dart';
import 'package:lawlink/features/profile/data/profile_repository.dart';
import 'package:lawlink/core/pagination/paginated.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/pagination.dart';

const _log = AppLogger('ChatScreen');

class ChatScreen extends ConsumerStatefulWidget {

  final String lawyerId;

  const ChatScreen({

    super.key,

    required this.lawyerId,
  });

  @override
  ConsumerState<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends ConsumerState<ChatScreen> {

  ChatRepository get _chat => ref.read(chatRepositoryProvider);

  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  String? conversationId;

  /// The other participant's user id (named lawyerId for historical reasons:
  /// for a lawyer it is the client's id).
  String get otherUserId => widget.lawyerId;

  String get myId => ref.read(currentUserIdProvider) ?? '';

  /// Id of the newest incoming message already marked as seen, so we only
  /// call the server when something new arrived.
  String? _lastMarkedMessageId;

  // =========================
  // OTHER USER INFO
  // =========================

  String otherUserName = "User";

  String? otherUserImage;

  bool initialScrollDone = false;

  @override
  void initState() {

    super.initState();

    initChat();

    loadOtherUserInfo();
  }

  // =========================
  // LOAD OTHER USER INFO
  // =========================

  Future<void> loadOtherUserInfo() async {
    try {
      final other = await ref.read(profileRepositoryProvider).fetchProfile(otherUserId);
      if (!mounted || other == null) return;
      setState(() {
        otherUserName = other.name;
        otherUserImage = other.profileImage;
      });
    } on AppException catch (e) {
      _log.warning('Load user info error', e);
    }
  }

  // =========================
  // INIT CHAT
  // =========================

  Future<void> initChat() async {
    try {
      // The router only shows this screen once the profile is loaded.
      final isLawyer = ref.read(currentProfileProvider).value?.isLawyer ?? false;

      final id = await _chat.getOrCreateConversation(
        clientId: isLawyer ? otherUserId : myId,
        lawyerId: isLawyer ? myId : otherUserId,
      );

      if (mounted) setState(() => conversationId = id);
    } on AppException catch (e) {
      _log.warning('Init chat error', e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  /// Prepends the previous page while keeping the visible messages in place
  /// (content added above would otherwise push them down).
  Future<void> _loadOlderMessages() async {
    final id = conversationId;
    if (id == null) return;
    final extentBefore =
        scrollController.hasClients ? scrollController.position.maxScrollExtent : 0.0;

    await ref.read(conversationMessagesProvider(id).notifier).loadOlder();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      final position = scrollController.position;
      final added = position.maxScrollExtent - extentBefore;
      if (added > 0) position.jumpTo(position.pixels + added);
    });
  }

  /// Marks incoming messages as seen after the frame (never during build).
  void _markSeenIfNeeded(List<ChatMessage> messages) {
    final incoming = messages.where((m) => m.receiverId == myId);
    if (incoming.isEmpty) return;
    final newest = incoming.last;
    if (newest.id == _lastMarkedMessageId || !incoming.any((m) => !m.isSeen)) return;
    _lastMarkedMessageId = newest.id;
    final id = conversationId!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chat.markConversationSeen(conversationId: id, myId: myId);
    });
  }

  // =========================
  // AUTO SCROLL
  // =========================

  void scrollToBottom({

    bool animated = true,
  }) {

    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      if (!scrollController
          .hasClients) {

        return;
      }

      final position =
          scrollController
              .position
              .maxScrollExtent;

      if (animated) {

        scrollController
            .animateTo(

          position,

          duration:
              const Duration(
            milliseconds: 250,
          ),

          curve:
              Curves.easeOut,
        );

      } else {

        scrollController
            .jumpTo(
          position,
        );
      }
    });
  }

  // =========================
  // FORMAT TIME
  // =========================

  // Created once, not per message per rebuild.
  static final _timeFormat = DateFormat('hh:mm a');

  String formatTime(DateTime time) => _timeFormat.format(time);

  @override
  void dispose() {

    controller.dispose();

    scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    if (conversationId ==
        null) {

      return const Scaffold(

        body: Center(

          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      // =========================
      // APPBAR
      // =========================

      appBar: AppBar(

        elevation: 0,

        scrolledUnderElevation:
            0,

        backgroundColor:
            const Color(
          0xFFF4F7FB,
        ),

        foregroundColor:
            const Color(
          0xFF0F172A,
        ),

        titleSpacing: 0,

        title: Row(

          children: [

            Hero(

              tag:
                  'chat_${widget.lawyerId}',

              child:
                  AppAvatar(
imageUrl: otherUserImage,
radius: 24,
backgroundColor: const Color(
                  0xFFDBEAFE,
                ),
placeholder: const Icon(

                            Icons.person,

                            color:
                                Color(
                              0xFF1E3A8A,
                            ),
                          ),
),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(

              child: Text(

                otherUserName,

                style:
                    const TextStyle(

                  fontSize: 19,

                  fontWeight:
                      FontWeight.bold,

                  color:
                      Color(
                    0xFF0F172A,
                  ),
                ),

                overflow:
                    TextOverflow
                        .ellipsis,
              ),
            ),
          ],
        ),
      ),

      // =========================
      // BODY
      // =========================

      body: Column(

        children: [

          // =========================
          // MESSAGES
          // =========================

          Expanded(

            child:
                AsyncValueView<Paginated<ChatMessage>>(

              value: ref.watch(conversationMessagesProvider(conversationId!)),

              data: (page) {

                final messages = page.items;

                // Row 0 is "load earlier messages" while older pages exist.
                final headerRows = page.hasMore || page.loadMoreError != null ? 1 : 0;

                _markSeenIfNeeded(messages);

                // =========================
                // INITIAL SCROLL
                // =========================

                if (!initialScrollDone &&
                    messages
                        .isNotEmpty) {

                  initialScrollDone =
                      true;

                  scrollToBottom(
                    animated: false,
                  );
                }

                if (messages
                    .isEmpty) {

                  return const Center(

                    child: Text(
                      "No messages yet",
                    ),
                  );
                }

                return ListView.builder(

                  controller:
                      scrollController,

                  padding:
                      const EdgeInsets.symmetric(

                    horizontal: 16,

                    vertical: 20,
                  ),

                  itemCount:
                      messages.length + headerRows,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {

                    if (index < headerRows) {
                      return _LoadEarlierMessages(
                        page: page,
                        onPressed: _loadOlderMessages,
                      );
                    }

                    final msg =
                        messages[index - headerRows];

                    final isMe = msg.senderId == myId;

                    final text = msg.content;

                    final time = formatTime(msg.createdAt);

                    final isSeen = msg.isSeen;

                    return Align(

                      alignment: isMe

                          ? Alignment
                              .centerRight

                          : Alignment
                              .centerLeft,

                      child: Container(

                        constraints:
                            BoxConstraints(

                          maxWidth:
                              MediaQuery.of(
                                            context,
                                          )
                                          .size
                                          .width *
                                      0.74,
                        ),

                        margin:
                            const EdgeInsets.only(
                          bottom: 14,
                        ),

                        padding:
                            const EdgeInsets.symmetric(

                          horizontal: 18,

                          vertical: 14,
                        ),

                        decoration:
                            BoxDecoration(

                          color:
                              isMe

                                  ? const Color(
                                      0xFF1E3A8A,
                                    )

                                  : Colors.white,

                          borderRadius:
                              BorderRadius.only(

                            topLeft:
                                const Radius.circular(
                              24,
                            ),

                            topRight:
                                const Radius.circular(
                              24,
                            ),

                            bottomLeft:
                                Radius.circular(
                              isMe
                                  ? 24
                                  : 6,
                            ),

                            bottomRight:
                                Radius.circular(
                              isMe
                                  ? 6
                                  : 24,
                            ),
                          ),

                          boxShadow: [

                            BoxShadow(

                              color:
                                  Colors.black
                                      .withValues(alpha: 0.04,),

                              blurRadius:
                                  16,

                              offset:
                                  const Offset(
                                0,
                                6,
                              ),
                            ),
                          ],
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .end,

                          children: [

                            Text(

                              text,

                              style:
                                  TextStyle(

                                fontSize:
                                    15.5,

                                height:
                                    1.45,

                                color:
                                    isMe

                                        ? Colors.white

                                        : Colors.black87,
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Row(

                              mainAxisSize:
                                  MainAxisSize
                                      .min,

                              children: [

                                Text(

                                  time,

                                  style:
                                      TextStyle(

                                    fontSize:
                                        11,

                                    color:
                                        isMe

                                            ? Colors.white70

                                            : Colors.grey,
                                  ),
                                ),

                                if (isMe) ...[

                                  const SizedBox(
                                    width: 6,
                                  ),

                                  Icon(

                                    isSeen

                                        ? Icons
                                            .done_all

                                        : Icons
                                            .done,

                                    size: 16,

                                    color:
                                        isSeen

                                            ? Colors
                                                .lightBlueAccent

                                            : Colors
                                                .white70,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // =========================
          // INPUT AREA
          // =========================

          SafeArea(

            child: Container(

              padding:
                  const EdgeInsets.only(

                left: 16,

                right: 16,

                top: 12,

                bottom: 14,
              ),

              decoration:
                  BoxDecoration(

                color: Colors.white,

                boxShadow: [

                  BoxShadow(

                    color:
                        Colors.black
                            .withValues(alpha: 0.04,),

                    blurRadius: 20,

                    offset:
                        const Offset(
                      0,
                      -4,
                    ),
                  ),
                ],
              ),

              child: Row(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .end,

                children: [

                  Expanded(

                    child: Container(

                      decoration:
                          BoxDecoration(

                        color:
                            const Color(
                          0xFFF1F5F9,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          24,
                        ),
                      ),

                      child: TextField(

                        controller:
                            controller,

                        minLines: 1,

                        maxLines: 5,

                        textCapitalization:
                            TextCapitalization
                                .sentences,

                        decoration:
                            const InputDecoration(

                          hintText:
                              "Type your message...",

                          border:
                              InputBorder.none,

                          hintStyle:
                              TextStyle(

                            color:
                                Color(
                              0xFF94A3B8,
                            ),
                          ),

                          contentPadding:
                              EdgeInsets.symmetric(

                            horizontal: 20,

                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  GestureDetector(

                    onTap: () async {

                      final message =
                          controller.text
                              .trim();

                      if (message
                          .isEmpty) {

                        return;
                      }

                      controller.clear();

                      scrollToBottom();

                      try {

                        await _chat.sendMessage(
                          conversationId: conversationId!,
                          senderId: myId,
                          receiverId: otherUserId,
                          text: message,
                        );

                        scrollToBottom();

                      } catch (e) {

                        if (!mounted) return;

                        ScaffoldMessenger.of(
                                context)
                            .showSnackBar(

                          SnackBar(

                            content:
                                Text(
                              '$e',
                            ),
                          ),
                        );
                      }
                    },

                    child: Container(

                      padding:
                          const EdgeInsets.all(
                        16,
                      ),

                      decoration:
                          const BoxDecoration(

                        color:
                            Color(
                          0xFF1E3A8A,
                        ),

                        shape:
                            BoxShape.circle,
                      ),

                      child: const Icon(

                        Icons.send_rounded,

                        color:
                            Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header row of a chat thread: loads the previous page of messages.
class _LoadEarlierMessages extends StatelessWidget {
  const _LoadEarlierMessages({required this.page, required this.onPressed});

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
