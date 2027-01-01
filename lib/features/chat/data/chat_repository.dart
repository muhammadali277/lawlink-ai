import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/supabase/realtime_changes.dart';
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

/// Messages per page in a chat thread.
const int kMessagePageSize = 30;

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
  }) => _guard(() async {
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
  Future<List<ConversationSummary>> fetchConversationSummaries() =>
      _guard(() async {
        final rows = await _client
            .from('conversation_summaries')
            .select()
            .order('last_message_time', ascending: false);
        return rows.map(ConversationSummary.fromMap).toList();
      });

  /// One conversation with both parties' display data, or null when it does
  /// not exist or the caller is not part of it (RLS).
  Future<ConversationSummary?> fetchConversationSummary(String id) =>
      _guard(() async {
        final row = await _client
            .from('conversation_summaries')
            .select()
            .eq('id', id)
            .maybeSingle();
        return row == null ? null : ConversationSummary.fromMap(row);
      });

  /// Live chat list. Re-queries the view (debounced) when a conversation
  /// changes or a message addressed to [myId] is inserted / marked seen.
  /// Uses change-only realtime channels, so no table snapshots are
  /// downloaded on each event.
  Stream<List<ConversationSummary>> watchConversationSummaries(String myId) {
    late final StreamController<List<ConversationSummary>> controller;
    RealtimeChannel? channel;
    Timer? debounce;

    Future<void> refresh() async {
      try {
        final summaries = await fetchConversationSummaries();
        if (!controller.isClosed) controller.add(summaries);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    void scheduleRefresh(PostgresChangePayload _) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 150), refresh);
    }

    controller = StreamController<List<ConversationSummary>>(
      onListen: () {
        refresh(); // initial load
        channel = _client
            .channel(
              'conversation-summaries:$myId:${DateTime.now().microsecondsSinceEpoch}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'conversations',
              callback: scheduleRefresh,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'messages',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'receiver_id',
                value: myId,
              ),
              callback: scheduleRefresh,
            )
            .subscribe();
      },
      onCancel: () async {
        debounce?.cancel();
        final c = channel;
        channel = null;
        if (c != null) await _client.removeChannel(c);
        await controller.close();
      },
    );
    return controller.stream;
  }

  // ---------------------------------------------------------------------------
  // Messages
  // ---------------------------------------------------------------------------

  /// One page of messages, returned oldest → newest for display. Pass the
  /// `createdAt` of the oldest message already loaded as [before] to get the
  /// page before it (keyset pagination).
  Future<List<ChatMessage>> fetchMessagesPage(
    String conversationId, {
    DateTime? before,
    int limit = kMessagePageSize,
  }) => _guard(() async {
    var query = _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId);
    if (before != null) {
      query = query.lt('created_at', before.toUtc().toIso8601String());
    }
    final rows = await query.order('created_at', ascending: false).limit(limit);
    return rows.map(ChatMessage.fromMap).toList().reversed.toList();
  });

  /// New / updated messages of a conversation as they happen.
  Stream<RowChange<ChatMessage>> watchMessageChanges(String conversationId) =>
      watchRowChanges(
        _client,
        table: 'messages',
        column: 'conversation_id',
        value: conversationId,
        fromMap: ChatMessage.fromMap,
      );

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

    final inserted = await _guard<Map<String, dynamic>>(
      () async => await _client
          .from('messages')
          .insert({
            'conversation_id': conversationId,
            'sender_id': senderId,
            'receiver_id': receiverId,
            'content': clean,
          })
          .select('id')
          .single(),
    );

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
