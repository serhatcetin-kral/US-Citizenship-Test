import 'package:american_citizenship_test/screens/question_list_screen.dart';
import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/study_progress_service.dart';
import '../widgets/banner_ad_widget.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final List<Map<String, dynamic>> categories = const [
    {
      "id": 0,
      "title": "Study All Questions",
      "icon": Icons.menu_book,
      "count": 100,
    },
    {
      "id": 1,
      "title": "Principles of American Democracy",
      "icon": Icons.account_balance,
      "count": 12,
    },
    {
      "id": 2,
      "title": "System of Government",
      "icon": Icons.gavel,
      "count": 35,
    },
    {
      "id": 3,
      "title": "Rights and Responsibilities",
      "icon": Icons.how_to_vote,
      "count": 10,
    },
    {
      "id": 4,
      "title": "American History",
      "icon": Icons.history_edu,
      "count": 30,
    },
    {
      "id": 5,
      "title": "Integrated Civics",
      "icon": Icons.flag,
      "count": 13,
    },
  ];

  Map<int, int> studiedByCategory = {};
  int totalStudied = 0;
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
      studiedByCategory = categoryCounts;
      totalStudied = studiedIds.length;
      loading = false;
    });
  }

  int _getStudiedCount(int categoryId) {
    if (categoryId == 0) {
      return totalStudied;
    }

    return studiedByCategory[categoryId] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Study"),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final item = categories[index];

          final int categoryId =
          item["id"] as int;

          final int totalQuestions =
          item["count"] as int;

          final int studied =
          _getStudiedCount(categoryId);

          final double progress =
          totalQuestions == 0
              ? 0
              : studied / totalQuestions;
          final int percentage =
          (progress * 100).round();

          final bool completed =
              studied >= totalQuestions &&
                  totalQuestions > 0;

          return Card(
            elevation: 4,
            margin:
            const EdgeInsets.only(bottom: 15),

            child: Padding(
              padding:
              const EdgeInsets.symmetric(
                vertical: 6,
              ),

              child: ListTile(
                leading: Icon(
                  item["icon"],
                  color: Colors.blue,
                  size: 34,
                ),

                title: Text(
                  item["title"],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    Text(
                      "$totalQuestions Questions",
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress.clamp(
                              0.0,
                              1.0,
                            ),
                            minHeight: 7,
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          "$percentage%",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: completed
                                ? Colors.green
                                : Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "$studied / $totalQuestions studied",
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                  ],
                ),

                trailing: completed
                    ? const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 28,
                )
                    : const Icon(
                  Icons.arrow_forward_ios,
                ),

                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          QuestionListScreen(
                            categoryId: categoryId,
                            title:
                            item["title"] as String,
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