import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/study_progress_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'flashcards_screen.dart';

class FlashCardCategoryScreen extends StatefulWidget {
  const FlashCardCategoryScreen({super.key});

  @override
  State<FlashCardCategoryScreen> createState() =>
      _FlashCardCategoryScreenState();
}

class _FlashCardCategoryScreenState
    extends State<FlashCardCategoryScreen> {
  final List<Map<String, dynamic>> categories = const [
    {
      "id": 1,
      "name": "Principles of American Democracy",
      "icon": Icons.account_balance,
      "count": 12,
    },
    {
      "id": 2,
      "name": "System of Government",
      "icon": Icons.gavel,
      "count": 35,
    },
    {
      "id": 3,
      "name": "Rights and Responsibilities",
      "icon": Icons.people,
      "count": 10,
    },
    {
      "id": 4,
      "name": "American History",
      "icon": Icons.history_edu,
      "count": 30,
    },
    {
      "id": 5,
      "name": "Integrated Civics",
      "icon": Icons.flag,
      "count": 13,
    },
  ];

  Map<int, int> reviewedByCategory = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final List<Question> questions =
    await QuestionService.loadQuestions();

    final Set<int> studiedIds =
    await StudyProgressService.getStudiedQuestionIds();

    final Map<int, int> categoryCounts = {};

    for (final question in questions) {
      if (studiedIds.contains(question.id)) {
        categoryCounts[question.category] =
            (categoryCounts[question.category] ?? 0) + 1;
      }
    }

    if (!mounted) return;

    setState(() {
      reviewedByCategory = categoryCounts;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flash Cards"),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];

          final int categoryId =
          category["id"] as int;

          final int totalQuestions =
          category["count"] as int;

          final int reviewed =
              reviewedByCategory[categoryId] ?? 0;

          final double progress =
          totalQuestions == 0
              ? 0
              : reviewed / totalQuestions;

          final int percentage =
          (progress * 100).round();

          final bool completed =
              reviewed >= totalQuestions;

          return Card(
            margin:
            const EdgeInsets.only(bottom: 12),

            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 5,
              ),

              child: ListTile(
                leading: Icon(
                  category["icon"] as IconData,
                  size: 32,
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                ),

                title: Text(
                  category["name"] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),

                    Text(
                      '$reviewed / '
                          '$totalQuestions reviewed',
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child:
                          LinearProgressIndicator(
                            value: progress.clamp(
                              0.0,
                              1.0,
                            ),
                            minHeight: 7,
                            borderRadius:
                            BorderRadius.circular(
                              20,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          '$percentage%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                            FontWeight.w600,
                            color: completed
                                ? Colors.green
                                : Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                trailing: completed
                    ? const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                )
                    : const Icon(
                  Icons.arrow_forward_ios,
                ),

                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FlashCardScreen(
                            categoryId: categoryId,
                            categoryName:
                            category["name"]
                            as String,
                          ),
                    ),
                  );

                  await _loadProgress();
                },
              ),
            ),
          );
        },
      ),

      bottomNavigationBar: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            6,
            12,
            8,
          ),
          child: BannerAdWidget(),
        ),
      ),
    );
  }
}