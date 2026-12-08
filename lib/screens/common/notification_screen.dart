import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/notification_model.dart';

import '../../services/app_notification_service.dart';

class NotificationScreen
    extends StatefulWidget {

  const NotificationScreen({
    super.key,
  });

  @override
  State<NotificationScreen>
      createState() =>
          _NotificationScreenState();
}

class _NotificationScreenState
    extends State<
        NotificationScreen> {

  final AppNotificationService
      notificationService =
      AppNotificationService();

  // =========================
  // MARK ALL AS READ
  // =========================

  Future<void>
      markAllAsRead(
    List<AppNotification>
        notifications,
  ) async {

    for (final notification
        in notifications) {

      if (!notification
          .isRead) {

        await notificationService
            .markAsRead(
          notification.id,
        );
      }
    }
  }

  // =========================
  // TIME FORMAT
  // =========================

  String formatTime(
    DateTime time,
  ) {

    return DateFormat(
      'MMM dd • hh:mm a',
    ).format(
      time.toLocal(),
    );
  }
  // =========================
  // ICON BY TYPE
  // =========================

  IconData getIcon(
    String type,
  ) {

    switch (type) {

      case 'appointment_request':

        return Icons.calendar_month;

      case 'appointment_approved':

        return Icons.check_circle;

      case 'appointment_rejected':

        return Icons.cancel;

      case 'chat_message':

        return Icons.chat;

      default:

        return Icons.notifications;
    }
  }

  // =========================
  // COLOR BY TYPE
  // =========================

  Color getColor(
    String type,
  ) {

    switch (type) {

      case 'appointment_request':

       return const Color(
            0xFF1E3A8A,
          );

      case 'appointment_approved':

        return Colors.green;

      case 'appointment_rejected':

        return Colors.red;

      case 'chat_message':

        return Colors.blue;

      default:

        return const Color(
          0xFF1E3A8A,
        );
    }
  }

  // =========================
  // BUILD CARD
  // =========================

  Widget buildCard(
    AppNotification notification,
  ) {

    final color =
        getColor(
      notification.type,
    );

    return GestureDetector(

      onTap: () async {

        if (!notification.isRead) {

          await notificationService
              .markAsRead(
            notification.id,
          );
        }
      },

      child: AnimatedContainer(

        duration:
            const Duration(
          milliseconds: 250,
        ),

        margin:
            const EdgeInsets.only(
          bottom: 16,
        ),

        padding:
            const EdgeInsets.symmetric(

          horizontal: 18,

          vertical: 20,
        ),

        decoration:
            BoxDecoration(

          color:
              notification.isRead
                  ? Colors.white
                  : color.withOpacity(
                      0.08,
                    ),

          borderRadius:
              BorderRadius.circular(
            22,
          ),

          border: Border.all(
            color:
                color.withOpacity(
              0.10,
            ),
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withOpacity(
                0.04,
              ),

              blurRadius: 14,

              offset:
                  const Offset(
                0,
                6,
              ),
            ),
          ],
        ),

        child: Row(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // =====================
            // ICON
            // =====================

            Container(

              padding:
                  const EdgeInsets.all(
                12,
              ),

              decoration:
                  BoxDecoration(

                color:
                    color.withOpacity(
                  0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              child: Icon(

                getIcon(
                  notification.type,
                ),

                color: color,

                size: 28,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            // =====================
            // TEXT
            // =====================

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Row(

                    children: [

                      Expanded(

                        child: Text(

                          notification.title,

                          style:
                              TextStyle(

                            fontSize: 16,

                            fontWeight:
                                notification
                                        .isRead
                                    ? FontWeight
                                        .w600
                                    : FontWeight
                                        .bold,
                          ),
                        ),
                      ),

                      if (!notification
                          .isRead)

                        Container(

                          width: 10,

                          height: 10,

                          decoration:
                              BoxDecoration(

                            color: color,

                            shape:
                                BoxShape
                                    .circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(

                    notification.body,

                    style: TextStyle(

                      color:
                          Colors.grey
                              .shade700,

                      height: 1.4,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  Text(

                    formatTime(
                      notification
                          .createdAt,
                    ),

                    style: TextStyle(

                      color:
                          Colors.grey
                              .shade500,

                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

    appBar: AppBar(

      elevation: 0,

      scrolledUnderElevation: 0,

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      foregroundColor:
          const Color(
        0xFF1E3A8A,
      ),

      titleSpacing: 0,

      title: const Text(

        'Notifications',

        style: TextStyle(

          fontSize: 28,

          fontWeight:
              FontWeight.bold,

          color:
              Color(
            0xFF1E3A8A,
          ),
        ),
      ),
    ),

      body: StreamBuilder<
          List<AppNotification>>(
        stream:
            notificationService
                .streamNotifications(),

        builder: (
          context,
          snapshot,
        ) {

          if (!snapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final notifications =
              snapshot.data!;

          WidgetsBinding.instance
              .addPostFrameCallback((_) {

            markAllAsRead(
              notifications,
            );
          });

          // =====================
          // EMPTY
          // =====================

          if (notifications
              .isEmpty) {

            return Center(

              child: Column(

                mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                children: [

                  Icon(
                    Icons.notifications_off,
                    size: 90,
                    color:
                        Colors.grey
                            .shade400,
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  Text(

                    'No Notifications Yet',

                    style: TextStyle(

                      fontSize: 20,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          Colors.grey
                              .shade700,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(

                    'Your notifications will appear here.',

                    style: TextStyle(

                      color:
                          Colors.grey
                              .shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          // =====================
          // LIST
          // =====================

          return ListView.builder(

            padding:
                const EdgeInsets.all(
              18,
            ),

            itemCount:
                notifications.length,

            itemBuilder:
                (context, index) {

              return buildCard(
                notifications[index],
              );
            },
          );
        },
      ),
    );
  }
}