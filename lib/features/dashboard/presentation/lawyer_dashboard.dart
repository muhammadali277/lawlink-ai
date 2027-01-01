import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/quick_action_card.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/today_schedule_section.dart';
import 'package:lawlink/features/dashboard/presentation/widgets/verification_banner.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/navigation/app_drawer.dart';

/// Lawyer home tab: verification status, quick actions and today's agenda.
class LawyerDashboard extends ConsumerWidget {
  const LawyerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lawyerAsync = ref.watch(currentLawyerProvider);
    final appointmentsAsync = ref.watch(lawyerAppointmentsProvider);
    final today = ref.watch(todayApprovedAppointmentsProvider);

    return Scaffold(
      drawer: const AppDrawer(currentRoute: 'dashboard', role: 'lawyer'),
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: AsyncValueView<Lawyer?>(
          value: lawyerAsync,
          onRetry: () => ref.invalidate(currentLawyerProvider),
          data: (lawyer) => AsyncValueView<List<Appointment>>(
            value: appointmentsAsync,
            onRetry: () => ref.invalidate(lawyerAppointmentsProvider),
            data: (_) => SingleChildScrollView(
              child: Column(
                children: [
                  DashboardHeader(lawyer: lawyer),
                  VerificationBanner(
                    status:
                        lawyer?.verificationStatus ??
                        VerificationStatus.pending,
                    rejectionReason: lawyer?.rejectionReason,
                  ),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _QuickActions(),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TodayScheduleSection(appointments: today),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            QuickActionCard(
              title: 'Appointments',
              icon: Icons.calendar_month,
              color: AppTheme.accent,
              onTap: () => context.go(AppRoutes.lawyer(LawyerTab.appointments)),
            ),
            const SizedBox(width: 14),
            QuickActionCard(
              title: 'Manage Slots',
              icon: Icons.schedule,
              color: AppTheme.warning,
              onTap: () => context.push(AppRoutes.lawyerSlots),
            ),
          ],
        ),
      ],
    );
  }
}
