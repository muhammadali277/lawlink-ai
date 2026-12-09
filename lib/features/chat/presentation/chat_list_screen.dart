import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';
import 'package:lawlink/features/chat/presentation/chat_screen.dart';
import 'package:lawlink/features/chat/presentation/providers/chat_providers.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';

class ChatListScreen
    extends ConsumerStatefulWidget {

  const ChatListScreen({
    super.key,
  });

  @override
  ConsumerState<ChatListScreen>
      createState() =>
          _ChatListScreenState();
}

class _ChatListScreenState
    extends ConsumerState<
        ChatListScreen> {

  // The list is realtime (conversation_summaries provider), so the old
  // 2-second polling timer that re-created the stream is gone.

  String formatTime(DateTime time) => DateFormat('hh:mm a').format(time);

  @override
  Widget build(
    BuildContext context,
  ) {
    final myId = ref.watch(currentUserIdProvider) ?? '';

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
          0xFF1E3A8A,
        ),

        titleSpacing: 20,

        title: const Text(

          "Messages",

          style: TextStyle(

            fontSize: 28,

            fontWeight:
                FontWeight.bold,

            color:
                Color(
              0xFF1E3A8A,
            ),
          ),
        ),
      ),

      // =========================
      // BODY
      // =========================

      body: AsyncValueView<List<ConversationSummary>>(

        value: ref.watch(conversationSummariesProvider),

        onRetry: () => ref.invalidate(conversationSummariesProvider),

        data: (list) {

          // =========================
          // EMPTY STATE
          // =========================

          if (list.isEmpty) {

            return Center(

              child: Padding(

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 30,
                ),

                child: Column(

                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,

                  children: [

                    Container(

                      width: 120,

                      height: 120,

                      decoration:
                          BoxDecoration(

                        color:
                            const Color(
                          0xFFDBEAFE,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          40,
                        ),
                      ),

                      child: const Icon(

                        Icons
                            .chat_bubble_outline_rounded,

                        size: 58,

                        color:
                            Color(
                          0xFF1E3A8A,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    const Text(

                      "No Conversations Yet",

                      textAlign:
                          TextAlign.center,

                      style: TextStyle(

                        fontSize: 24,

                        fontWeight:
                            FontWeight.bold,

                        color:
                            Color(
                          0xFF0F172A,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    Text(

                      "Your conversations with lawyers and clients will appear here.",

                      textAlign:
                          TextAlign.center,

                      style: TextStyle(

                        fontSize: 15,

                        height: 1.6,

                        color:
                            Colors.grey
                                .shade600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(

            color:
                AppTheme.primary,

            backgroundColor:
                Colors.white,

            onRefresh: () async {

              setState(() {});
            },

            child: ListView.builder(

              padding:
                  const EdgeInsets.symmetric(

                horizontal: 18,

                vertical: 18,
              ),

              itemCount:
                  list.length,

              itemBuilder:
                  (
                context,
                index,
              ) {

                final conv =
                    list[index];

                final name = conv.otherPartyName(myId);

                final otherUserId = conv.otherPartyId(myId);

                final lastMessage = conv.lastMessage;

                final lastTime = formatTime(conv.lastMessageTime);

                final unreadCount = conv.unreadCount;

                final isSeen = conv.isSeen;

                final isMyMessage = conv.lastMessageIsMine(myId);

                final imageUrl = conv.otherPartyImage(myId);

                return GestureDetector(

                  onTap: () async {

                    await Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            ChatScreen(

                          lawyerId:
                              otherUserId,
                        ),
                      ),
                    );
                  },

                  child:
                      AnimatedContainer(

                    duration:
                        const Duration(
                      milliseconds: 220,
                    ),

                    margin:
                        const EdgeInsets.only(
                      bottom: 16,
                    ),

                    padding:
                        const EdgeInsets.all(
                      18,
                    ),

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        28,
                      ),

                      boxShadow: [

                        BoxShadow(

                          color:
                              Colors.black
                                  .withValues(alpha: 0.04,),

                          blurRadius:
                              18,

                          offset:
                              const Offset(
                            0,
                            8,
                          ),
                        ),
                      ],
                    ),

                    child: Row(

                      children: [

                        // ====================
                        // AVATAR
                        // ====================

                        Hero(

                          tag:
                              'chat_$otherUserId',

                          child:
                              CircleAvatar(

                            radius: 32,

                            backgroundColor:
                                const Color(
                              0xFFDBEAFE,
                            ),

                            backgroundImage:
                                imageUrl !=
                                        null

                                    ? NetworkImage(
                                        imageUrl,
                                      )

                                    : null,

                            child:
                                imageUrl ==
                                        null

                                    ? Text(

                                        name[0]
                                            .toUpperCase(),

                                        style:
                                            const TextStyle(

                                          color:
                                              AppTheme.primary,

                                          fontWeight:
                                              FontWeight.bold,

                                          fontSize: 22,
                                        ),
                                      )

                                    : null,
                          ),
                        ),

                        const SizedBox(
                          width: 16,
                        ),

                        // ====================
                        // MESSAGE AREA
                        // ====================

                        Expanded(

                          child: Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Row(

                                children: [

                                  Expanded(

                                    child: Text(

                                      name,

                                      style:
                                          TextStyle(

                                        fontSize:
                                            17,

                                        fontWeight:
                                            unreadCount >
                                                    0

                                                ? FontWeight
                                                    .bold

                                                : FontWeight
                                                    .w600,

                                        color:
                                            const Color(
                                          0xFF0F172A,
                                        ),
                                      ),

                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                    ),
                                  ),

                                  Text(

                                    lastTime,

                                    style:
                                        TextStyle(

                                      fontSize:
                                          12.5,

                                      fontWeight:
                                          unreadCount >
                                                  0

                                              ? FontWeight
                                                  .w600

                                              : FontWeight
                                                  .normal,

                                      color:
                                          unreadCount >
                                                  0

                                              ? AppTheme
                                                  .primary

                                              : Colors
                                                  .grey
                                                  .shade500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Row(

                                children: [

                                  // ====================
                                  // MESSAGE STATUS
                                  // ====================

                                  if (isMyMessage)

                                    Icon(

                                      isSeen

                                          ? Icons
                                              .done_all

                                          : Icons
                                              .done,

                                      size: 18,

                                      color:
                                          isSeen

                                              ? AppTheme
                                                  .primary

                                              : Colors
                                                  .grey,
                                    ),

                                  if (isMyMessage)

                                    const SizedBox(
                                      width: 6,
                                    ),

                                  Expanded(

                                    child: Text(

                                      lastMessage,

                                      maxLines: 1,

                                      overflow:
                                          TextOverflow
                                              .ellipsis,

                                      style:
                                          TextStyle(

                                        color:
                                            unreadCount >
                                                    0

                                                ? const Color(
                                                    0xFF0F172A,
                                                  )

                                                : Colors
                                                    .grey
                                                    .shade600,

                                        fontSize:
                                            14.5,

                                        height:
                                            1.4,

                                        fontWeight:
                                            unreadCount >
                                                    0

                                                ? FontWeight
                                                    .w600

                                                : FontWeight
                                                    .normal,
                                      ),
                                    ),
                                  ),

                                  if (unreadCount >
                                      0)

                                    Container(

                                      margin:
                                          const EdgeInsets.only(
                                        left: 12,
                                      ),

                                      padding:
                                          const EdgeInsets.symmetric(

                                        horizontal:
                                            10,

                                        vertical:
                                            5,
                                      ),

                                      decoration:
                                          BoxDecoration(

                                        color:
                                            const Color(
                                          0xFFDBEAFE,
                                        ),

                                        borderRadius:
                                            BorderRadius.circular(
                                          30,
                                        ),
                                      ),

                                      child: Text(

                                        unreadCount
                                            .toString(),

                                        style:
                                            const TextStyle(

                                          color:
                                              AppTheme.primary,

                                          fontSize:
                                              12,

                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}