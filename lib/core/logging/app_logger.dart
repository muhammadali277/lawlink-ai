import 'package:flutter/foundation.dart';

/// Lightweight, dependency-free logger.
///
/// * Debug builds: everything is printed with a level + tag prefix.
/// * Release builds: nothing is printed (no tokens, emails or stack traces in
///   the browser console / device logs). Warnings and errors are forwarded to
///   [AppLogger.reporter] so a crash-reporting service (Sentry, Crashlytics…)
///   can be plugged in later without touching call sites.
///
/// Usage:
/// ```dart
/// const _log = AppLogger('ChatRepository');
/// _log.info('Message sent');
/// _log.error('Sending failed', error, stackTrace);
/// ```
class AppLogger {
  const AppLogger(this.tag);

  final String tag;

  /// Optional sink for warnings/errors in all build modes.
  static void Function(
    String tag,
    String message,
    Object? error,
    StackTrace? stackTrace,
  )?
  reporter;

  void debug(String message) => _emit('DEBUG', message);

  void info(String message) => _emit('INFO', message);

  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _emit('WARN', message, error, stackTrace);
    reporter?.call(tag, message, error, stackTrace);
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _emit('ERROR', message, error, stackTrace);
    reporter?.call(tag, message, error, stackTrace);
  }

  void _emit(
    String level,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (!kDebugMode) return;
    debugPrint('[$level][$tag] $message${error == null ? '' : ' — $error'}');
    if (stackTrace != null) debugPrint(stackTrace.toString());
  }
}
