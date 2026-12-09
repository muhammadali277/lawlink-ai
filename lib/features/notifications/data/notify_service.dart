import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lawlink/core/logging/app_logger.dart';

const _log = AppLogger('NotifyService');


/// Thin client for the `notify` Edge Function.
///
/// The client only says *what happened* ("appointment X was requested").
/// The server verifies the caller is allowed to announce that event, looks up
/// the real recipients, and sends the in-app notification, push and email.
/// Clients can no longer choose recipients, titles, bodies or email HTML.
///
/// Every call is best-effort: a notification failure must never make a
/// booking or a chat message look like it failed.
class NotifyService {
  NotifyService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> appointmentRequested(String appointmentId) =>
      _send({'event': 'appointment.requested', 'appointment_id': appointmentId});

  Future<void> appointmentStatusChanged(String appointmentId) => _send(
        {'event': 'appointment.status_changed', 'appointment_id': appointmentId},
      );

  Future<void> chatMessage(String messageId) =>
      _send({'event': 'chat.message', 'message_id': messageId});

  Future<void> _send(Map<String, dynamic> body) async {
    try {
      await _client.functions.invoke('notify', body: body);
    } catch (e, st) {
      _log.warning('notify(${body['event']}) failed', e, st);
    }
  }
}
