import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import '../widgets/banner_ad_widget.dart';
import 'package:url_launcher/url_launcher.dart';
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

class _StateSelectionScreenState
    extends State<StateSelectionScreen> {
  // ==========================================
  // STATES
  // ==========================================

  final List<String> states = const [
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
  Future<void> _findMyDistrict() async {
    final Uri url = Uri.parse(
      'https://www.house.gov/representatives/find-your-representative',
    );

    try {
      final bool opened = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open the official U.S. House district finder.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      debugPrint(
        'District finder error: $error',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the district finder.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ==========================================
  // CONGRESSIONAL DISTRICT COUNTS
  // ==========================================
  //
  // Current U.S. House apportionment.
  //
  // States with only one representative
  // automatically use District 1.
  //
  // District of Columbia is also treated
  // as District 1 for app lookup purposes.
  // ==========================================

  final Map<String, int> districtCounts = const {
    'Alabama': 7,
    'Alaska': 1,
    'Arizona': 9,
    'Arkansas': 4,
    'California': 52,
    'Colorado': 8,
    'Connecticut': 5,
    'Delaware': 1,
    'District of Columbia': 1,
    'Florida': 28,
    'Georgia': 14,
    'Hawaii': 2,
    'Idaho': 2,
    'Illinois': 17,
    'Indiana': 9,
    'Iowa': 4,
    'Kansas': 4,
    'Kentucky': 6,
    'Louisiana': 6,
    'Maine': 2,
    'Maryland': 8,
    'Massachusetts': 9,
    'Michigan': 13,
    'Minnesota': 8,
    'Mississippi': 4,
    'Missouri': 8,
    'Montana': 2,
    'Nebraska': 3,
    'Nevada': 4,
    'New Hampshire': 2,
    'New Jersey': 12,
    'New Mexico': 3,
    'New York': 26,
    'North Carolina': 14,
    'North Dakota': 1,
    'Ohio': 15,
    'Oklahoma': 5,
    'Oregon': 6,
    'Pennsylvania': 17,
    'Rhode Island': 2,
    'South Carolina': 7,
    'South Dakota': 1,
    'Tennessee': 9,
    'Texas': 38,
    'Utah': 4,
    'Vermont': 1,
    'Virginia': 11,
    'Washington': 10,
    'West Virginia': 2,
    'Wisconsin': 8,
    'Wyoming': 1,
  };

  String? selectedState;
  int? selectedDistrict;

  bool isLoading = true;

  // ==========================================
  // INIT
  // ==========================================

  @override
  void initState() {
    super.initState();

    _loadCurrentState();
  }

  // ==========================================
  // LOAD SAVED STATE + DISTRICT
  // ==========================================

  Future<void> _loadCurrentState() async {
    final prefs =
    await SharedPreferences.getInstance();

    final savedState =
    prefs.getString(
      'selected_state',
    );

    int? savedDistrict =
    prefs.getInt(
      'selected_district',
    );

    if (savedState != null) {
      final districtCount =
          districtCounts[savedState] ?? 1;

      // Automatically use District 1
      // for at-large states.
      if (districtCount == 1) {
        savedDistrict = 1;
      }

      // Remove invalid old district value.
      if (savedDistrict != null &&
          savedDistrict > districtCount) {
        savedDistrict = null;
      }
    }

    if (!mounted) return;

    setState(() {
      selectedState = savedState;
      selectedDistrict = savedDistrict;

      isLoading = false;
    });
  }

  // ==========================================
  // SAVE STATE + DISTRICT
  // ==========================================

  Future<void> saveState() async {
    if (selectedState == null) {
      return;
    }

    final districtCount =
        districtCounts[selectedState!] ?? 1;

    // A district must be selected for states
    // with more than one congressional district.
    if (districtCount > 1 &&
        selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select your congressional district.',
          ),
        ),
      );

      return;
    }

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      'selected_state',
      selectedState!,
    );

    // At-large states always use district 1.
    final districtToSave =
    districtCount == 1
        ? 1
        : selectedDistrict;

    if (districtToSave != null) {
      await prefs.setInt(
        'selected_district',
        districtToSave,
      );
    } else {
      await prefs.remove(
        'selected_district',
      );
    }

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
          builder: (_) =>
          const HomeScreen(),
        ),
      );
    }
  }

  // ==========================================
  // STATE PICKER
  // ==========================================

  Future<void> _showStatePicker() async {
    final result =
    await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
      Colors.transparent,
      builder: (context) {
        return _StatePickerSheet(
          states: states,
          selectedState:
          selectedState,
        );
      },
    );

    if (result == null) {
      return;
    }

    final districtCount =
        districtCounts[result] ?? 1;

    setState(() {
      selectedState = result;

      // At-large state:
      // automatically select District 1.
      if (districtCount == 1) {
        selectedDistrict = 1;
      } else {
        // Different state means the previous
        // district is no longer valid.
        selectedDistrict = null;
      }
    });
  }

  // ==========================================
  // DISTRICT PICKER
  // ==========================================

  Future<void> _showDistrictPicker() async {
    if (selectedState == null) {
      return;
    }

    final districtCount =
        districtCounts[selectedState!] ?? 1;

    // No picker is necessary for at-large states.
    if (districtCount == 1) {
      setState(() {
        selectedDistrict = 1;
      });

      return;
    }

    final result =
    await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
      Colors.transparent,
      builder: (context) {
        return _DistrictPickerSheet(
          districtCount: districtCount,
          selectedDistrict: selectedDistrict,
          stateName: selectedState!,
          onFindDistrict: _findMyDistrict,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedDistrict =
            result;
      });
    }
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? const Center(
          child:
          CircularProgressIndicator(),
        )
            : LayoutBuilder(
          builder: (
              context,
              constraints,
              ) {
            final width =
                constraints.maxWidth;

            final horizontalPadding =
            width < 380
                ? 16.0
                : 20.0;

            final titleSize =
            width < 380
                ? 27.0
                : 31.0;

            final districtCount =
            selectedState == null
                ? 0
                : districtCounts[
            selectedState!] ??
                1;

            final requiresDistrict =
                selectedState != null &&
                    districtCount > 1;

            final canContinue =
                selectedState != null &&
                    (!requiresDistrict ||
                        selectedDistrict !=
                            null);

            return Column(
              children: [
                Expanded(
                  child:
                  SingleChildScrollView(
                    physics:
                    const BouncingScrollPhysics(),
                    padding:
                    EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16,
                      horizontalPadding,
                      18,
                    ),
                    child: Column(
                      children: [
                        // ======================
                        // TITLE
                        // ======================

                        Text(
                          widget.isChangingState
                              ? 'Change Your State'
                              : 'Select Your State',
                          textAlign:
                          TextAlign.center,
                          style: TextStyle(
                            fontSize:
                            titleSize,
                            fontWeight:
                            FontWeight
                                .w800,
                            color:
                            const Color(
                              0xFF123C82,
                            ),
                            letterSpacing:
                            -0.5,
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        // ======================
                        // FLAG
                        // ======================

                        const Text(
                          '🇺🇸',
                          style:
                          TextStyle(
                            fontSize: 72,
                          ),
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        // ======================
                        // INFO CARD
                        // ======================

                        ClipRRect(
                          borderRadius:
                          BorderRadius
                              .circular(
                            26,
                          ),
                          child:
                          AspectRatio(
                            aspectRatio:
                            388 / 295,
                            child:
                            Image.asset(
                              'assets/images/state_info_card.png',
                              width:
                              double
                                  .infinity,
                              fit:
                              BoxFit.cover,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        // ======================
                        // STATE LABEL
                        // ======================

                        Text(
                          widget.isChangingState
                              ? 'Choose your new state.'
                              : 'Choose your current state.',
                          textAlign:
                          TextAlign.center,
                          style: TextStyle(
                            fontSize:
                            width < 380
                                ? 20
                                : 22,
                            fontWeight:
                            FontWeight
                                .w700,
                            color:
                            const Color(
                              0xFF173A73,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        // ======================
                        // STATE SELECTOR
                        // ======================

                        InkWell(
                          onTap:
                          _showStatePicker,
                          borderRadius:
                          BorderRadius
                              .circular(
                            20,
                          ),
                          child: Container(
                            height: 64,
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal:
                              18,
                            ),
                            decoration:
                            BoxDecoration(
                              color:
                              Colors.white,
                              borderRadius:
                              BorderRadius
                                  .circular(
                                20,
                              ),
                              border:
                              Border.all(
                                color:
                                const Color(
                                  0xFFD4DAE4,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons
                                      .location_on_rounded,
                                  color:
                                  Color(
                                    0xFF175BB5,
                                  ),
                                ),

                                const SizedBox(
                                  width: 14,
                                ),

                                Expanded(
                                  child: Text(
                                    selectedState ??
                                        'Select State',
                                    style:
                                    TextStyle(
                                      fontSize:
                                      16,
                                      fontWeight:
                                      FontWeight.w600,
                                      color: selectedState ==
                                          null
                                          ? Colors.grey.shade600
                                          : const Color(
                                        0xFF202124,
                                      ),
                                    ),
                                  ),
                                ),

                                const Icon(
                                  Icons
                                      .keyboard_arrow_down_rounded,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ======================
                        // DISTRICT SECTION
                        // ======================

                        if (selectedState !=
                            null) ...[
                          const SizedBox(
                            height: 18,
                          ),

                          Text(
                            districtCount == 1
                                ? 'Congressional District'
                                : 'Choose your congressional district.',
                            textAlign:
                            TextAlign.center,
                            style:
                            const TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight
                                  .w700,
                              color:
                              Color(
                                0xFF173A73,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          InkWell(
                            onTap:
                            _showDistrictPicker,
                            borderRadius:
                            BorderRadius
                                .circular(
                              20,
                            ),
                            child:
                            Container(
                              height: 64,
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal:
                                18,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                Colors.white,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  20,
                                ),
                                border:
                                Border.all(
                                  color:
                                  const Color(
                                    0xFFD4DAE4,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons
                                        .map_rounded,
                                    color:
                                    Color(
                                      0xFF175BB5,
                                    ),
                                  ),

                                  const SizedBox(
                                    width:
                                    14,
                                  ),

                                  Expanded(
                                    child:
                                    Text(
                                      selectedDistrict ==
                                          null
                                          ? 'Select Congressional District'
                                          : districtCount ==
                                          1
                                          ? 'At-Large District'
                                          : 'District $selectedDistrict',
                                      style:
                                      TextStyle(
                                        fontSize:
                                        16,
                                        fontWeight:
                                        FontWeight.w600,
                                        color: selectedDistrict ==
                                            null
                                            ? Colors.grey.shade600
                                            : const Color(
                                          0xFF202124,
                                        ),
                                      ),
                                    ),
                                  ),

                                  if (districtCount >
                                      1)
                                    const Icon(
                                      Icons
                                          .keyboard_arrow_down_rounded,
                                      size:
                                      28,
                                    )
                                  else
                                    const Icon(
                                      Icons
                                          .check_circle_rounded,
                                      color:
                                      Color(
                                        0xFF15945A,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),

                          if (districtCount >
                              1) ...[
                            const SizedBox(
                              height: 10,
                            ),

                            const Text(
                              'Your district is used only to show the correct U.S. Representative for your civics questions.',
                              textAlign:
                              TextAlign.center,
                              style:
                              TextStyle(
                                fontSize:
                                12.5,
                                height:
                                1.35,
                                color:
                                Color(
                                  0xFF657080,
                                ),
                              ),
                            ),
                          ],
                        ],

                        const SizedBox(
                          height: 24,
                        ),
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
                          canContinue
                              ? saveState
                              : null,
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
                                widget.isChangingState
                                    ? 'Save State & District'
                                    : 'Continue',
                                style:
                                const TextStyle(
                                  fontSize:
                                  18,
                                  fontWeight:
                                  FontWeight.w700,
                                ),
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              Icon(
                                widget.isChangingState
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

// ============================================================
// STATE PICKER
// ============================================================

class _StatePickerSheet
    extends StatefulWidget {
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
  final TextEditingController
  _searchController =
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
    widget.states.where(
          (state) {
        return state
            .toLowerCase()
            .contains(
          searchText.toLowerCase(),
        );
      },
    ).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.50,
      maxChildSize: 0.92,
      builder: (
          context,
          scrollController,
          ) {
        return Container(
          decoration:
          const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),

              Container(
                width: 42,
                height: 5,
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

              const SizedBox(height: 18),

              const Text(
                'Select Your State',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  Color(0xFF173A73),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 18,
                ),
                child: TextField(
                  controller:
                  _searchController,
                  autofocus: false,
                  decoration:
                  InputDecoration(
                    hintText:
                    'Search states...',
                    prefixIcon:
                    const Icon(
                      Icons
                          .search_rounded,
                    ),
                    filled: true,
                    fillColor:
                    const Color(
                      0xFFF3F6FA,
                    ),
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        18,
                      ),
                      borderSide:
                      BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchText =
                          value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child:
                filteredStates.isEmpty
                    ? const Center(
                  child:
                  Text(
                    'No state found',
                  ),
                )
                    : ListView.builder(
                  controller:
                  scrollController,
                  itemCount:
                  filteredStates
                      .length,
                  itemBuilder:
                      (
                      context,
                      index,
                      ) {
                    final state =
                    filteredStates[
                    index];

                    final isSelected =
                        state ==
                            widget
                                .selectedState;

                    return ListTile(
                      contentPadding:
                      const EdgeInsets
                          .symmetric(
                        horizontal:
                        22,
                      ),
                      leading:
                      Icon(
                        Icons
                            .location_on_rounded,
                        color:
                        isSelected
                            ? const Color(
                          0xFF1565C0,
                        )
                            : Colors.grey.shade500,
                      ),
                      title:
                      Text(
                        state,
                        style:
                        TextStyle(
                          fontSize:
                          16,
                          fontWeight:
                          isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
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
                      trailing:
                      isSelected
                          ? const Icon(
                        Icons.check_circle_rounded,
                        color: Color(
                          0xFF1565C0,
                        ),
                      )
                          : null,
                      onTap:
                          () {
                        Navigator
                            .pop(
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

// ============================================================
// DISTRICT PICKER
// ============================================================

class _DistrictPickerSheet
    extends StatelessWidget {
  final int districtCount;
  final int? selectedDistrict;
  final String stateName;
  final VoidCallback onFindDistrict;

  const _DistrictPickerSheet({
    required this.districtCount,
    required this.selectedDistrict,
    required this.stateName,
    required this.onFindDistrict,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize:
      districtCount > 15
          ? 0.78
          : 0.62,
      minChildSize: 0.45,
      maxChildSize: 0.90,
      builder: (
          context,
          scrollController,
          ) {
        return Container(
          decoration:
          const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),

              Container(
                width: 42,
                height: 5,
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

              const SizedBox(height: 18),

              const Text(
                'Select Your District',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  Color(0xFF173A73),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                stateName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF657080),
                ),
              ),

              const SizedBox(height: 6),

              TextButton.icon(
                onPressed: onFindDistrict,
                icon: const Icon(
                  Icons.location_searching_rounded,
                  size: 19,
                ),
                label: const Text(
                  'Not sure? Find My District',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1565C0),
                ),
              ),

              const SizedBox(height: 6),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFC5DCF7),
                ),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.location_searching_rounded,
                        color: Color(0xFF1565C0),
                        size: 24,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Not sure which district you live in?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF173A73),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Use the official U.S. House lookup, then return here and select your district.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Color(0xFF536176),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onFindDistrict,
                      icon: const Icon(
                        Icons.open_in_new_rounded,
                      ),
                      label: const Text(
                        'Find My District',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: districtCount,
              itemBuilder: (
                  context,
                  index,
                  ) {
                final district = index + 1;

                final isSelected =
                    district == selectedDistrict;

                return ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isSelected
                        ? const Color(0xFF1565C0)
                        : const Color(0xFFEAF3FF),
                    foregroundColor: isSelected
                        ? Colors.white
                        : const Color(0xFF1565C0),
                    child: Text(
                      '$district',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    'District $district',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF1565C0)
                          : const Color(0xFF202124),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF1565C0),
                  )
                      : null,
                  onTap: () {
                    Navigator.pop(
                      context,
                      district,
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