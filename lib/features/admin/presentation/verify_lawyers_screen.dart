import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/admin/presentation/providers/admin_providers.dart';
import 'package:lawlink/features/admin/presentation/widgets/admin_lawyer_tile.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/empty_state.dart';

/// `/admin/verify-lawyers` — every lawyer application; tap to review.
class VerifyLawyersScreen extends ConsumerWidget {
  const VerifyLawyersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Lawyer Verification')),
      body: AsyncValueView<List<Lawyer>>(
        value: ref.watch(adminLawyersProvider),
        onRetry: () => ref.invalidate(adminLawyersProvider),
        data: (lawyers) {
          if (lawyers.isEmpty) {
            return const EmptyState(
              icon: Icons.gavel_rounded,
              title: 'No lawyers yet',
              subtitle: 'New lawyer applications will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(adminLawyersProvider.future),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: lawyers.length,
              itemBuilder: (context, index) {
                final lawyer = lawyers[index];
                return AdminLawyerTile(
                  key: ValueKey(lawyer.id),
                  lawyer: lawyer,
                  onTap: () => context.push(AppRoutes.adminLawyer(lawyer.id)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
