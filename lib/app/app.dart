import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/app/router.dart';
import 'package:lawlink/core/navigation/app_keys.dart';
import 'package:lawlink/core/theme/app_theme.dart';

class LawLinkApp extends ConsumerWidget {
  const LawLinkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'LawLink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
