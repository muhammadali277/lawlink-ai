import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lawlink/features/meeting_notes/domain/meeting_note.dart';
import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/meeting_notes/data/meeting_notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawlink/core/logging/app_logger.dart';

const _log = AppLogger('ClientMeetingNotesScreen');

class ClientMeetingNotesScreen extends ConsumerStatefulWidget {
  final String appointmentId;

  const ClientMeetingNotesScreen({
    super.key,
    required this.appointmentId,
  });

  @override
  ConsumerState<ClientMeetingNotesScreen> createState() =>
      _ClientMeetingNotesScreenState();
}

class _ClientMeetingNotesScreenState
    extends ConsumerState<ClientMeetingNotesScreen> {

  Appointment? appointmentData;
  
  bool isLoading = true;

  MeetingNote? note;

  @override
  void initState() {
    super.initState();
    loadNote();
  }

    Future<void> loadNote() async {
    try {
        appointmentData = await ref
            .read(appointmentRepositoryProvider)
            .fetchAppointment(widget.appointmentId);

        // Clients get the shared view (private notes are never returned).
        note = await ref
            .read(meetingNotesRepositoryProvider)
            .fetchSharedNote(widget.appointmentId);
    } on AppException catch (e) {
        _log.warning('Load client note error', e);
    }

    if (mounted) {
        setState(() {
        isLoading = false;
        });
    }
  }

  Widget buildPersonTile({
    required String title,
    required String name,
    String? imageUrl,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFFEFF4FF),
          backgroundImage:
              imageUrl != null &&
                      imageUrl.isNotEmpty
                  ? NetworkImage(imageUrl)
                  : null,
          child:
              imageUrl == null ||
                      imageUrl.isEmpty
                  ? Text(
                      name.isNotEmpty
                          ? name[0].toUpperCase()
                          : "?",
                      style: const TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildInfoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [

        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF1E3A8A),
            size: 22,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget buildCard(
    String title,
    String? value,
    IconData icon,
  ) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF1E3A8A),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E3A8A),
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> buildNoteCards() {
    final items = <Widget>[];

    void addCard(String title, String? value, IconData icon) {
      if (value == null || value.trim().isEmpty) return;

      if (items.isNotEmpty) {
        items.add(const SizedBox(height: 18));
      }
      items.add(buildCard(title, value, icon));
    }

    addCard(
      "Case Summary",
      note!.caseSummary,
      Icons.description_outlined,
    );

    addCard(
      "Meeting Discussion",
      note!.meetingDiscussion,
      Icons.forum_outlined,
    );

    addCard(
      "Documents Required",
      note!.documentsRequired,
      Icons.folder_open_outlined,
    );

    addCard(
      "Next Hearing",
      note!.nextHearing == null
          ? null
          : DateFormat('dd MMM yyyy').format(
              note!.nextHearing!,
            ),
      Icons.event_outlined,
    );

    return items;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: Color(0xFF1E3A8A),
              ),
              SizedBox(height: 16),
              Text(
                "Loading Meeting Notes...",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E3A8A),
        centerTitle: true,
        title: const Text(
          "Meeting Notes",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // Appointment Information Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .05),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Appointment Information",
                      style: TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildPersonTile(
                      title: "Lawyer",
                      name: appointmentData?.lawyerName ?? '',
                      imageUrl: appointmentData?.lawyerImage,
                    ),

                    const SizedBox(height: 14),

                    buildInfoTile(
                      Icons.calendar_today,
                      "Date",
                      appointmentData?.appointmentDate != null
                          ? DateFormat('dd MMM yyyy').format(
                              DateTime.parse(
                                appointmentData!.appointmentDate,
                              ),
                            )
                          : '',
                    ),

                    const SizedBox(height: 14),

                    buildInfoTile(
                      Icons.access_time,
                      "Time",
                      appointmentData?.slotTime ?? '',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "Meeting Notes",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),

              if (note?.updatedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  "Last updated: ${DateFormat('dd MMM yyyy • h:mm a').format(note!.updatedAt!)}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],

              const SizedBox(height: 16),

              if (note == null)
                Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 36,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 70,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "No Meeting Notes Yet",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Your lawyer hasn't added notes after your "
                          "consultation yet. Once they do, they'll "
                          "appear here.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Column(
                  children: buildNoteCards(),
                ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.08,),
                  borderRadius:
                      BorderRadius.circular(18),
                ),
                child: const Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Colors.blue,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "These notes are shared by your lawyer after your meeting. They are read-only and cannot be edited by clients.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}