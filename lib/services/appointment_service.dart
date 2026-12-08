import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/log.dart';
import '../models/appointment_model.dart';
import 'notify_service.dart';

class AppointmentService {
  final supabase = Supabase.instance.client;
  final NotifyService _notify = NotifyService();

  // =========================
  // CREATE LAWYER SLOT
  // =========================

  Future<void> createSlot({
    required String lawyerId,
    required DateTime date,
    required String time,
  }) async {
    try {
      // CHECK DUPLICATE SLOT

      final existing = await supabase
          .from('lawyer_slots')
          .select()
          .eq('lawyer_id', lawyerId)
          .eq(
            'slot_date',
            date
                .toIso8601String()
                .split('T')[0],
          )
          .eq('slot_time', time);

      if (existing.isNotEmpty) {
        logDebug('Slot already exists');
        return;
      }

      await supabase
          .from('lawyer_slots')
          .insert({
        'lawyer_id': lawyerId,

        // FIXED
        'slot_date':
            date
                .toIso8601String()
                .split('T')[0],

        'slot_time': time,

        'is_booked': false,
      });

      logDebug('Slot created');
    } catch (e) {
      logDebug('Create Slot Error', e);
    }
  }

  // =========================
  // GET AVAILABLE SLOTS
  // =========================

  Future<List<Map<String, dynamic>>>
      getAvailableSlots({
    required String lawyerId,
    required DateTime selectedDate,
  }) async {
    try {
      final formattedDate =
          selectedDate.toIso8601String().split('T')[0];

      // is_booked is maintained server-side and is true while a pending or
      // approved appointment holds the slot.
      final slots = await supabase
          .from('lawyer_slots')
          .select()
          .eq('lawyer_id', lawyerId)
          .eq('slot_date', formattedDate)
          .eq('is_booked', false)
          .order('slot_time');

      return List<Map<String, dynamic>>.from(slots);
    } catch (e) {
      logDebug('Get Available Slots Error', e);
      return [];
    }
  }

  // =========================
  // BOOK SLOT APPOINTMENT
  // =========================

  /// Books a slot atomically via the `book_appointment` RPC. The server locks
  /// the slot, validates the lawyer/slot/client, fills in names and images,
  /// and rejects double bookings. Throws [AppointmentException] with a
  /// user-friendly message on failure.
  ///
  /// lawyerId/lawyerName/slotTime/date are kept for call-site compatibility;
  /// the server derives them from the slot.
  Future<void> bookSlotAppointment({
    required String lawyerId,
    required String lawyerName,
    required String slotId,
    required String slotTime,
    required DateTime date,
    String meetingType = 'online',
    String notes = '',
  }) async {
    try {
      final appointmentId = await supabase.rpc(
        'book_appointment',
        params: {
          'p_slot_id': slotId,
          'p_meeting_type': meetingType,
          'p_notes': notes,
        },
      );

      // In-app notification, push and emails are sent server-side by the
      // `notify` Edge Function, which derives recipients from the database.
      unawaited(_notify.appointmentRequested(appointmentId.toString()));
    } on PostgrestException catch (e, st) {
      logDebug('Booking appointment failed', e, st);
      throw AppointmentException(e.message);
    }
  }

  // =========================
  // GET USER APPOINTMENTS
  // =========================

  Future<List<Appointment>>
      getUserAppointments() async {
    final user =
        supabase.auth.currentUser;

    if (user == null) return [];

    final response =
        await supabase
            .from('appointments')
            .select()
            .eq('client_id', user.id)
            .order(
              'appointment_date',
              ascending: false,
            );

    return (response as List)
        .map(
          (e) =>
              Appointment.fromMap(e),
        )
        .toList();
  }

  // =========================
  // CLIENT REALTIME APPOINTMENTS
  // =========================

  Stream<List<Appointment>>
      streamUserAppointments() {
    final user =
        supabase.auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return supabase
        .from('appointments')
        .stream(primaryKey: ['id'])
        .eq('client_id', user.id)
        .map(
          (data) {
            final appointments =
                data
                    .map(
                      (e) =>
                          Appointment
                              .fromMap(e),
                    )
                    .toList();

            appointments.sort(
              (a, b) {
                final aDate =
                    DateTime.parse(
                  a.date,
                ).toLocal();

                final bDate =
                    DateTime.parse(
                  b.date,
                ).toLocal();

                return bDate.compareTo(
                  aDate,
                );
              },
            );

            return appointments;
          },
        );
  }

