import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';

/// Calendar day without a time, as used for availability keys.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

const _unset = Object();

/// Everything the booking page shows and edits for one lawyer.
@immutable
class BookingState {
  const BookingState({
    required this.availability,
    this.selectedDate,
    this.slots = const AsyncData(<LawyerSlot>[]),
    this.selectedSlot,
    this.meetingType = MeetingType.online,
    this.isSubmitting = false,
  });

  /// Day → `available` or `full` (days without slots are absent).
  final Map<DateTime, String> availability;
  final DateTime? selectedDate;

  /// Free slots on [selectedDate].
  final AsyncValue<List<LawyerSlot>> slots;
  final LawyerSlot? selectedSlot;

  /// One of [MeetingType].
  final String meetingType;
  final bool isSubmitting;

  String? statusOf(DateTime day) => availability[dateOnly(day)];
  bool isAvailable(DateTime day) => statusOf(day) == 'available';
  bool get canContinue => selectedSlot != null && !isSubmitting;

  BookingState copyWith({
    Map<DateTime, String>? availability,
    Object? selectedDate = _unset,
    AsyncValue<List<LawyerSlot>>? slots,
    Object? selectedSlot = _unset,
    String? meetingType,
    bool? isSubmitting,
  }) => BookingState(
    availability: availability ?? this.availability,
    selectedDate: identical(selectedDate, _unset)
        ? this.selectedDate
        : selectedDate as DateTime?,
    slots: slots ?? this.slots,
    selectedSlot: identical(selectedSlot, _unset)
        ? this.selectedSlot
        : selectedSlot as LawyerSlot?,
    meetingType: meetingType ?? this.meetingType,
    isSubmitting: isSubmitting ?? this.isSubmitting,
  );
}

/// Booking form of `/lawyers/:id/book`, keyed by lawyer id.
final bookingProvider = AsyncNotifierProvider.autoDispose
    .family<BookingNotifier, BookingState, String>(BookingNotifier.new);

class BookingNotifier extends AsyncNotifier<BookingState> {
  BookingNotifier(this.lawyerId);

  final String lawyerId;

  static const maxNotesLength = 500;

  AppointmentRepository get _repo => ref.read(appointmentRepositoryProvider);

  @override
  Future<BookingState> build() async {
    final availability = await ref
        .watch(appointmentRepositoryProvider)
        .fetchAvailability(lawyerId);
    return BookingState(availability: availability);
  }

  /// Picks a day and loads its free slots. Days without free slots are
  /// ignored. If another day is picked before the slots arrive, the older
  /// response is dropped.
  Future<void> selectDate(DateTime day) async {
    final current = state.value;
    if (current == null || current.isSubmitting) return;
    final date = dateOnly(day);
    if (!current.isAvailable(date)) return;

    state = AsyncData(
      current.copyWith(
        selectedDate: date,
        slots: const AsyncLoading<List<LawyerSlot>>(),
        selectedSlot: null,
      ),
    );
    final result = await AsyncValue.guard(
      () => _repo.fetchAvailableSlots(lawyerId: lawyerId, date: date),
    );
    if (!ref.mounted) return;
    final latest = state.value;
    if (latest == null || latest.selectedDate != date) return;
    state = AsyncData(latest.copyWith(slots: result));
  }

  void selectSlot(LawyerSlot slot) {
    final current = state.value;
    if (current == null || current.isSubmitting) return;
    state = AsyncData(current.copyWith(selectedSlot: slot));
  }

  void setMeetingType(String type) {
    final current = state.value;
    if (current == null || !MeetingType.values.contains(type)) return;
    state = AsyncData(current.copyWith(meetingType: type));
  }

  /// Message for the notes field, or null when valid.
  static String? validateNotes(String? notes) {
    final length = notes?.trim().length ?? 0;
    return length > maxNotesLength
        ? 'Please keep your note under $maxNotesLength characters.'
        : null;
  }

  /// Books the selected slot. Throws an [AppException] (validation or
  /// server, e.g. "This slot is already booked.") for the UI to show.
  Future<void> submit({String notes = ''}) async {
    final current = state.value;
    if (current == null || current.isSubmitting) return;
    final slot = current.selectedSlot;
    if (slot == null) {
      throw const ValidationException('Please choose a time slot first.');
    }
    final notesError = validateNotes(notes);
    if (notesError != null) throw ValidationException(notesError);

    state = AsyncData(current.copyWith(isSubmitting: true));
    try {
      await _repo.book(
        slotId: slot.id,
        meetingType: current.meetingType,
        notes: notes.trim(),
      );
    } catch (e, st) {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? current).copyWith(isSubmitting: false),
        );
      }
      throw AppException.from(e, st);
    }
    if (!ref.mounted) return;

    // The slot is taken now: drop it and clear the selection.
    final remaining = [
      for (final s in current.slots.value ?? const <LawyerSlot>[])
        if (s.id != slot.id) s,
    ];
    state = AsyncData(
      current.copyWith(
        slots: AsyncData(remaining),
        selectedSlot: null,
        isSubmitting: false,
      ),
    );
  }
}
