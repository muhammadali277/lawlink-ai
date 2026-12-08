import 'package:supabase_flutter/supabase_flutter.dart';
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
}