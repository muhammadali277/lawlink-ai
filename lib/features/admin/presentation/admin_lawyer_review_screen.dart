import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/admin/presentation/providers/admin_providers.dart';
import 'package:lawlink/features/admin/presentation/widgets/reject_lawyer_dialog.dart';
import 'package:lawlink/features/admin/presentation/widgets/review_info_tile.dart';
import 'package:lawlink/features/admin/presentation/widgets/verification_style.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/widgets/practising_courts_card.dart';
import 'package:lawlink/shared/widgets/app_avatar.dart';
import 'package:lawlink/shared/widgets/app_back_button.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

/// `/admin/lawyers/:id` — review one application, then verify or reject.
class AdminLawyerReviewScreen extends ConsumerWidget {
  const AdminLawyerReviewScreen({super.key, required this.lawyerId});

  final String lawyerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppBackButton(
          fallbackLocation: AppRoutes.adminVerifyLawyers,
        ),
        title: const Text('Review Lawyer'),
      ),
      body: AsyncValueView<Lawyer?>(
        value: ref.watch(adminLawyerProvider(lawyerId)),
        onRetry: () => ref.invalidate(adminLawyerProvider(lawyerId)),
        data: (lawyer) => lawyer == null
            ? const NotFoundView(
                title: 'Lawyer not found',
                message: 'This application does not exist.',
              )
            : _ReviewBody(lawyer: lawyer),
      ),
    );
  }
}

class _ReviewBody extends ConsumerWidget {
  const _ReviewBody({required this.lawyer});

  final Lawyer lawyer;

  Future<void> _act(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (context.mounted) {
        context.canPop()
            ? context.pop()
            : context.go(AppRoutes.adminVerifyLawyers);
      }
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(lawyerReviewProvider(lawyer.id));
    final review = ref.read(lawyerReviewProvider(lawyer.id).notifier);
    final status = lawyer.verificationStatus;
    final reason = lawyer.rejectionReason;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                AppAvatar(
                  imageUrl: lawyer.profileImage,
                  name: lawyer.name,
                  radius: 38,
                  backgroundColor: AppTheme.primarySoft,
                  foregroundColor: AppTheme.primary,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lawyer.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lawyer.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
                VerificationStatusChip(status: status),
              ],
            ),
            const SizedBox(height: 28),
            ReviewInfoTile(
              icon: Icons.gavel_rounded,
              title: 'Main Specialty',
              value: lawyer.specialty,
            ),
            ReviewInfoTile(
              icon: Icons.list_alt_rounded,
              title: 'Sub Specialties',
              value: lawyer.subSpecialties,
            ),
            ReviewInfoTile(
              icon: Icons.location_on,
              title: 'City',
              value: lawyer.city,
            ),
            ReviewInfoTile(
              icon: Icons.badge,
              title: 'License Number',
              value: lawyer.licenseNumber,
            ),
            ReviewInfoTile(
              icon: Icons.work_history,
              title: 'Experience',
              value: '${lawyer.experienceYears} years',
            ),
            ReviewInfoTile(
              icon: Icons.payments_rounded,
              title: 'Consultation Fee',
              value: 'PKR ${lawyer.fee}',
            ),
            const SizedBox(height: 6),
            PractisingCourtsCard(lawyerId: lawyer.id),
            if (status == VerificationStatus.rejected && reason != null) ...[
              const SizedBox(height: 18),
              _RejectionReason(reason: reason),
            ],
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: busy || status == VerificationStatus.verified
                        ? null
                        : () => _act(context, review.verify, 'Lawyer verified'),
                    icon: const Icon(Icons.verified_rounded),
                    label: const Text('Verify'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.danger,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: busy
                        ? null
                        : () async {
                            final reason = await showRejectLawyerDialog(
                              context,
                            );
                            if (reason == null || !context.mounted) return;
                            await _act(
                              context,
                              () => review.reject(reason),
                              'Lawyer rejected',
                            );
                          },
                    icon: const Icon(Icons.cancel_rounded),
                    label: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RejectionReason extends StatelessWidget {
  const _RejectionReason({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rejection Reason',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.danger,
            ),
          ),
          const SizedBox(height: 8),
          Text(reason),
        ],
      ),
    );
  }
}
