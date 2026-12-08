import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'config/env.dart';
import 'config/supabase.dart';
import 'core/app_keys.dart';
import 'core/log.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Route uncaught framework + async errors through one place instead of
  // letting them crash silently. (Crash reporting hooks in here later.)
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logDebug('FlutterError', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    logDebug('Uncaught async error', error, stack);
    return true;
  };

  // Fail fast with a readable screen if the build is missing configuration.
  if (Env.missing.isNotEmpty) {
    runApp(_ConfigErrorApp(missing: Env.missing));
    return;
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await SupabaseConfig.init();

  runApp(const LawLinkApp());

  // Push setup must never block or break app start-up.
  unawaited(
    NotificationService.instance.initialize().catchError(
      (Object e) => logDebug('Notification init failed', e),
    ),
  );
}

class LawLinkApp extends StatelessWidget {
  const LawLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LawLink',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp({required this.missing});

  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              kDebugMode
                  ? 'Missing build configuration: ${missing.join(', ')}.\n\n'
                      'Run with: flutter run --dart-define-from-file=env/dev.json'
                  : 'LawLink is temporarily unavailable. Please try again later.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
