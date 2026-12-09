import 'package:flutter/material.dart';

import 'package:lawlink/features/notifications/data/app_notification_service.dart';

class NotificationBadgeIcon
    extends StatelessWidget {

  final VoidCallback onTap;

  const NotificationBadgeIcon({

    super.key,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return StreamBuilder<int>(

      stream:
          AppNotificationService()
              .unreadCount(),

      builder:
          (context, snapshot) {

        final unreadCount =
            snapshot.data ?? 0;

        return Stack(

          clipBehavior:
              Clip.none,

          children: [

            IconButton(

              onPressed: onTap,

              icon: const Icon(

                Icons.notifications_none,

                size: 28,
              ),
            ),

            // =====================
            // BADGE
            // =====================

            if (unreadCount > 0)

              Positioned(

                right: 6,

                top: 6,

                child: Container(

                  padding:
                      const EdgeInsets.all(
                    6,
                  ),

                  constraints:
                      const BoxConstraints(

                    minWidth: 20,

                    minHeight: 20,
                  ),

                  decoration:
                      const BoxDecoration(

                    color: Colors.red,

                    shape:
                        BoxShape.circle,
                  ),

                  child: Center(

                    child: Text(

                      unreadCount > 9
                          ? '9+'
                          : unreadCount
                              .toString(),

                      style:
                          const TextStyle(

                        color:
                            Colors.white,

                        fontSize: 11,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}