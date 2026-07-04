import 'package:flutter/material.dart';

import 'practice_quiz_screen.dart';

class PracticeTestScreen extends StatelessWidget {
  const PracticeTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Practice Test"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            buildCard(
              context,
              "Quick Test",
              "10 Questions",
              10,
              Icons.flash_on,
            ),

            buildCard(
              context,
              "Standard Test",
              "20 Questions",
              20,
              Icons.school,
            ),

            buildCard(
              context,
              "Challenge Test",
              "50 Questions",
              50,
              Icons.emoji_events,
            ),

            buildCard(
              context,
              "Full USCIS Test",
              "100 Questions",
              100,
              Icons.flag,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCard(
      BuildContext context,
      String title,
      String subtitle,
      int total,
      IconData icon,
      ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 18),
      child: ListTile(
        leading: Icon(
          icon,
          size: 38,
          color: Colors.blue,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PracticeQuizScreen(
                totalQuestions: total,
              ),
            ),
          );
        },
      ),
    );
  }
}