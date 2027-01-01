import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/auth/presentation/providers/signup_form_provider.dart';
import 'package:lawlink/features/auth/presentation/widgets/auth_dropdown.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';
import 'package:lawlink/features/lawyers/domain/court_catalog.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';

/// Province → city → court pickers plus the list of courts already added.
class PractisingCourtsPicker extends ConsumerWidget {
  const PractisingCourtsPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courtsAsync = ref.watch(courtsProvider);
    final courts = courtsAsync.value ?? const <Court>[];
    final form = ref.watch(signupFormProvider);
    final notifier = ref.read(signupFormProvider.notifier);

    return Column(
      children: [
        AuthDropdown<String>(
          hint: 'Province',
          value: form.province,
          items: CourtCatalog.provinces(courts),
          icon: Icons.map_outlined,
          onChanged: courts.isEmpty ? null : notifier.selectProvince,
        ),
        const SizedBox(height: 22),
        AuthDropdown<String>(
          hint: 'City',
          value: form.courtCity,
          items: CourtCatalog.cities(courts, form.province),
          icon: Icons.location_city_outlined,
          onChanged: form.province == null ? null : notifier.selectCourtCity,
        ),
        const SizedBox(height: 22),
        AuthDropdown<Court>(
          hint: 'Court',
          value: form.courtToAdd,
          items: CourtCatalog.courtsIn(
            courts,
            province: form.province,
            city: form.courtCity,
          ),
          icon: Icons.account_balance_outlined,
          labelOf: (court) => court.courtName,
          onChanged: form.courtCity == null ? null : notifier.selectCourt,
        ),
        const SizedBox(height: 16),
        if (courtsAsync.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ),
        if (courtsAsync.hasError && !courtsAsync.isLoading)
          TextButton.icon(
            onPressed: () => ref.invalidate(courtsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load the courts list. Retry'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.authText),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: form.courtToAdd == null
                ? null
                : notifier.addSelectedCourt,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const Text('Add Court'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.accent),
          ),
        ),
        if (form.selectedCourts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final court in form.selectedCourts)
                  Chip(
                    label: Text(
                      '${court.courtName} · ${court.city}',
                      overflow: TextOverflow.ellipsis,
                    ),
                    backgroundColor: AppTheme.ink,
                    labelStyle: const TextStyle(
                      color: AppTheme.authText,
                      fontSize: 13,
                    ),
                    deleteIconColor: AppTheme.authHint,
                    deleteButtonTooltipMessage: 'Remove ${court.courtName}',
                    onDeleted: () => notifier.removeCourt(court),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: AppTheme.onPrimary.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
