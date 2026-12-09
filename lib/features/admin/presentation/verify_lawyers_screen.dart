import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/core/errors/app_exception.dart';
import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/admin/presentation/providers/admin_providers.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/shared/widgets/async_value_view.dart';
import 'package:lawlink/core/theme/app_theme.dart';

class VerifyLawyersScreen
    extends ConsumerStatefulWidget {
  const VerifyLawyersScreen({
    super.key,
  });

  @override
  ConsumerState<VerifyLawyersScreen>
      createState() =>
          _VerifyLawyersScreenState();
}

class _VerifyLawyersScreenState
    extends ConsumerState<VerifyLawyersScreen> {
  AdminRepository get _admin => ref.read(adminRepositoryProvider);

  /// Runs an admin action, refreshes the list, and reports failures.
  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
      ref.invalidate(adminLawyersProvider);
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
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
              onPressed: () => _runAction(
                () => _admin.rejectLawyer(lawyerId, reasonController.text.trim()),
              ),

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
    Lawyer lawyer,
  ) {
    final status =
        lawyer.verificationStatus;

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
                          lawyer.profileImage !=
                                  null
                              ? NetworkImage(
                                  lawyer.profileImage!,
                                )
                              : null,

                      child:
                          lawyer.profileImage ==
                                  null
                              ? Text(
                                  (lawyer.name)[0]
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
                            lawyer.name,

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
                            lawyer.email ??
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
                  lawyer.specialty,
                ),

                buildInfoTile(
                  Icons.list_alt_rounded,
                  "Sub Specialties",
                  lawyer.subSpecialties,
                ),

                buildInfoTile(
                  Icons.location_on,
                  "City",
                  lawyer.city,
                ),

                buildInfoTile(
                  Icons.account_balance,
                  "Court Type",
                  lawyer.courtType,
                ),

                buildInfoTile(
                  Icons.badge,
                  "License Number",
                  lawyer.licenseNumber,
                ),

                buildInfoTile(
                  Icons.work_history,
                  "Experience",
                  "${lawyer.experienceYears} Years",
                ),

                buildInfoTile(
                  Icons.payments_rounded,
                  "Consultation Fee",
                  "PKR ${lawyer.fee}",
                ),

                buildInfoTile(
                  getStatusIcon(status),
                  "Verification Status",
                  status.toUpperCase(),
                ),

                if (status ==
                        'rejected' &&
                    lawyer.rejectionReason !=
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
                          .withValues(alpha: 0.08),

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
                          lawyer.rejectionReason!,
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
                            () => _runAction(
                          () => _admin.verifyLawyer(lawyer.id),
                        ),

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
                            lawyer.id,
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
                  .withValues(alpha: 0.1),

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
          AsyncValueView<List<Lawyer>>(
        value: ref.watch(adminLawyersProvider),

        onRetry: () => ref.invalidate(adminLawyersProvider),

        data: (list) {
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
                  lawyer.verificationStatus;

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
                            .withValues(alpha: 0.04),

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
                            color.withValues(alpha: 0.12),

                        backgroundImage:
                            lawyer.profileImage !=
                                    null
                                ? NetworkImage(
                                  lawyer.profileImage!,
                                  )
                                : null,

                        child:
                            lawyer.profileImage ==
                                    null
                                ? Text(
                                    (lawyer.name)[0]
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
                              lawyer.name,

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
                              lawyer.specialty,

                              style:
                                  const TextStyle(
                                color:
                                    Colors.grey,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              lawyer.courtType,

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
                              .withValues(alpha: 0.12),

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