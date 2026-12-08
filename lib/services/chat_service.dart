import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/log.dart';
import 'notify_service.dart';

class ChatService {

  final supabase =
      Supabase.instance.client;

  final NotifyService _notify = NotifyService();

  // =============================
  // GET OR CREATE CONVERSATION
  // =============================

  Future<String> getOrCreateConversation(
    String clientId,
    String lawyerId,
  ) async {

    try {

      final existing =
          await supabase
              .from('conversations')
              .select()
              .eq(
                'client_id',
                clientId,
              )
              .eq(
                'lawyer_id',
                lawyerId,
              )
              .maybeSingle();

      if (existing != null) {

        return existing['id']
            .toString();
      }

      final newConversation =
          await supabase
              .from('conversations')
              .insert({

        'client_id': clientId,

        'lawyer_id': lawyerId,

        'last_message': '',

        'last_sender_id': '',

        'last_message_time':
            DateTime.now()
                .toIso8601String(),
      })
              .select()
              .single();

      return newConversation['id']
          .toString();

    } catch (e) {

      logDebug('Get/Create Conversation Error', e);

      rethrow;
    }
  }

  // =============================
  // SEND MESSAGE
  // =============================

  Future<void> sendMessage({

    required String conversationId,

    required String senderId,

    required String receiverId,

    required String text,
  }) async {

    try {

      final cleanText =
          text.trim();

      if (cleanText.isEmpty) return;

      // =============================
      // INSERT MESSAGE
      // =============================

      final inserted = await supabase
          .from('messages')
          .insert({

        'conversation_id':
            conversationId,

        'sender_id':
            senderId,

        'receiver_id':
            receiverId,

        'content':
            cleanText,

        'is_seen':
            false,
      })
          .select('id')
          .single();

      // =============================
      // UPDATE CONVERSATION
      // =============================

      await supabase
          .from('conversations')
          .update({

        'last_message':
            cleanText,

        'last_sender_id':
            senderId,

        'last_message_time':
            DateTime.now()
                .toIso8601String(),
      })
          .eq(
            'id',
            conversationId,
          );

      // Push to the receiver is sent server-side (sender name, recipient
      // and content are read from the database, not trusted from the client).
      unawaited(
        _notify.chatMessage(inserted['id'].toString()),
      );

    } catch (e) {

      logDebug('Send Message Error', e);

      rethrow;
    }
  }

  // =============================
  // STREAM MESSAGES
  // =============================

  Stream<List<Map<String, dynamic>>>
      streamMessages(
    String conversationId,
  ) {

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq(
          'conversation_id',
          conversationId,
        )
        .map((data) {

      final messages =
          List<
              Map<String,
                  dynamic>>.from(
        data,
      );

      // SORT OLDEST -> NEWEST

      messages.sort((a, b) {

        final aTime =
            DateTime.parse(
          a['created_at'],
        ).toLocal();

        final bTime =
            DateTime.parse(
          b['created_at'],
        ).toLocal();

        return aTime.compareTo(
          bTime,
        );
      });

      return messages;
    });
  }

  // =============================
  // MARK AS SEEN
  // =============================

  Future<void>
      markMessagesAsSeen({

    required String
        conversationId,

    required String
        currentUserId,
  }) async {

    try {

      await supabase
          .from('messages')
          .update({

        'is_seen': true,
      })
          .eq(
            'conversation_id',
            conversationId,
          )
          .neq(
            'sender_id',
            currentUserId,
          )
          .eq(
            'is_seen',
            false,
          );

    } catch (e) {

      logDebug('Mark Seen Error', e);
    }
  }

  // =============================
  // GET UNREAD COUNT
  // =============================

  Future<int> getUnreadCount(

    String conversationId,

    String currentUserId,
  ) async {

    try {

      final data =
          await supabase
              .from('messages')
              .select('id')
              .eq(
                'conversation_id',
                conversationId,
              )
              .neq(
                'sender_id',
                currentUserId,
              )
              .eq(
                'is_seen',
                false,
              );

      return data.length;

    } catch (e) {

      logDebug('Unread Count Error', e);

      return 0;
    }
  }

  // =============================
  // GET CHATS
  // =============================

