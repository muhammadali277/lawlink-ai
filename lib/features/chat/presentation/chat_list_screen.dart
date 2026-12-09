import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/chat/data/chat_service.dart';
import 'package:lawlink/core/theme/app_theme.dart';

import 'package:lawlink/features/chat/presentation/chat_screen.dart';

import 'package:intl/intl.dart';
import 'package:lawlink/core/logging/app_logger.dart';

const _log = AppLogger('ChatListScreen');

class ChatListScreen
    extends StatefulWidget {

  const ChatListScreen({
    super.key,
  });

  @override
  State<ChatListScreen>
      createState() =>
          _ChatListScreenState();
}

class _ChatListScreenState
    extends State<
        ChatListScreen> {

  final ChatService service =
      ChatService();

  Timer? refreshTimer;

  @override
  void initState() {

    super.initState();

    // AUTO REFRESH

    refreshTimer =
        Timer.periodic(

      const Duration(
        seconds: 2,
      ),

      (_) {

        if (mounted) {

          setState(() {});
        }
      },
    );
  }

  @override
  void dispose() {

    refreshTimer?.cancel();

    super.dispose();
  }

    String formatTime(
      String? time,
    ) {

      if (time == null) {
        return "";
      }

      try {

        final dt =
            DateTime.parse(
              time,
            );

        return DateFormat(
          'hh:mm a',
        ).format(dt);

      } catch (e) {

        _log.warning('Time format error', e);

        return "";
      }
    }

  // =========================
  // GET NAME
  // =========================

  String getName(

    Map<String, dynamic> conv,

    bool isClient,
  ) {

    try {

      final lawyerData =
          conv['lawyer']
              as Map<
                  String,
                  dynamic>?;

      final clientData =
          conv['client']
              as Map<
                  String,
                  dynamic>?;

      if (isClient) {

        return (lawyerData?[
                    'name'] ??
                "Lawyer")
            .toString();

      } else {

        return (clientData?[
                    'name'] ??
                "Client")
            .toString();
      }

    } catch (e) {

      return "Unknown";
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final user =
        Supabase.instance.client
            .auth.currentUser;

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

      body: StreamBuilder<
          List<
              Map<String,
                  dynamic>>>(
        stream:
            service.streamChats(),

        builder:
            (
          context,
          snapshot,
        ) {

          if (snapshot
              .hasError) {

            return Center(

              child: Text(
                "Error: ${snapshot.error}",
              ),
            );
          }

          if (!snapshot
              .hasData) {

            return const Center(

              child:
                  CircularProgressIndicator(),
            );
          }

          final list =
              snapshot.data!;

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

                final isClient =
                    conv['client_id'] ==
                        user?.id;

                final name =
                    getName(
                  conv,
                  isClient,
                );

                final otherUserId =
                    isClient

                        ? (conv['lawyer_id'] ??
                                '')
                            .toString()

                        : (conv['client_id'] ??
                                '')
                            .toString();

                final lastMessage =
                    (conv['last_message'] ??
                            "No messages yet")
                        .toString();

                final lastTime =
                    formatTime(
                  conv[
                      'last_message_time'],
                );

                final unreadCount =
                    conv['unread_count'] ??
                        0;

                final isSeen =
                    conv['is_seen'] ==
                        true;

                final lastSenderId =
                    conv['last_sender_id']
                        ?.toString();

                final isMyMessage =
                    lastSenderId ==
                        user?.id;

                // =========================
                // PROFILE IMAGE
                // =========================

                final Map<
                        String,
                        dynamic>?
                    lawyerData =
                    conv['lawyer']
                        as Map<
                            String,
                            dynamic>?;

                final Map<
                        String,
                        dynamic>?
                    clientData =
                    conv['client']
                        as Map<
                            String,
                            dynamic>?;

                String? imageUrl;

                if (isClient) {

                  imageUrl =
                      lawyerData?[
                              'profile_image']
                          ?.toString();

                } else {

                  imageUrl =
                      clientData?[
                              'profile_image']
                          ?.toString();
                }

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

                    setState(() {});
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