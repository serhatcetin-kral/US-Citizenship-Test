import 'package:flutter/material.dart';

import 'flashcards_screen.dart';

import '../widgets/banner_ad_widget.dart';
class FlashCardCategoryScreen extends StatelessWidget {
  const FlashCardCategoryScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {
      "id": 1,
      "name": "Principles of American Democracy",
      "icon": Icons.account_balance,
    },
    {
      "id": 2,
      "name": "System of Government",
      "icon": Icons.gavel,
    },
    {
      "id": 3,
      "name": "Rights and Responsibilities",
      "icon": Icons.people,
    },
    {
      "id": 4,
      "name": "American History",
      "icon": Icons.history_edu,
    },
    {
      "id": 5,
      "name": "Integrated Civics",
      "icon": Icons.flag,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flash Cards"),
        centerTitle: true,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                category["icon"] as IconData,
                size: 32,
              ),
              title: Text(
                category["name"] as String,
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlashCardScreen(
                      categoryId: category["id"] as int,
                      categoryName:
                      category["name"] as String,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            12,
            6,
            12,
            8,
          ),
          child: const BannerAdWidget(),
        ),
      ),
    );
  }
}