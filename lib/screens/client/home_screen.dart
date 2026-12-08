import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/lawyer_model.dart';
import '../../services/lawyer_service.dart';

import '../../widgets/client/lawyer_discovery_card.dart';
import '../../widgets/client/client_filter_chip.dart';
import '../../widgets/client/client_section_header.dart';

import '../../widgets/notifications/notification_badge_icon.dart';

import '../../widgets/navigation/app_drawer.dart';

import '../common/notification_screen.dart';

import 'lawyer_detail_screen.dart';

class HomeScreen
    extends StatefulWidget {

  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen>
      createState() =>
          _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  final LawyerService lawyerService =
      LawyerService();

  final TextEditingController
      searchController =
      TextEditingController();

  late Future<List<Lawyer>> lawyers;

  String selectedCity = 'All';

  String selectedSpecialty =
      'All';

  String searchQuery = '';

  final cities = [

    'All',

    'Karachi',

    'Lahore',

    'Islamabad',
  ];

  final specialties = [

    'All',

    'Criminal Law',

    'Family Law',

    'Corporate Law',

    'Civil Law',
  ];

  @override
  void initState() {

    super.initState();

    lawyers =
        lawyerService.getLawyers();
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final user =
        Supabase.instance.client
            .auth.currentUser;

    return Scaffold(

      drawer: const AppDrawer(

        currentRoute: 'dashboard',

        role: 'client',
      ),

      backgroundColor:
          const Color(
        0xFFF4F7FB,
      ),

      body: SafeArea(

        child: Column(

          children: [

            // =====================
            // HERO HEADER
            // =====================

            Container(

              width: double.infinity,

              padding:
                  const EdgeInsets.fromLTRB(

                22,

                24,

                22,

                34,
              ),

              decoration:
                  const BoxDecoration(

                gradient:
                    LinearGradient(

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
                    BorderRadius.only(

                  bottomLeft:
                      Radius.circular(
                    36,
                  ),

                  bottomRight:
                      Radius.circular(
                    36,
                  ),
                ),
              ),

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  // =====================
                  // TITLE
                  // =====================

                  Row(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // =====================
                      // MENU BUTTON
                      // =====================

                    Builder(

                      builder: (context) {

                        return GestureDetector(

                          onTap: () {

                            Scaffold.of(context)
                                .openDrawer();
                          },

                          child: Container(

                            padding:
                                const EdgeInsets.all(
                              12,
                            ),

                            decoration:
                                BoxDecoration(

                              color:
                                  Colors.white
                                      .withOpacity(
                                0.10,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),

                              border: Border.all(

                                color:
                                    Colors.white
                                        .withOpacity(
                                  0.08,
                                ),
                              ),
                            ),

                            child: const Icon(

                              Icons.menu_rounded,

                              color:
                                  Colors.white,

                              size: 24,
                            ),
                          ),
                        );
                      },
                    ),

                      const SizedBox(
                        width: 16,
                      ),

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            const Text(

                              "Find Trusted Lawyers",

                              style:
                                  TextStyle(

                                color:
                                    Colors.white,

                                fontSize: 32,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Text(

                              "Connect with verified legal experts easily.",

                              style:
                                  TextStyle(

                                color:
                                    Colors.white
                                        .withOpacity(
                                  0.88,
                                ),

                                fontSize: 15,

                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      Container(

                        decoration:
                            BoxDecoration(

                          color:
                              Colors.white
                                  .withOpacity(
                            0.10,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),

                          border: Border.all(

                            color:
                                Colors.white
                                    .withOpacity(
                              0.08,
                            ),
                          ),
                        ),

                        child:
                            NotificationBadgeIcon(

                          onTap: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder:
                                    (_) =>
                                        const NotificationScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 28,
                  ),

                  // =====================
                  // SEARCH BAR
                  // =====================

                  Container(

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),

                    child: TextField(

                      controller:
                          searchController,

                      onChanged:
                          (value) {

                        setState(() {

                          searchQuery =
                              value
                                  .toLowerCase();
                        });
                      },

                      decoration:
                          const InputDecoration(

                        hintText:
                            "Search by name, city, or specialization",

                        prefixIcon:
                            Icon(
                          Icons.search,
                        ),

                        border:
                            InputBorder.none,

                        contentPadding:
                            EdgeInsets.symmetric(
                          vertical: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =====================
            // BODY
            // =====================

            Expanded(

              child:
                  FutureBuilder<
                      List<Lawyer>>(

                future: lawyers,

                builder:
                    (
                  context,
                  snapshot,
                ) {

                  if (!snapshot
                      .hasData) {

                    return const Center(

                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  final list =
                      snapshot.data!;

                  final filtered =
                      list.where(
                    (
                      lawyer,
                    ) {

                      final cityMatch =
                          selectedCity ==
                                  'All' ||

                              lawyer.city ==
                                  selectedCity;

                      final specMatch =
                          selectedSpecialty ==
                                  'All' ||

                              lawyer.specialty ==
                                  selectedSpecialty;

                      final searchMatch =
                          lawyer.name
                                  .toLowerCase()
                                  .contains(
                                    searchQuery,
                                  ) ||

                              lawyer.specialty
                                  .toLowerCase()
                                  .contains(
                                    searchQuery,
                                  ) ||

                              lawyer.city
                                  .toLowerCase()
                                  .contains(
                                    searchQuery,
                                  );

                      return cityMatch &&
                          specMatch &&
                          searchMatch;
                    },
                  ).toList();

                  return SingleChildScrollView(

                    padding:
                        const EdgeInsets.all(
                      18,
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        // =====================
                        // CITY FILTERS
                        // =====================

                        SizedBox(

                          height: 46,

                          child: ListView(

                            scrollDirection:
                                Axis.horizontal,

                            children:
                                cities.map(
                              (
                                city,
                              ) {

                                return ClientFilterChip(

                                  label:
                                      city,

                                  isSelected:
                                      selectedCity ==
                                          city,

                                  onTap:
                                      () {

                                    setState(() {

                                      selectedCity =
                                          city;
                                    });
                                  },
                                );
                              },
                            ).toList(),
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        // =====================
                        // SPECIALTY FILTERS
                        // =====================

                        SizedBox(

                          height: 46,

                          child: ListView(

                            scrollDirection:
                                Axis.horizontal,

                            children:
                                specialties.map(
                              (
                                specialty,
                              ) {

                                return ClientFilterChip(

                                  label:
                                      specialty,

                                  isSelected:
                                      selectedSpecialty ==
                                          specialty,

                                  onTap:
                                      () {

                                    setState(() {

                                      selectedSpecialty =
                                          specialty;
                                    });
                                  },
                                );
                              },
                            ).toList(),
                          ),
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        ClientSectionHeader(

                          title:
                              'Verified Lawyers',

                          subtitle:
                              '${filtered.length} legal experts available',
                        ),

                        const SizedBox(
                          height: 22,
                        ),

                        if (filtered
                            .isEmpty)

                          Center(

                            child: Padding(

                              padding:
                                  const EdgeInsets.only(
                                top: 60,
                              ),

                              child: Column(

                                children: [

                                  Icon(

                                    Icons.search_off,

                                    size: 90,

                                    color:
                                        Colors.grey
                                            .shade400,
                                  ),

                                  const SizedBox(
                                    height: 18,
                                  ),

                                  Text(

                                    "No lawyers found",

                                    style:
                                        TextStyle(

                                      fontSize: 20,

                                      fontWeight:
                                          FontWeight.bold,

                                      color:
                                          Colors.grey
                                              .shade700,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 10,
                                  ),

                                  Text(

                                    "Try changing filters or search keywords.",

                                    style:
                                        TextStyle(

                                      color:
                                          Colors.grey
                                              .shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )

                        else

                          Column(

                            children:
                                filtered.map(
                              (
                                lawyer,
                              ) {

                                return LawyerDiscoveryCard(

                                  lawyer:
                                      lawyer,

                                  onTap:
                                      () {

                                    Navigator.push(

                                      context,

                                      MaterialPageRoute(

                                        builder:
                                            (_) =>
                                                LawyerDetailScreen(

                                          lawyer:
                                              lawyer,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ).toList(),
                          ),

                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}