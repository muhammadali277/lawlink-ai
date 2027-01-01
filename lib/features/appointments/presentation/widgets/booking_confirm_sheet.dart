import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/booking_providers.dart';
import 'package:lawlink/features/appointments/presentation/widgets/meeting_type_card.dart';

/// Opens the confirmation sheet. Resolves to true when the booking was sent.
Future<bool> showBookingConfirmSheet(
  BuildContext context, {
  required String lawyerId,
  required String lawyerName,
}) async {
  final booked = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        BookingConfirmSheet(lawyerId: lawyerId, lawyerName: lawyerName),
  );
  return booked ?? false;
}

/// Summary of the chosen slot plus meeting type and notes, then "Confirm".
class BookingConfirmSheet extends ConsumerStatefulWidget {
  const BookingConfirmSheet({
    super.key,
    required this.lawyerId,
    required this.lawyerName,
  });

  final String lawyerId;
  final String lawyerName;

  @override
  ConsumerState<BookingConfirmSheet> createState() =>
      _BookingConfirmSheetState();
}

class _BookingConfirmSheetState extends ConsumerState<BookingConfirmSheet> {
  static final _dateFormat = DateFormat('EEE, d MMM yyyy');

  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(bookingProvider(widget.lawyerId).notifier)
          .submit(notes: _notes.text);
      if (mounted) Navigator.of(context).pop(true);
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.lawyerId)).value;
    final slot = booking?.selectedSlot;
    final date = booking?.selectedDate;
    if (booking == null || slot == null || date == null) {
      return const SizedBox.shrink();
    }
    final notifier = ref.read(bookingProvider(widget.lawyerId).notifier);

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Confirm Consultation',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceMuted,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(icon: Icons.person, text: widget.lawyerName),
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.calendar_today,
                        text: _dateFormat.format(date),
                      ),
                      const SizedBox(height: 14),
                      _InfoRow(icon: Icons.access_time, text: slot.slotTime),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const _Label('Meeting Type'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: MeetingTypeCard(
                        title: 'Online',
                        icon: Icons.videocam_rounded,
                        isSelected: booking.meetingType == MeetingType.online,
                        onTap: () =>
                            notifier.setMeetingType(MeetingType.online),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: MeetingTypeCard(
                        title: 'In Office',
                        icon: Icons.location_city_rounded,
                        isSelected: booking.meetingType == MeetingType.office,
                        onTap: () =>
                            notifier.setMeetingType(MeetingType.office),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const _Label('Additional Notes'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  maxLines: 4,
                  maxLength: BookingNotifier.maxNotesLength,
                  validator: BookingNotifier.validateNotes,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Briefly describe your legal concern...',
                    fillColor: AppTheme.surfaceMuted,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: booking.isSubmitting ? null : _confirm,
                    child: booking.isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          )
                        : const Text('Confirm Appointment'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
