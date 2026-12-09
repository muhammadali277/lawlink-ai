/// Compile-time configuration injected with `--dart-define` /
/// `--dart-define-from-file`.
///
/// Nothing secret lives here: the Supabase publishable (anon) key and the
/// FCM VAPID key are public by design. Keeping them out of source simply lets
/// each environment (local, staging, production) use its own project without
/// code changes.
///
/// Local run:   flutter run --dart-define-from-file=env/dev.json
/// CI / Netlify: values come from environment variables (see scripts/).
class Env {
  const Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Web-push certificate public key (Firebase console → Project settings →
  /// Cloud Messaging → Web configuration). Only used on web.
  static const String fcmVapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  /// Names of required values that were not provided at build time.
  static List<String> get missing => [
        if (supabaseUrl.isEmpty) 'SUPABASE_URL',
        if (supabasePublishableKey.isEmpty) 'SUPABASE_PUBLISHABLE_KEY',
      ];
}
