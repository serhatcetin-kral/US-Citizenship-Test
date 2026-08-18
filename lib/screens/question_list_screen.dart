import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/study_progress_service.dart';
import 'question_detail_screen.dart';

class QuestionListScreen extends StatefulWidget {
  final int categoryId;
  final String title;

  const QuestionListScreen({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  State<QuestionListScreen> createState() =>
      _QuestionListScreenState();
}

class _QuestionListScreenState
    extends State<QuestionListScreen> {
  Set<int> studiedIds = {};

  @override
  void initState() {
    super.initState();
    _loadStudiedQuestions();
  }

  Future<void> _loadStudiedQuestions() async {
    final ids =
    await StudyProgressService.getStudiedQuestionIds();

    if (!mounted) return;

    setState(() {
      studiedIds = ids;
    });
  }

  Future<List<Question>> _loadQuestions() {
    if (widget.categoryId == 0) {
      return QuestionService.loadQuestions();
    }

    return QuestionService.loadQuestionsByCategory(
      widget.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Question>>(
        future: _loadQuestions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
              ),
            );
          }

          final questions = snapshot.data ?? [];

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: 10),

            itemBuilder: (context, index) {
              final question = questions[index];

              final bool studied =
              studiedIds.contains(question.id);

              return Card(
                elevation: 3,

                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      question.uscisNumber.toString(),
                    ),
                  ),

                  title: Text(
                    question.question,
                  ),

                  subtitle: studied
                      ? const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Colors.green,
                          size: 16,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Studied',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                      : null,

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                  ),

                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuestionDetailScreen(
                              questions: questions,
                              initialIndex: index,
                            ),
                      ),
                    );

                    await _loadStudiedQuestions();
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