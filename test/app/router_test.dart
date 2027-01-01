import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  late FakeLawyerRepository lawyers;

  setUp(() {
    lawyers = FakeLawyerRepository(
      0,
      profiles: {lawyerId: verifiedLawyer()},
      courts: [court('c1')],
    );
  });

  group('lawyer profile /lawyers/:id', () {
    testWidgets('a shared link opens the profile directly', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/$lawyerId', user: clientUser),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
        ],
      );
      await pumpApp(tester, container);

      expect(currentLocation(container), '/lawyers/$lawyerId');
      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(find.text('Verified Lawyer'), findsOneWidget);
      expect(find.text('Court c1'), findsOneWidget); // practising courts
      expect(find.text('Book Appointment'), findsOneWidget);
      expect(lawyers.fetchedIds, [lawyerId]);
    });

    testWidgets('a malformed id shows not found without querying', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/not-a-uuid', user: clientUser),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
        ],
      );
      await pumpApp(tester, container);

      expect(find.text('Page not found'), findsOneWidget);
      expect(lawyers.fetchedIds, isEmpty);
    });

    testWidgets('an unknown id shows a clean not-found page', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/$unknownId', user: clientUser),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
        ],
      );
      await pumpApp(tester, container);

      expect(find.text('Lawyer not found'), findsOneWidget);
      expect(find.text('Go home'), findsOneWidget);
    });

    testWidgets('the booking link opens the booking page', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/$lawyerId/book', user: clientUser),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
          appointmentRepositoryProvider.overrideWithValue(
            FakeAppointmentRepository(),
          ),
        ],
      );
      await pumpApp(tester, container);

      expect(currentLocation(container), '/lawyers/$lawyerId/book');
      expect(find.textContaining('no open slots'), findsOneWidget);
    });

    testWidgets('unverified lawyers cannot be booked', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/$lawyerId/book', user: clientUser),
          lawyerRepositoryProvider.overrideWithValue(
            FakeLawyerRepository(
              0,
              profiles: {
                lawyerId: verifiedLawyer(status: VerificationStatus.pending),
              },
            ),
          ),
          appointmentRepositoryProvider.overrideWithValue(
            FakeAppointmentRepository(),
          ),
        ],
      );
      await pumpApp(tester, container);

      expect(find.text('Not accepting bookings'), findsOneWidget);
    });
  });

  group('chat /chats/:conversationId', () {
    testWidgets('opens the thread and sends a message', (tester) async {
      final chat = FakeChatRepository(
        [message('m1', DateTime.utc(2026, 12, 9, 10))],
        summaries: {conversationId: conversation()},
      );
      addTearDown(chat.dispose);
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/chats/$conversationId', user: clientUser),
          chatRepositoryProvider.overrideWithValue(chat),
        ],
      );
      await pumpApp(tester, container);

      // The client sees the lawyer's name, and the loaded messages.
      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(find.text('msg m1'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '  Hello  ');
      await tester.tap(find.byTooltip('Send message'));
      await settle(tester);
      expect(chat.sent, ['Hello']);
    });

    testWidgets('someone else\'s or unknown conversation is not found', (
      tester,
    ) async {
      final chat = FakeChatRepository(const []);
      addTearDown(chat.dispose);
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/chats/$unknownId', user: clientUser),
          chatRepositoryProvider.overrideWithValue(chat),
        ],
      );
      await pumpApp(tester, container);

      expect(find.text('Conversation not found'), findsOneWidget);
    });
  });

  testWidgets('/appointments/:id/notes with an unknown id is not found', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        ...session(
          location: '/appointments/$unknownId/notes',
          user: clientUser,
        ),
        appointmentRepositoryProvider.overrideWithValue(
          FakeAppointmentRepository(),
        ),
      ],
    );
    await pumpApp(tester, container);

    expect(find.text('Appointment not found'), findsOneWidget);
  });

  group('admin /admin/lawyers/:id', () {
    testWidgets('reviews and verifies an application', (tester) async {
      final admin = FakeAdminRepository(
        lawyers: {lawyerId: verifiedLawyer(status: VerificationStatus.pending)},
      );
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/admin/lawyers/$lawyerId', user: adminUser),
          adminRepositoryProvider.overrideWithValue(admin),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
        ],
      );
      await pumpApp(tester, container);

      expect(find.text('Review Lawyer'), findsOneWidget);
      expect(find.text('LHC-1234'), findsOneWidget);
      await tester.tap(find.text('Verify'));
      await settle(tester);

      expect(admin.verified, [lawyerId]);
      // Opened from a link, so "back" after the action is the list.
      expect(currentLocation(container), '/admin/verify-lawyers');
    });
  });

  group('guards', () {
    testWidgets('signed-out deep links go to login', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/lawyers/$lawyerId'),
          lawyerRepositoryProvider.overrideWithValue(lawyers),
        ],
      );
      await pumpApp(tester, container);

      expect(currentLocation(container), '/login');
      expect(lawyers.fetchedIds, isEmpty);
    });

    testWidgets('a role that may not open a page is sent to its home', (
      tester,
    ) async {
      final chat = FakeChatRepository(const []);
      addTearDown(chat.dispose);
      final container = ProviderContainer(
        overrides: [
          ...session(location: '/chats/$conversationId', user: adminUser),
          chatRepositoryProvider.overrideWithValue(chat),
        ],
      );
      await pumpApp(tester, container);

      expect(currentLocation(container), '/admin');
    });

    testWidgets('unknown paths show the not-found page', (tester) async {
      final container = ProviderContainer(
        overrides: [...session(location: '/nowhere', user: adminUser)],
      );
      await pumpApp(tester, container);

      expect(find.text('Page not found'), findsOneWidget);
    });
  });
}
