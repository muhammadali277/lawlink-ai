import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';

/// Gradient header of a lawyer profile: photo, name, specialty and city.
class LawyerProfileHero extends StatelessWidget {
  const LawyerProfileHero({super.key, required this.lawyer});

  final Lawyer lawyer;

  @override
  Widget build(BuildContext context) {
    final subtle = AppTheme.onPrimary.withValues(alpha: 0.85);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        children: [
          Semantics(
            label: 'Profile photo of ${lawyer.name}',
            image: true,
            child: Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.onPrimary.withValues(alpha: 0.18),
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: AppNetworkImage(
                  imageUrl: lawyer.profileImage,
                  width: 118,
                  height: 118,
                  fallback: _InitialAvatar(name: lawyer.name),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  lawyer.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.onPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (lawyer.isVerified)
                const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(
                    Icons.verified,
                    color: AppTheme.onPrimary,
                    size: 26,
                    semanticLabel: 'Verified lawyer',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lawyer.specialty,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: subtle, fontSize: 16),
          ),
          if (lawyer.city.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, color: subtle, size: 18),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    lawyer.city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: subtle),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.accent, AppTheme.primary]),
      ),
      child: Center(
        child: Text(
          AppAvatar.initialsOf(name),
          style: const TextStyle(
            color: AppTheme.onPrimary,
            fontSize: 42,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
