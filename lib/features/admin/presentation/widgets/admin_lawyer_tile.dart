import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/admin/presentation/widgets/verification_style.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';

/// One row of the admin verification list.
class AdminLawyerTile extends StatelessWidget {
  const AdminLawyerTile({super.key, required this.lawyer, required this.onTap});

  final Lawyer lawyer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = VerificationStyle.of(lawyer.verificationStatus);
    final subtitle = [
      lawyer.specialty,
      lawyer.city,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                AppAvatar(
                  imageUrl: lawyer.profileImage,
                  name: lawyer.name,
                  radius: 30,
                  backgroundColor: style.color.withValues(alpha: 0.12),
                  foregroundColor: style.color,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lawyer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.ink,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                VerificationStatusChip(status: lawyer.verificationStatus),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
