import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/log.dart';
import '../models/meeting_note_model.dart';

class MeetingNotesService {
  final supabase = Supabase.instance.client;

  // ==========================
  // SAVE OR UPDATE NOTE
  // ==========================

  Future<void> saveMeetingNote(MeetingNote note) async {
    try {
      final existing = await supabase
          .from('meeting_notes')
          .select('id')
          .eq('appointment_id', note.appointmentId)
          .maybeSingle();

      final data = {
        'appointment_id': note.appointmentId,
        'lawyer_id': note.lawyerId,
        'client_id': note.clientId,
        'case_summary': note.caseSummary,
        'meeting_discussion': note.meetingDiscussion,
        'documents_required': note.documentsRequired,
        'next_hearing':
            note.nextHearing?.toIso8601String().split('T')[0],
        'private_notes': note.privateNotes,
      };

      if (existing == null) {
        await supabase
            .from('meeting_notes')
            .insert(data);

        print("MEETING NOTE CREATED");
      } else {
        await supabase
            .from('meeting_notes')
            .update({
              ...data,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', existing['id']);

        print("MEETING NOTE UPDATED");
      }
    } catch (e) {
      print("SAVE MEETING NOTE ERROR: $e");
      rethrow;
    }
  }

  // ==========================
  // GET NOTE
  // ==========================

  Future<MeetingNote?> getMeetingNote(
      String appointmentId) async {
    try {
      final response = await supabase
          .from('meeting_notes')
          .select()
          .eq('appointment_id', appointmentId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return MeetingNote.fromMap(response);
    } catch (e) {
      print("GET MEETING NOTE ERROR: $e");
      return null;
    }
  }

  // ==========================
  // GET SHARED NOTE (CLIENT VIEW)
  // ==========================

  /// What the client may see: everything except `private_notes`, which the
  /// database never returns to clients.
  Future<MeetingNote?> getSharedMeetingNote(String appointmentId) async {
    try {
      final rows = await supabase.rpc(
        'get_shared_meeting_note',
        params: {'p_appointment_id': appointmentId},
      ) as List<dynamic>;

      if (rows.isEmpty) return null;
      return MeetingNote.fromMap(Map<String, dynamic>.from(rows.first as Map));
    } catch (e) {
      logDebug('Get shared meeting note failed', e);
      return null;
    }
  }
}
