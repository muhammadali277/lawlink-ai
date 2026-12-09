import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/meeting_notes/domain/meeting_note_model.dart';
import 'package:lawlink/features/meeting_notes/data/meeting_notes_service.dart';
import 'package:intl/intl.dart';
import 'package:lawlink/core/logging/app_logger.dart';

const _log = AppLogger('MeetingNotesScreen');

class MeetingNotesScreen extends StatefulWidget {
  final String appointmentId;

  const MeetingNotesScreen({
    super.key,
    required this.appointmentId,
  });

  @override
  State<MeetingNotesScreen> createState() => _MeetingNotesScreenState();
}

class _MeetingNotesScreenState extends State<MeetingNotesScreen> {
  final caseSummaryController = TextEditingController();
  final discussionController = TextEditingController();
  final documentsController = TextEditingController();
  final privateNotesController = TextEditingController();

  final MeetingNotesService meetingNotesService = MeetingNotesService();

  final supabase = Supabase.instance.client;

  bool isLoading = true;
  bool isSaving = false;

  Map<String, dynamic>? appointmentData;

  DateTime? nextHearing;

  @override
  void initState() {
    super.initState();
    loadMeetingNotes();
  }

    Future<void> loadMeetingNotes() async {
      try {
        // Load appointment details
        appointmentData = await supabase
            .from('appointments')
            .select()
            .eq('id', widget.appointmentId)
            .single();

        // Load meeting note
        final note = await meetingNotesService.getMeetingNote(
          widget.appointmentId,
        );

        if (note != null) {
          caseSummaryController.text = note.caseSummary ?? '';
          discussionController.text = note.meetingDiscussion ?? '';
          documentsController.text = note.documentsRequired ?? '';
          privateNotesController.text = note.privateNotes ?? '';
          nextHearing = note.nextHearing;
        }
      } catch (e) {
        _log.warning('Load meeting data error', e);
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }

  @override
  void dispose() {
    caseSummaryController.dispose();
    discussionController.dispose();
    documentsController.dispose();
    privateNotesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: nextHearing ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        nextHearing = picked;
      });
    }
  }

  Widget buildSection({
    required String title,
    required TextEditingController controller,
    int maxLines = 4,
    String hint = "",
  }) {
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
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1E3A8A),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: maxLines,
              enabled: !isSaving,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: hint,

                filled: true,
                fillColor: const Color(0xFFF8FAFC),

                contentPadding:
                    const EdgeInsets.all(18),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                ),

                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(16),
                  ),
                  borderSide: BorderSide(
                    color: Color(0xFF1E3A8A),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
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
            children: [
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Appointment Details",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildPersonTile(
                      title: "Client",
                      name: appointmentData?['client_name'] ?? '',
                      imageUrl: appointmentData?['client_profile_image'],
                    ),

                    const SizedBox(height: 14),

                    buildPersonTile(
                      title: "Lawyer",
                      name: appointmentData?['lawyer_name'] ?? '',
                      imageUrl: appointmentData?['lawyer_image'],
                    ),

                    const SizedBox(height: 14),

                    buildInfoTile(
                      Icons.calendar_today,
                      "Date",
                      appointmentData?['appointment_date'] != null
                          ? DateFormat('dd MMM yyyy').format(
                              DateTime.parse(
                                appointmentData!['appointment_date'],
                              ),
                            )
                          : '',
                    ),

                    const SizedBox(height: 14),

                    buildInfoTile(
                      Icons.access_time,
                      "Time",
                      appointmentData?['slot_time'] ?? '',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              buildSection(
                title: "Case Summary",
                controller:
                    caseSummaryController,
                hint:
                    "Brief overview of the client's case...",
              ),

              const SizedBox(height: 18),

              buildSection(
                title:
                    "Meeting Discussion",
                controller:
                    discussionController,
                hint:
                    "Discussion during consultation...",
              ),

              const SizedBox(height: 18),

              buildSection(
                title:
                    "Documents Required",
                controller:
                    documentsController,
                hint:
                    "Mention documents the client should provide...",
              ),

              const SizedBox(height: 18),

              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Next Hearing",
                        style: TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 15),
                      InkWell(
                        onTap: pickDate,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF1E3A8A),
                            ),
                          ),
                          child: Row(
                            children: [

                              const Icon(
                                Icons.event,
                                color: Color(0xFF1E3A8A),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  nextHearing == null
                                      ? "Select Hearing Date"
                                      : DateFormat(
                                          'dd MMM yyyy',
                                        ).format(nextHearing!),
                                ),
                              ),

                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              buildSection(
                title:
                    "Private Notes (Lawyer Only)",
                controller:
                    privateNotesController,
                hint:
                    "Only visible to the lawyer...",
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 52,
                child:
                    ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFF1E3A8A),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                  ),
                  icon:
                      const Icon(Icons.save_rounded, color: Colors.white),
                  label: isSaving
                      ? const Text(
                          "Saving...",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Save Meeting Notes",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                  onPressed: isSaving
                      ? null
                      : () async {
                    final user =
                        supabase.auth.currentUser;

                    if (user == null) return;

                    setState(() {
                      isSaving = true;
                    });

                    try {
                      final appointment =
                          await supabase
                              .from(
                                  'appointments')
                              .select()
                              .eq(
                                'id',
                                widget
                                    .appointmentId,
                              )
                              .single();

                      final note =
                          MeetingNote(
                        id: '',
                        appointmentId:
                            widget
                                .appointmentId,
                        lawyerId:
                            user.id,
                        clientId:
                            appointment[
                                'client_id'],
                        caseSummary:
                            caseSummaryController
                                .text
                                .trim(),
                        meetingDiscussion:
                            discussionController
                                .text
                                .trim(),
                        documentsRequired:
                            documentsController
                                .text
                                .trim(),
                        nextHearing:
                            nextHearing,
                        privateNotes:
                            privateNotesController
                                .text
                                .trim(),
                      );

                      await meetingNotesService
                          .saveMeetingNote(
                              note);

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          content: const Text(
                            "Meeting notes saved successfully!",
                          ),
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          isSaving = false;
                        });
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}