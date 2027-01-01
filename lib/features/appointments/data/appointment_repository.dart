import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/core/utils/json_parsing.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';
import 'package:lawlink/features/notifications/data/notify_service.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => AppointmentRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(notifyServiceProvider),
  ),
);

const _log = AppLogger('AppointmentRepository');

/// Booking and appointment lifecycle. Writes go through RPCs so the server
/// validates and locks (see supabase/migrations/*_rpcs.sql).
class AppointmentRepository {
  AppointmentRepository(this._client, this._notify);

  final SupabaseClient _client;
  final NotifyService _notify;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  /// Realtime list of a client's appointments, newest date first.
  Stream<List<Appointment>> watchClientAppointments(String clientId) => _client
      .from('appointments')
      .stream(primaryKey: ['id'])
      .eq('client_id', clientId)
      .order('appointment_date', ascending: false)
      .map(_toAppointments)
      .handleError(_rethrowAsAppException);

  /// Realtime list of a lawyer's appointments, most recently created first.
  /// Client name/photo are denormalised on the row, so no per-row lookups.
  Stream<List<Appointment>> watchLawyerAppointments(String lawyerId) => _client
      .from('appointments')
      .stream(primaryKey: ['id'])
      .eq('lawyer_id', lawyerId)
      .order('created_at', ascending: false)
      .map(_toAppointments)
      .handleError(_rethrowAsAppException);

  /// The appointment, or null when it does not exist or the caller is not
  /// one of its two parties (RLS hides it).
  Future<Appointment?> findAppointment(String id) => _guard(() async {
    final row = await _client
        .from('appointments')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Appointment.fromMap(row);
  });

  Future<Appointment> fetchAppointment(String id) => _guard(() async {
    final row = await _client
        .from('appointments')
        .select()
        .eq('id', id)
        .single();
    return Appointment.fromMap(row);
  });

  /// Unbooked slots of [lawyerId] on [date], sorted by time.
  Future<List<LawyerSlot>> fetchAvailableSlots({
    required String lawyerId,
    required DateTime date,
  }) => _guard(() async {
    final rows = await _client
        .from('lawyer_slots')
        .select()
        .eq('lawyer_id', lawyerId)
        .eq('slot_date', toDateKey(date))
        .eq('is_booked', false)
        .order('slot_time');
    return rows.map(LawyerSlot.fromMap).toList();
  });

  /// Calendar markers: for each day with slots, `available` or `full`.
  Future<Map<DateTime, String>> fetchAvailability(String lawyerId) =>
      _guard(() async {
        final rows = await _client
            .from('lawyer_slots')
            .select('slot_date, is_booked')
            .eq('lawyer_id', lawyerId);

        final total = <DateTime, int>{};
        final booked = <DateTime, int>{};
        for (final row in rows) {
          final d = DateTime.parse(row['slot_date'] as String);
          final day = DateTime(d.year, d.month, d.day);
          total[day] = (total[day] ?? 0) + 1;
          if (row['is_booked'] == true) booked[day] = (booked[day] ?? 0) + 1;
        }
        return {
          for (final day in total.keys)
            day: (booked[day] ?? 0) < total[day]! ? 'available' : 'full',
        };
      });

  // ---------------------------------------------------------------------------
  // Writes (RPCs)
  // ---------------------------------------------------------------------------

  /// Atomically books [slotId] for the signed-in client. Throws an
  /// [AppException] such as "This slot is already booked."
  Future<void> book({
    required String slotId,
    String meetingType = 'online',
    String notes = '',
  }) async {
    final appointmentId = await _guard<dynamic>(
      () async => await _client.rpc(
        'book_appointment',
        params: {
          'p_slot_id': slotId,
          'p_meeting_type': meetingType,
          'p_notes': notes,
        },
      ),
    );
    // In-app notification, push and email are sent server-side.
    unawaited(_notify.appointmentRequested(appointmentId.toString()));
  }

  /// Lawyer decision: `approved`, `rejected`, `completed` or `cancelled`.
  Future<void> setStatus({
    required String appointmentId,
    required String status,
  }) async {
    await _guard<void>(() async {
      await _client.rpc(
        'set_appointment_status',
        params: {'p_appointment_id': appointmentId, 'p_status': status},
      );
    });
    unawaited(_notify.appointmentStatusChanged(appointmentId));
  }

  /// Client withdraws a pending/approved appointment.
  Future<void> cancel(String appointmentId) => _guard<void>(() async {
    await _client.rpc(
      'cancel_appointment',
      params: {'p_appointment_id': appointmentId},
    );
  });

  // ---------------------------------------------------------------------------

  static List<Appointment> _toAppointments(List<Map<String, dynamic>> rows) =>
      rows.map(Appointment.fromMap).toList();

  static Never _rethrowAsAppException(Object e, StackTrace st) =>
      throw AppException.from(e, st);

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      _log.warning('Request failed', e, st);
      throw AppException.from(e, st);
    }
  }
}
