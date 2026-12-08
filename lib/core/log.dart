import 'package:flutter/foundation.dart';

/// Minimal logger: prints in debug builds only, so release builds never leak
/// tokens, emails or stack traces to the browser console / device logs.
///
/// Will be replaced by a structured logger in Phase 2.
void logDebug(String message, [Object? error, StackTrace? stackTrace]) {
  if (!kDebugMode) return;
  debugPrint(error == null ? message : '$message: $error');
  if (stackTrace != null) debugPrint(stackTrace.toString());
}
