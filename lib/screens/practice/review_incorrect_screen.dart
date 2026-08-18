import 'package:flutter/material.dart';

import '../../models/question.dart';

class ReviewIncorrectScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<int, String> userAnswers;

  const ReviewIncorrectScreen({
    super.key,
    required this.questions,
    required this.userAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final incorrectQuestions = questions.where((question) {
      final userAnswer = userAnswers[question.id];

      if (userAnswer == null) {
        return true;
      }

      return !question.answers.contains(userAnswer);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Incorrect Answers'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: incorrectQuestions.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final question = incorrectQuestions[index];

          final userAnswer =
              userAnswers[question.id] ?? 'No answer';

          return Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1} of ${incorrectQuestions.length}',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),
                  Text(
                    'Question ${question.uscisNumber}',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    question.question,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Row(
                    children: [
                      Icon(
                        Icons.cancel,
                        color: Colors.red,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Your Answer',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Text(
                    userAnswer,
                    style: const TextStyle(
                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Correct Answer',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  ...question.answers.map(
                        (answer) => Padding(
                      padding:
                      const EdgeInsets.only(
                        bottom: 4,
                      ),
                      child: Text(
                        answer,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.arrow_back,
            ),
            label: const Text(
              'Back to Results',
            ),
          ),
        ),
      ),
    );
  }
}