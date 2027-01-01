import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lawlink/app/routes.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';
import 'package:lawlink/features/appointments/presentation/providers/booking_providers.dart';
import 'package:lawlink/features/appointments/presentation/widgets/booking_calendar.dart';
import 'package:lawlink/features/appointments/presentation/widgets/booking_confirm_sheet.dart';
import 'package:lawlink/features/appointments/presentation/widgets/slot_picker.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/presentation/providers/lawyer_providers.dart';
import 'package:lawlink/shared/widgets/app_back_button.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

/// `/lawyers/:id/book` — pick a day and a free slot, then confirm.
class LawyerBookingScreen extends ConsumerWidget {
  const LawyerBookingScreen({super.key, required this.lawyerId});

  final String lawyerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lawyerAsync = ref.watch(lawyerProfileProvider(lawyerId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: AppBackButton(
          fallbackLocation: AppRoutes.lawyerProfile(lawyerId),
        ),
        title: const Text('Book Appointment'),
      ),
      body: AsyncValueView<Lawyer?>(
        value: lawyerAsync,
        onRetry: () => ref.invalidate(lawyerProfileProvider(lawyerId)),
        data: (lawyer) {
          if (lawyer == null) {
            return const NotFoundView(
              title: 'Lawyer not found',
              message: "This profile doesn't exist or is no longer listed.",
            );
          }
          if (!lawyer.isVerified) {
            return const NotFoundView(
              title: 'Not accepting bookings',
              message:
                  'This lawyer is not verified yet, so bookings are '
                  'closed for now.',
            );
          }
          return _BookingBody(lawyer: lawyer);
        },
      ),
    );
  }
}

class _BookingBody extends ConsumerWidget {
  const _BookingBody({required this.lawyer});

  final Lawyer lawyer;

  Future<void> _continue(BuildContext context) async {
    final booked = await showBookingConfirmSheet(
      context,
      lawyerId: lawyer.id,
      lawyerName: lawyer.name,
    );
    if (!booked || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment request sent successfully')),
    );
    context.go(AppRoutes.client(ClientTab.appointments));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = bookingProvider(lawyer.id);

    return AsyncValueView<BookingState>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (booking) {
        final notifier = ref.read(provider.notifier);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _LawyerSummary(lawyer: lawyer),
                const SizedBox(height: 20),
                if (booking.availability.isEmpty)
                  const _Notice(
                    'This lawyer has no open slots right now. '
                    'Please check again later.',
                  )
                else
                  BookingCalendar(
                    booking: booking,
                    onDaySelected: notifier.selectDate,
                  ),
                const SizedBox(height: 22),
                if (booking.selectedDate != null)
                  booking.slots.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (e, _) => ErrorView(
                      message: AppException.from(e).message,
                      onRetry: () => notifier.selectDate(booking.selectedDate!),
                    ),
                    data: (List<LawyerSlot> slots) => SlotPicker(
                      slots: slots,
                      selectedSlotId: booking.selectedSlot?.id,
                      onSelected: notifier.selectSlot,
                    ),
                  ),
                if (booking.selectedSlot != null) ...[
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 58,
                    child: ElevatedButton(
                      onPressed: booking.canContinue
                          ? () => _continue(context)
                          : null,
                      child: const Text('Continue'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LawyerSummary extends StatelessWidget {
  const _LawyerSummary({required this.lawyer});

  final Lawyer lawyer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.gavel_rounded, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${lawyer.name} · ${lawyer.specialty}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Rs ${lawyer.fee}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}
