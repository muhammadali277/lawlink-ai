import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/theme/app_theme.dart';

/// Friendly "not found" state for unknown routes and for detail pages whose
/// id does not exist (or is not visible to the signed-in user).
class NotFoundView extends StatelessWidget {
  const NotFoundView({
    super.key,
    this.title = 'Page not found',
    this.message = "The link may be broken, or the page may have been removed.",
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 56,
                color: AppTheme.muted,
                semanticLabel: 'Not found',
              ),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.splash),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Go home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A full page wrapping [NotFoundView], with a back button when there is
/// somewhere to go back to.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.title, this.message});

  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: NotFoundView(
        title: title ?? 'Page not found',
        message:
            message ??
            "The link may be broken, or the page may have been removed.",
      ),
    );
  }
}
