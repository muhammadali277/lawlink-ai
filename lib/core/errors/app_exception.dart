import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Every error that reaches the UI is an [AppException] whose [message] is
/// safe to show to the user. The original error is kept in [cause] for logs.
///
/// Repositories convert low-level errors with [AppException.from]:
/// ```dart
/// try { ... } catch (e, st) { throw AppException.from(e, st); }
/// ```
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  /// User-facing, already-translated text.
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => message;

  /// Maps any thrown object to the most specific [AppException].
  static AppException from(Object error, [StackTrace? stackTrace]) {
    if (error is AppException) return error;

    if (error is AuthException) {
      if (error is AuthRetryableFetchException) {
        return NetworkException(cause: error, stackTrace: stackTrace);
      }
      // Supabase Auth messages are user-safe ("Invalid login credentials").
      return AuthenticationException(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is PostgrestException) {
      return _fromPostgrest(error, stackTrace);
    }

    if (error is FunctionException) {
      return ServerException(cause: error, stackTrace: stackTrace);
    }

    if (error is TimeoutException || _looksLikeNetworkError(error)) {
      return NetworkException(cause: error, stackTrace: stackTrace);
    }

    return UnknownException(cause: error, stackTrace: stackTrace);
  }

  static AppException _fromPostgrest(PostgrestException e, StackTrace? st) {
    switch (e.code) {
      // Raised deliberately by our RPCs with a user-friendly message
      // (see supabase/migrations/*_rpcs.sql).
      case 'P0001':
        return BusinessRuleException(e.message, cause: e, stackTrace: st);
      case 'P0002':
      case 'PGRST116': // .single() found no row
        return NotFoundException(cause: e, stackTrace: st);
      case '22023':
      case '23514': // check constraint
      case '22001': // value too long
        return ValidationException(
          e.code == '22023'
              ? e.message
              : 'Some of the information entered is invalid.',
          cause: e,
          stackTrace: st,
        );
      case '23505':
        return ConflictException(cause: e, stackTrace: st);
      case '42501':
        return PermissionException(cause: e, stackTrace: st);
      case '28000':
      case 'PGRST301': // JWT expired / invalid
      case 'PGRST303':
        return const AuthenticationException(
          'Your session has expired. Please sign in again.',
        );
      default:
        return ServerException(cause: e, stackTrace: st);
    }
  }

  static bool _looksLikeNetworkError(Object error) {
    final text = error.toString();
    return text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('XMLHttpRequest') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection refused') ||
        text.contains('Network is unreachable');
  }
}

final class NetworkException extends AppException {
  const NetworkException({super.cause, super.stackTrace})
    : super('No connection. Check your internet and try again.');
}

final class AuthenticationException extends AppException {
  const AuthenticationException(super.message, {super.cause, super.stackTrace});
}

final class PermissionException extends AppException {
  const PermissionException({super.cause, super.stackTrace})
    : super("You don't have permission to do that.");
}

final class NotFoundException extends AppException {
  const NotFoundException({super.cause, super.stackTrace})
    : super('We couldn\'t find what you were looking for.');
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause, super.stackTrace});
}

final class ConflictException extends AppException {
  const ConflictException({super.cause, super.stackTrace})
    : super('That already exists.');
}

/// A rule enforced by the server, e.g. "This slot is already booked."
final class BusinessRuleException extends AppException {
  const BusinessRuleException(super.message, {super.cause, super.stackTrace});
}

final class ServerException extends AppException {
  const ServerException({super.cause, super.stackTrace})
    : super('Something went wrong on our side. Please try again.');
}

final class UnknownException extends AppException {
  const UnknownException({super.cause, super.stackTrace})
    : super('Something went wrong. Please try again.');
}
