import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

/// Tells a lawyer whether their profile is verified, pending or rejected.
class VerificationBanner extends StatelessWidget {
  const VerificationBanner({
    super.key,
    required this.status,
    this.rejectionReason,
  });

  /// One of [VerificationStatus].
  final String status;
  final String? rejectionReason;

  @override
  Widget build(BuildContext context) {
    final reason = rejectionReason?.trim() ?? '';
    final (color, icon, title, subtitle) = switch (status) {
      VerificationStatus.verified => (
        AppTheme.success,
        Icons.verified_rounded,
        'Verified Lawyer',
        'Your profile is visible to clients.',
      ),
      VerificationStatus.rejected => (
        AppTheme.danger,
        Icons.cancel_rounded,
        'Verification Rejected',
        reason.isNotEmpty
            ? reason
            : 'Admin rejected your verification request.',
      ),
      _ => (
        AppTheme.warning,
        Icons.pending_actions,
        'Verification Pending',
        'Your lawyer account is under review.',
      ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppTheme.ink, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
