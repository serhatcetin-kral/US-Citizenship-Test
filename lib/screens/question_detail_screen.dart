import 'package:flutter/material.dart';

import '../models/question.dart';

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

      body: Padding(
        padding: const EdgeInsets.all(20),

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
                icon: const Icon(Icons.visibility),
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

            const SizedBox(height: 25),

            if (showAnswer)
              Expanded(
                child: ListView(
                  children: question.answers.map(
                        (answer) {
                      return Card(
                        margin:
                        const EdgeInsets.only(bottom: 10),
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
                ),
              )
            else
              const Spacer(),

            Row(
              children: [

                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back),
                    label: const Text("Previous"),
                    onPressed: currentIndex == 0
                        ? null
                        : () {
                      setState(() {
                        currentIndex--;
                        showAnswer = false;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(
                      currentIndex ==
                          widget.questions.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      currentIndex ==
                          widget.questions.length - 1
                          ? "Finish"
                          : "Next",
                    ),
                    onPressed: () {

                      if (currentIndex ==
                          widget.questions.length - 1) {

                        Navigator.pop(context);

                      } else {

                        setState(() {
                          currentIndex++;
                          showAnswer = false;
                        });

                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

          ],
        ),
      ),

      bottomNavigationBar: Container(
        height: 60,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Text(
          'Banner Ad',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}