import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/study_progress_service.dart';
import 'question_detail_screen.dart';

class QuestionListScreen extends StatefulWidget {
  final int categoryId;
  final String title;

  const QuestionListScreen({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  State<QuestionListScreen> createState() =>
      _QuestionListScreenState();
}

class _QuestionListScreenState
    extends State<QuestionListScreen> {
  Set<int> studiedIds = {};

  @override
  void initState() {
    super.initState();
    _loadStudiedQuestions();
  }

  Future<void> _loadStudiedQuestions() async {
    final ids =
    await StudyProgressService.getStudiedQuestionIds();

    if (!mounted) return;

    setState(() {
      studiedIds = ids;
    });
  }

  Future<List<Question>> _loadQuestions() {
    if (widget.categoryId == 0) {
      return QuestionService.loadQuestions();
    }

    return QuestionService.loadQuestionsByCategory(
      widget.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Question>>(
        future: _loadQuestions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final questions = snapshot.data ?? [];

          if (questions.isEmpty) {
            return const Center(
              child: Text(
                'No questions found.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          final studiedCount = questions
              .where(
                (question) =>
                studiedIds.contains(question.id),
          )
              .length;

          final progress =
          questions.isEmpty
              ? 0.0
              : studiedCount / questions.length;

          return Column(
            children: [
              // =====================================
              // CATEGORY PROGRESS
              // =====================================

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  6,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius:
                    BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFD6E7FA),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            color: Color(0xFF1565C0),
                            size: 22,
                          ),

                          const SizedBox(width: 9),

                          const Text(
                            'Study Progress',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF173A73),
                            ),
                          ),

                          const Spacer(),

                          Text(
                            '$studiedCount / ${questions.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1565C0),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 9,
                          backgroundColor:
                          const Color(0xFFDCE7F5),
                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            Color(0xFF1565C0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // =====================================
              // QUESTION LIST
              // =====================================

              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadStudiedQuestions,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      10,
                      16,
                      24,
                    ),
                    itemCount: questions.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final question = questions[index];

                      final studied =
                      studiedIds.contains(question.id);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius:
                          BorderRadius.circular(20),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    QuestionDetailScreen(
                                      questions: questions,
                                      initialIndex: index,
                                    ),
                              ),
                            );

                            await _loadStudiedQuestions();
                          },
                          child: Container(
                            padding:
                            const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                              BorderRadius.circular(20),
                              border: Border.all(
                                color: studied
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
                                // QUESTION NUMBER

                                Container(
                                  width: 46,
                                  height: 46,
                                  alignment:
                                  Alignment.center,
                                  decoration: BoxDecoration(
                                    color: studied
                                        ? const Color(
                                      0xFFE9F8EF,
                                    )
                                        : const Color(
                                      0xFFEAF3FF,
                                    ),
                                    borderRadius:
                                    BorderRadius.circular(
                                      14,
                                    ),
                                  ),
                                  child: Text(
                                    question.uscisNumber
                                        .toString(),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                      FontWeight.w800,
                                      color: studied
                                          ? const Color(
                                        0xFF15945A,
                                      )
                                          : const Color(
                                        0xFF1565C0,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 14),

                                // QUESTION TEXT

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                    children: [
                                      Text(
                                        question.question,
                                        maxLines: 3,
                                        overflow:
                                        TextOverflow.ellipsis,
                                        style:
                                        const TextStyle(
                                          fontSize: 16,
                                          height: 1.3,
                                          fontWeight:
                                          FontWeight.w700,
                                          color: Color(
                                            0xFF263445,
                                          ),
                                        ),
                                      ),

                                      if (studied) ...[
                                        const SizedBox(
                                          height: 7,
                                        ),
                                        const Row(
                                          mainAxisSize:
                                          MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons
                                                  .check_circle_rounded,
                                              color:
                                              Color(
                                                0xFF15945A,
                                              ),
                                              size: 17,
                                            ),

                                            SizedBox(
                                              width: 5,
                                            ),

                                            Text(
                                              'Studied',
                                              style:
                                              TextStyle(
                                                fontSize:
                                                12.5,
                                                fontWeight:
                                                FontWeight
                                                    .w700,
                                                color:
                                                Color(
                                                  0xFF15945A,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // ARROW

                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: studied
                                        ? const Color(
                                      0xFFE9F8EF,
                                    )
                                        : const Color(
                                      0xFFF1F4F8,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons
                                        .chevron_right_rounded,
                                    size: 23,
                                    color: studied
                                        ? const Color(
                                      0xFF15945A,
                                    )
                                        : const Color(
                                      0xFF7B8794,
                                    ),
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
              ),
            ],
          );
        },
      ),
    );
  }
}