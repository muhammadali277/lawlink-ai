import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';

enum RowChangeType { insert, update, delete }

/// A single realtime change to a table row, already mapped to a model.
class RowChange<T> {
  const RowChange.insert(T this.record)
    : type = RowChangeType.insert,
      deletedId = null;

  const RowChange.update(T this.record)
    : type = RowChangeType.update,
      deletedId = null;

  const RowChange.delete(this.deletedId)
    : type = RowChangeType.delete,
      record = null;

  final RowChangeType type;
  final T? record;
  final String? deletedId;
}

/// Realtime *changes only* (no initial snapshot) for rows where
/// `column = value`. Unlike `.stream()`, this does not re-download the whole
/// result set on every change, which is what makes paginated lists cheap.
/// The channel is opened on first listen and removed on cancel. RLS applies.
Stream<RowChange<T>> watchRowChanges<T>(
  SupabaseClient client, {
  required String table,
  required String column,
  required String value,
  required T Function(Map<String, dynamic> row) fromMap,
}) {
  late final StreamController<RowChange<T>> controller;
  RealtimeChannel? channel;

  void emit(RowChange<T> Function() build) {
    if (controller.isClosed) return;
    try {
      controller.add(build());
    } catch (e, st) {
      controller.addError(AppException.from(e, st), st);
    }
  }

  controller = StreamController<RowChange<T>>(
    onListen: () {
      channel = client
          .channel(
            '$table:$column=$value:${DateTime.now().microsecondsSinceEpoch}',
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: column,
              value: value,
            ),
            callback: (payload) {
              switch (payload.eventType) {
                case PostgresChangeEvent.insert:
                  emit(() => RowChange.insert(fromMap(payload.newRecord)));
                case PostgresChangeEvent.update:
                  emit(() => RowChange.update(fromMap(payload.newRecord)));
                case PostgresChangeEvent.delete:
                  emit(
                    () => RowChange.delete(payload.oldRecord['id']?.toString()),
                  );
                case PostgresChangeEvent.all:
                  break; // never delivered as a concrete event
              }
            },
          )
          .subscribe();
    },
    // Single-subscription stream: once the listener cancels, nothing can
    // listen again, so the controller is closed along with the channel.
    onCancel: () async {
      final c = channel;
      channel = null;
      if (c != null) await client.removeChannel(c);
      await controller.close();
    },
  );
  return controller.stream;
}
