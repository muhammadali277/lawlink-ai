/// Typed row of `public.lawyer_slots`, optionally enriched with the name of
/// the client currently holding it.
class LawyerSlot {
  const LawyerSlot({
    required this.id,
    required this.lawyerId,
    required this.slotDate,
    required this.slotTime,
    required this.isBooked,
    this.bookedClientName,
  });

  final String id;
  final String lawyerId;

  /// `YYYY-MM-DD`.
  final String slotDate;

  /// e.g. `10:00 AM`.
  final String slotTime;

  /// True while a pending or approved appointment holds the slot.
  final bool isBooked;
  final String? bookedClientName;

  DateTime get date => DateTime.parse(slotDate);

  bool get isExpired {
    final now = DateTime.now();
    return date.isBefore(DateTime(now.year, now.month, now.day));
  }

  LawyerSlot copyWith({String? bookedClientName}) => LawyerSlot(
        id: id,
        lawyerId: lawyerId,
        slotDate: slotDate,
        slotTime: slotTime,
        isBooked: isBooked,
        bookedClientName: bookedClientName ?? this.bookedClientName,
      );

  factory LawyerSlot.fromMap(Map<String, dynamic> map) => LawyerSlot(
        id: map['id'] as String,
        lawyerId: map['lawyer_id'] as String,
        slotDate: map['slot_date'] as String,
        slotTime: (map['slot_time'] as String?) ?? '',
        isBooked: (map['is_booked'] as bool?) ?? false,
      );
}
