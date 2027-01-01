import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/chat/presentation/open_chat.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';

/// One approved consultation in the lawyer's "Today's Schedule".
class TodayAppointmentTile extends ConsumerWidget {
  const TodayAppointmentTile({super.key, required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = appointment;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          AppAvatar(
            imageUrl: a.clientProfileImage,
            name: a.clientName,
            radius: 30,
            backgroundColor: AppTheme.primarySoft,
            foregroundColor: AppTheme.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppTheme.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          a.slotTime,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        a.meetingType.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Chat with ${a.clientName}',
            onPressed: () =>
                openChatWith(context, ref, otherUserId: a.clientId),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.primarySoft,
              foregroundColor: AppTheme.primary,
            ),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ],
      ),
    );
  }
}
