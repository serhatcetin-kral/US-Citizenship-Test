import 'package:flutter/material.dart';

import '../../models/practice_option.dart';
import '../../models/question.dart';
import '../../services/practice_option_service.dart';
import '../../services/question_service.dart';
import '../../services/statistics_service.dart';
import '../../widgets/banner_ad_widget.dart';
import 'practice_result_screen.dart';
class PracticeQuizScreen extends StatefulWidget {
  final int totalQuestions;

  const PracticeQuizScreen({
    super.key,
    required this.totalQuestions,
  });

  @override
  State<PracticeQuizScreen> createState() =>
      _PracticeQuizScreenState();
}

class _PracticeQuizScreenState extends State<PracticeQuizScreen> {
  bool loading = true;

  List<Question> questions = [];
  Map<int, PracticeOption> optionMap = {};

  // Stores shuffled options for each question.
  // This prevents options from reshuffling every time setState runs.
  final Map<int, List<String>> shuffledOptionMap = {};

  int currentIndex = 0;
  String? selectedOption;
  bool answered = false;
  int score = 0;
  final Map<int, String> userAnswers = {};

  @override
  void initState() {
    super.initState();
    loadPracticeData();
  }

  Future<void> loadPracticeData() async {
    try {
      debugPrint('Loading questions...');
      final allQuestions =
      await QuestionService.loadQuestions();

      debugPrint(
        'Questions loaded: ${allQuestions.length}',
      );

      debugPrint('Loading options...');
      final loadedOptions =
      await PracticeOptionService.loadOptions();

      debugPrint(
        'Options loaded: ${loadedOptions.length}',
      );

      // Only use questions that have practice options.
      final availableQuestions = allQuestions
          .where(
            (question) =>
            loadedOptions.containsKey(question.id),
      )
          .toList();

      // Randomize question order.
      availableQuestions.shuffle();

      final requestedQuestions = widget.totalQuestions;

      final actualQuestionCount =
      requestedQuestions > availableQuestions.length
          ? availableQuestions.length
          : requestedQuestions;

      final selectedQuestions = availableQuestions
          .take(actualQuestionCount)
          .toList();

      // Shuffle answer options once for every selected question.
      for (final question in selectedQuestions) {
        final options = List<String>.from(
          loadedOptions[question.id]?.options ?? [],
        );

        options.shuffle();

        shuffledOptionMap[question.id] = options;
      }

      if (!mounted) return;

      setState(() {
        questions = selectedQuestions;
        optionMap = loadedOptions;
        loading = false;
      });

      debugPrint(
        'Practice questions: ${questions.length}',
      );
      debugPrint(
        'Requested: ${widget.totalQuestions} | '
            'Available: ${availableQuestions.length}',
      );
    } catch (error, stackTrace) {
      debugPrint('Practice loading error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  void submitAnswer() {
    if (selectedOption == null || answered) return;

    final question = questions[currentIndex];

    final isCorrect =
    question.answers.contains(selectedOption);

    setState(() {
      answered = true;

      userAnswers[question.id] = selectedOption!;

      if (isCorrect) {
        score++;
      }
    });
  }

  void nextQuestion() {
    if (!answered) return;

    if (currentIndex == questions.length - 1) {
      showResult();
      return;
    }

    setState(() {
      currentIndex++;
      selectedOption = null;
      answered = false;
    });
  }

  Future<void> showResult() async {
    await StatisticsService.saveQuizResult(
      correctAnswers: score,
      totalQuestions: questions.length,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeResultScreen(
          score: score,
          totalQuestions: questions.length,
          questions: questions,
          userAnswers: userAnswers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'No practice options found.',
          ),
        ),
      );
    }

    final question = questions[currentIndex];

    final options =
        shuffledOptionMap[question.id] ?? [];

    final progress =
        (currentIndex + 1) / questions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice Test'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${currentIndex + 1} / '
                    '${questions.length}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ClipRRect(
                borderRadius:
                BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                ),
              ),

              const SizedBox(height: 24),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(18),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding:
                    const EdgeInsets.all(20),
                    child: Text(
                      question.question,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];

                    return answerCard(
                      option: option,
                      letter: String.fromCharCode(
                        65 + index,
                      ),
                      correctAnswers: question.answers,
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: BannerAdWidget(),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: selectedOption == null
                      ? null
                      : answered
                      ? nextQuestion
                      : submitAnswer,
                  child: Text(
                    answered ? 'Next' : 'Submit',
                    style: const TextStyle(
                      fontSize: 18,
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

  Widget answerCard({
    required String option,
    required String letter,
    required List<String> correctAnswers,
  }) {
    final isSelected =
        selectedOption == option;

    final isCorrect =
    correctAnswers.contains(option);

    Color backgroundColor = Colors.white;
    Color borderColor = Colors.grey.shade300;
    IconData icon = Icons.circle_outlined;
    Color iconColor = Colors.grey;

    if (!answered && isSelected) {
      backgroundColor = Colors.blue.shade50;
      borderColor = Colors.blue;
      icon = Icons.radio_button_checked;
      iconColor = Colors.blue;
    }

    if (answered && isCorrect) {
      backgroundColor = Colors.green.shade50;
      borderColor = Colors.green;
      icon = Icons.check_circle;
      iconColor = Colors.green;
    } else if (
    answered &&
        isSelected &&
        !isCorrect) {
      backgroundColor = Colors.red.shade50;
      borderColor = Colors.red;
      icon = Icons.cancel;
      iconColor = Colors.red;
    }

    return Padding(
      padding:
      const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius:
        BorderRadius.circular(16),
        onTap: answered
            ? null
            : () {
          setState(() {
            selectedOption = option;
          });
        },
        child: AnimatedContainer(
          duration:
          const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius:
            BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: isSelected ||
                  (answered && isCorrect)
                  ? 2
                  : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                child: Text(letter),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                icon,
                color: iconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}