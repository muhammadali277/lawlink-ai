class MeetingNote {
  final String id;
  final String appointmentId;
  final String lawyerId;
  final String clientId;
  final String? caseSummary;
  final String? meetingDiscussion;
  final String? documentsRequired;
  final DateTime? nextHearing;
  final String? privateNotes;
  final DateTime? updatedAt;

  MeetingNote({
    required this.id,
    required this.appointmentId,
    required this.lawyerId,
    required this.clientId,
    this.caseSummary,
    this.meetingDiscussion,
    this.documentsRequired,
    this.nextHearing,
    this.privateNotes,
    this.updatedAt,
  });

  factory MeetingNote.fromMap(Map<String, dynamic> map) {
    return MeetingNote(
      id: map['id'],
      appointmentId: map['appointment_id'],
      lawyerId: map['lawyer_id'],
      clientId: map['client_id'],
      caseSummary: map['case_summary'],
      meetingDiscussion: map['meeting_discussion'],
      documentsRequired: map['documents_required'],
      nextHearing: map['next_hearing'] != null
          ? DateTime.parse(map['next_hearing'])
          : null,
      privateNotes: map['private_notes'],
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appointment_id': appointmentId,
      'lawyer_id': lawyerId,
      'client_id': clientId,
      'case_summary': caseSummary,
      'meeting_discussion': meetingDiscussion,
      'documents_required': documentsRequired,
      'next_hearing': nextHearing?.toIso8601String().split('T')[0],
      'private_notes': privateNotes,
    };
  }
}
