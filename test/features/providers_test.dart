import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/notifications/data/notify_service.dart';

/// A client that is never used for network calls; it only satisfies the
/// repository constructors.
final _unusedClient = SupabaseClient(
  'http://localhost:54321',
  'test-anon-key',
  authOptions: const AuthClientOptions(autoRefreshToken: false),
);

class _FakeAppointmentRepository extends AppointmentRepository {
  _FakeAppointmentRepository(this._items)
    : super(_unusedClient, NotifyService(_unusedClient));

  final List<Appointment> _items;
  final watchedClientIds = <String>[];

  @override
  Stream<List<Appointment>> watchClientAppointments(String clientId) {
    watchedClientIds.add(clientId);
    return Stream.value(_items);
  }
}

Appointment _appointment(String id) => Appointment.fromMap({
  'id': id,
  'client_id': 'client-1',
  'lawyer_id': 'lawyer-1',
  'appointment_date': '2026-12-10',
});

void main() {
  group('clientAppointmentsProvider', () {
    test(
      'streams the signed-in client\'s appointments from the repository',
      () async {
        final repo = _FakeAppointmentRepository([
          _appointment('a1'),
          _appointment('a2'),
        ]);
        final container = ProviderContainer(
          overrides: [
            currentUserIdProvider.overrideWithValue('client-1'),
            appointmentRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);
        container.listen(clientAppointmentsProvider, (_, __) {});

        final list = await container.read(clientAppointmentsProvider.future);

        expect(list.map((a) => a.id), ['a1', 'a2']);
        expect(repo.watchedClientIds, ['client-1']);
      },
    );

    test('is empty and never queries when signed out', () async {
      final repo = _FakeAppointmentRepository([_appointment('a1')]);
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          appointmentRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      container.listen(clientAppointmentsProvider, (_, __) {});

      final list = await container.read(clientAppointmentsProvider.future);

      expect(list, isEmpty);
      expect(repo.watchedClientIds, isEmpty);
    });
  });
}
