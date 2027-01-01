import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/auth/domain/signup_validators.dart';
import 'package:lawlink/features/auth/presentation/providers/signup_form_provider.dart';
import 'package:lawlink/features/lawyers/domain/court_catalog.dart';

import '../support/fakes.dart';

const _client = SignupDetails(
  name: ' Sara Malik ',
  email: 'sara@example.pk',
  password: 'secret123',
);

const _lawyer = SignupDetails(
  name: 'Ayesha Khan',
  email: 'ayesha@example.pk',
  password: 'secret123',
  city: 'Lahore',
  experienceYears: '8',
  fee: '5000',
  licenseNumber: 'LHC-1234',
);

void main() {
  group('SignupValidators', () {
    test('email', () {
      expect(SignupValidators.email(''), 'Email is required');
      expect(SignupValidators.email('ali@'), 'Enter a valid email');
      expect(SignupValidators.email('ali@law.pk'), isNull);
    });

    test('password mirrors the server policy', () {
      expect(SignupValidators.password('short1'), contains('8 characters'));
      expect(SignupValidators.password('lettersonly'), contains('letters'));
      expect(SignupValidators.password('12345678'), contains('letters'));
      expect(SignupValidators.password('abc12345'), isNull);
    });

    test('numeric lawyer fields', () {
      expect(SignupValidators.experienceYears('ten'), isNotNull);
      expect(SignupValidators.experienceYears('71'), isNotNull);
      expect(SignupValidators.experienceYears('0'), isNull);
      expect(SignupValidators.fee('-1'), isNotNull);
      expect(SignupValidators.fee('2500'), isNull);
    });
  });

  group('CourtCatalog', () {
    final courts = [
      court('c1', province: 'Sindh', city: 'Karachi'),
      court('c2', province: 'Punjab', city: 'Lahore'),
      court('c3', province: 'Punjab', city: 'Lahore'),
      court('c4', province: 'Punjab', city: 'Multan'),
    ];

    test('provinces and cities are distinct and sorted', () {
      expect(CourtCatalog.provinces(courts), ['Punjab', 'Sindh']);
      expect(CourtCatalog.cities(courts, 'Punjab'), ['Lahore', 'Multan']);
      expect(CourtCatalog.cities(courts, null), isEmpty);
    });

    test('courts need both province and city', () {
      expect(
        CourtCatalog.courtsIn(
          courts,
          province: 'Punjab',
          city: 'Lahore',
        ).map((c) => c.id),
        ['c2', 'c3'],
      );
      expect(
        CourtCatalog.courtsIn(courts, province: 'Punjab', city: null),
        isEmpty,
      );
    });
  });

  group('SignupFormNotifier', () {
    late FakeAuthRepository auth;
    late ProviderContainer container;

    SignupFormNotifier form() => container.read(signupFormProvider.notifier);
    SignupFormState state() => container.read(signupFormProvider);

    setUp(() {
      auth = FakeAuthRepository();
      container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
      );
      container.listen(signupFormProvider, (_, __) {});
    });
    tearDown(() => container.dispose());

    test('changing the province resets city and court below it', () {
      form()
        ..selectProvince('Punjab')
        ..selectCourtCity('Lahore')
        ..selectCourt(court('c2'))
        ..selectProvince('Sindh');
      expect(state().province, 'Sindh');
      expect(state().courtCity, isNull);
      expect(state().courtToAdd, isNull);
    });

    test('a court is added once and can be removed', () {
      form()
        ..selectCourt(court('c2'))
        ..addSelectedCourt()
        ..selectCourt(court('c2'))
        ..addSelectedCourt();
      expect(state().selectedCourts.map((c) => c.id), ['c2']);
      expect(state().courtToAdd, isNull);

      form().removeCourt(court('c2'));
      expect(state().selectedCourts, isEmpty);
    });

    test('unknown specialties are ignored', () {
      form().setSpecialty('Family Law');
      form().setSpecialty('Space Law');
      expect(state().specialty, 'Family Law');
    });

    test('clients sign up with the basic fields only', () async {
      final outcome = await form().submit(_client);

      expect(outcome, SignUpOutcome.confirmationRequired);
      final request = auth.requests.single;
      expect(request.name, 'Sara Malik');
      expect(request.isLawyer, isFalse);
      expect(request.toMetadata()['role'], 'client');
      expect(request.courtIds, isEmpty);
      expect(state().isSubmitting, isFalse);
    });

    test('lawyers must add at least one court', () async {
      form().setLawyer(true);
      expect(form().validate(_lawyer), contains('at least one court'));
      await expectLater(
        form().submit(_lawyer),
        throwsA(isA<ValidationException>()),
      );
      expect(auth.requests, isEmpty);
    });

    test('lawyer details and court ids are sent', () async {
      form()
        ..setLawyer(true)
        ..setSpecialty('Family Law')
        ..selectCourt(court('c2'))
        ..addSelectedCourt()
        ..selectCourt(court('c3'))
        ..addSelectedCourt();
      await form().submit(_lawyer);

      final request = auth.requests.single;
      expect(request.isLawyer, isTrue);
      expect(request.specialty, 'Family Law');
      expect(request.courtIds, ['c2', 'c3']);
      expect(request.fee, '5000');
    });

    test('invalid fields are refused even if the form was bypassed', () async {
      await expectLater(
        form().submit(const SignupDetails(name: '', email: 'x', password: 'y')),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'Name is required',
          ),
        ),
      );
    });

    test(
      'auth errors are rethrown as AppException and unlock the form',
      () async {
        auth.error = const AuthenticationException('User already registered');
        await expectLater(
          form().submit(_client),
          throwsA(isA<AuthenticationException>()),
        );
        expect(state().isSubmitting, isFalse);
      },
    );
  });
}
