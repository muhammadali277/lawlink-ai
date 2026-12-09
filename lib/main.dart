import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'package:lawlink/app/app.dart';
import 'package:lawlink/core/config/env.dart';
import 'package:lawlink/core/config/supabase_config.dart';
import 'package:lawlink/core/logging/app_logger.dart';
import 'package:lawlink/features/notifications/data/push_notification_service.dart';
import 'package:lawlink/firebase_options.dart';

const _log = AppLogger('main');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean web URLs (/client/home instead of /#/client/home). No-op on mobile.
  usePathUrlStrategy();

  // Route uncaught framework + async errors through the logger.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _log.error('FlutterError', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _log.error('Uncaught async error', error, stack);
    return true;
  };

  // Fail fast with a readable screen if the build is missing configuration.
  if (Env.missing.isNotEmpty) {
    runApp(_ConfigErrorApp(missing: Env.missing));
    return;
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseConfig.init();

  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: container, child: const LawLinkApp()),
  );

  // Push setup must never block or break start-up.
  unawaited(
    container
        .read(pushNotificationServiceProvider)
        .initialize()
        .catchError(
          (Object e, StackTrace st) => _log.warning('Push init failed', e, st),
        ),
  );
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
