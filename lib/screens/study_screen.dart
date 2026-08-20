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
    },
    {
      "id": 1,
      "title": "Principles of American Government",
      "icon": Icons.account_balance,
    },
    {
      "id": 2,
      "title": "System of Government",
      "icon": Icons.gavel,
    },
    {
      "id": 3,
      "title": "Rights and Responsibilities",
      "icon": Icons.how_to_vote,
    },
    {
      "id": 4,
      "title": "American History",
      "icon": Icons.history_edu,
    },
    {
      "id": 5,
      "title": "Integrated Civics",
      "icon": Icons.flag,
    },
  ];

  Map<int, int> studiedByCategory = {};
  Map<int, int> totalByCategory = {};

  int totalStudied = 0;
  int totalQuestions = 0;

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      debugPrint('Study: loading questions...');

      final List<Question> questions =
      await QuestionService.loadQuestions();

      debugPrint(
        'Study: questions loaded = ${questions.length}',
      );

      final Set<int> studiedIds =
      await StudyProgressService
          .getStudiedQuestionIds();

      final Map<int, int> categoryStudiedCounts = {};
      final Map<int, int> categoryTotalCounts = {};

      for (final question in questions) {
        categoryTotalCounts[question.category] =
            (categoryTotalCounts[question.category] ?? 0) + 1;

        if (studiedIds.contains(question.id)) {
          categoryStudiedCounts[question.category] =
              (categoryStudiedCounts[question.category] ?? 0) + 1;
        }
      }

      final validQuestionIds =
      questions.map((question) => question.id).toSet();

      final validStudiedCount =
          studiedIds.where(validQuestionIds.contains).length;

      if (!mounted) return;

      setState(() {
        studiedByCategory = categoryStudiedCounts;
        totalByCategory = categoryTotalCounts;

        totalQuestions = questions.length;
        totalStudied = validStudiedCount;

        loading = false;
        errorMessage = null;
      });
    } catch (error, stackTrace) {
      debugPrint(
        'Study loading error: $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = error.toString();
      });
    }
  }

  int _getStudiedCount(int categoryId) {
    if (categoryId == 0) {
      return totalStudied;
    }

    return studiedByCategory[categoryId] ?? 0;
  }

  int _getTotalCount(int categoryId) {
    if (categoryId == 0) {
      return totalQuestions;
    }

    return totalByCategory[categoryId] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Study",
        ),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 14),
              const Text(
                'Could not load study questions.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    loading = true;
                    errorMessage = null;
                  });

                  _loadProgress();
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
                label: const Text(
                  'Try Again',
                ),
              ),
            ],
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final item = categories[index];

          final int categoryId =
          item["id"] as int;

          final int categoryTotal =
          _getTotalCount(categoryId);

          final int studied =
          _getStudiedCount(categoryId);

          final double progress =
          categoryTotal == 0
              ? 0
              : studied / categoryTotal;

          final int percentage =
          (progress * 100).round();

          final bool completed =
              studied >= categoryTotal &&
                  categoryTotal > 0;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(
              bottom: 15,
            ),
            child: Padding(
              padding:
              const EdgeInsets.symmetric(
                vertical: 6,
              ),
              child: ListTile(
                leading: Icon(
                  item["icon"] as IconData,
                  color: Colors.blue,
                  size: 34,
                ),
                title: Text(
                  item["title"] as String,
                  style: const TextStyle(
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    Text(
                      "$categoryTotal Questions",
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child:
                          LinearProgressIndicator(
                            value:
                            progress.clamp(
                              0.0,
                              1.0,
                            ),
                            minHeight: 7,
                            borderRadius:
                            BorderRadius.circular(
                              10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "$percentage%",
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

                    const SizedBox(height: 5),

                    Text(
                      "$studied / $categoryTotal studied",
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                  ],
                ),
                trailing: completed
                    ? const Icon(
                  Icons
                      .check_circle_rounded,
                  color: Colors.green,
                  size: 28,
                )
                    : const Icon(
                  Icons
                      .arrow_forward_ios,
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          QuestionListScreen(
                            categoryId:
                            categoryId,
                            title:
                            item["title"]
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