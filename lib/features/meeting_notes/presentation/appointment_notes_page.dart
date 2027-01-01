import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:lawlink/features/auth/presentation/providers/session_providers.dart';
import 'package:lawlink/features/meeting_notes/presentation/client_meeting_notes_screen.dart';
import 'package:lawlink/features/meeting_notes/presentation/meeting_notes_screen.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/shared/widgets/not_found_view.dart';

/// `/appointments/:id/notes` — the lawyer edits the meeting note, the client
/// reads its shared part. Which one is decided by who the caller is *on this
/// appointment*, not only by role.
class AppointmentNotesPage extends ConsumerWidget {
  const AppointmentNotesPage({super.key, required this.appointmentId});

  final String appointmentId;

  static const _notFound = NotFoundPage(
    title: 'Appointment not found',
    message: "This appointment doesn't exist or isn't one of yours.",
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myId = ref.watch(currentUserIdProvider);
    final async = ref.watch(appointmentByIdProvider(appointmentId));

    return async.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: '$e',
          onRetry: () => ref.invalidate(appointmentByIdProvider(appointmentId)),
        ),
      ),
      data: (Appointment? appointment) {
        if (appointment == null || myId == null) return _notFound;
        if (appointment.lawyerId == myId) {
          return MeetingNotesScreen(appointmentId: appointmentId);
        }
        if (appointment.clientId == myId) {
          return ClientMeetingNotesScreen(appointmentId: appointmentId);
        }
        return _notFound;
      },
    );
  }
}
