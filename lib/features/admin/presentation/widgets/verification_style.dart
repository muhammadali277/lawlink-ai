import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

/// Colour, icon and label for a lawyer's verification status.
class VerificationStyle {
  const VerificationStyle._(this.color, this.icon, this.label);

  factory VerificationStyle.of(String status) => switch (status) {
    VerificationStatus.verified => const VerificationStyle._(
      AppTheme.success,
      Icons.verified_rounded,
      'Verified',
    ),
    VerificationStatus.rejected => const VerificationStyle._(
      AppTheme.danger,
      Icons.cancel_rounded,
      'Rejected',
    ),
    _ => const VerificationStyle._(
      AppTheme.warning,
      Icons.pending_actions_rounded,
      'Pending',
    ),
  };

  final Color color;
  final IconData icon;
  final String label;
}

/// Pill showing a verification status in its colour.
class VerificationStatusChip extends StatelessWidget {
  const VerificationStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final style = VerificationStyle.of(status);
    return Semantics(
      label: 'Status: ${style.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: style.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          style.label.toUpperCase(),
          style: TextStyle(color: style.color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
