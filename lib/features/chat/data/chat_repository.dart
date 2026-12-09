import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';
import 'package:lawlink/features/notifications/data/notify_service.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(notifyServiceProvider),
  ),
);

const _log = AppLogger('ChatRepository');

/// 1:1 client ↔ lawyer messaging.
class ChatRepository {
  ChatRepository(this._client, this._notify);

  final SupabaseClient _client;
  final NotifyService _notify;

  // ---------------------------------------------------------------------------
  // Conversations
  // ---------------------------------------------------------------------------

  /// Returns the existing conversation between the two users or creates one
  /// (RLS decides whether the caller may start it).
  Future<String> getOrCreateConversation({
    required String clientId,
    required String lawyerId,
  }) =>
      _guard(() async {
        final existing = await _client
            .from('conversations')
            .select('id')
            .eq('client_id', clientId)
            .eq('lawyer_id', lawyerId)
            .maybeSingle();
        if (existing != null) return existing['id'] as String;

        final created = await _client
            .from('conversations')
            .insert({'client_id': clientId, 'lawyer_id': lawyerId})
            .select('id')
            .single();
        return created['id'] as String;
      });

  /// The chat list in ONE query via the `conversation_summaries` view
  /// (names, avatars, unread counts and last-message state included).
  Future<List<ConversationSummary>> fetchConversationSummaries() => _guard(() async {
        final rows = await _client
            .from('conversation_summaries')
            .select()
            .order('last_message_time', ascending: false);
        return rows.map(ConversationSummary.fromMap).toList();
      });

  /// Live chat list. Re-queries the view (debounced) whenever a conversation
  /// changes or a message addressed to [myId] arrives / is marked seen.
  Stream<List<ConversationSummary>> watchConversationSummaries(String myId) {
    late final StreamController<List<ConversationSummary>> controller;
    final subscriptions = <StreamSubscription<dynamic>>[];
    Timer? debounce;

    Future<void> refresh() async {
      try {
        final summaries = await fetchConversationSummaries();
        if (!controller.isClosed) controller.add(summaries);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    void scheduleRefresh([Object? _]) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 150), refresh);
    }

    void onError(Object e, StackTrace st) {
      if (!controller.isClosed) controller.addError(AppException.from(e, st), st);
    }

    controller = StreamController<List<ConversationSummary>>(
      onListen: () {
        subscriptions
          ..add(_client
              .from('conversations')
              .stream(primaryKey: ['id'])
              .listen(scheduleRefresh, onError: onError))
          ..add(_client
              .from('messages')
              .stream(primaryKey: ['id'])
              .eq('receiver_id', myId)
              .listen(scheduleRefresh, onError: onError));
      },
      onCancel: () async {
        debounce?.cancel();
        for (final s in subscriptions) {
          await s.cancel();
        }
        subscriptions.clear();
      },
    );
    return controller.stream;
  }

  // ---------------------------------------------------------------------------
  // Messages
  // ---------------------------------------------------------------------------

  /// Realtime messages of a conversation, oldest first.
  Stream<List<ChatMessage>> watchMessages(String conversationId) => _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      .order('created_at', ascending: true)
      .map((rows) => rows.map(ChatMessage.fromMap).toList())
      .handleError((Object e, StackTrace st) => throw AppException.from(e, st));

  /// Total unread messages addressed to [myId] (badge on the Chats tab).
  Stream<int> watchUnreadCount(String myId) => _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('receiver_id', myId)
      .map((rows) => rows.where((m) => m['is_seen'] == false).length)
      .handleError((Object e, StackTrace st) => throw AppException.from(e, st));

  /// Sends a message. The conversation preview is updated by a DB trigger and
  /// the push notification is sent server-side.
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final inserted = await _guard<Map<String, dynamic>>(() async => await _client
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'sender_id': senderId,
          'receiver_id': receiverId,
          'content': clean,
        })
        .select('id')
        .single());

    unawaited(_notify.chatMessage(inserted['id'] as String));
  }

  /// Marks every message the caller received in this conversation as seen.
  /// Best-effort: failures are logged, never shown.
  Future<void> markConversationSeen({
    required String conversationId,
    required String myId,
  }) async {
    try {
      await _client
          .from('messages')
          .update({'is_seen': true})
          .eq('conversation_id', conversationId)
          .eq('receiver_id', myId)
          .eq('is_seen', false);
    } catch (e, st) {
      _log.warning('Marking messages seen failed', e, st);
    }
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      _log.warning('Request failed', e, st);
      throw AppException.from(e, st);
    }
  }
}
