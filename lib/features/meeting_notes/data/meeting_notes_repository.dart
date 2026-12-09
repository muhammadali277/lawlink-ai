import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/features/meeting_notes/domain/meeting_note.dart';

final meetingNotesRepositoryProvider = Provider<MeetingNotesRepository>(
  (ref) => MeetingNotesRepository(ref.watch(supabaseClientProvider)),
);

/// Lawyer's notes per appointment. Clients only ever receive the shared
/// fields via the `get_shared_meeting_note` RPC — never `private_notes`.
class MeetingNotesRepository {
  MeetingNotesRepository(this._client);

  final SupabaseClient _client;

  /// Full note including private notes (lawyer only; RLS enforced).
  Future<MeetingNote?> fetchNote(String appointmentId) => _guard(() async {
    final row = await _client
        .from('meeting_notes')
        .select()
        .eq('appointment_id', appointmentId)
        .maybeSingle();
    return row == null ? null : MeetingNote.fromMap(row);
  });

  /// Client-safe view of the note.
  Future<MeetingNote?> fetchSharedNote(String appointmentId) => _guard(
    () async {
      final rows =
          await _client.rpc(
                'get_shared_meeting_note',
                params: {'p_appointment_id': appointmentId},
              )
              as List<dynamic>;
      if (rows.isEmpty) return null;
      return MeetingNote.fromMap(Map<String, dynamic>.from(rows.first as Map));
    },
  );

  /// Creates or updates the note for its appointment (one per appointment).
  Future<void> saveNote(MeetingNote note) => _guard(() async {
    await _client
        .from('meeting_notes')
        .upsert(note.toMap(), onConflict: 'appointment_id');
  });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      throw AppException.from(e, st);
    }
  }
}
