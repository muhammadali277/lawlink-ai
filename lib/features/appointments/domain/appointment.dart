import 'package:lawlink/core/utils/json_parsing.dart';

/// Values of `appointments.status` (enforced by a DB check constraint).
abstract final class AppointmentStatus {
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
  static const cancelled = 'cancelled';
  static const completed = 'completed';
}

/// Values of `appointments.meeting_type`.
abstract final class MeetingType {
  static const online = 'online';
  static const office = 'office';

  static const values = [online, office];
}

/// Typed row of `public.appointments`.
///
/// Name/image fields are display copies maintained server-side by the
/// booking RPC and the `profiles_propagate_changes` trigger.
class Appointment {
  const Appointment({
    required this.id,
    required this.clientId,
    required this.lawyerId,
    required this.appointmentDate,
    required this.slotTime,
    required this.meetingType,
    required this.notes,
    required this.status,
    required this.clientName,
    required this.lawyerName,
    required this.createdAt,
    this.slotId,
    this.clientProfileImage,
    this.lawyerImage,
  });

  final String id;
  final String clientId;
  final String lawyerId;
  final String? slotId;

  /// Calendar date as stored in Postgres: `YYYY-MM-DD`.
  final String appointmentDate;
  final String slotTime;

  /// `online` or `office`.
  final String meetingType;
  final String notes;

  /// One of [AppointmentStatus].
  final String status;
  final String clientName;
  final String? clientProfileImage;
  final String lawyerName;
  final String? lawyerImage;
  final DateTime createdAt;

  DateTime get date => DateTime.tryParse(appointmentDate) ?? createdAt;

  bool get hasNotes => notes.trim().isNotEmpty;

  bool get isApproved => status == AppointmentStatus.approved;

  bool isOn(DateTime day) {
    final d = date;
    return d.year == day.year && d.month == day.month && d.day == day.day;
  }

  factory Appointment.fromMap(Map<String, dynamic> map) => Appointment(
    id: map['id'] as String,
    clientId: map['client_id'] as String,
    lawyerId: map['lawyer_id'] as String,
    slotId: map['slot_id'] as String?,
    appointmentDate: (map['appointment_date'] as String?) ?? '',
    slotTime: (map['slot_time'] as String?) ?? '',
    meetingType: (map['meeting_type'] as String?) ?? 'online',
    notes: (map['notes'] as String?) ?? '',
    status: (map['status'] as String?) ?? AppointmentStatus.pending,
    clientName: nonEmptyString(map['client_name']) ?? 'Client',
    clientProfileImage: nonEmptyString(map['client_profile_image']),
    lawyerName: nonEmptyString(map['lawyer_name']) ?? 'Lawyer',
    lawyerImage: nonEmptyString(map['lawyer_image']),
    createdAt: parseDateTimeOr(map['created_at']),
  );
}
