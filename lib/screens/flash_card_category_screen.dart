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
      "icon": Icons.account_balance_rounded,
    },
    {
      "id": 2,
      "name": "System of Government",
      "icon": Icons.gavel_rounded,
    },
    {
      "id": 3,
      "name": "Rights and Responsibilities",
      "icon": Icons.groups_rounded,
    },
    {
      "id": 4,
      "name": "American History",
      "icon": Icons.history_edu_rounded,
    },
    {
      "id": 5,
      "name": "Integrated Civics",
      "icon": Icons.flag_rounded,
    },
  ];

  Map<int, int> reviewedByCategory = {};
  Map<int, int> totalByCategory = {};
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
    final Map<int, int> totalCounts = {};

    for (final question in questions) {
      // Count ALL questions in each category.
      totalCounts[question.category] =
          (totalCounts[question.category] ?? 0) + 1;

      // Count reviewed questions in each category.
      if (studiedIds.contains(question.id)) {
        categoryCounts[question.category] =
            (categoryCounts[question.category] ?? 0) + 1;
      }
    }

    if (!mounted) return;

    setState(() {
      reviewedByCategory = categoryCounts;
      totalByCategory = totalCounts;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Flash Cards',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          20,
        ),
        children: [
          // ==========================
          // HEADER
          // ==========================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE97818),
                  Color(0xFFF39A3C),
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE97818)
                      .withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.style_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(width: 16),

                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose a Category',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Flip cards, review answers, and track your progress.',
                        style: TextStyle(
                          color: Color(0xFFFFF0E5),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172B4D),
            ),
          ),

          const SizedBox(height: 12),

          ...List.generate(
            categories.length,
                (index) {
              final category = categories[index];

              final int categoryId =
              category["id"] as int;

              final int totalQuestions =
                  totalByCategory[categoryId] ?? 0;

              final int reviewed =
                  reviewedByCategory[categoryId] ?? 0;

              final double progress =
              totalQuestions == 0
                  ? 0
                  : reviewed / totalQuestions;

              final int percentage =
              (progress * 100).round();

              final bool completed =
                  totalQuestions > 0 && reviewed >= totalQuestions;

              return Padding(
                padding:
                const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius:
                    BorderRadius.circular(22),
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
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: completed
                            ? const Color(0xFFE9F8EF)
                            : Colors.white,
                        borderRadius:
                        BorderRadius.circular(22),
                        border: Border.all(
                          color: completed
                              ? const Color(0xFFB8E3C9)
                              : const Color(0xFFE3E8EF),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(0.035),
                            blurRadius: 10,
                            offset:
                            const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.center,
                        children: [
                          // ICON

                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: completed
                                  ? const Color(
                                0xFFDFF5E8,
                              )
                                  : const Color(
                                0xFFFFF1E6,
                              ),
                              borderRadius:
                              BorderRadius.circular(
                                17,
                              ),
                            ),
                            child: Icon(
                              category["icon"]
                              as IconData,
                              size: 30,
                              color: completed
                                  ? const Color(
                                0xFF15945A,
                              )
                                  : const Color(
                                0xFFE97818,
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // TEXT + PROGRESS

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category["name"]
                                  as String,
                                  style:
                                  const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.w800,
                                    color: Color(
                                      0xFF263445,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  '$reviewed / $totalQuestions reviewed',
                                  style:
                                  const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(
                                      0xFF6B7685,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Row(
                                  children: [
                                    Expanded(
                                      child:
                                      ClipRRect(
                                        borderRadius:
                                        BorderRadius
                                            .circular(
                                          20,
                                        ),
                                        child:
                                        LinearProgressIndicator(
                                          value: progress
                                              .clamp(
                                            0.0,
                                            1.0,
                                          ),
                                          minHeight: 7,
                                          backgroundColor:
                                          const Color(
                                            0xFFE9EDF2,
                                          ),
                                          valueColor:
                                          AlwaysStoppedAnimation<
                                              Color>(
                                            completed
                                                ? const Color(
                                              0xFF15945A,
                                            )
                                                : const Color(
                                              0xFFE97818,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    Text(
                                      '$percentage%',
                                      style:
                                      TextStyle(
                                        fontSize: 12.5,
                                        fontWeight:
                                        FontWeight.w800,
                                        color: completed
                                            ? const Color(
                                          0xFF15945A,
                                        )
                                            : const Color(
                                          0xFFE97818,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 10),

                          // TRAILING

                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: completed
                                  ? const Color(
                                0xFFDFF5E8,
                              )
                                  : const Color(
                                0xFFFFF1E6,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              completed
                                  ? Icons
                                  .check_rounded
                                  : Icons
                                  .chevron_right_rounded,
                              color: completed
                                  ? const Color(
                                0xFF15945A,
                              )
                                  : const Color(
                                0xFFE97818,
                              ),
                              size: 23,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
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
