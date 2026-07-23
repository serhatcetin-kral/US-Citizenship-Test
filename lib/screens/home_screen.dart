import 'package:flutter/material.dart';

import '../widgets/banner_ad_widget.dart';
import 'flashcard_category_screen.dart';
import 'study_screen.dart';
import 'practice_test_screen.dart';
import 'favorites_screen.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';
import 'search_questions_screen.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("US Citizenship Test"),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16), // Reserve space for banner ad
          child: Column(
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Text(
                      "🇺🇸",
                      style: TextStyle(fontSize: 60),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "US Citizenship Test",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Prepare for your Naturalization Interview",
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [

                    buildCard(
                      context,
                      Icons.menu_book,
                      "Study",
                      const StudyScreen(),
                    ),
                    buildCard(
                      context,
                      Icons.search,
                      'Search',
                      const SearchQuestionsScreen(),
                    ),

                    buildCard(
                      context,
                      Icons.quiz,
                      "Practice Test",
                      const PracticeTestScreen(),
                    ),

                    buildCard(
                      context,
                      Icons.style,
                      "Flash Cards",
                      const FlashCardCategoryScreen(),
                    ),

                    buildCard(
                      context,
                      Icons.favorite,
                      'Favorites',
                      const FavoritesScreen(),
                    ),

                    buildCard(
                      context,
                      Icons.bar_chart,
                      "Statistics",
                      const StatisticsScreen(),

                    ),

                    buildCard(
                      context,
                      Icons.settings,
                      "Settings",
                      const SettingsScreen(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: const BannerAdWidget(),
        ),
      ),
    );
  }

  Widget buildCard(
      BuildContext context,
      IconData icon,
      String title,
      Widget page,
      ) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => page,
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              size: 45,
              color: Colors.blue,
            ),

            const SizedBox(height: 15),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}