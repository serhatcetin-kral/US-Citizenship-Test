import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import '../widgets/banner_ad_widget.dart';

class StateSelectionScreen extends StatefulWidget {
  final bool isChangingState;

  const StateSelectionScreen({
    super.key,
    this.isChangingState = false,
  });

  @override
  State<StateSelectionScreen> createState() =>
      _StateSelectionScreenState();
}


class _StateSelectionScreenState extends State<StateSelectionScreen> {
  final List<String> states = [
    'Alabama',
    'Alaska',
    'Arizona',
    'Arkansas',
    'California',
    'Colorado',
    'Connecticut',
    'Delaware',
    'District of Columbia',
    'Florida',
    'Georgia',
    'Hawaii',
    'Idaho',
    'Illinois',
    'Indiana',
    'Iowa',
    'Kansas',
    'Kentucky',
    'Louisiana',
    'Maine',
    'Maryland',
    'Massachusetts',
    'Michigan',
    'Minnesota',
    'Mississippi',
    'Missouri',
    'Montana',
    'Nebraska',
    'Nevada',
    'New Hampshire',
    'New Jersey',
    'New Mexico',
    'New York',
    'North Carolina',
    'North Dakota',
    'Ohio',
    'Oklahoma',
    'Oregon',
    'Pennsylvania',
    'Rhode Island',
    'South Carolina',
    'South Dakota',
    'Tennessee',
    'Texas',
    'Utah',
    'Vermont',
    'Virginia',
    'Washington',
    'West Virginia',
    'Wisconsin',
    'Wyoming',
  ];

  String? selectedState;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentState();
  }

  Future<void> _loadCurrentState() async {
    final prefs = await SharedPreferences.getInstance();

    final savedState = prefs.getString('selected_state');

    if (!mounted) return;

    setState(() {
      selectedState = savedState;
      isLoading = false;
    });
  }

  Future<void> saveState() async {
    if (selectedState == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'selected_state',
      selectedState!,
    );

    if (!mounted) return;

    if (widget.isChangingState) {
      Navigator.pop(
        context,
        selectedState,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    }

  }
  Future<void> _showStatePicker() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _StatePickerSheet(
          states: states,
          selectedState: selectedState,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedState = result;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : LayoutBuilder(
          builder: (
              context,
              constraints,
              ) {
            final width = constraints.maxWidth;

            final horizontalPadding =
            width < 380 ? 16.0 : 20.0;



            final titleSize =
            width < 380 ? 27.0 : 31.0;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics:
                    const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16,
                      horizontalPadding,
                      18,
                    ),
                    child: Column(
                      children: [
                        // ==========================
                        // TITLE
                        // ==========================

                        Text(
                          widget.isChangingState
                              ? 'Change Your State'
                              : 'Select Your State',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight:
                            FontWeight.w800,
                            color: const Color(
                              0xFF123C82,
                            ),
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ==========================
                        // FLAG
                        // ==========================

                        const Text(
                          '🇺🇸',
                          style: TextStyle(
                            fontSize: 72,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ==========================
                        // PATRIOTIC INFO CARD
                        // ==========================

                        ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: AspectRatio(
                            aspectRatio: 388 / 295,
                            child: Image.asset(
                              'assets/images/state_info_card.png',
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ==========================
                        // SELECT LABEL
                        // ==========================

                        Text(
                          widget.isChangingState
                              ? 'Choose your new state.'
                              : 'Choose your current state.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize:
                            width < 380
                                ? 20
                                : 22,
                            fontWeight:
                            FontWeight.w700,
                            color: const Color(
                              0xFF173A73,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ==========================
                        // DROPDOWN
                        // ==========================

                        InkWell(
                          onTap: _showStatePicker,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            height: 64,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFD4DAE4),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFF175BB5),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Text(
                                    selectedState ?? 'Select State',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: selectedState == null
                                          ? Colors.grey.shade600
                                          : const Color(0xFF202124),
                                    ),
                                  ),
                                ),

                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // ==========================
                // BOTTOM AREA
                // ==========================

                Padding(
                  padding:
                  EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    10,
                  ),
                  child: Column(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      const BannerAdWidget(),

                      const SizedBox(
                        height: 10,
                      ),

                      SizedBox(
                        width:
                        double.infinity,
                        height: 58,
                        child:
                        ElevatedButton(
                          onPressed:
                          selectedState ==
                              null
                              ? null
                              : saveState,
                          style:
                          ElevatedButton
                              .styleFrom(
                            elevation: 2,
                            backgroundColor:
                            const Color(
                              0xFF174EA6,
                            ),
                            foregroundColor:
                            Colors.white,
                            disabledBackgroundColor:
                            const Color(
                              0xFFE2E8F0,
                            ),
                            disabledForegroundColor:
                            const Color(
                              0xFF8C96A5,
                            ),
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                22,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                            children: [
                              Text(
                                widget
                                    .isChangingState
                                    ? 'Save State'
                                    : 'Continue',
                                style:
                                const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .w700,
                                ),
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              Icon(
                                widget
                                    .isChangingState
                                    ? Icons
                                    .check_rounded
                                    : Icons
                                    .arrow_forward_rounded,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatePickerSheet extends StatefulWidget {
  final List<String> states;
  final String? selectedState;

  const _StatePickerSheet({
    required this.states,
    required this.selectedState,
  });

  @override
  State<_StatePickerSheet> createState() =>
      _StatePickerSheetState();
}

class _StatePickerSheetState
    extends State<_StatePickerSheet> {
  final TextEditingController _searchController =
  TextEditingController();

  String searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredStates =
    widget.states.where((state) {
      return state
          .toLowerCase()
          .contains(searchText.toLowerCase());
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.50,
      maxChildSize: 0.92,
      builder: (
          context,
          scrollController,
          ) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),

              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius:
                  BorderRadius.circular(20),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Select Your State',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF173A73),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                child: TextField(
                  controller:
                  _searchController,
                  autofocus: false,
                  decoration: InputDecoration(
                    hintText: 'Search states...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                    ),
                    filled: true,
                    fillColor:
                    const Color(0xFFF3F6FA),
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                        18,
                      ),
                      borderSide:
                      BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: filteredStates.isEmpty
                    ? const Center(
                  child: Text(
                    'No state found',
                  ),
                )
                    : ListView.builder(
                  controller:
                  scrollController,
                  itemCount:
                  filteredStates.length,
                  itemBuilder:
                      (context, index) {
                    final state =
                    filteredStates[index];

                    final isSelected =
                        state ==
                            widget
                                .selectedState;

                    return ListTile(
                      contentPadding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 22,
                      ),
                      leading: Icon(
                        Icons
                            .location_on_rounded,
                        color: isSelected
                            ? const Color(
                          0xFF1565C0,
                        )
                            : Colors
                            .grey.shade500,
                      ),
                      title: Text(
                        state,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                          isSelected
                              ? FontWeight
                              .w700
                              : FontWeight
                              .w500,
                          color:
                          isSelected
                              ? const Color(
                            0xFF1565C0,
                          )
                              : const Color(
                            0xFF202124,
                          ),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                        Icons
                            .check_circle_rounded,
                        color: Color(
                          0xFF1565C0,
                        ),
                      )
                          : null,
                      onTap: () {
                        Navigator.pop(
                          context,
                          state,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}