import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/utils/json_parsing.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';
import 'package:lawlink/features/chat/presentation/providers/chat_providers.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_filters.dart';

Appointment _appt(String id, String status, DateTime date) =>
    Appointment.fromMap({
      'id': id,
      'client_id': 'c',
      'lawyer_id': 'l',
      'status': status,
      'appointment_date': toDateKey(date),
    });

ConversationSummary _conv(String id, int unread) =>
    ConversationSummary.fromMap({
      'id': id,
      'client_id': 'c',
      'lawyer_id': 'l',
      'last_message_time': '2026-12-09T10:00:00Z',
      'unread_count': unread,
    });

void main() {
  test(
    'appointment counts and today\'s agenda are derived once from the stream',
    () async {
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      final container = ProviderContainer(
        overrides: [
          lawyerAppointmentsProvider.overrideWith(
            (ref) => Stream.value([
              _appt('a', AppointmentStatus.pending, today),
              _appt('b', AppointmentStatus.approved, today),
              _appt('c', AppointmentStatus.approved, tomorrow),
              _appt('d', AppointmentStatus.rejected, today),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(lawyerAppointmentCountsProvider, (_, __) {});
      await container.read(lawyerAppointmentsProvider.future);

      expect(
        container.read(lawyerAppointmentCountsProvider),
        const AppointmentCounts(total: 4, pending: 1, approved: 2, rejected: 1),
      );
      expect(
        container.read(todayApprovedAppointmentsProvider).map((a) => a.id),
        ['b'],
      );
    },
  );

  test(
    'unread message badge is the sum over the already-loaded chat list',
    () async {
      final container = ProviderContainer(
        overrides: [
          conversationSummariesProvider.overrideWith(
            (ref) =>
                Stream.value([_conv('1', 2), _conv('2', 0), _conv('3', 5)]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(unreadMessageCountProvider, (_, __) {});
      await container.read(conversationSummariesProvider.future);

      expect(container.read(unreadMessageCountProvider), 7);
    },
  );

  group('LawyerFilters', () {
    test(
      'searchTerm strips characters that would break the PostgREST filter',
      () {
        expect(
          const LawyerFilters(query: 'khan, (family)%').searchTerm,
          'khan   family',
        );
        expect(const LawyerFilters(query: '   ').searchTerm, isNull);
      },
    );

    test('value equality (so unchanged filters do not refetch)', () {
      expect(
        const LawyerFilters(city: 'Lahore'),
        const LawyerFilters(city: 'Lahore'),
      );
      expect(
        const LawyerFilters(city: 'Lahore') == const LawyerFilters(),
        isFalse,
      );
    });
  });
}
