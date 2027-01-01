import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/today_appointment_tile.dart';

/// "Today's Schedule": up to [maxShown] approved consultations for today.
class TodayScheduleSection extends StatelessWidget {
  const TodayScheduleSection({
    super.key,
    required this.appointments,
    this.maxShown = 4,
  });

  final List<Appointment> appointments;
  final int maxShown;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                "Today's Schedule",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.ink,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primarySoft,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '${appointments.length} Today',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (appointments.isEmpty)
          const _EmptyToday()
        else
          for (final appointment in appointments.take(maxShown))
            TodayAppointmentTile(
              key: ValueKey(appointment.id),
              appointment: appointment,
            ),
      ],
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              size: 34,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Consultations Today',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your approved appointments for today will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
