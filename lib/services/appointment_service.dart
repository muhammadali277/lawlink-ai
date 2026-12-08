import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/log.dart';
import '../models/appointment_model.dart';
import 'notify_service.dart';

class AppointmentService {
  final supabase = Supabase.instance.client;
  final NotifyService _notify = NotifyService();

  static const Set<String> _lawyerDecisions = {'approved', 'rejected'};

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
          selectedDate
              .toIso8601String()
              .split('T')[0];

      // GET ALL AVAILABLE SLOTS

      final slots = await supabase
          .from('lawyer_slots')
          .select()
          .eq('lawyer_id', lawyerId)
          .eq('slot_date', formattedDate)
          .eq('is_booked', false)
          .order('slot_time');

      // GET PENDING + APPROVED APPOINTMENTS

      final appointments =
          await supabase
              .from('appointments')
              .select(
                'slot_id, status',
              )
              .eq(
                'lawyer_id',
                lawyerId,
              )
              .eq(
                'appointment_date',
                formattedDate,
              )
              .inFilter(
                'status',
                ['pending', 'approved'],
              );

      final blockedSlotIds =
          appointments
              .map(
                (e) => e['slot_id']
                    .toString(),
              )
              .toList();

      // REMOVE BLOCKED SLOTS

      final availableSlots =
          slots.where((slot) {
        return !blockedSlotIds.contains(
          slot['id'].toString(),
        );
      }).toList();

      return List<
          Map<String,
              dynamic>>.from(
        availableSlots,
      );
    } catch (e) {
      logDebug('Get Available Slots Error', e);

      return [];
    }
  }

  // =========================
  // BOOK SLOT APPOINTMENT
  // =========================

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
      final user =
          supabase.auth.currentUser;

      if (user == null) return;

      // CHECK EXISTING BOOKING

      final existing =
          await supabase
              .from('appointments')
              .select()
              .eq('slot_id', slotId)
              .inFilter(
                'status',
                [
                  'pending',
                  'approved',
                ],
              );

      if (existing.isNotEmpty) {
        throw Exception(
          'This slot is already booked.',
        );
      }

      // GET CLIENT PROFILE

      final profile =
          await supabase
              .from('profiles')
              .select()
              .eq('id', user.id)
              .single();

      // CREATE APPOINTMENT

      final inserted = await supabase
          .from('appointments')
          .insert({
        'client_id': user.id,

        'client_email': user.email,

        'client_name':
            profile['name'],

        'client_profile_image':
            profile['profile_image'],

        'lawyer_id': lawyerId,

        'lawyer_name': lawyerName,

        'lawyer_image':
        (
          await supabase
              .from('profiles')
              .select(
                'profile_image',
              )
              .eq(
                'id',
                lawyerId,
              )
              .single()
        )['profile_image'],
        
        'appointment_date':
            date
                .toIso8601String()
                .split('T')[0],

        'appointment_slot':
            slotTime,

        'slot_time': slotTime,

        'slot_id': slotId,

        'meeting_type':
            meetingType,

        'notes': notes,

        // IMPORTANT
        'status': 'pending',
      })
          .select('id')
          .single();

      // In-app notification, push and emails are sent server-side by the
      // `notify` Edge Function, which derives recipients from the database.
      unawaited(
        _notify.appointmentRequested(inserted['id'].toString()),
      );
    } catch (e, st) {
      logDebug('Booking appointment failed', e, st);
      rethrow;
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
    Future<void> updateAppointmentStatus(
      String appointmentId,
      String? slotId,
      String status,
    ) async {
      if (!_lawyerDecisions.contains(status)) {
        throw ArgumentError.value(status, 'status', 'Unsupported status');
      }

      await supabase
          .from('appointments')
          .update({
            'status': status,
          })
          .eq('id', appointmentId);

      if (slotId != null) {
        await supabase
            .from('lawyer_slots')
            .update({
              'is_booked': status == 'approved',
            })
            .eq('id', slotId);
      }

      // Client in-app notification, push and email are sent server-side.
      unawaited(_notify.appointmentStatusChanged(appointmentId));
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