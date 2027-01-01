import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';

/// Titled glass panel grouping related signup fields.
class SignupSection extends StatelessWidget {
  const SignupSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.onPrimary.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.onPrimary.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: AppTheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: AppTheme.onPrimary.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }
}
