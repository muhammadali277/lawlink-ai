import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';

void main() {
  group('Appointment.fromMap', () {
    test('parses a full row', () {
      final a = Appointment.fromMap({
        'id': 'a1',
        'client_id': 'c1',
        'lawyer_id': 'l1',
        'slot_id': 's1',
        'appointment_date': '2026-12-10',
        'slot_time': '10:00 AM',
        'meeting_type': 'office',
        'notes': 'Bring documents',
        'status': 'approved',
        'client_name': 'Sara',
        'client_profile_image': 'https://img/c.png',
        'lawyer_name': 'Adv. Khan',
        'lawyer_image': null,
        'created_at': '2026-12-01T09:00:00+00:00',
      });

      expect(a.slotId, 's1');
      expect(a.meetingType, 'office');
      expect(a.isApproved, isTrue);
      expect(a.hasNotes, isTrue);
      expect(a.clientProfileImage, 'https://img/c.png');
      expect(a.lawyerImage, isNull);
      expect(a.isOn(DateTime(2026, 12, 10, 18)), isTrue);
      expect(a.isOn(DateTime(2026, 12, 11)), isFalse);
    });

    test('applies safe defaults for missing/blank optional fields', () {
      final a = Appointment.fromMap({
        'id': 'a1',
        'client_id': 'c1',
        'lawyer_id': 'l1',
        'appointment_date': '2026-12-10',
        'client_name': '   ',
      });

      expect(a.status, AppointmentStatus.pending);
      expect(a.meetingType, 'online');
      expect(a.notes, '');
      expect(a.hasNotes, isFalse);
      expect(a.clientName, 'Client');
      expect(a.lawyerName, 'Lawyer');
      expect(a.slotTime, '');
    });
  });

  group('LawyerSlot', () {
    Map<String, dynamic> row(String date, {bool booked = false}) => {
          'id': 's1',
          'lawyer_id': 'l1',
          'slot_date': date,
          'slot_time': '11:00 AM',
          'is_booked': booked,
        };

    test('isExpired is true only for days before today', () {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      String key(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      expect(LawyerSlot.fromMap(row(key(yesterday))).isExpired, isTrue);
      expect(LawyerSlot.fromMap(row(key(today))).isExpired, isFalse);
    });

    test('copyWith adds the booked client name and keeps the rest', () {
      final slot = LawyerSlot.fromMap(row('2026-12-10', booked: true));
      final named = slot.copyWith(bookedClientName: 'Sara');

      expect(named.bookedClientName, 'Sara');
      expect(named.isBooked, isTrue);
      expect(named.slotTime, '11:00 AM');
      expect(slot.bookedClientName, isNull);
    });
  });
}
