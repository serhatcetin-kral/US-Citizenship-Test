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
      Navigator.pop(context, selectedState);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.isChangingState
              ? 'Change State'
              : 'Select Your State',
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              const Text(
                '🇺🇸',
                style: TextStyle(fontSize: 70),
              ),

              const SizedBox(height: 20),

              Text(
                widget.isChangingState
                    ? 'Choose your new state.'
                    : 'Choose your current state.',
                style: const TextStyle(
                  fontSize: 20,
                ),
              ),

              const SizedBox(height: 40),

              DropdownButtonFormField<String>(
                initialValue: selectedState,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                hint: const Text('Select State'),
                items: states.map((state) {
                  return DropdownMenuItem(
                    value: state,
                    child: Text(state),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedState = value;
                  });
                },
              ),

              const Spacer(),

              const Center(
                child: BannerAdWidget(),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  selectedState == null ? null : saveState,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      55,
                    ),
                  ),
                  child: Text(
                    widget.isChangingState
                        ? 'Save State'
                        : 'Continue',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}