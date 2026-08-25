import 'package:flutter/material.dart';

import '../../models/practice_option.dart';
import '../../models/question.dart';
import '../../services/practice_option_service.dart';
import '../../services/question_service.dart';
import '../../services/statistics_service.dart';
import '../../widgets/banner_ad_widget.dart';
import 'practice_result_screen.dart';
import '../../services/question_answer_service.dart';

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

class _PracticeQuizScreenState
    extends State<PracticeQuizScreen> {
  bool loading = true;
  bool preparingQuestion = false;

  List<Question> questions = [];
  Map<int, PracticeOption> optionMap = {};

  final Map<int, List<String>> shuffledOptionMap = {};
  final Map<int, List<String>> resolvedAnswerMap = {};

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

  // ==========================================
  // LOAD PRACTICE DATA
  // ==========================================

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

      final availableQuestions = allQuestions
          .where(
            (question) =>
            loadedOptions.containsKey(question.id),
      )
          .toList();

      availableQuestions.shuffle();

      final requestedQuestions =
          widget.totalQuestions;

      final actualQuestionCount =
      requestedQuestions > availableQuestions.length
          ? availableQuestions.length
          : requestedQuestions;

      final selectedQuestions = availableQuestions
          .take(actualQuestionCount)
          .toList();

      if (!mounted) return;

      setState(() {
        questions = selectedQuestions;
        optionMap = loadedOptions;
      });

      // Prepare only the first question.
      if (selectedQuestions.isNotEmpty) {
        await _prepareQuestion(
          selectedQuestions.first,
        );
      }

      if (!mounted) return;

      setState(() {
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
      debugPrint(
        'Practice loading error: $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  // ==========================================
  // PREPARE ONE QUESTION
  // ==========================================

  Future<void> _prepareQuestion(
      Question question,
      ) async {
    if (shuffledOptionMap.containsKey(question.id) &&
        resolvedAnswerMap.containsKey(question.id)) {
      return;
    }

    final baseOptions = List<String>.from(
      optionMap[question.id]?.options ?? [],
    );

    final resolvedAnswers =
    await QuestionAnswerService.getAnswers(
      question,
    );

    resolvedAnswerMap[question.id] =
        resolvedAnswers;

    final List<String> finalOptions = [];

    // Add one valid correct answer.
    if (resolvedAnswers.isNotEmpty) {
      finalOptions.add(
        resolvedAnswers.first,
      );
    }

    // Add distractors.
    for (final option in baseOptions) {
      if (finalOptions.length >= 4) {
        break;
      }

      // Do not add another valid correct answer
      // as an incorrect choice.
      if (resolvedAnswers.contains(option)) {
        continue;
      }

      if (!finalOptions.contains(option)) {
        finalOptions.add(option);
      }
    }

    finalOptions.shuffle();

    shuffledOptionMap[question.id] =
        finalOptions;
  }

  // ==========================================
  // SUBMIT ANSWER
  // ==========================================

  void submitAnswer() {
    if (selectedOption == null || answered) {
      return;
    }

    final question =
    questions[currentIndex];

    final correctAnswers =
        resolvedAnswerMap[question.id] ??
            question.answers;

    final isCorrect =
    correctAnswers.contains(
      selectedOption,
    );

    setState(() {
      answered = true;

      userAnswers[question.id] =
      selectedOption!;

      if (isCorrect) {
        score++;
      }
    });
  }

  // ==========================================
  // NEXT QUESTION
  // ==========================================

  Future<void> nextQuestion() async {
    if (!answered ||
        preparingQuestion) {
      return;
    }

    if (currentIndex ==
        questions.length - 1) {
      await showResult();
      return;
    }

    final nextIndex =
        currentIndex + 1;

    if (!mounted) return;

    setState(() {
      preparingQuestion = true;
    });

    try {
      await _prepareQuestion(
        questions[nextIndex],
      );

      if (!mounted) return;

      setState(() {
        currentIndex = nextIndex;
        selectedOption = null;
        answered = false;
        preparingQuestion = false;
      });
    } catch (error, stackTrace) {
      debugPrint(
        'Next question loading error: $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        preparingQuestion = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load the next question.',
          ),
        ),
      );
    }
  }

  // ==========================================
  // SHOW RESULT
  // ==========================================

  Future<void> showResult() async {
    await StatisticsService.saveQuizResult(
      correctAnswers: score,
      totalQuestions: questions.length,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PracticeResultScreen(
              score: score,
              totalQuestions:
              questions.length,
              questions: questions,
              userAnswers: userAnswers,
            ),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor:
        Color(0xFFF7F9FC),
        body: Center(
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              CircularProgressIndicator(),

              SizedBox(height: 14),

              Text(
                'Preparing your practice test...',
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

    if (questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'No practice options found.',
          ),
        ),
      );
    }

    final question =
    questions[currentIndex];

    final options =
        shuffledOptionMap[question.id] ??
            [];

    final progress =
        (currentIndex + 1) /
            questions.length;

    final percentage =
    (progress * 100).round();

    final correctAnswers =
        resolvedAnswerMap[question.id] ??
            question.answers;

    final selectedIsCorrect =
        selectedOption != null &&
            correctAnswers.contains(
              selectedOption,
            );

    return Scaffold(
      backgroundColor:
      const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Practice Test',
          style: TextStyle(
            fontWeight:
            FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
              SingleChildScrollView(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  16,
                  12,
                  16,
                  18,
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    // ==========================
                    // PROGRESS HEADER
                    // ==========================

                    Row(
                      children: [
                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 13,
                            vertical: 7,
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
                              30,
                            ),
                          ),
                          child: Text(
                            'Question ${currentIndex + 1} of ${questions.length}',
                            style:
                            const TextStyle(
                              color: Color(
                                0xFF1565C0,
                              ),
                              fontSize: 13,
                              fontWeight:
                              FontWeight
                                  .w700,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          '$percentage%',
                          style:
                          const TextStyle(
                            color: Color(
                              0xFF1565C0,
                            ),
                            fontSize: 14,
                            fontWeight:
                            FontWeight
                                .w800,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ClipRRect(
                      borderRadius:
                      BorderRadius
                          .circular(
                        20,
                      ),
                      child:
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 9,
                        backgroundColor:
                        const Color(
                          0xFFE2E8F0,
                        ),
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Color(
                            0xFF1565C0,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    // ==========================
                    // QUESTION CARD
                    // ==========================

                    Container(
                      width:
                      double.infinity,
                      padding:
                      const EdgeInsets
                          .all(
                        22,
                      ),
                      decoration:
                      BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius
                            .circular(
                          24,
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
                            blurRadius: 14,
                            offset:
                            const Offset(
                              0,
                              5,
                            ),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration:
                                const BoxDecoration(
                                  color: Color(
                                    0xFFEAF3FF,
                                  ),
                                  shape:
                                  BoxShape
                                      .circle,
                                ),
                                child:
                                const Icon(
                                  Icons
                                      .help_outline_rounded,
                                  color: Color(
                                    0xFF1565C0,
                                  ),
                                  size: 22,
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              const Text(
                                'Civics Question',
                                style:
                                TextStyle(
                                  fontSize:
                                  13,
                                  color: Color(
                                    0xFF1565C0,
                                  ),
                                  fontWeight:
                                  FontWeight
                                      .w700,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 17,
                          ),

                          Text(
                            question.question,
                            style:
                            const TextStyle(
                              fontSize: 22,
                              height: 1.35,
                              fontWeight:
                              FontWeight
                                  .w800,
                              color: Color(
                                0xFF172B4D,
                              ),
                            ),
                          ),

                          if (question
                              .requiredAnswerCount >
                              1) ...[
                            const SizedBox(
                              height: 16,
                            ),

                            Container(
                              width:
                              double.infinity,
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                const Color(
                                  0xFFFFF7E6,
                                ),
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  14,
                                ),
                                border:
                                Border.all(
                                  color:
                                  const Color(
                                    0xFFFFD58A,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  const Icon(
                                    Icons
                                        .info_outline_rounded,
                                    color:
                                    Color(
                                      0xFFE58A00,
                                    ),
                                    size: 20,
                                  ),

                                  const SizedBox(
                                    width: 9,
                                  ),

                                  Expanded(
                                    child: Text(
                                      'On the USCIS test, you must give '
                                          '${question.requiredAnswerCount} '
                                          'answers for this question.',
                                      style:
                                      const TextStyle(
                                        fontSize:
                                        13.5,
                                        height:
                                        1.35,
                                        fontWeight:
                                        FontWeight
                                            .w600,
                                        color:
                                        Color(
                                          0xFF805600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // ==========================
                    // ANSWERS
                    // ==========================

                    const Text(
                      'Choose your answer',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w700,
                        color: Color(
                          0xFF657080,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ...List.generate(
                      options.length,
                          (index) {
                        final option =
                        options[index];

                        return answerCard(
                          option: option,
                          letter:
                          String.fromCharCode(
                            65 + index,
                          ),
                          correctAnswers:
                          correctAnswers,
                        );
                      },
                    ),

                    // ==========================
                    // ANSWER FEEDBACK
                    // ==========================

                    if (answered) ...[
                      const SizedBox(
                        height: 2,
                      ),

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
                          selectedIsCorrect
                              ? const Color(
                            0xFFE9F8EF,
                          )
                              : const Color(
                            0xFFFFECEF,
                          ),
                          borderRadius:
                          BorderRadius
                              .circular(
                            16,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selectedIsCorrect
                                  ? Icons
                                  .check_circle_rounded
                                  : Icons
                                  .cancel_rounded,
                              color:
                              selectedIsCorrect
                                  ? const Color(
                                0xFF15945A,
                              )
                                  : const Color(
                                0xFFE5394F,
                              ),
                            ),

                            const SizedBox(
                              width: 10,
                            ),

                            Expanded(
                              child: Text(
                                selectedIsCorrect
                                    ? 'Correct! Great job.'
                                    : 'Not quite. The correct answer is highlighted above.',
                                style:
                                TextStyle(
                                  fontSize:
                                  13.5,
                                  fontWeight:
                                  FontWeight
                                      .w700,
                                  color:
                                  selectedIsCorrect
                                      ? const Color(
                                    0xFF117443,
                                  )
                                      : const Color(
                                    0xFFB3263A,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ==========================
            // BOTTOM ACTION AREA
            // ==========================

            Container(
              padding:
              const EdgeInsets
                  .fromLTRB(
                16,
                7,
                16,
                10,
              ),
              decoration:
              const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color:
                    Color(
                      0xFFE9EDF2,
                    ),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  const BannerAdWidget(),

                  const SizedBox(
                    height: 8,
                  ),

                  SizedBox(
                    width:
                    double.infinity,
                    height: 56,
                    child:
                    FilledButton(
                      onPressed:
                      preparingQuestion ||
                          selectedOption ==
                              null
                          ? null
                          : answered
                          ? nextQuestion
                          : submitAnswer,
                      style:
                      FilledButton
                          .styleFrom(
                        backgroundColor:
                        const Color(
                          0xFF1565C0,
                        ),
                        foregroundColor:
                        Colors.white,
                        disabledBackgroundColor:
                        const Color(
                          0xFFE1E7EF,
                        ),
                        disabledForegroundColor:
                        const Color(
                          0xFF8B95A3,
                        ),
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            18,
                          ),
                        ),
                      ),
                      child:
                      preparingQuestion
                          ? const Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                        children: [
                          SizedBox(
                            width:
                            20,
                            height:
                            20,
                            child:
                            CircularProgressIndicator(
                              strokeWidth:
                              2.5,
                              color:
                              Colors.white,
                            ),
                          ),
                          SizedBox(
                            width:
                            12,
                          ),
                          Text(
                            'Loading Next Question...',
                            style:
                            TextStyle(
                              fontSize:
                              16,
                              fontWeight:
                              FontWeight
                                  .w700,
                            ),
                          ),
                        ],
                      )
                          : Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                        children: [
                          Text(
                            answered
                                ? currentIndex ==
                                questions.length -
                                    1
                                ? 'See Results'
                                : 'Next Question'
                                : 'Submit Answer',
                            style:
                            const TextStyle(
                              fontSize:
                              17,
                              fontWeight:
                              FontWeight
                                  .w700,
                            ),
                          ),

                          const SizedBox(
                            width:
                            7,
                          ),

                          Icon(
                            answered
                                ? currentIndex ==
                                questions.length -
                                    1
                                ? Icons
                                .emoji_events_rounded
                                : Icons
                                .arrow_forward_rounded
                                : Icons
                                .check_rounded,
                            size:
                            21,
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
  }

  // ==========================================
  // ANSWER CARD
  // ==========================================

  Widget answerCard({
    required String option,
    required String letter,
    required List<String>
    correctAnswers,
  }) {
    final isSelected =
        selectedOption == option;

    final isCorrect =
    correctAnswers.contains(option);

    Color backgroundColor =
        Colors.white;

    Color borderColor =
    const Color(0xFFDDE3EA);

    Color letterBackground =
    const Color(0xFFF1F4F8);

    Color letterColor =
    const Color(0xFF586575);

    IconData icon =
        Icons.circle_outlined;

    Color iconColor =
    const Color(0xFF9AA3AE);

    if (!answered && isSelected) {
      backgroundColor =
      const Color(0xFFEAF3FF);

      borderColor =
      const Color(0xFF1565C0);

      letterBackground =
      const Color(0xFF1565C0);

      letterColor =
          Colors.white;

      icon =
          Icons.radio_button_checked;

      iconColor =
      const Color(0xFF1565C0);
    }

    if (answered && isCorrect) {
      backgroundColor =
      const Color(0xFFE9F8EF);

      borderColor =
      const Color(0xFF15945A);

      letterBackground =
      const Color(0xFF15945A);

      letterColor =
          Colors.white;

      icon =
          Icons.check_circle_rounded;

      iconColor =
      const Color(0xFF15945A);
    } else if (answered &&
        isSelected &&
        !isCorrect) {
      backgroundColor =
      const Color(0xFFFFECEF);

      borderColor =
      const Color(0xFFE5394F);

      letterBackground =
      const Color(0xFFE5394F);

      letterColor =
          Colors.white;

      icon =
          Icons.cancel_rounded;

      iconColor =
      const Color(0xFFE5394F);
    }

    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 11,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius:
          BorderRadius.circular(
            18,
          ),
          onTap: answered ||
              preparingQuestion
              ? null
              : () {
            setState(() {
              selectedOption =
                  option;
            });
          },
          child:
          AnimatedContainer(
            duration:
            const Duration(
              milliseconds: 220,
            ),
            padding:
            const EdgeInsets.all(
              15,
            ),
            decoration:
            BoxDecoration(
              color: backgroundColor,
              borderRadius:
              BorderRadius.circular(
                18,
              ),
              border: Border.all(
                color: borderColor,
                width: isSelected ||
                    (answered &&
                        isCorrect)
                    ? 2
                    : 1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration:
                  const Duration(
                    milliseconds: 220,
                  ),
                  width: 38,
                  height: 38,
                  alignment:
                  Alignment.center,
                  decoration:
                  BoxDecoration(
                    color:
                    letterBackground,
                    shape:
                    BoxShape.circle,
                  ),
                  child: Text(
                    letter,
                    style:
                    TextStyle(
                      fontSize: 15,
                      fontWeight:
                      FontWeight
                          .w800,
                      color:
                      letterColor,
                    ),
                  ),
                ),

                const SizedBox(
                  width: 13,
                ),

                Expanded(
                  child: Text(
                    option,
                    style:
                    const TextStyle(
                      fontSize: 16,
                      height: 1.3,
                      fontWeight:
                      FontWeight
                          .w600,
                      color: Color(
                        0xFF263445,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 8,
                ),

                Icon(
                  icon,
                  color: iconColor,
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}