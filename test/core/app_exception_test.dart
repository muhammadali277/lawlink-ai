import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/errors/app_exception.dart';

void main() {
  PostgrestException pg(String code, [String message = 'raw db error']) =>
      PostgrestException(message: message, code: code);

  test('RPC business-rule errors keep their user-friendly message', () {
    final e = AppException.from(pg('P0001', 'This slot is already booked.'));
    expect(e, isA<BusinessRuleException>());
    expect(e.message, 'This slot is already booked.');
  });

  test('RLS denials become a permission error without leaking SQL', () {
    final e = AppException.from(
      pg('42501', 'new row violates row-level security policy'),
    );
    expect(e, isA<PermissionException>());
    expect(e.message, isNot(contains('row-level')));
  });

  test('unique violations become conflicts', () {
    expect(AppException.from(pg('23505')), isA<ConflictException>());
  });

  test('auth errors pass through Supabase\'s user-safe message', () {
    final e = AppException.from(AuthException('Invalid login credentials'));
    expect(e, isA<AuthenticationException>());
    expect(e.message, 'Invalid login credentials');
  });

  test('timeouts and socket errors become network errors', () {
    expect(
      AppException.from(TimeoutException('slow')),
      isA<NetworkException>(),
    );
    expect(
      AppException.from(Exception('SocketException: Failed host lookup')),
      isA<NetworkException>(),
    );
  });

  test('anything else is a generic, friendly error', () {
    final e = AppException.from(StateError('boom'));
    expect(e, isA<UnknownException>());
    expect(e.message, isNot(contains('boom')));
  });

  test('AppExceptions are returned unchanged', () {
    const original = ValidationException('Bad input');
    expect(identical(AppException.from(original), original), isTrue);
  });
}
