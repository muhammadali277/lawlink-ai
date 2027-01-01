import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/booking_providers.dart';

import '../support/fakes.dart';

void main() {
  final day1 = DateTime(2030, 1, 10);
  final day2 = DateTime(2030, 1, 11);
  final fullDay = DateTime(2030, 1, 12);

  late FakeAppointmentRepository repo;
  late ProviderContainer container;

  BookingNotifier notifier() =>
      container.read(bookingProvider(lawyerId).notifier);
  BookingState state() => container.read(bookingProvider(lawyerId)).value!;

  setUp(() async {
    repo = FakeAppointmentRepository(
      availability: {day1: 'available', day2: 'available', fullDay: 'full'},
      slotsByDay: {
        day1: [slot('s1', '10:00 AM'), slot('s2', '11:00 AM')],
        day2: [slot('s3', '02:00 PM')],
      },
    );
    container = ProviderContainer(
      overrides: [appointmentRepositoryProvider.overrideWithValue(repo)],
    );
    container.listen(bookingProvider(lawyerId), (_, __) {});
    await container.read(bookingProvider(lawyerId).future);
  });
  tearDown(() => container.dispose());

  test('loads availability and starts with nothing selected', () {
    final s = state();
    expect(s.isAvailable(day1), isTrue);
    expect(s.statusOf(fullDay), 'full');
    expect(s.selectedDate, isNull);
    expect(s.canContinue, isFalse);
    expect(s.meetingType, MeetingType.online);
  });

  test('selecting an available day loads its slots', () async {
    // A time of day is ignored: availability is per calendar day.
    await notifier().selectDate(day1.add(const Duration(hours: 15)));
    expect(state().selectedDate, day1);
    expect(state().slots.value!.map((s) => s.id), ['s1', 's2']);
  });

  test('fully booked and unknown days cannot be selected', () async {
    await notifier().selectDate(fullDay);
    await notifier().selectDate(DateTime(2030, 2, 1));
    expect(state().selectedDate, isNull);
  });

  test(
    'a slower response for an older day never overwrites a newer day',
    () async {
      repo.slotGate = {day1: Completer<void>(), day2: Completer<void>()};
      final first = notifier().selectDate(day1);
      final second = notifier().selectDate(day2);
      repo.slotGate![day2]!.complete();
      await second;
      repo.slotGate![day1]!.complete(); // day 1 answers last
      await first;

      expect(state().selectedDate, day2);
      expect(state().slots.value!.map((s) => s.id), ['s3']);
    },
  );

  test('changing the day clears the selected slot', () async {
    await notifier().selectDate(day1);
    notifier().selectSlot(state().slots.value!.first);
    expect(state().canContinue, isTrue);
    await notifier().selectDate(day2);
    expect(state().selectedSlot, isNull);
  });

  test('only known meeting types are accepted', () {
    notifier().setMeetingType(MeetingType.office);
    expect(state().meetingType, MeetingType.office);
    notifier().setMeetingType('teleport');
    expect(state().meetingType, MeetingType.office);
  });

  group('submit', () {
    test('requires a slot', () async {
      await expectLater(
        notifier().submit(),
        throwsA(isA<ValidationException>()),
      );
      expect(repo.bookings, isEmpty);
    });

    test('rejects notes over the limit without calling the server', () async {
      await notifier().selectDate(day1);
      notifier().selectSlot(state().slots.value!.first);
      final long = 'x' * (BookingNotifier.maxNotesLength + 1);
      expect(BookingNotifier.validateNotes(long), isNotNull);
      await expectLater(
        notifier().submit(notes: long),
        throwsA(isA<ValidationException>()),
      );
      expect(repo.bookings, isEmpty);
    });

    test('books the slot with the chosen type and trimmed notes', () async {
      await notifier().selectDate(day1);
      notifier()
        ..selectSlot(state().slots.value!.first)
        ..setMeetingType(MeetingType.office);
      await notifier().submit(notes: '  Property dispute  ');

      expect(repo.bookings.single.slotId, 's1');
      expect(repo.bookings.single.meetingType, MeetingType.office);
      expect(repo.bookings.single.notes, 'Property dispute');
      // The booked slot disappears and the selection is cleared.
      expect(state().slots.value!.map((s) => s.id), ['s2']);
      expect(state().selectedSlot, isNull);
      expect(state().isSubmitting, isFalse);
    });

    test('server errors surface as AppException and unlock the form', () async {
      repo.bookError = const BusinessRuleException(
        'This slot is already booked.',
      );
      await notifier().selectDate(day1);
      notifier().selectSlot(state().slots.value!.first);

      await expectLater(
        notifier().submit(),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            'This slot is already booked.',
          ),
        ),
      );
      expect(state().isSubmitting, isFalse);
      expect(state().selectedSlot, isNotNull); // user can pick another
    });
  });
}
