import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/data/slot_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';

/// Signed-in client's appointments (realtime, newest date first).
final clientAppointmentsProvider = StreamProvider<List<Appointment>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(appointmentRepositoryProvider)
      .watchClientAppointments(userId);
});

/// Signed-in lawyer's appointments (realtime, most recently created first).
final lawyerAppointmentsProvider = StreamProvider<List<Appointment>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(appointmentRepositoryProvider)
      .watchLawyerAppointments(userId);
});

/// Signed-in lawyer's slots, annotated with who booked them.
final mySlotsProvider = StreamProvider<List<LawyerSlot>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(slotRepositoryProvider).watchSlots(userId);
});

/// One appointment by id (`/appointments/:id/notes`); null when missing or
/// not visible to the signed-in user.
final appointmentByIdProvider = FutureProvider.autoDispose
    .family<Appointment?, String>(
      (ref, id) => ref.watch(appointmentRepositoryProvider).findAppointment(id),
    );

/// Status counts of the signed-in lawyer's appointments. Computed once per
/// data change instead of on every rebuild of every widget that shows them.
final lawyerAppointmentCountsProvider = Provider<AppointmentCounts>((ref) {
  final list =
      ref.watch(lawyerAppointmentsProvider).value ?? const <Appointment>[];
  return AppointmentCounts.of(list);
});

/// The lawyer's approved appointments happening today (dashboard agenda).
final todayApprovedAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final list =
      ref.watch(lawyerAppointmentsProvider).value ?? const <Appointment>[];
  final today = DateTime.now();
  return [
    for (final a in list)
      if (a.isApproved && a.isOn(today)) a,
  ];
});

class AppointmentCounts {
  const AppointmentCounts({
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
  });

  factory AppointmentCounts.of(List<Appointment> list) {
    var pending = 0, approved = 0, rejected = 0;
    for (final a in list) {
      switch (a.status) {
        case AppointmentStatus.pending:
          pending++;
        case AppointmentStatus.approved:
          approved++;
        case AppointmentStatus.rejected:
          rejected++;
      }
    }
    return AppointmentCounts(
      total: list.length,
      pending: pending,
      approved: approved,
      rejected: rejected,
    );
  }

  final int total;
  final int pending;
  final int approved;
  final int rejected;

  @override
  bool operator ==(Object other) =>
      other is AppointmentCounts &&
      other.total == total &&
      other.pending == pending &&
      other.approved == approved &&
      other.rejected == rejected;

  @override
  int get hashCode => Object.hash(total, pending, approved, rejected);
}
