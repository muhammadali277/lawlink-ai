import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/chat_service.dart';

import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {

  final String lawyerId;

  const ChatScreen({

    super.key,

    required this.lawyerId,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends State<ChatScreen> {

  final ChatService service =
      ChatService();

  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  String? conversationId;

  final user =
      Supabase.instance.client.auth.currentUser;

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

      final userId = user!.id;

      final existingLawyer =
          await Supabase.instance.client

              .from('lawyers')

              .select('id')

              .eq('id', userId)

              .maybeSingle();

      final isLawyer =
          existingLawyer != null;

      final otherUserId =
          widget.lawyerId;

      if (isLawyer) {

        final client =
            await Supabase.instance.client

                .from('profiles')

                .select(
                  'name, profile_image',
                )

                .eq(
                  'id',
                  otherUserId,
                )

                .single();

        otherUserName =
            (client['name'] ??
                    'Client')
                .toString();

        otherUserImage =
            client['profile_image']
                ?.toString();

      } else {

        final lawyer =
            await Supabase.instance.client

                .from('lawyers')

                .select(
                  'name, profile_image',
                )

                .eq(
                  'id',
                  otherUserId,
                )

                .single();

        otherUserName =
            (lawyer['name'] ??
                    'Lawyer')
                .toString();

        otherUserImage =
            lawyer['profile_image']
                ?.toString();
      }

      if (mounted) {

        setState(() {});
      }

    } catch (e) {

      print(
        'LOAD USER INFO ERROR: $e',
      );
    }
  }

  // =========================
  // INIT CHAT
  // =========================

  Future<void> initChat() async {

    try {

      final userId = user!.id;

      String clientId;

      String lawyerId;

      final existingLawyer =
          await Supabase.instance.client

              .from('lawyers')

              .select('id')

              .eq('id', userId)

              .maybeSingle();

      final isLawyer =
          existingLawyer != null;

      if (isLawyer) {

        lawyerId = userId;

        clientId =
            widget.lawyerId;

      } else {

        clientId = userId;

        lawyerId =
            widget.lawyerId;
      }

      final id =
          await service
              .getOrCreateConversation(
        clientId,
        lawyerId,
      );

      if (mounted) {

        setState(() {

          conversationId = id;
        });
      }

    } catch (e) {

      print(
        'INIT CHAT ERROR: $e',
      );
    }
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

      String formatTime(
      String? time,
    ) {

      if (time == null) {
        return "";
      }

      try {

        final dt =
            DateTime.parse(
              '${time}Z',
            ).toLocal();

        return DateFormat(
          'hh:mm a',
        ).format(dt);

      } catch (e) {

        return "";
      }
    }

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
                  CircleAvatar(

                radius: 24,

                backgroundColor:
                    const Color(
                  0xFFDBEAFE,
                ),

                backgroundImage:
                    otherUserImage !=
                            null

                        ? NetworkImage(
                            otherUserImage!,
                          )

                        : null,

                child:
                    otherUserImage ==
                            null

                        ? const Icon(

                            Icons.person,

                            color:
                                Color(
                              0xFF1E3A8A,
                            ),
                          )

                        : null,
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
                StreamBuilder<
                    List<
                        Map<String,
                            dynamic>>>(

              stream:
                  service
                      .streamMessages(
                conversationId!,
              ),

              builder:
                  (
                context,
                snapshot,
              ) {

                if (snapshot
                    .hasError) {

                  return const Center(

                    child: Text(
                      'Connection lost',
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

                final messages =
                    snapshot.data!;

                // =========================
                // MARK AS SEEN
                // =========================

                service
                    .markMessagesAsSeen(

                  conversationId:
                      conversationId!,

                  currentUserId:
                      user!.id,
                );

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
                      messages.length,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {

                    final msg =
                        messages[index];

                    final senderId =
                        (msg['sender_id'] ??
                                '')
                            .toString();

                    final isMe =
                        senderId ==
                            user?.id;

                    final text =
                        (msg['content'] ??
                                '')
                            .toString();

                    final time =
                        formatTime(
                      msg['created_at'],
                    );

                    final isSeen =
                        msg['is_seen'] ==
                            true;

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
                                      .withOpacity(
                                0.04,
                              ),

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
                            .withOpacity(
                      0.04,
                    ),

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

                        await service
                            .sendMessage(

                          conversationId:
                              conversationId!,

                          senderId:
                              user!.id,

                          receiverId:
                              widget
                                  .lawyerId,

                          text: message,
                        );

                        scrollToBottom();

                      } catch (e) {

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