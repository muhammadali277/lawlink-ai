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
  return ref.watch(appointmentRepositoryProvider).watchClientAppointments(userId);
});

/// Signed-in lawyer's appointments (realtime, most recently created first).
final lawyerAppointmentsProvider = StreamProvider<List<Appointment>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(appointmentRepositoryProvider).watchLawyerAppointments(userId);
});

/// Signed-in lawyer's slots, annotated with who booked them.
final mySlotsProvider = StreamProvider<List<LawyerSlot>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(slotRepositoryProvider).watchSlots(userId);
});
