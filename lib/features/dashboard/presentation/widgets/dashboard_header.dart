import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/notifications/presentation/widgets/notification_badge_icon.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';

/// "Good Morning" / "Good Afternoon" / "Good Evening" for [now].
String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good Morning';
  if (now.hour < 17) return 'Good Afternoon';
  return 'Good Evening';
}

/// Gradient header of the lawyer dashboard: menu, greeting, name,
/// notifications and profile shortcut.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.lawyer});

  final Lawyer? lawyer;

  @override
  Widget build(BuildContext context) {
    final name = lawyer?.name ?? 'Advocate';
    final subtle = AppTheme.onPrimary.withValues(alpha: 0.72);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 34),
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GlassButton(
            child: IconButton(
              tooltip: 'Open menu',
              onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: AppTheme.onPrimary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingFor(DateTime.now()),
                  style: TextStyle(
                    color: subtle,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Advocate $name',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.onPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Manage your consultations and legal practice efficiently.',
                  style: TextStyle(color: subtle, fontSize: 15, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              _GlassButton(
                child: IconTheme(
                  data: const IconThemeData(color: AppTheme.onPrimary),
                  child: NotificationBadgeIcon(
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                button: true,
                label: 'Open my profile',
                excludeSemantics: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go(AppRoutes.lawyer(LawyerTab.profile)),
                  child: AppAvatar(
                    imageUrl: lawyer?.profileImage,
                    name: name,
                    radius: 24,
                    backgroundColor: AppTheme.onPrimary.withValues(alpha: 0.18),
                    foregroundColor: AppTheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.onPrimary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.onPrimary.withValues(alpha: 0.08)),
      ),
      child: child,
    );
  }
}