  // =========================
  // LAWYER REALTIME APPOINTMENTS
  // =========================

  Stream<List<Map<String, dynamic>>>
      streamLawyerAppointments(
    String lawyerId,
  ) {
    return supabase
        .from('appointments')
        .stream(primaryKey: ['id'])
        .eq('lawyer_id', lawyerId)
        .asyncMap((
          appointments,
        ) async {
          List<
              Map<String,
                  dynamic>> enriched = [];

          for (final appt
              in appointments) {
            final clientId =
                appt['client_id'];

            final clientProfile =
                await supabase
                    .from('profiles')
                    .select(
                      'profile_image',
                    )
                    .eq(
                      'id',
                      clientId,
                    )
                    .maybeSingle();

            enriched.add({
              ...appt,

              'client_profile_image':
                  clientProfile?[
                      'profile_image'],
            });
          }

          enriched.sort((a, b) {
            final aDate =
                DateTime.parse(
              a['appointment_date'],
            ).toLocal();

            final bDate =
                DateTime.parse(
              b['appointment_date'],
            ).toLocal();

            return bDate.compareTo(
              aDate,
            );
          });

          return enriched;
        });
  }

    // =========================
    // UPDATE APPOINTMENT STATUS
    // =========================
    /// Lawyer approves/rejects (or completes/cancels) an appointment via the
    /// `set_appointment_status` RPC, which also frees the slot when needed.
    /// [slotId] is kept for call-site compatibility.
    Future<void> updateAppointmentStatus(
      String appointmentId,
      String? slotId,
      String status,
    ) async {
      try {
        await supabase.rpc(
          'set_appointment_status',
          params: {
            'p_appointment_id': appointmentId,
            'p_status': status,
          },
        );
      } on PostgrestException catch (e, st) {
        logDebug('Updating appointment status failed', e, st);
        throw AppointmentException(e.message);
      }

      // Client in-app notification, push and email are sent server-side.
      unawaited(_notify.appointmentStatusChanged(appointmentId));
    }

    /// Client withdraws their own pending/approved appointment.
    Future<void> cancelAppointment(String appointmentId) async {
      try {
        await supabase.rpc(
          'cancel_appointment',
          params: {'p_appointment_id': appointmentId},
        );
      } on PostgrestException catch (e, st) {
        logDebug('Cancelling appointment failed', e, st);
        throw AppointmentException(e.message);
      }
    }

      // =========================
    // GET LAWYER AVAILABILITY
    // =========================

    Future<Map<DateTime, String>>
        getLawyerAvailabilityDates(
      String lawyerId,
    ) async {
      try {
        final slots = await supabase
            .from('lawyer_slots')
            .select()
            .eq('lawyer_id', lawyerId);

        final Map<DateTime, List<dynamic>>
            grouped = {};

        // GROUP SLOTS BY DATE

        for (final slot in slots) {
          final date = DateTime.parse(
            slot['slot_date'],
          ).toLocal();

          final normalized =
              DateTime(
            date.year,
            date.month,
            date.day,
          );

          grouped.putIfAbsent(
            normalized,
            () => [],
          );

          grouped[normalized]!.add(slot);
        }

        final Map<DateTime, String>
            availability = {};

        // CHECK STATUS

        grouped.forEach(
          (date, slotList) {
            final total =
                slotList.length;

            final booked =
                slotList
                    .where(
                      (slot) =>
                          slot['is_booked'] ==
                          true,
                    )
                    .length;

            if (booked < total) {
              availability[date] =
                  'available';
            } else {
              availability[date] =
                  'full';
            }
          },
        );

        return availability;
      } catch (e) {
        logDebug('Get Availability Error', e);

        return {};
      }
    }
}

/// User-facing error from an appointment operation (message is safe to show).
class AppointmentException implements Exception {
  AppointmentException(this.message);

  final String message;

  @override
  String toString() => message;
}
