import 'package:flutter/material.dart';

import '../../services/app_prompt_service.dart';
import '../../models/question.dart';
import 'review_incorrect_screen.dart';

class PracticeResultScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;

  final List<Question> questions;
  final Map<int, String> userAnswers;

  const PracticeResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<PracticeResultScreen> createState() =>
      _PracticeResultScreenState();
}

class _PracticeResultScreenState extends State<PracticeResultScreen> {
  bool _testRecorded = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordCompletedPracticeTest();
    });
  }

  List<Question> get _incorrectQuestions {
    return widget.questions.where((question) {
      final userAnswer =
      widget.userAnswers[question.id];

      if (userAnswer == null) {
        return true;
      }

      return !question.answers.contains(userAnswer);
    }).toList();
  }
  Future<void> _recordCompletedPracticeTest() async {
    if (_testRecorded) {
      return;
    }

    _testRecorded = true;

    await AppPromptService.recordCompletedPracticeTest(context);
  }

  double get _percentage {
    if (widget.totalQuestions == 0) {
      return 0;
    }

    return widget.score / widget.totalQuestions;
  }

  int get _percentageScore {
    return (_percentage * 100).round();
  }

  int get _incorrectAnswers {
    return widget.totalQuestions - widget.score;
  }

  String get _resultTitle {
    if (_percentage >= 0.90) {
      return 'Excellent Work!';
    }

    if (_percentage >= 0.75) {
      return 'Great Job!';
    }

    if (_percentage >= 0.60) {
      return 'Good Progress!';
    }

    return 'Keep Practicing!';
  }

  String get _resultMessage {
    if (_percentage >= 0.90) {
      return 'You have a strong understanding of the civics questions.';
    }

    if (_percentage >= 0.75) {
      return 'You are doing very well. Review a few more questions and try again.';
    }

    if (_percentage >= 0.60) {
      return 'You are making progress. Continue studying to improve your score.';
    }

    return 'Review the study questions and flash cards, then take another practice test.';
  }

  IconData get _resultIcon {
    if (_percentage >= 0.75) {
      return Icons.emoji_events_outlined;
    }

    if (_percentage >= 0.60) {
      return Icons.thumb_up_alt_outlined;
    }

    return Icons.school_outlined;
  }

  void _finish() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme =
        Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice Results'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 12),

              CircleAvatar(
                radius: 46,
                backgroundColor:
                colorScheme.primaryContainer,
                child: Icon(
                  _resultIcon,
                  size: 50,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                _resultTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                _resultMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Text(
                        '$_percentageScore%',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '${widget.score} out of '
                            '${widget.totalQuestions} correct',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium,
                      ),

                      const SizedBox(height: 20),

                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: _percentage,
                          minHeight: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _ResultSummaryCard(
                      icon: Icons.check_circle_outline,
                      title: 'Correct',
                      value: '${widget.score}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ResultSummaryCard(
                      icon: Icons.cancel_outlined,
                      title: 'Incorrect',
                      value: '$_incorrectAnswers',
                    ),
                  ),
                ],
              ),



              const SizedBox(height: 28),

// REVIEW INCORRECT ANSWERS
              if (_incorrectQuestions.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReviewIncorrectScreen(
                            questions: widget.questions,
                            userAnswers: widget.userAnswers,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.fact_check_outlined,
                    ),
                    label: Text(
                      'Review Incorrect Answers '
                          '(${_incorrectQuestions.length})',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
              ],

// RETURN TO HOME
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _finish,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Return to Home'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

// TRY ANOTHER TEST




              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Another Test'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ResultSummaryCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 18,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}