  Future<List<Map<String, dynamic>>>
      getChats() async {

    final user =
        supabase.auth.currentUser;

    if (user == null) return [];

    try {

      final data =
          await supabase
              .from('conversations')
              .select()
              .or(
                'client_id.eq.${user.id},lawyer_id.eq.${user.id}',
              )
              .order(
                'last_message_time',
                ascending: false,
              );

      for (var conv in data) {

        final clientId =
            conv['client_id']
                .toString();

        final lawyerId =
            conv['lawyer_id']
                .toString();

        // CLIENT DATA

        final client =
            await supabase
                .from('profiles')
                .select(
                  'name, profile_image',
                )
                .eq(
                  'id',
                  clientId,
                )
                .maybeSingle();

        // LAWYER DATA

        final lawyer =
            await supabase
                .from('lawyers')
                .select(
                  'name, profile_image',
                )
                .eq(
                  'id',
                  lawyerId,
                )
                .maybeSingle();

        conv['client'] = client;

        conv['lawyer'] = lawyer;

        // UNREAD COUNT

        final unreadCount =
            await getUnreadCount(

          conv['id'].toString(),

          user.id,
        );

        conv['unread_count'] =
            unreadCount;

        // LAST MESSAGE STATUS

        final lastMessage =
            await supabase
                .from('messages')
                .select(
                  'is_seen, sender_id',
                )
                .eq(
                  'conversation_id',
                  conv['id'],
                )
                .order(
                  'created_at',
                  ascending: false,
                )
                .limit(1)
                .maybeSingle();

        if (lastMessage != null) {

          conv['is_seen'] =
              lastMessage[
                      'is_seen'] ??
                  false;

          conv['last_sender_id'] =
              lastMessage[
                  'sender_id'];

        } else {

          conv['is_seen'] =
              false;
        }
      }

      return List<
          Map<String,
              dynamic>>.from(
        data,
      );

    } catch (e) {

      logDebug('Get Chats Error', e);

      return [];
    }
  }

  // =============================
  // STREAM CHATS (REALTIME)
  // =============================

  Stream<List<Map<String, dynamic>>>
      streamChats() {

    final user =
        supabase.auth.currentUser;

    if (user == null) {

      return const Stream.empty();
    }

    return supabase
        .from('conversations')
        .stream(primaryKey: ['id'])

        .map((data) async {

      final filtered =
          data.where((conv) {

        return conv['client_id'] ==
                    user.id ||

                conv['lawyer_id'] ==
                    user.id;

      }).toList();

      filtered.sort((a, b) {

        final aTime =
            DateTime.parse(

          a['last_message_time'] ??

              DateTime.now()
                  .toIso8601String(),
        ).toLocal();

        final bTime =
            DateTime.parse(

          b['last_message_time'] ??

              DateTime.now()
                  .toIso8601String(),
        ).toLocal();

        return bTime.compareTo(
          aTime,
        );
      });

      for (var conv in filtered) {

        final clientId =
            conv['client_id']
                .toString();

        final lawyerId =
            conv['lawyer_id']
                .toString();

        final client =
            await supabase
                .from('profiles')
                .select(
                  'name, profile_image',
                )
                .eq(
                  'id',
                  clientId,
                )
                .maybeSingle();

        final lawyer =
            await supabase
                .from('lawyers')
                .select(
                  'name, profile_image',
                )
                .eq(
                  'id',
                  lawyerId,
                )
                .maybeSingle();

        conv['client'] = client;

        conv['lawyer'] = lawyer;

        final unreadCount =
            await getUnreadCount(

          conv['id'].toString(),

          user.id,
        );

        conv['unread_count'] =
            unreadCount;

        final lastMessage =
            await supabase
                .from('messages')
                .select(
                  'is_seen, sender_id',
                )
                .eq(
                  'conversation_id',
                  conv['id'],
                )
                .order(
                  'created_at',
                  ascending: false,
                )
                .limit(1)
                .maybeSingle();

        if (lastMessage != null) {

          conv['is_seen'] =
              lastMessage[
                      'is_seen'] ??
                  false;

          conv['last_sender_id'] =
              lastMessage[
                  'sender_id'];

        } else {

          conv['is_seen'] =
              false;
        }
      }

      return List<
          Map<String,
              dynamic>>.from(
        filtered,
      );

    }).asyncMap(
          (event) async => event,
        );
  }

  // =============================
  // STREAM TOTAL UNREAD COUNT
  // =============================

  Stream<int>
      streamTotalUnreadCount() {

    final user =
        supabase.auth.currentUser;

    if (user == null) {

      return Stream.value(0);
    }

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])

        .map((messages) {

      final unread =
          messages.where((msg) {

        return msg['receiver_id'] ==
                    user.id &&

                msg['sender_id'] !=
                    user.id &&

                msg['is_seen'] ==
                    false;

      }).length;

      return unread;
    });
  }
}