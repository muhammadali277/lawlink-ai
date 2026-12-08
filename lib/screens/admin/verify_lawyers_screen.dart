import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../theme/app_theme.dart';

class VerifyLawyersScreen
    extends StatefulWidget {
  const VerifyLawyersScreen({
    super.key,
  });

  @override
  State<VerifyLawyersScreen>
      createState() =>
          _VerifyLawyersScreenState();
}

class _VerifyLawyersScreenState
    extends State<VerifyLawyersScreen> {
  final AdminService service =
      AdminService();

  late Future<List<Map<String, dynamic>>>
      lawyers;

  @override
  void initState() {
    super.initState();
    loadLawyers();
  }

  void loadLawyers() {
    lawyers = service.getLawyers();
  }

  // =========================
  // STATUS COLORS
  // =========================

  Color getStatusColor(String status) {
    switch (status) {
      case 'verified':
        return Colors.green;

      case 'rejected':
        return Colors.red;

      default:
        return Colors.orange;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'verified':
        return Icons.verified_rounded;

      case 'rejected':
        return Icons.cancel_rounded;

      default:
        return Icons.pending_actions_rounded;
    }
  }

  // =========================
  // REJECTION DIALOG
  // =========================

  Future<void> showRejectDialog(
    String lawyerId,
  ) async {
    final reasonController =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            "Reject Lawyer",
          ),

          content: TextField(
            controller:
                reasonController,

            maxLines: 4,

            decoration:
                const InputDecoration(
              hintText:
                  "Enter rejection reason",
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton(
              onPressed: () async {
                await service
                    .rejectLawyer(
                  lawyerId,
                  reasonController.text
                      .trim(),
                );

                if (mounted) {
                  Navigator.pop(context);

                  setState(() {
                    loadLawyers();
                  });
                }
              },

              child: const Text(
                "Reject",
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // LAWYER DETAILS SHEET
  // =========================

  void showLawyerDetails(
    Map<String, dynamic> lawyer,
  ) {
    final status =
        lawyer['verification_status'] ??
            'pending';

    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.white,

      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),

      builder: (_) {
        return Padding(
          padding:
              const EdgeInsets.all(24),

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 6,

                    decoration:
                        BoxDecoration(
                      color: Colors.grey[300],

                      borderRadius:
                          BorderRadius
                              .circular(20),
                    ),
                  ),
                ),

                const SizedBox(
                    height: 24),

                Row(
                  children: [
                    CircleAvatar(
                      radius: 38,

                      backgroundColor:
                          const Color(
                        0xFFDBEAFE,
                      ),

                      backgroundImage:
                          lawyer['profile_image'] !=
                                  null
                              ? NetworkImage(
                                  lawyer[
                                      'profile_image'],
                                )
                              : null,

                      child:
                          lawyer['profile_image'] ==
                                  null
                              ? Text(
                                  (lawyer['name'] ??
                                          'L')[0]
                                      .toUpperCase(),

                                  style:
                                      const TextStyle(
                                    fontSize: 28,

                                    fontWeight:
                                        FontWeight
                                            .bold,

                                    color: Color(
                                      0xFF1E3A8A,
                                    ),
                                  ),
                                )
                              : null,
                    ),

                    const SizedBox(
                        width: 18),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          Text(
                            lawyer['name'] ??
                                '',

                            style:
                                const TextStyle(
                              fontSize: 24,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                              height: 6),

                          Text(
                            lawyer['email'] ??
                                '',

                            style:
                                TextStyle(
                              color: Colors
                                  .grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 28),

                buildInfoTile(
                  Icons.gavel_rounded,
                  "Main Specialty",
                  lawyer['specialty'] ??
                      '',
                ),

                buildInfoTile(
                  Icons.list_alt_rounded,
                  "Sub Specialties",
                  lawyer[
                          'sub_specialties'] ??
                      '',
                ),

                buildInfoTile(
                  Icons.location_on,
                  "City",
                  lawyer['city'] ?? '',
                ),

                buildInfoTile(
                  Icons.account_balance,
                  "Court Type",
                  lawyer['court_type'] ??
                      '',
                ),

                buildInfoTile(
                  Icons.badge,
                  "License Number",
                  lawyer[
                          'license_number'] ??
                      '',
                ),

                buildInfoTile(
                  Icons.work_history,
                  "Experience",
                  "${lawyer['experience_years'] ?? 0} Years",
                ),

                buildInfoTile(
                  Icons.payments_rounded,
                  "Consultation Fee",
                  "PKR ${lawyer['fee'] ?? 0}",
                ),

                buildInfoTile(
                  getStatusIcon(status),
                  "Verification Status",
                  status.toUpperCase(),
                ),

                if (status ==
                        'rejected' &&
                    lawyer[
                            'rejection_reason'] !=
                        null) ...[
                  const SizedBox(
                      height: 18),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets
                            .all(18),

                    decoration:
                        BoxDecoration(
                      color: Colors.red
                          .withOpacity(
                              0.08),

                      borderRadius:
                          BorderRadius
                              .circular(
                                  18),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        const Text(
                          "Rejection Reason",

                          style: TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,

                            color: Colors.red,
                          ),
                        ),

                        const SizedBox(
                            height: 8),

                        Text(
                          lawyer[
                              'rejection_reason'],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(
                    height: 28),

                Row(
                  children: [
                    Expanded(
                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              Colors.green,

                          padding:
                              const EdgeInsets
                                  .symmetric(
                            vertical: 16,
                          ),
                        ),

                        onPressed:
                            () async {
                          await service
                              .verifyLawyer(
                            lawyer['id'],
                          );

                          if (mounted) {
                            Navigator.pop(
                                context);

                            setState(() {
                              loadLawyers();
                            });
                          }
                        },

                        child: const Text(
                          "Verify",
                        ),
                      ),
                    ),

                    const SizedBox(
                        width: 14),

                    Expanded(
                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              Colors.red,

                          padding:
                              const EdgeInsets
                                  .symmetric(
                            vertical: 16,
                          ),
                        ),

                        onPressed:
                            () async {
                          Navigator.pop(
                              context);

                          await showRejectDialog(
                            lawyer['id'],
                          );
                        },

                        child: const Text(
                          "Reject",
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================
  // INFO TILE
  // =========================

  Widget buildInfoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),

      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.grey.shade50,

        borderRadius:
            BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color: AppTheme.primary
                  .withOpacity(0.1),

              borderRadius:
                  BorderRadius.circular(
                      14),
            ),

            child: Icon(
              icon,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  title,

                  style: TextStyle(
                    color:
                        Colors.grey[600],

                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                    height: 4),

                Text(
                  value,

                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,

                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F7FB),

      appBar: AppBar(
        title: const Text(
          "Lawyer Verification",
        ),
      ),

      body:
          FutureBuilder<
              List<
                  Map<String, dynamic>>>(
        future: lawyers,

        builder:
            (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final list =
              snapshot.data!;

          if (list.isEmpty) {
            return const Center(
              child: Text(
                "No lawyers found",
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(16),

            itemCount: list.length,

            itemBuilder:
                (context, index) {
              final lawyer =
                  list[index];

              final status =
                  lawyer[
                          'verification_status'] ??
                      'pending';

              final color =
                  getStatusColor(
                status,
              );

              return GestureDetector(
                onTap: () {
                  showLawyerDetails(
                    lawyer,
                  );
                },

                child: Container(
                  margin:
                      const EdgeInsets.only(
                    bottom: 18,
                  ),

                  padding:
                      const EdgeInsets.all(
                    18,
                  ),

                  decoration:
                      BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(
                            24),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(
                                0.04),

                        blurRadius: 16,

                        offset:
                            const Offset(
                          0,
                          6,
                        ),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,

                        backgroundColor:
                            color.withOpacity(
                                0.12),

                        backgroundImage:
                            lawyer['profile_image'] !=
                                    null
                                ? NetworkImage(
                                    lawyer[
                                        'profile_image'],
                                  )
                                : null,

                        child:
                            lawyer['profile_image'] ==
                                    null
                                ? Text(
                                    (lawyer['name'] ??
                                            'L')[0]
                                        .toUpperCase(),

                                    style:
                                        TextStyle(
                                      color:
                                          color,

                                      fontWeight:
                                          FontWeight
                                              .bold,

                                      fontSize:
                                          24,
                                    ),
                                  )
                                : null,
                      ),

                      const SizedBox(
                          width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            Text(
                              lawyer['name'] ??
                                  '',

                              style:
                                  const TextStyle(
                                fontSize: 18,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              lawyer[
                                      'specialty'] ??
                                  '',

                              style:
                                  const TextStyle(
                                color:
                                    Colors.grey,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              lawyer[
                                      'court_type'] ??
                                  '',

                              style:
                                  TextStyle(
                                color: Colors
                                        .grey[
                                    700],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),

                        decoration:
                            BoxDecoration(
                          color: color
                              .withOpacity(
                                  0.12),

                          borderRadius:
                              BorderRadius.circular(
                                  14),
                        ),

                        child: Text(
                          status
                              .toUpperCase(),

                          style: TextStyle(
                            color: color,

                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}