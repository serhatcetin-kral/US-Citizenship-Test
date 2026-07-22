import 'package:flutter/material.dart';
import '../widgets/banner_ad_widget.dart';
import '../models/question.dart';
import '../services/question_service.dart';
import '../widgets/flash_card.dart';
class FlashCardScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const FlashCardScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<FlashCardScreen> createState() => _FlashCardScreenState();
}

class _FlashCardScreenState extends State<FlashCardScreen> {
  List<Question> _questions = [];

  int _currentIndex = 0;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }
  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }
  Future<void> _loadQuestions() async {
    final questions =
    await QuestionService.loadQuestionsByCategory(widget.categoryId);

    setState(() {
      _questions = questions;
      _loading = false;
    });
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.categoryName),
        ),
        body: const Center(
          child: Text("No questions found."),
        ),
      );
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            Text(
              "${_currentIndex + 1} / ${_questions.length}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Expanded(
                child: FlashCard(
                  question: question.question,
                  answers: question.answers,
                ),
              ),
            ),

            // const SizedBox(height: 20),
            //
            // Container(
            //   height: 60,
            //   width: double.infinity,
            //   margin: const EdgeInsets.symmetric(vertical: 16),
            //   decoration: BoxDecoration(
            //     color: Colors.grey.shade200,
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   alignment: Alignment.center,
            //   child: const Text(
            //     "Google Banner Ad",
            //     style: TextStyle(
            //       fontWeight: FontWeight.bold,
            //     ),
            //   ),
            // ),

            // const SizedBox(height: 20),
            const SizedBox(height: 52),

            const BannerAdWidget(),

            const SizedBox(height: 12),

            Row(
              children: [

                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex == 0
                          ? null
                          : _previousQuestion,
                      icon: const Icon(Icons.arrow_back_ios_new),
                      label: const Text(
                        "Previous",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: FilledButton.icon(
                      onPressed: _currentIndex < _questions.length - 1
                          ? _nextQuestion
                          : null,
                      icon: const Icon(Icons.arrow_forward_ios),
                      label: const Text(
                        "Next",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            )


          ],
        ),
      ),
    );
  }
}