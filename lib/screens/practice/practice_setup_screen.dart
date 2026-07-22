import 'package:flutter/material.dart';

import 'practice_quiz_screen.dart';

class PracticeSetupScreen extends StatefulWidget {
  const PracticeSetupScreen({super.key});

  @override
  State<PracticeSetupScreen> createState() =>
      _PracticeSetupScreenState();
}

class _PracticeSetupScreenState
    extends State<PracticeSetupScreen> {
  int selectedQuestions = 10;

  final List<int> options = [10, 20, 50, 100];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Practice Test"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.quiz_rounded,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 16),

            const Text(
              "Practice for Your USCIS Interview",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Choose how many questions you want to answer.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final value = options[index];
                  final selected =
                      selectedQuestions == value;

                  return Padding(
                    padding:
                    const EdgeInsets.only(bottom: 14),
                    child: InkWell(
                      borderRadius:
                      BorderRadius.circular(16),
                      onTap: () {
                        setState(() {
                          selectedQuestions = value;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(
                            milliseconds: 250),
                        padding:
                        const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.blue.shade50
                              : Colors.white,
                          borderRadius:
                          BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? Colors.blue
                                : Colors.grey.shade300,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons
                                  .radio_button_unchecked,
                              color: selected
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              "$value Questions",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  "Start Practice",
                  style: TextStyle(fontSize: 18),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PracticeQuizScreen(
                            totalQuestions:
                            selectedQuestions,
                          ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}