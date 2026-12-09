import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/core/supabase/supabase_providers.dart';
import 'package:lawlink/core/utils/json_parsing.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';

final slotRepositoryProvider = Provider<SlotRepository>(
  (ref) => SlotRepository(ref.watch(supabaseClientProvider)),
);

const _log = AppLogger('SlotRepository');

/// A lawyer's own availability slots.
class SlotRepository {
  SlotRepository(this._client);

  final SupabaseClient _client;

  /// Realtime slots of [lawyerId], each annotated with the client currently
  /// holding it. Two queries per change in total (slots + live bookings),
  /// instead of one query per slot.
  Stream<List<LawyerSlot>> watchSlots(String lawyerId) => _client
      .from('lawyer_slots')
      .stream(primaryKey: ['id'])
      .eq('lawyer_id', lawyerId)
      .order('slot_date', ascending: true)
      .asyncMap((rows) async {
        final slots = rows.map(LawyerSlot.fromMap).toList();
        if (!slots.any((s) => s.isBooked)) return slots;

        final bookings = await _client
            .from('appointments')
            .select('slot_id, client_name')
            .eq('lawyer_id', lawyerId)
            .inFilter('status', [
              AppointmentStatus.pending,
              AppointmentStatus.approved,
            ]);
        final clientBySlot = {
          for (final b in bookings)
            if (b['slot_id'] != null)
              b['slot_id'] as String: b['client_name'] as String?,
        };
        return [
          for (final slot in slots)
            slot.copyWith(bookedClientName: clientBySlot[slot.id]),
        ];
      })
      .handleError((Object e, StackTrace st) => throw AppException.from(e, st));

  /// `"YYYY-MM-DD|<time>"` keys of slots that already exist in the range,
  /// used to skip duplicates when bulk-creating.
  Future<Set<String>> existingSlotKeys({
    required String lawyerId,
    required DateTime start,
    required DateTime end,
  }) => _guard(() async {
    final rows = await _client
        .from('lawyer_slots')
        .select('slot_date, slot_time')
        .eq('lawyer_id', lawyerId)
        .gte('slot_date', toDateKey(start))
        .lte('slot_date', toDateKey(end));
    return {
      for (final r in rows)
        slotKey(r['slot_date'] as String, r['slot_time'] as String),
    };
  });

  static String slotKey(String dateKey, String time) => '$dateKey|$time';

  /// Creates all given slots in one request. Duplicates (same lawyer, date
  /// and time) are ignored by the unique constraint. Returns how many rows
  /// were actually inserted.
  Future<int> createSlots({
    required String lawyerId,
    required List<({DateTime date, String time})> slots,
  }) => _guard(() async {
    if (slots.isEmpty) return 0;
    final inserted = await _client
        .from('lawyer_slots')
        .upsert(
          [
            for (final s in slots)
              {
                'lawyer_id': lawyerId,
                'slot_date': toDateKey(s.date),
                'slot_time': s.time,
              },
          ],
          onConflict: 'lawyer_id,slot_date,slot_time',
          ignoreDuplicates: true,
        )
        .select('id');
    return inserted.length;
  });

  /// Deletes an unbooked slot. Booked slots are protected by RLS, which
  /// silently matches zero rows — surfaced here as a clear error.
  Future<void> deleteSlot(String slotId) => _guard(() async {
    final deleted = await _client
        .from('lawyer_slots')
        .delete()
        .eq('id', slotId)
        .select('id');
    if (deleted.isEmpty) {
      throw const BusinessRuleException('Booked slots cannot be deleted.');
    }
  });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e, st) {
      _log.warning('Request failed', e, st);
      throw AppException.from(e, st);
    }
  }
}
