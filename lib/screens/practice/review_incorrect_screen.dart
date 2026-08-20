import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../services/question_answer_service.dart';

class ReviewIncorrectScreen extends StatefulWidget {
  final List<Question> questions;
  final Map<int, String> userAnswers;

  const ReviewIncorrectScreen({
    super.key,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<ReviewIncorrectScreen> createState() =>
      _ReviewIncorrectScreenState();
}

class _ReviewIncorrectScreenState
    extends State<ReviewIncorrectScreen> {
  final Map<int, List<String>>
  _resolvedAnswerMap = {};

  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _loadAnswers();
  }

  // ==========================================
  // LOAD RESOLVED / DYNAMIC ANSWERS
  // ==========================================

  Future<void> _loadAnswers() async {
    try {
      for (final question in widget.questions) {
        final answers =
        await QuestionAnswerService.getAnswers(
          question,
        );

        _resolvedAnswerMap[question.id] =
            answers;
      }
    } catch (error) {
      debugPrint(
        'Review answer loading error: $error',
      );

      // Fallback to static answers.
      for (final question in widget.questions) {
        _resolvedAnswerMap[question.id] =
            question.answers;
      }
    }

    if (!mounted) return;

    setState(() {
      _loading = false;
    });
  }

  // ==========================================
  // INCORRECT QUESTIONS
  // ==========================================

  List<Question> get _incorrectQuestions {
    return widget.questions.where((question) {
      final userAnswer =
      widget.userAnswers[question.id];

      if (userAnswer == null) {
        return true;
      }

      final correctAnswers =
          _resolvedAnswerMap[question.id] ??
              question.answers;

      return !correctAnswers.contains(
        userAnswer,
      );
    }).toList();
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    // ==========================================
    // LOADING
    // ==========================================

    if (_loading) {
      return Scaffold(
        backgroundColor:
        const Color(0xFFF7F9FC),

        appBar: AppBar(
          title: const Text(
            'Review Incorrect Answers',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          centerTitle: true,
        ),

        body: const Center(
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              CircularProgressIndicator(),

              SizedBox(height: 14),

              Text(
                'Loading answers...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w600,
                  color:
                  Color(0xFF657080),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final incorrectQuestions =
        _incorrectQuestions;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Review Incorrect Answers',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: incorrectQuestions.isEmpty
            ? const Center(
          child: Text(
            'No incorrect answers to review.',
            style: TextStyle(
              fontSize: 16,
              fontWeight:
              FontWeight.w600,
            ),
          ),
        )
            : ListView.separated(
          padding:
          const EdgeInsets
              .fromLTRB(
            16,
            12,
            16,
            24,
          ),
          itemCount:
          incorrectQuestions.length,
          separatorBuilder:
              (_, __) =>
          const SizedBox(
            height: 14,
          ),
          itemBuilder:
              (context, index) {
            final question =
            incorrectQuestions[
            index];

            final userAnswer =
                widget.userAnswers[
                question.id] ??
                    'No answer';

            final correctAnswers =
                _resolvedAnswerMap[
                question.id] ??
                    question.answers;

            return Container(
              decoration:
              BoxDecoration(
                color:
                Colors.white,
                borderRadius:
                BorderRadius
                    .circular(
                  22,
                ),
                border:
                Border.all(
                  color:
                  const Color(
                    0xFFE5EAF0,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black
                        .withOpacity(
                      0.045,
                    ),
                    blurRadius:
                    14,
                    offset:
                    const Offset(
                      0,
                      5,
                    ),
                  ),
                ],
              ),
              child: Padding(
                padding:
                const EdgeInsets
                    .all(
                  18,
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    // ==========================
                    // QUESTION HEADER
                    // ==========================

                    Row(
                      children: [
                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal:
                            10,
                            vertical:
                            5,
                          ),
                          decoration:
                          BoxDecoration(
                            color:
                            const Color(
                              0xFFEAF3FF,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              20,
                            ),
                          ),
                          child:
                          Text(
                            '${index + 1} of ${incorrectQuestions.length}',
                            style:
                            const TextStyle(
                              color:
                              Color(
                                0xFF1565C0,
                              ),
                              fontSize:
                              12,
                              fontWeight:
                              FontWeight
                                  .w700,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          'USCIS #${question.uscisNumber}',
                          style:
                          const TextStyle(
                            fontSize:
                            12.5,
                            fontWeight:
                            FontWeight
                                .w700,
                            color:
                            Color(
                              0xFF7B8794,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    // ==========================
                    // QUESTION
                    // ==========================

                    Text(
                      question.question,
                      style:
                      const TextStyle(
                        fontSize:
                        20,
                        height:
                        1.35,
                        fontWeight:
                        FontWeight
                            .w800,
                        color:
                        Color(
                          0xFF172B4D,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // ==========================
                    // USER ANSWER
                    // ==========================

                    _AnswerReviewBox(
                      icon:
                      Icons
                          .cancel_rounded,
                      title:
                      'Your Answer',
                      text:
                      userAnswer,
                      color:
                      const Color(
                        0xFFE5394F,
                      ),
                      backgroundColor:
                      const Color(
                        0xFFFFECEF,
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==========================
                    // CORRECT ANSWERS
                    // ==========================

                    Container(
                      width:
                      double.infinity,
                      padding:
                      const EdgeInsets
                          .all(
                        14,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        const Color(
                          0xFFE9F8EF,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          16,
                        ),
                        border:
                        Border.all(
                          color:
                          const Color(
                            0xFF15945A,
                          ).withOpacity(
                            0.18,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons
                                    .check_circle_rounded,
                                color:
                                Color(
                                  0xFF15945A,
                                ),
                                size:
                                22,
                              ),

                              SizedBox(
                                width:
                                8,
                              ),

                              Text(
                                'Correct Answer',
                                style:
                                TextStyle(
                                  color:
                                  Color(
                                    0xFF117443,
                                  ),
                                  fontSize:
                                  14,
                                  fontWeight:
                                  FontWeight
                                      .w800,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height:
                            10,
                          ),

                          if (correctAnswers
                              .isEmpty)
                            const Text(
                              'Current answer information is not available.',
                              style:
                              TextStyle(
                                fontSize:
                                15,
                                height:
                                1.35,
                                fontWeight:
                                FontWeight
                                    .w600,
                                color:
                                Color(
                                  0xFF657080,
                                ),
                              ),
                            )
                          else
                            ...correctAnswers
                                .map(
                                  (answer) =>
                                  Padding(
                                    padding:
                                    const EdgeInsets
                                        .only(
                                      bottom:
                                      6,
                                    ),
                                    child:
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      children: [
                                        const Padding(
                                          padding:
                                          EdgeInsets
                                              .only(
                                            top:
                                            6,
                                          ),
                                          child:
                                          Icon(
                                            Icons
                                                .circle,
                                            size:
                                            7,
                                            color:
                                            Color(
                                              0xFF15945A,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                          width:
                                          9,
                                        ),

                                        Expanded(
                                          child:
                                          Text(
                                            answer,
                                            style:
                                            const TextStyle(
                                              fontSize:
                                              15.5,
                                              height:
                                              1.35,
                                              fontWeight:
                                              FontWeight.w600,
                                              color:
                                              Color(
                                                0xFF263445,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),

      // ==========================================
      // BOTTOM BUTTON
      // ==========================================

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding:
          const EdgeInsets.fromLTRB(
            16,
            10,
            16,
            12,
          ),
          decoration:
          const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color:
                Color(0xFFE8EDF2),
              ),
            ),
          ),
          child: SizedBox(
            width:
            double.infinity,
            height: 56,
            child:
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },
              icon: const Icon(
                Icons
                    .arrow_back_rounded,
              ),
              label: const Text(
                'Back to Results',
                style:
                TextStyle(
                  fontSize:
                  16,
                  fontWeight:
                  FontWeight
                      .w700,
                ),
              ),
              style:
              FilledButton.styleFrom(
                backgroundColor:
                const Color(
                  0xFF1565C0,
                ),
                foregroundColor:
                Colors.white,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius
                      .circular(
                    18,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ANSWER REVIEW BOX
// ==========================================

class _AnswerReviewBox
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final Color backgroundColor;

  const _AnswerReviewBox({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(
        14,
      ),
      decoration:
      BoxDecoration(
        color:
        backgroundColor,
        borderRadius:
        BorderRadius
            .circular(
          16,
        ),
        border:
        Border.all(
          color:
          color.withOpacity(
            0.18,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 22,
              ),

              const SizedBox(
                width: 8,
              ),

              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 9,
          ),

          Text(
            text,
            style:
            const TextStyle(
              fontSize: 15.5,
              height: 1.35,
              fontWeight:
              FontWeight.w600,
              color:
              Color(
                0xFF263445,
              ),
            ),
          ),
        ],
      ),
    );
  }
}