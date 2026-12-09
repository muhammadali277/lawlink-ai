import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Page not found', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.splash),
              child: const Text('Go home'),
            ),
          ],
        ),
      ),
    );
  }
}
