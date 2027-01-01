import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/utils/json_parsing.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/booking_screen.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/appointments/presentation/providers/booking_providers.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/presentation/signup_screen.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:lawlink/features/dashboard/presentation/lawyer_dashboard.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/features/notifications/presentation/providers/notification_providers.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<dynamic> overrides,
) async {
  tester.view
    ..physicalSize = const Size(1200, 2400)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(home: screen),
    ),
  );
  await settle(tester);
}

Appointment _approvedToday() => Appointment.fromMap({
  'id': appointmentId,
  'client_id': clientId,
  'lawyer_id': lawyerId,
  'client_name': 'Bilal Ahmed',
  'status': AppointmentStatus.approved,
  'appointment_date': toDateKey(DateTime.now()),
  'slot_time': '10:00 AM',
  'meeting_type': MeetingType.office,
});

void main() {
  group('LawyerDashboard', () {
    testWidgets('pending lawyer with an empty day', (tester) async {
      await _pump(tester, const LawyerDashboard(), [
        currentLawyerProvider.overrideWith(
          (ref) async => verifiedLawyer(status: VerificationStatus.pending),
        ),
        lawyerAppointmentsProvider.overrideWith(
          (ref) => Stream.value(const <Appointment>[]),
        ),
        unreadNotificationCountProvider.overrideWith((ref) async => 0),
      ]);

      expect(find.text('Advocate Ayesha Khan'), findsOneWidget);
      expect(find.text('Verification Pending'), findsOneWidget);
      expect(find.text('No Consultations Today'), findsOneWidget);
      expect(find.text('0 Today'), findsOneWidget);
      expect(find.byTooltip('Open menu'), findsOneWidget);
    });

    testWidgets("lists today's approved consultations", (tester) async {
      await _pump(tester, const LawyerDashboard(), [
        currentLawyerProvider.overrideWith((ref) async => verifiedLawyer()),
        lawyerAppointmentsProvider.overrideWith(
          (ref) => Stream.value([_approvedToday()]),
        ),
        unreadNotificationCountProvider.overrideWith((ref) async => 2),
      ]);

      expect(find.text('Verified Lawyer'), findsOneWidget);
      expect(find.text('1 Today'), findsOneWidget);
      expect(find.text('Bilal Ahmed'), findsOneWidget);
      expect(find.text('OFFICE'), findsOneWidget);
      expect(find.byTooltip('Chat with Bilal Ahmed'), findsOneWidget);
    });

    test('greeting follows the time of day', () {
      expect(greetingFor(DateTime(2027, 1, 1, 9)), 'Good Morning');
      expect(greetingFor(DateTime(2027, 1, 1, 13)), 'Good Afternoon');
      expect(greetingFor(DateTime(2027, 1, 1, 20)), 'Good Evening');
    });
  });

  group('SignupScreen', () {
    List<dynamic> overrides() => [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      lawyerRepositoryProvider.overrideWithValue(
        FakeLawyerRepository(0, courts: [court('c1')]),
      ),
    ];

    testWidgets('shows field errors instead of submitting', (tester) async {
      await _pump(tester, const SignupScreen(), overrides());

      await tester.tap(find.byType(AuthPrimaryButton));
      await settle(tester);

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('the lawyer role reveals the professional sections', (
      tester,
    ) async {
      await _pump(tester, const SignupScreen(), overrides());
      expect(find.text('Practicing Courts'), findsNothing);

      await tester.tap(find.text('Lawyer'));
      await settle(tester);

      expect(find.text('Professional Information'), findsOneWidget);
      expect(find.text('Practicing Courts'), findsOneWidget);
      expect(find.text('Verification'), findsOneWidget);
    });
  });

  group('LawyerBookingScreen', () {
    testWidgets('pick a slot, then confirm in the sheet', (tester) async {
      final today = dateOnly(DateTime.now());
      final repo = FakeAppointmentRepository(
        availability: {today: 'available'},
        slotsByDay: {
          today: [slot('s1', '10:00 AM'), slot('s2', '11:00 AM')],
        },
      );
      await _pump(tester, const LawyerBookingScreen(lawyerId: lawyerId), [
        lawyerRepositoryProvider.overrideWithValue(
          FakeLawyerRepository(0, profiles: {lawyerId: verifiedLawyer()}),
        ),
        appointmentRepositoryProvider.overrideWithValue(repo),
      ]);

      expect(find.text('Choose Appointment Date'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LawyerBookingScreen)),
      );
      await container
          .read(bookingProvider(lawyerId).notifier)
          .selectDate(today);
      await settle(tester);

      expect(find.text('Available Slots'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Time slot 11:00 AM'));
      await settle(tester);
      await tester.tap(find.text('Continue'));
      await settle(tester);

      expect(find.text('Confirm Consultation'), findsOneWidget);
      expect(find.text('11:00 AM'), findsWidgets);
      expect(find.bySemanticsLabel('In Office meeting'), findsOneWidget);
    });
  });

  testWidgets('NotFoundView explains and offers a way home', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: NotFoundView(title: 'Lawyer not found')),
      const [],
    );
    expect(find.text('Lawyer not found'), findsOneWidget);
    expect(find.text('Go home'), findsOneWidget);
  });
}
