import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:lawlink/core/theme/app_theme.dart';
import 'package:lawlink/features/appointments/presentation/providers/booking_providers.dart';

/// Month calendar that marks days with free slots (green) and fully booked
/// days (red). Only available days can be selected.
class BookingCalendar extends StatefulWidget {
  const BookingCalendar({
    super.key,
    required this.booking,
    required this.onDaySelected,
  });

  final BookingState booking;
  final ValueChanged<DateTime> onDaySelected;

  @override
  State<BookingCalendar> createState() => _BookingCalendarState();
}

class _BookingCalendarState extends State<BookingCalendar> {
  late DateTime _focusedDay = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final booking = widget.booking;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose Appointment Date',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 16),
          TableCalendar(
            firstDay: today,
            lastDay: DateTime(today.year + 2, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(booking.selectedDate, day),
            enabledDayPredicate: booking.isAvailable,
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
            ),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppTheme.primarySoft,
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(color: AppTheme.ink),
              selectedDecoration: BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            onDaySelected: (selected, focused) {
              setState(() => _focusedDay = focused);
              widget.onDaySelected(selected);
            },
            onPageChanged: (focused) => _focusedDay = focused,
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, _) =>
                  _DayCell(day: day, status: booking.statusOf(day)),
            ),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Legend(color: AppTheme.success, label: 'Available'),
              _Legend(color: AppTheme.danger, label: 'Fully booked'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.status});

  final DateTime day;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'available' => AppTheme.success,
      'full' => AppTheme.danger,
      _ => null,
    };
    final description = switch (status) {
      'available' => ', slots available',
      'full' => ', fully booked',
      _ => '',
    };
    return Semantics(
      label: '${day.day}$description',
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: color != null ? AppTheme.onPrimary : AppTheme.ink,
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
