import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/chat/presentation/open_chat.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/features/lawyers/presentation/widgets/lawyer_info_card.dart';
import 'package:lawlink/features/lawyers/presentation/widgets/lawyer_profile_hero.dart';
import 'package:lawlink/features/lawyers/presentation/widgets/practising_courts_card.dart';
import 'package:lawlink/features/profile/domain/user_role.dart';
import 'package:lawlink/shared/widgets/app_back_button.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

/// `/lawyers/:id` — a lawyer's public profile, loaded by id.
///
/// [initial] is the directory row passed as route `extra`, so the page shows
/// at once when opened from the list; a refreshed or shared link loads it.
class LawyerDetailScreen extends ConsumerWidget {
  const LawyerDetailScreen({super.key, required this.lawyerId, this.initial});

  final String lawyerId;
  final Lawyer? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(lawyerProfileProvider(lawyerId));
    final lawyer = async.value ?? initial;

    if (lawyer == null) {
      if (async.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (async.hasError) {
        return Scaffold(
          appBar: AppBar(leading: const _Back()),
          body: ErrorView(
            message: AppException.from(async.error!).message,
            onRetry: () => ref.invalidate(lawyerProfileProvider(lawyerId)),
          ),
        );
      }
      return const NotFoundPage(
        title: 'Lawyer not found',
        message: "This profile doesn't exist or is no longer listed.",
      );
    }

    final isClient =
        ref.watch(currentProfileProvider).value?.role == UserRole.client;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopBar(isVerified: lawyer.isVerified),
                  const SizedBox(height: 28),
                  LawyerProfileHero(lawyer: lawyer),
                  const SizedBox(height: 28),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LawyerInfoCard(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Consultation Fee',
                          value: 'Rs ${lawyer.fee}',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: LawyerInfoCard(
                          icon: Icons.work_history_outlined,
                          title: 'Experience',
                          value: '${lawyer.experienceYears} years',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    'Professional Overview',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _OverviewCard(lawyer: lawyer),
                  const SizedBox(height: 20),
                  PractisingCourtsCard(lawyerId: lawyer.id),
                  if (isClient) ...[
                    const SizedBox(height: 32),
                    _Actions(lawyer: lawyer),
                  ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) =>
      AppBackButton(fallbackLocation: AppRoutes.client(ClientTab.home));
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.isVerified});

  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.cardShadow,
          ),
          child: AppBackButton(
            fallbackLocation: AppRoutes.client(ClientTab.home),
            color: AppTheme.primary,
          ),
        ),
        const Spacer(),
        if (isVerified)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Text(
              'Verified Lawyer',
              style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.lawyer});

  final Lawyer lawyer;

  String get _text {
    final bio = lawyer.bio;
    if (bio != null) return bio;
    final where = lawyer.city.isEmpty ? '' : ' based in ${lawyer.city}';
    return '${lawyer.name} is a trusted ${lawyer.specialty} lawyer$where. '
        'Schedule secure consultations, discuss legal matters '
        "professionally, and connect through LawLink's appointment system.";
  }

  @override
  Widget build(BuildContext context) {
    final extra = lawyer.subSpecialties.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _text,
            style: const TextStyle(
              height: 1.7,
              fontSize: 15,
              color: AppTheme.darkText,
            ),
          ),
          if (extra.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Also handles: $extra',
              style: const TextStyle(fontSize: 14, color: AppTheme.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.lawyer});

  final Lawyer lawyer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton.icon(
            onPressed: () => context.push(AppRoutes.lawyerBooking(lawyer.id)),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Book Appointment'),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: OutlinedButton.icon(
            onPressed: () => openChatWith(context, ref, otherUserId: lawyer.id),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Chat with Lawyer'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
