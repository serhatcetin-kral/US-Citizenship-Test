import 'package:flutter/material.dart';

class PracticeQuizScreen extends StatelessWidget {
  final int totalQuestions;

  const PracticeQuizScreen({
    super.key,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Practice Test"),
      ),
      body: const Center(
        child: Text(
          "Practice Test",
          style: TextStyle(fontSize: 30),
        ),
      ),
    );
  }
}