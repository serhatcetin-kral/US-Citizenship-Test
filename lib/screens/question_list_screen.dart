import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import 'question_detail_screen.dart';

class QuestionListScreen extends StatelessWidget {
  final int categoryId;
  final String title;

  const QuestionListScreen({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Question>>(
        future: categoryId == 0
            ? QuestionService.loadQuestions()
            : QuestionService.loadQuestionsByCategory(categoryId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final questions = snapshot.data ?? [];

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final question = questions[index];

              return Card(
                elevation: 3,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      question.uscisNumber.toString(),
                    ),
                  ),
                  title: Text(question.question),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuestionDetailScreen(
                          questions: questions,
                          initialIndex: index,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}