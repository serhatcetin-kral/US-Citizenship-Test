import 'package:american_citizenship_test/screens/question_list_screen.dart';
import 'package:flutter/material.dart';

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  final List<Map<String, dynamic>> categories = const [

    {
      "id": 0,
      "title": "Study All Questions",
      "icon": Icons.menu_book,
      "count": 100,
    },

    {
      "id": 1,
      "title": "Principles of American Democracy",
      "icon": Icons.account_balance,
      "count": 12,
    },

    {
      "id": 2,
      "title": "System of Government",
      "icon": Icons.gavel,
      "count": 35,
    },

    {
      "id": 3,
      "title": "Rights and Responsibilities",

      "icon": Icons.how_to_vote,
      "count": 10,
    },

    {
      "id": 4,
      "title": "American History",
      "icon": Icons.history_edu,
      "count": 30,
    },

    {
      "id": 5,
      "title": "Integrated Civics",
      "icon": Icons.flag,
      "count": 13,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Study"),
        centerTitle: true,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: categories.length,
        itemBuilder: (context, index) {

          final item = categories[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 15),

            child: ListTile(
              leading: Icon(
                item["icon"],
                color: Colors.blue,
                size: 34,
              ),

              title: Text(
                item["title"],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(
                "${item["count"]} Questions",
              ),

              trailing: const Icon(Icons.arrow_forward_ios),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuestionListScreen(
                      categoryId: item["id"] as int,
                      title: item["title"] as String,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),

      bottomNavigationBar: Container(
        height: 60,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Text(
          "Banner Ad",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}