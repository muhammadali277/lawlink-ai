import 'package:flutter/material.dart';

class DrawerTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final Color activeColor;

  const DrawerTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.activeColor = const Color(0xFF2563EB),
  });

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),

      child: Material(

        color: Colors.transparent,

        child: InkWell(

          borderRadius: BorderRadius.circular(18),

          onTap: onTap,

          child: AnimatedContainer(

            duration: const Duration(
              milliseconds: 180,
            ),

            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),

            decoration: BoxDecoration(

              color: isActive
                  ? activeColor.withValues(alpha: 0.12)
                  : Colors.transparent,

              borderRadius:
                  BorderRadius.circular(18),

              border: isActive
                  ? Border.all(
                      color: activeColor.withValues(alpha: 0.18),
                    )
                  : null,
            ),

            child: Row(

              children: [

                Icon(

                  icon,

                  color: isActive
                      ? activeColor
                      : Colors.grey.shade700,

                  size: 22,
                ),

                const SizedBox(
                  width: 16,
                ),

                Expanded(

                  child: Text(

                    title,

                    style: TextStyle(

                      fontSize: 15,

                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w500,

                      color: isActive
                          ? activeColor
                          : const Color(0xFF1E293B),
                    ),
                  ),
                ),

                if (isActive)

                  Container(

                    width: 8,
                    height: 8,

                    decoration: BoxDecoration(

                      color: activeColor,

                      shape: BoxShape.circle,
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