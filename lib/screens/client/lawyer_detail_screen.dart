import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/lawyer_model.dart';
import '../../services/appointment_service.dart';
import '../common/chat_screen.dart';

class LawyerDetailScreen
    extends StatefulWidget {

  final Lawyer lawyer;

  const LawyerDetailScreen({

    super.key,

    required this.lawyer,
  });

  @override
  State<LawyerDetailScreen>
      createState() =>
          _LawyerDetailScreenState();
}

class _LawyerDetailScreenState
    extends State<
        LawyerDetailScreen> {

  final AppointmentService
      appointmentService =
      AppointmentService();

  DateTime? selectedDate;

  List<Map<String, dynamic>>
      availableSlots = [];

  bool isLoadingSlots = false;

  String? selectedSlotId;

  String? selectedSlotTime;

  Map<DateTime, String>
      availabilityDates = {};

  DateTime focusedDay =
      DateTime.now();

  bool showCalendar = false;

  String selectedMeetingType =
    'online';

  final TextEditingController
      notesController =
      TextEditingController();

  @override
  void initState() {

    super.initState();

    loadAvailability();
  }

  // =========================
  // LOAD AVAILABILITY
  // =========================

  Future<void> loadAvailability() async {

    final result =
        await appointmentService
            .getLawyerAvailabilityDates(
      widget.lawyer.id,
    );

    setState(() {

      availabilityDates = result;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final lawyer = widget.lawyer;

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      body: SafeArea(

        child:
            SingleChildScrollView(

          padding:
              const EdgeInsets.all(
            20,
          ),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [

              // =====================
              // TOP BAR
              // =====================

              Row(

                children: [

                  Container(

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),

                      boxShadow: [

                        BoxShadow(

                          color:
                              Colors.black
                                  .withOpacity(
                            0.04,
                          ),

                          blurRadius:
                              10,

                          offset:
                              const Offset(
                            0,
                            4,
                          ),
                        ),
                      ],
                    ),

                    child: IconButton(

                      onPressed: () {

                        Navigator.pop(
                          context,
                        );
                      },

                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Color(
                          0xFF1E3A8A,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  Container(

                    padding:
                        const EdgeInsets.symmetric(

                      horizontal: 14,

                      vertical: 10,
                    ),

                    decoration:
                        BoxDecoration(

                      color:
                          const Color(
                        0xFFDBEAFE,
                      ),

                      borderRadius:
                          BorderRadius.circular(
                        40,
                      ),
                    ),

                    child: const Text(

                      'Verified Lawyer',

                      style: TextStyle(

                        color:
                            Color(
                          0xFF1E3A8A,
                        ),

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 34,
              ),

              // =====================
              // HERO PROFILE
              // =====================

              Container(

                width: double.infinity,

                padding:
                    const EdgeInsets.all(
                  28,
                ),

                decoration:
                    BoxDecoration(

                  gradient:
                      const LinearGradient(

                    colors: [

                      Color(0xFF0F172A),

                      Color(0xFF1E3A8A),
                    ],

                    begin:
                        Alignment.topLeft,

                    end:
                        Alignment.bottomRight,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    34,
                  ),
                ),

                child: Column(

                  children: [

                    Container(

                      width: 118,

                      height: 118,

                      decoration:
                          BoxDecoration(

                        shape:
                            BoxShape.circle,

                        border: Border.all(

                          color:
                              Colors.white
                                  .withOpacity(
                            0.18,
                          ),

                          width: 3,
                        ),
                      ),

                      child: ClipOval(

                        child:
                            lawyer.profileImage !=
                                    null
                                ? Image.network(

                                    lawyer.profileImage!,

                                    fit: BoxFit.cover,

                                    errorBuilder:
                                        (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return buildFallbackAvatar(
                                        lawyer.name,
                                      );
                                    },
                                  )
                                : buildFallbackAvatar(
                                    lawyer.name,
                                  ),
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    Row(

                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,

                      children: [

                        Flexible(

                          child: Text(

                            lawyer.name,

                            textAlign:
                                TextAlign.center,

                            style:
                                const TextStyle(

                              color:
                                  Colors.white,

                              fontSize: 30,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        if (lawyer
                                .verificationStatus ==
                            'verified')

                          const Padding(

                            padding:
                                EdgeInsets.only(
                              left: 10,
                            ),

                            child: Icon(

                              Icons.verified,

                              color:
                                  Colors.white,

                              size: 28,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    Text(

                      lawyer.specialty,

                      style:
                          TextStyle(

                        color:
                            Colors.white
                                .withOpacity(
                          0.88,
                        ),

                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(

                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,

                      children: [

                        Icon(

                          Icons.location_on,

                          color:
                              Colors.white
                                  .withOpacity(
                            0.80,
                          ),

                          size: 18,
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Text(

                          lawyer.city,

                          style:
                              TextStyle(

                            color:
                                Colors.white
                                    .withOpacity(
                              0.85,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 28,
              ),

              // =====================
              // QUICK INFO
              // =====================

              Row(

                children: [

                  Expanded(

                    child:
                        buildInfoCard(

                      icon:
                          Icons.account_balance_wallet_outlined,

                      title:
                          'Consultation Fee',

                      value:
                          'Rs ${lawyer.fee}',
                    ),
                  ),

                  const SizedBox(
                    width: 14,
                  ),

                  Expanded(

                    child:
                        buildInfoCard(

                      icon:
                          Icons.gavel,

                      title:
                          'Expertise',

                      value:
                          lawyer.specialty,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 34,
              ),

              // =====================
              // ABOUT
              // =====================

              const Text(

                'Professional Overview',

                style: TextStyle(

                  fontSize: 24,

                  fontWeight:
                      FontWeight.bold,

                  color:
                      Color(
                    0xFF0F172A,
                  ),
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              Container(

                width: double.infinity,

                padding:
                    const EdgeInsets.all(
                  22,
                ),

                decoration:
                    BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                    28,
                  ),

                  boxShadow: [

                    BoxShadow(

                      color:
                          Colors.black
                              .withOpacity(
                        0.04,
                      ),

                      blurRadius: 16,

                      offset:
                          const Offset(
                        0,
                        8,
                      ),
                    ),
                  ],
                ),

                child: Text(

                  '${lawyer.name} is a trusted ${lawyer.specialty} lawyer based in ${lawyer.city}. Schedule secure consultations, discuss legal matters professionally, and connect through LawLink’s trusted appointment system.',

                  style: TextStyle(

                    height: 1.7,

                    fontSize: 15,

                    color:
                        Colors.grey[800],
                  ),
                ),
              ),

              const SizedBox(
                height: 36,
              ),

              // =====================
              // BOOK BUTTON
              // =====================

              SizedBox(

                width: double.infinity,

                height: 58,

                child:
                    ElevatedButton.icon(

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        const Color(
                      0xFF1E3A8A,
                    ),

                    elevation: 0,

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),
                  ),

                  onPressed: () {

                    setState(() {

                      showCalendar =
                          !showCalendar;
                    });
                  },

                  icon: Icon(

                    showCalendar

                        ? Icons.expand_less

                        : Icons.calendar_month,

                    color: Colors.white,
                  ),

                  label: Text(

                    showCalendar

                        ? 'Hide Appointment Calendar'

                        : 'Book Appointment',

                    style:
                        const TextStyle(

                      fontSize: 17,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // =====================
              // CALENDAR
              // =====================

              AnimatedCrossFade(

                duration:
                    const Duration(
                  milliseconds: 280,
                ),

                crossFadeState:
                    showCalendar

                        ? CrossFadeState.showFirst

                        : CrossFadeState.showSecond,

                firstChild: Column(

                  children: [

                    Container(

                      padding:
                          const EdgeInsets.all(
                        18,
                      ),

                      decoration:
                          BoxDecoration(

                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          28,
                        ),

                        boxShadow: [

                          BoxShadow(

                            color:
                                Colors.black
                                    .withOpacity(
                              0.04,
                            ),

                            blurRadius: 16,

                            offset:
                                const Offset(
                              0,
                              8,
                            ),
                          ),
                        ],
                      ),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          const Text(

                            'Choose Appointment Date',

                            style: TextStyle(

                              fontSize: 22,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          TableCalendar(

                            firstDay:
                                DateTime.now(),

                            lastDay:
                                DateTime(2030),

                            focusedDay:
                                focusedDay,

                            selectedDayPredicate:
                                (day) {
                              return isSameDay(
                                selectedDate,
                                day,
                              );
                            },

                            enabledDayPredicate:
                                (day) {

                              final normalized =
                                  DateTime(

                                day.year,

                                day.month,

                                day.day,
                              );

                              return availabilityDates[
                                      normalized] ==
                                  'available';
                            },

                            headerStyle:
                                const HeaderStyle(

                              titleCentered: true,

                              formatButtonVisible: false,
                            ),

                            calendarStyle:
                                const CalendarStyle(

                              todayDecoration:
                                  BoxDecoration(

                                color:
                                    Color(
                                  0xFF93C5FD,
                                ),

                                shape:
                                    BoxShape.circle,
                              ),

                              selectedDecoration:
                                  BoxDecoration(

                                color:
                                    Color(
                                  0xFF1E3A8A,
                                ),

                                shape:
                                    BoxShape.circle,
                              ),
                            ),

                            onDaySelected:
                                (
                              selectedDay,
                              focusedDayValue,
                            ) async {

                              setState(() {

                                selectedDate =
                                    selectedDay;

                                focusedDay =
                                    focusedDayValue;

                                isLoadingSlots =
                                    true;

                                availableSlots = [];

                                selectedSlotId =
                                    null;

                                selectedSlotTime =
                                    null;
                              });

                              final slots =
                                  await appointmentService
                                      .getAvailableSlots(

                                lawyerId:
                                    lawyer.id,

                                selectedDate:
                                    selectedDay,
                              );

                              setState(() {

                                availableSlots =
                                    slots;

                                isLoadingSlots =
                                    false;
                              });
                            },

                            calendarBuilders:
                                CalendarBuilders(

                              defaultBuilder:
                                  (
                                context,
                                day,
                                focusedDay,
                              ) {

                                final normalized =
                                    DateTime(

                                  day.year,

                                  day.month,

                                  day.day,
                                );

                                final status =
                                    availabilityDates[
                                        normalized];

                                Color? bgColor;

                                if (status ==
                                    'available') {
                                  bgColor =
                                      const Color(
                                    0xFF16A34A,
                                  );
                                }

                                if (status ==
                                    'full') {
                                  bgColor =
                                      const Color(
                                    0xFFDC2626,
                                  );
                                }

                                return Container(

                                  margin:
                                      const EdgeInsets.all(
                                    6,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        bgColor,

                                    shape:
                                        BoxShape.circle,
                                  ),

                                  child: Center(

                                    child: Text(

                                      '${day.day}',

                                      style:
                                          TextStyle(

                                        color:
                                            bgColor !=
                                                    null

                                                ? Colors.white

                                                : Colors.black,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          Row(

                            children: [

                              buildLegendDot(
                                const Color(
                                  0xFF16A34A,
                                ),
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              const Text(
                                'Available',
                              ),

                              const SizedBox(
                                width: 24,
                              ),

                              buildLegendDot(
                                const Color(
                                  0xFFDC2626,
                                ),
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              const Text(
                                'Fully Booked',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),
                  ],
                ),

                secondChild:
                    const SizedBox.shrink(),
              ),

              // =====================
              // LOADING
              // =====================

              if (isLoadingSlots)

                const Center(

                  child:
                      Padding(

                    padding: EdgeInsets.only(
                      top: 12,
                    ),

                    child:
                        CircularProgressIndicator(),
                  ),
                ),

              // =====================
              // EMPTY
              // =====================

              if (!isLoadingSlots &&
                  selectedDate != null &&
                  availableSlots.isEmpty)

                Container(

                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(
                    20,
                  ),

                  decoration:
                      BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),
                  ),

                  child: const Text(

                    'No slots available for this date.',

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(

                      fontSize: 15,

                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),

               // =====================
              // SLOTS
              // =====================

              if (availableSlots.isNotEmpty)

                Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    const Text(

                      'Available Slots',

                      style: TextStyle(

                        fontSize: 22,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    Wrap(

                      spacing: 12,

                      runSpacing: 12,

                      children:
                          availableSlots.map(
                        (slot) {

                          final isSelected =
                              selectedSlotId ==
                                  slot['id']
                                      .toString();

                          return GestureDetector(

                            onTap: () {

                              setState(() {

                                selectedSlotId =
                                    slot['id']
                                        .toString();

                                selectedSlotTime =
                                    slot['slot_time']
                                        .toString();
                              });
                            },

                            child:
                                AnimatedContainer(

                              duration:
                                  const Duration(
                                milliseconds: 220,
                              ),

                              padding:
                                  const EdgeInsets.symmetric(

                                horizontal: 18,

                                vertical: 14,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    isSelected

                                        ? const Color(
                                            0xFF1E3A8A,
                                          )

                                        : Colors.white,

                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),

                                border:
                                    Border.all(

                                  color:
                                      isSelected

                                          ? const Color(
                                              0xFF1E3A8A,
                                            )

                                          : Colors.grey
                                              .shade300,
                                ),

                                boxShadow: [

                                  if (isSelected)

                                    BoxShadow(

                                      color:
                                          const Color(
                                            0xFF1E3A8A,
                                          ).withOpacity(
                                        0.18,
                                      ),

                                      blurRadius: 14,

                                      offset:
                                          const Offset(
                                        0,
                                        6,
                                      ),
                                    ),
                                ],
                              ),

                              child: Text(

                                slot['slot_time'],

                                style: TextStyle(

                                  color:
                                      isSelected

                                          ? Colors.white

                                          : const Color(
                                              0xFF0F172A,
                                            ),

                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ).toList(),
                    ),

                    const SizedBox(
                      height: 30,
                    ),

                    SizedBox(

                      width: double.infinity,

                      height: 58,

                      child: ElevatedButton(

                        style:
                            ElevatedButton.styleFrom(

                          backgroundColor:
                              const Color(
                            0xFF1E3A8A,
                          ),

                          elevation: 0,

                          shape:
                              RoundedRectangleBorder(

                            borderRadius:
                                BorderRadius.circular(
                              20,
                            ),
                          ),
                        ),

                        onPressed:
                            selectedSlotId == null

                                ? null

                                : () {

                                    showModalBottomSheet(

                                      context:
                                          context,

                                      isScrollControlled:
                                          true,

                                      backgroundColor:
                                          Colors.transparent,

                                      builder:
                                          (context) {

                                        return StatefulBuilder(

                                          builder:
                                              (
                                            context,
                                            setModalState,
                                          ) {

                                            return Container(

                                              padding:
                                                  EdgeInsets.only(

                                                left: 24,

                                                right: 24,

                                                top: 28,

                                                bottom:
                                                    MediaQuery.of(
                                                              context,
                                                            )
                                                            .viewInsets
                                                            .bottom +
                                                        28,
                                              ),

                                              decoration:
                                                  const BoxDecoration(

                                                color:
                                                    Colors.white,

                                                borderRadius:
                                                    BorderRadius.vertical(

                                                  top:
                                                      Radius.circular(
                                                    34,
                                                  ),
                                                ),
                                              ),

                                              child:
                                                  SingleChildScrollView(

                                                child:
                                                    Column(

                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,

                                                  mainAxisSize:
                                                      MainAxisSize.min,

                                                  children: [

                                                    Center(

                                                      child:
                                                          Container(

                                                        width:
                                                            54,

                                                        height:
                                                            5,

                                                        decoration:
                                                            BoxDecoration(

                                                          color:
                                                              Colors.grey.shade300,

                                                          borderRadius:
                                                              BorderRadius.circular(
                                                            20,
                                                          ),
                                                        ),
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          28,
                                                    ),

                                                    const Text(

                                                      'Confirm Consultation',

                                                      style:
                                                          TextStyle(

                                                        fontSize:
                                                            26,

                                                        fontWeight:
                                                            FontWeight.bold,

                                                        color:
                                                            Color(
                                                          0xFF0F172A,
                                                        ),
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          24,
                                                    ),

                                                    Container(

                                                      width:
                                                          double.infinity,

                                                      padding:
                                                          const EdgeInsets.all(
                                                        20,
                                                      ),

                                                      decoration:
                                                          BoxDecoration(

                                                        color:
                                                            const Color(
                                                          0xFFF8FAFC,
                                                        ),

                                                        borderRadius:
                                                            BorderRadius.circular(
                                                          24,
                                                        ),
                                                      ),

                                                      child:
                                                          Column(

                                                        crossAxisAlignment:
                                                            CrossAxisAlignment.start,

                                                        children: [

                                                          buildBookingInfoRow(
                                                            Icons.person,
                                                            lawyer.name,
                                                          ),

                                                          const SizedBox(
                                                            height:
                                                                14,
                                                          ),

                                                          buildBookingInfoRow(
                                                            Icons.calendar_today,
                                                            '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                                          ),

                                                          const SizedBox(
                                                            height:
                                                                14,
                                                          ),

                                                          buildBookingInfoRow(
                                                            Icons.access_time,
                                                            selectedSlotTime!,
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          30,
                                                    ),

                                                    const Text(

                                                      'Meeting Type',

                                                      style:
                                                          TextStyle(

                                                        fontSize:
                                                            18,

                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          16,
                                                    ),

                                                    Row(

                                                      children: [

                                                        Expanded(

                                                          child:
                                                              buildMeetingTypeCard(

                                                            title:
                                                                'Online',

                                                            icon:
                                                                Icons.videocam_rounded,

                                                            value:
                                                                'online',

                                                            current:
                                                                selectedMeetingType,

                                                            onTap:
                                                                () {

                                                              setModalState(() {

                                                                selectedMeetingType =
                                                                    'online';
                                                              });
                                                            },
                                                          ),
                                                        ),

                                                        const SizedBox(
                                                          width:
                                                              14,
                                                        ),

                                                        Expanded(

                                                          child:
                                                              buildMeetingTypeCard(

                                                            title:
                                                                'In Office',

                                                            icon:
                                                                Icons.location_city_rounded,

                                                            value:
                                                                'office',

                                                            current:
                                                                selectedMeetingType,

                                                            onTap:
                                                                () {

                                                              setModalState(() {

                                                                selectedMeetingType =
                                                                    'office';
                                                              });
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          30,
                                                    ),

                                                    const Text(

                                                      'Additional Notes',

                                                      style:
                                                          TextStyle(

                                                        fontSize:
                                                            18,

                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          14,
                                                    ),

                                                    TextField(

                                                      controller:
                                                          notesController,

                                                      maxLines:
                                                          4,

                                                      decoration:
                                                          InputDecoration(

                                                        hintText:
                                                            'Briefly describe your legal concern...',

                                                        filled:
                                                            true,

                                                        fillColor:
                                                            const Color(
                                                          0xFFF8FAFC,
                                                        ),

                                                        border:
                                                            OutlineInputBorder(

                                                          borderRadius:
                                                              BorderRadius.circular(
                                                            20,
                                                          ),

                                                          borderSide:
                                                              BorderSide.none,
                                                        ),

                                                        contentPadding:
                                                            const EdgeInsets.all(
                                                          18,
                                                        ),
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          34,
                                                    ),

                                                    SizedBox(

                                                      width:
                                                          double.infinity,

                                                      height:
                                                          58,

                                                      child:
                                                          ElevatedButton(

                                                        style:
                                                            ElevatedButton.styleFrom(

                                                          backgroundColor:
                                                              const Color(
                                                            0xFF1E3A8A,
                                                          ),

                                                          elevation:
                                                              0,

                                                          shape:
                                                              RoundedRectangleBorder(

                                                            borderRadius:
                                                                BorderRadius.circular(
                                                              20,
                                                            ),
                                                          ),
                                                        ),

                                                        onPressed:
                                                            () async {

                                                          try {

                                                            await appointmentService
                                                                .bookSlotAppointment(

                                                              lawyerId:
                                                                  lawyer.id,

                                                              lawyerName:
                                                                  lawyer.name,

                                                              slotId:
                                                                  selectedSlotId!,

                                                              slotTime:
                                                                  selectedSlotTime!,

                                                              date:
                                                                  selectedDate!,

                                                              meetingType:
                                                                  selectedMeetingType,

                                                              notes:
                                                                  notesController
                                                                      .text
                                                                      .trim(),
                                                            );

                                                            if (context.mounted) {

                                                              Navigator.pop(
                                                                context,
                                                              );

                                                              ScaffoldMessenger.of(
                                                                      context)
                                                                  .showSnackBar(

                                                                const SnackBar(

                                                                  content:
                                                                      Text(
                                                                    'Appointment request sent successfully',
                                                                  ),
                                                                ),
                                                              );

                                                              setState(() {

                                                                availableSlots =
                                                                    [];

                                                                selectedSlotId =
                                                                    null;

                                                                selectedSlotTime =
                                                                    null;
                                                              });

                                                              notesController
                                                                  .clear();
                                                            }

                                                          } catch (e) {

                                                            if (context.mounted) {

                                                              ScaffoldMessenger.of(
                                                                      context)
                                                                  .showSnackBar(

                                                                SnackBar(

                                                                  content:
                                                                      Text(
                                                                    e.toString(),
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          }
                                                        },

                                                        child:
                                                            const Text(

                                                          'Confirm Appointment',

                                                          style:
                                                              TextStyle(

                                                            fontSize:
                                                                17,

                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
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
                                    );
                                  },

                        child:
                            const Text(

                          'Book Appointment',

                          style: TextStyle(

                            fontSize: 17,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              // =====================
              // CHAT BUTTON
              // =====================

              SizedBox(

                width: double.infinity,

                height: 58,

                child: OutlinedButton(

                  style:
                      OutlinedButton.styleFrom(

                    side:
                        const BorderSide(

                      color:
                          Color(
                        0xFF1E3A8A,
                      ),

                      width: 1.4,
                    ),

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),
                  ),

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            ChatScreen(

                          lawyerId:
                              lawyer.id,
                        ),
                      ),
                    );
                  },

                  child: const Text(

                    'Chat with Lawyer',

                    style: TextStyle(

                      color:
                          Color(
                        0xFF1E3A8A,
                      ),

                      fontSize: 16,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // AVATAR FALLBACK
  // =========================

  Widget buildFallbackAvatar(
    String name,
  ) {

    return Container(

      decoration:
          const BoxDecoration(

        gradient:
            LinearGradient(

          colors: [

            Color(0xFF2563EB),

            Color(0xFF1E3A8A),
          ],
        ),
      ),

      child: Center(

        child: Text(

          name[0].toUpperCase(),

          style:
              const TextStyle(

            color: Colors.white,

            fontSize: 42,

            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // =========================
  // INFO CARD
  // =========================

  Widget buildInfoCard({

    required IconData icon,

    required String title,

    required String value,
  }) {

    return Container(

      padding:
          const EdgeInsets.all(
        20,
      ),

      decoration:
          BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          28,
        ),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black
                    .withOpacity(
              0.04,
            ),

            blurRadius: 16,

            offset:
                const Offset(
              0,
              8,
            ),
          ),
        ],
      ),

      child: Column(

        children: [

          Container(

            padding:
                const EdgeInsets.all(
              14,
            ),

            decoration:
                BoxDecoration(

              color:
                  const Color(
                0xFFDBEAFE,
              ),

              borderRadius:
                  BorderRadius.circular(
                18,
              ),
            ),

            child: Icon(

              icon,

              color:
                  const Color(
                0xFF1E3A8A,
              ),

              size: 28,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          Text(

            title,

            style: TextStyle(

              color:
                  Colors.grey[600],

              fontSize: 14,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(

            value,

            textAlign:
                TextAlign.center,

            style:
                const TextStyle(

              fontWeight:
                  FontWeight.bold,

              fontSize: 16,

              color:
                  Color(
                0xFF0F172A,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // HELPER WIDGETS
  // =========================
    Widget buildMeetingTypeCard({

    required String title,

    required IconData icon,

    required String value,

    required String current,

    required VoidCallback onTap,
  }) {

    final isSelected =
        current == value;

    return GestureDetector(

      onTap: onTap,

      child: AnimatedContainer(

        duration:
            const Duration(
          milliseconds: 220,
        ),

        padding:
            const EdgeInsets.symmetric(
          vertical: 20,
        ),

        decoration:
            BoxDecoration(

          color:
              isSelected

                  ? const Color(
                      0xFF1E3A8A,
                    )

                  : const Color(
                      0xFFF8FAFC,
                    ),

          borderRadius:
              BorderRadius.circular(
            22,
          ),

          border: Border.all(

            color:
                isSelected

                    ? const Color(
                        0xFF1E3A8A,
                      )

                    : Colors.grey
                        .shade300,
          ),
        ),

        child: Column(

          children: [

            Icon(

              icon,

              color:
                  isSelected

                      ? Colors.white

                      : const Color(
                          0xFF1E3A8A,
                        ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(

              title,

              style: TextStyle(

                color:
                    isSelected

                        ? Colors.white

                        : const Color(
                            0xFF0F172A,
                          ),

                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBookingInfoRow(
    IconData icon,
    String text,
  ) {

    return Row(

      children: [

        Icon(

          icon,

          color:
              const Color(
            0xFF1E3A8A,
          ),

          size: 20,
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(

          child: Text(

            text,

            style:
                const TextStyle(

              fontSize: 15,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
  // =========================
  // LEGEND DOT
  // =========================

  Widget buildLegendDot(
    Color color,
  ) {

    return Container(

      width: 14,

      height: 14,

      decoration:
          BoxDecoration(

        color: color,

        shape: BoxShape.circle,
      ),
    );
  }
}
