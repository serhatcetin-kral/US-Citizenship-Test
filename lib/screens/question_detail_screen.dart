import 'package:flutter/material.dart';

import '../models/question.dart';
import '../widgets/banner_ad_widget.dart';
class QuestionDetailScreen extends StatefulWidget {
  final List<Question> questions;
  final int initialIndex;

  const QuestionDetailScreen({
    super.key,
    required this.questions,
    required this.initialIndex,
  });


  @override
  State<QuestionDetailScreen> createState() =>
      _QuestionDetailScreenState();
}

class _QuestionDetailScreenState
    extends State<QuestionDetailScreen> {

  late int currentIndex;

  bool showAnswer = false;
  void _previousQuestion() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        showAnswer = false;
      });
    }
  }

  void _nextQuestion() {
    if (currentIndex < widget.questions.length - 1) {
      setState(() {
        currentIndex++;
        showAnswer = false;
      });
    }
  }
  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question ${currentIndex + 1} of ${widget.questions.length}',
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value:
                (currentIndex + 1) /
                    widget.questions.length,
              ),

              const SizedBox(height: 25),

              Text(
                'USCIS Question ${question.uscisNumber}',
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(
                  icon: Icon(
                    showAnswer
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  label: Text(
                    showAnswer
                        ? 'Hide Answer'
                        : 'Show Answer',
                  ),
                  onPressed: () {
                    setState(() {
                      showAnswer = !showAnswer;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: showAnswer
                    ? ListView(
                  children: question.answers.map(
                        (answer) {
                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text(
                            answer,
                            style: const TextStyle(
                              fontSize: 18,
                            ),
                          ),
                        ),
                      );
                    },
                  ).toList(),
                )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: currentIndex == 0
                          ? null
                          : _previousQuestion,
                      icon: const Icon(
                        Icons.arrow_back,
                      ),
                      label: const Text(
                        'Previous',
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                      currentIndex ==
                          widget.questions.length - 1
                          ? null
                          : _nextQuestion,
                      icon: const Icon(
                        Icons.arrow_forward,
                      ),
                      label: const Text(
                        'Next',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            12,
            4,
            12,
            8,
          ),
          child: const BannerAdWidget(),
        ),
      ),
    );
  }
}