import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';

/// One choice of "Online" / "In office" in the booking confirmation.
class MeetingTypeCard extends StatelessWidget {
  const MeetingTypeCard({
    super.key,
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppTheme.onPrimary : AppTheme.primary;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title meeting',
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppTheme.primary : AppTheme.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isSelected ? AppTheme.primary : AppTheme.border,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            child: Column(
              children: [
                Icon(icon, color: foreground),
                const SizedBox(height: 10),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? AppTheme.onPrimary : AppTheme.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
