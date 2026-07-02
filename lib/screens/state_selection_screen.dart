import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/language_model.dart';
import 'home_screen.dart';

class StateSelectionScreen extends StatefulWidget {
  const StateSelectionScreen({super.key});

  @override
  State<StateSelectionScreen> createState() =>
      _StateSelectionScreenState();
}

class _StateSelectionScreenState
    extends State<StateSelectionScreen> {

  final List<LanguageModel> languages = const [

    LanguageModel(
      code: 'en',
      name: 'English',
      flag: '🇺🇸',
    ),

    LanguageModel(
      code: 'es',
      name: 'Español',
      flag: '🇪🇸',
    ),

    LanguageModel(
      code: 'tr',
      name: 'Türkçe',
      flag: '🇹🇷',
    ),
  ];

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

  LanguageModel? selectedLanguage;
  String? selectedState;

  Future<void> continueApp() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      'language',
      selectedLanguage!.code,
    );

    await prefs.setString(
      'state',
      selectedState!,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
        const HomeScreen(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    selectedLanguage =
        languages.first;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Welcome',
        ),
      ),

      body: Padding(

        padding:
        const EdgeInsets.all(20),

        child: Column(

          children: [

            const SizedBox(height: 20),

            const Text(
              '🇺🇸',
              style: TextStyle(
                fontSize: 70,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'US Citizenship Test',
              style: TextStyle(
                fontSize: 26,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Prepare for your Naturalization Interview',
              textAlign:
              TextAlign.center,
            ),

            const SizedBox(height: 35),

            DropdownButtonFormField<LanguageModel>(

              value: selectedLanguage,

              decoration:
              const InputDecoration(
                labelText:
                'Language',
                border:
                OutlineInputBorder(),
              ),

              items: languages.map((e) {

                return DropdownMenuItem(
                  value: e,
                  child: Text(
                    '${e.flag} ${e.name}',
                  ),
                );

              }).toList(),

              onChanged: (value) {

                setState(() {

                  selectedLanguage =
                      value;

                });

              },
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(

              value: selectedState,

              decoration:
              const InputDecoration(
                labelText:
                'State',
                border:
                OutlineInputBorder(),
              ),

              items:
              states.map((state) {

                return DropdownMenuItem(
                  value: state,
                  child: Text(state),
                );

              }).toList(),

              onChanged: (value) {

                setState(() {

                  selectedState =
                      value;

                });

              },
            ),

            const Spacer(),

            SizedBox(

              width:
              double.infinity,

              child:
              ElevatedButton(

                onPressed:

                selectedState == null
                    ? null
                    : continueApp,

                child: const Padding(

                  padding:
                  EdgeInsets.all(15),

                  child: Text(
                    'Start Learning',
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}