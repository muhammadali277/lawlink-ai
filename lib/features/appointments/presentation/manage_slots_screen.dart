import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/features/appointments/data/appointment_service.dart';

import 'package:lawlink/features/appointments/presentation/widgets/slot_time_chip.dart';
import 'package:lawlink/features/appointments/presentation/widgets/created_slot_tile.dart';
import 'package:lawlink/features/appointments/presentation/widgets/slot_section_title.dart';

class ManageSlotsScreen extends StatefulWidget {
  const ManageSlotsScreen({
    super.key,
  });

  @override
  State<ManageSlotsScreen> createState() =>
      _ManageSlotsScreenState();
}

class _ManageSlotsScreenState
    extends State<ManageSlotsScreen> {
  final AppointmentService service =
      AppointmentService();

  final user =
      Supabase.instance.client.auth.currentUser;

  DateTime startDate =
      DateTime.now();

  DateTime endDate =
      DateTime.now();

  bool creatingSlots = false;

  final List<String> slots = [
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '1:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
    '5:00 PM',
  ];

  final List<String> selectedSlots = [];

  final List<int> selectedWeekdays = [
    1,
    2,
    3,
    4,
    5,
  ];

  final Map<int, String> weekdays = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  // =========================
  // PICK START DATE
  // =========================

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        startDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
        );

        if (endDate.isBefore(startDate)) {
          endDate = startDate;
        }
      });
    }
  }

  // =========================
  // PICK END DATE
  // =========================

  Future<void> pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.isBefore(startDate)
          ? startDate
          : endDate,
      firstDate: startDate,
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        endDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
        );
      });
    }
  }

  // =========================
  // FORMAT DATE
  // =========================

  String formatDate(
    DateTime date,
  ) {
    return "${date.day}/${date.month}/${date.year}";
  }

  // =========================
  // GET DATES IN RANGE
  // =========================

  List<DateTime> getSelectedDates() {
    final List<DateTime> dates = [];

    DateTime current = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final DateTime last = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    while (!current.isAfter(last)) {
      if (selectedWeekdays.contains(
        current.weekday,
      )) {
        dates.add(current);
      }

      current = current.add(
        const Duration(days: 1),
      );
    }

    return dates;
  }

  // =========================
  // CHECK EXISTING SLOTS
  // =========================

  Future<Set<String>> getExistingSlotKeys({
    required DateTime start,
    required DateTime end,
  }) async {
    final rangeStart = DateTime(
      start.year,
      start.month,
      start.day,
    );

    final rangeEnd = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(
      const Duration(days: 1),
    );

    final data = await Supabase
        .instance.client
        .from('lawyer_slots')
        .select(
          'slot_date, slot_time',
        )
        .eq(
          'lawyer_id',
          user!.id,
        )
        .gte(
          'slot_date',
          rangeStart.toIso8601String(),
        )
        .lt(
          'slot_date',
          rangeEnd.toIso8601String(),
        );

    final existingKeys = <String>{};

    for (final slot in data) {
      final date = DateTime.parse(
        slot['slot_date'],
      );

      final dateKey =
          "${date.year}-${date.month}-${date.day}";

      final timeKey =
          slot['slot_time'].toString();

      existingKeys.add(
        "$dateKey-$timeKey",
      );
    }

    return existingKeys;
  }

  // =========================
  // CREATE BULK SLOTS
  // =========================

  Future<void> createSlots() async {
    if (user == null) {
      return;
    }

    if (selectedSlots.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Select at least one time slot',
          ),
        ),
      );

      return;
    }

    if (selectedWeekdays.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Select at least one weekday',
          ),
        ),
      );

      return;
    }

    final selectedDates =
        getSelectedDates();

    if (selectedDates.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'No valid dates found in selected range',
          ),
        ),
      );

      return;
    }

    try {
      setState(() {
        creatingSlots = true;
      });

      final existingSlotKeys =
          await getExistingSlotKeys(
        start: startDate,
        end: endDate,
      );

      int createdCount = 0;
      int skippedCount = 0;

      for (final date in selectedDates) {
        final dateKey =
            "${date.year}-${date.month}-${date.day}";

        for (final slot in selectedSlots) {
          final key = "$dateKey-$slot";

          if (existingSlotKeys.contains(key)) {
            skippedCount++;
            continue;
          }

          await service.createSlot(
            lawyerId: user!.id,
            date: date,
            time: slot,
          );

          createdCount++;
        }
      }

      if (mounted) {
        setState(() {
          selectedSlots.clear();
          creatingSlots = false;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Created $createdCount slots. Skipped $skippedCount duplicate slots.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          creatingSlots = false;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text('$e'),
          ),
        );
      }
    }
  }

  // =========================
  // STREAM SLOTS
  // =========================

  Stream<List<Map<String, dynamic>>>
      streamSlots() {
    return Supabase
        .instance.client
        .from('lawyer_slots')
        .stream(
          primaryKey: ['id'],
        )
        .eq(
          'lawyer_id',
          user!.id,
        )
        .order(
          'slot_date',
        );
  }

  // =========================
  // DELETE SLOT
  // =========================

  Future<void> deleteSlot(
    String slotId,
  ) async {
    try {
      await Supabase
          .instance.client
          .from('lawyer_slots')
          .delete()
          .eq(
            'id',
            slotId,
          );

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Slot deleted',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text('$e'),
        ),
      );
    }
  }

  // =========================
  // DATE BOX
  // =========================

  Widget buildDateBox({
    required String title,
    required String date,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withValues(alpha: 0.04),
                blurRadius: 10,
                offset:
                    const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month,
                color: Color(0xFF1E3A8A),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color:
                            Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style:
                          const TextStyle(
                        fontSize: 15,
                        fontWeight:
                            FontWeight.w600,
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

  // =========================
  // WEEKDAY CHIP
  // =========================

  Widget buildWeekdayChip(
    int day,
    String label,
  ) {
    final isSelected =
        selectedWeekdays.contains(day);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedWeekdays.remove(day);
          } else {
            selectedWeekdays.add(day);
          }
        });
      },
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E3A8A)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1E3A8A)
                : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : Colors.black87,
            fontWeight:
                FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F7FB),

      appBar: AppBar(
        title: const Text(
          'Manage Slots',
        ),
        backgroundColor:
            Colors.transparent,
        foregroundColor:
            Colors.black,
        elevation: 0,
      ),

      body: StreamBuilder<
          List<Map<String, dynamic>>>(
        stream: streamSlots(),
        builder: (context, snapshot) {
          final createdSlots =
              snapshot.data ?? [];

          return SingleChildScrollView(
            padding:
                const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // =====================
                // HEADER
                // =====================

                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient:
                        const LinearGradient(
                      colors: [
                        Color(0xFF0F172A),
                        Color(0xFF1E3A8A),
                      ],
                      begin: Alignment.topLeft,
                      end:
                          Alignment.bottomRight,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      28,
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage Availability',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Create slots for a single day, whole week, month, or custom date range.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // =====================
                // DATE RANGE SECTION
                // =====================

                const SlotSectionTitle(
                  title: 'Select Date Range',
                  subtitle:
                      'Choose one day, a week, or even a full month.',
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    buildDateBox(
                      title: 'Start Date',
                      date: formatDate(startDate),
                      onTap: pickStartDate,
                    ),
                    const SizedBox(width: 12),
                    buildDateBox(
                      title: 'End Date',
                      date: formatDate(endDate),
                      onTap: pickEndDate,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // =====================
                // WEEKDAYS SECTION
                // =====================

                const SlotSectionTitle(
                  title: 'Select Working Days',
                  subtitle:
                      'Slots will be created only for selected days.',
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: weekdays.entries
                      .map(
                        (entry) =>
                            buildWeekdayChip(
                          entry.key,
                          entry.value,
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 30),

                // =====================
                // SLOT SECTION
                // =====================

                const SlotSectionTitle(
                  title:
                      'Available Time Slots',
                  subtitle:
                      'Select one or multiple consultation times.',
                ),

                const SizedBox(height: 18),

                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: slots.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 2.5,
                  ),
                  itemBuilder:
                      (context, index) {
                    final slot =
                        slots[index];

                    final isSelected =
                        selectedSlots.contains(
                      slot,
                    );

                    return SlotTimeChip(
                      time: slot,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedSlots.remove(
                              slot,
                            );
                          } else {
                            selectedSlots.add(
                              slot,
                            );
                          }
                        });
                      },
                    );
                  },
                ),

                const SizedBox(height: 28),

                // =====================
                // BUTTON
                // =====================

                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: creatingSlots
                        ? null
                        : createSlots,
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(
                        0xFF1E3A8A,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),
                    ),
                    child: creatingSlots
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Bulk Slots',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 36),

                // =====================
                // CREATED SLOTS
                // =====================

                const SlotSectionTitle(
                  title: 'Created Slots',
                  subtitle:
                      'Manage your existing availability.',
                ),

                const SizedBox(height: 18),

                if (createdSlots.isEmpty)
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(
                      24,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'No slots created yet',
                      ),
                    ),
                  )
                else
                  Column(
                    children:
                        createdSlots.map(
                      (slot) {
                        final slotDate =
                            DateTime.parse(
                          slot['slot_date'],
                        );

                        final isExpired =
                            slotDate.isBefore(
                          DateTime(
                            DateTime.now()
                                .year,
                            DateTime.now()
                                .month,
                            DateTime.now()
                                .day,
                          ),
                        );

                        return FutureBuilder(
                          future: Supabase
                              .instance.client
                              .from(
                                'appointments',
                              )
                              .select(
                                'client_name',
                              )
                              .eq(
                                'slot_id',
                                slot['id'],
                              )
                              // Only the live booking; older rejected or
                              // cancelled ones would make maybeSingle() throw.
                              .inFilter(
                                'status',
                                ['pending', 'approved'],
                              )
                              .maybeSingle(),
                          builder: (
                            context,
                            appointmentSnapshot,
                          ) {
                            String? clientName;

                            if (appointmentSnapshot
                                .hasData) {
                              clientName =
                                  appointmentSnapshot
                                          .data?[
                                      'client_name'];
                            }

                            return CreatedSlotTile(
                              date:
                                  slot['slot_date'],
                              time:
                                  slot['slot_time'],
                              isBooked:
                                  slot['is_booked'] ??
                                      false,
                              isExpired:
                                  isExpired,
                              clientName:
                                  clientName,
                              onDelete: () {
                                deleteSlot(
                                  slot['id'],
                                );
                              },
                            );
                          },
                        );
                      },
                    ).toList(),
                  ),

                const SizedBox(height: 120),
              ],
            ),
          );
        },
      ),
    );
  }
}
