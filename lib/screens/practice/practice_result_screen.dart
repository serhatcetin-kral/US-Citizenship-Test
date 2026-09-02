import 'package:flutter/material.dart';

import '../../services/app_prompt_service.dart';
import '../../models/question.dart';
import 'review_incorrect_screen.dart';
import '../../services/question_answer_service.dart';

class PracticeResultScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;

  final List<Question> questions;
  final Map<int, String> userAnswers;

  const PracticeResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<PracticeResultScreen> createState() =>
      _PracticeResultScreenState();
}

class _PracticeResultScreenState
    extends State<PracticeResultScreen> {
  bool _testRecorded = false;

  final Map<int, List<String>> _resolvedAnswerMap = {};

  bool _answersLoaded = false;

  Future<void> _loadResolvedAnswers() async {
    try {
      for (final question in widget.questions) {
        final answers =
        await QuestionAnswerService.getAnswers(
          question,
        );

        _resolvedAnswerMap[question.id] = answers;
      }

      if (!mounted) return;

      setState(() {
        _answersLoaded = true;
      });
    } catch (error) {
      debugPrint(
        'Result answer loading error: $error',
      );

      // Safe fallback to static answers.
      for (final question in widget.questions) {
        _resolvedAnswerMap[question.id] =
            question.answers;
      }

      if (!mounted) return;

      setState(() {
        _answersLoaded = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _loadResolvedAnswers();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordCompletedPracticeTest();
    });
  }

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

  Future<void> _recordCompletedPracticeTest() async {
    if (_testRecorded) {
      return;
    }

    _testRecorded = true;

    await AppPromptService
        .recordCompletedPracticeTest(context);
  }

  double get _percentage {
    if (widget.totalQuestions == 0) {
      return 0;
    }

    return widget.score /
        widget.totalQuestions;
  }

  int get _percentageScore {
    return (_percentage * 100).round();
  }

  int get _incorrectAnswers {
    return widget.totalQuestions -
        widget.score;
  }

  String get _resultTitle {
    if (_percentage >= 0.90) {
      return 'Excellent Work!';
    }

    if (_percentage >= 0.75) {
      return 'Great Job!';
    }

    if (_percentage >= 0.60) {
      return 'Good Progress!';
    }

    return 'Keep Practicing!';
  }

  String get _resultMessage {
    if (_percentage >= 0.90) {
      return 'You have a strong understanding of the civics questions.';
    }

    if (_percentage >= 0.75) {
      return 'You are doing very well. Review a few more questions and try again.';
    }

    if (_percentage >= 0.60) {
      return 'You are making progress. Continue studying to improve your score.';
    }

    return 'Review the study questions and flash cards, then take another practice test.';
  }

  IconData get _resultIcon {
    if (_percentage >= 0.90) {
      return Icons.emoji_events_rounded;
    }

    if (_percentage >= 0.75) {
      return Icons.workspace_premium_rounded;
    }

    if (_percentage >= 0.60) {
      return Icons.thumb_up_alt_rounded;
    }

    return Icons.school_rounded;
  }

  Color get _resultColor {
    if (_percentage >= 0.90) {
      return const Color(0xFF15945A);
    }

    if (_percentage >= 0.75) {
      return const Color(0xFF1565C0);
    }

    if (_percentage >= 0.60) {
      return const Color(0xFFE97818);
    }

    return const Color(0xFFE5394F);
  }

  Color get _resultBackground {
    if (_percentage >= 0.90) {
      return const Color(0xFFE9F8EF);
    }

    if (_percentage >= 0.75) {
      return const Color(0xFFEAF3FF);
    }

    if (_percentage >= 0.60) {
      return const Color(0xFFFFF1E6);
    }

    return const Color(0xFFFFECEF);
  }

  void _finish() {
    Navigator.of(context)
        .popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Practice Results',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.fromLTRB(
            16,
            10,
            16,
            50,
          ),
          child: Column(
            children: [
              // =====================================
              // RESULT HERO
              // =====================================

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _resultBackground,
                  borderRadius:
                  BorderRadius.circular(26),
                  border: Border.all(
                    color:
                    _resultColor.withOpacity(
                      0.12,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                      _resultColor.withOpacity(
                        0.08,
                      ),
                      blurRadius: 16,
                      offset:
                      const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: _resultColor
                            .withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _resultIcon,
                        size: 42,
                        color: _resultColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _resultTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight:
                        FontWeight.w800,
                        color: Color(
                          0xFF172B4D,
                        ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      _resultMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Color(
                          0xFF657080,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // =====================================
              // SCORE CARD
              // =====================================

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(24),
                  border: Border.all(
                    color:
                    const Color(
                      0xFFE5EAF0,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.045),
                      blurRadius: 14,
                      offset:
                      const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Your Score',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w700,
                        color: Color(
                          0xFF657080,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '$_percentageScore%',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight:
                        FontWeight.w900,
                        color: _resultColor,
                        height: 1,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      '${widget.score} out of ${widget.totalQuestions} correct',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight:
                        FontWeight.w600,
                        color: Color(
                          0xFF435064,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(20),
                      child:
                      LinearProgressIndicator(
                        value: _percentage,
                        minHeight: 10,
                        backgroundColor:
                        const Color(
                          0xFFE6EBF1,
                        ),
                        valueColor:
                        AlwaysStoppedAnimation<
                            Color>(
                          _resultColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // =====================================
              // SUMMARY CARDS
              // =====================================

              Row(
                children: [
                  Expanded(
                    child:
                    _ResultSummaryCard(
                      icon: Icons
                          .check_circle_rounded,
                      title: 'Correct',
                      value:
                      '${widget.score}',
                      color:
                      const Color(
                        0xFF15945A,
                      ),
                      backgroundColor:
                      const Color(
                        0xFFE9F8EF,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child:
                    _ResultSummaryCard(
                      icon:
                      Icons.cancel_rounded,
                      title: 'Incorrect',
                      value:
                      '$_incorrectAnswers',
                      color:
                      const Color(
                        0xFFE5394F,
                      ),
                      backgroundColor:
                      const Color(
                        0xFFFFECEF,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // =====================================
              // CHECKING DYNAMIC ANSWERS
              // =====================================

              if (!_answersLoaded) ...[
                const Padding(
                  padding:
                  EdgeInsets.symmetric(
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),

                      SizedBox(width: 10),

                      Text(
                        'Checking your answers...',
                        style: TextStyle(
                          color:
                          Color(0xFF657080),
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),
              ],

              // =====================================
              // REVIEW INCORRECT
              // =====================================

              if (_answersLoaded &&
                  _incorrectQuestions
                      .isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child:
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReviewIncorrectScreen(
                                questions:
                                widget.questions,
                                userAnswers:
                                widget.userAnswers,
                              ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.fact_check_rounded,
                    ),
                    label: Text(
                      'Review Incorrect Answers (${_incorrectQuestions.length})',
                      style:
                      const TextStyle(
                        fontSize: 15,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                    style:
                    FilledButton.styleFrom(
                      backgroundColor:
                      const Color(
                        0xFFEAF3FF,
                      ),
                      foregroundColor:
                      const Color(
                        0xFF1565C0,
                      ),
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          18,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],

              // =====================================
              // HOME
              // =====================================

              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _finish,
                  icon: const Icon(
                    Icons.home_rounded,
                  ),
                  label: const Text(
                    'Return to Home',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight.w700,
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
                      BorderRadius.circular(
                        18,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // =====================================
              // ANOTHER TEST
              // =====================================

              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context)
                        .pop();
                  },
                  icon: const Icon(
                    Icons.refresh_rounded,
                  ),
                  label: const Text(
                    'Try Another Test',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                  style:
                  OutlinedButton.styleFrom(
                    foregroundColor:
                    const Color(
                      0xFF435064,
                    ),
                    side: const BorderSide(
                      color:
                      Color(0xFFD8DEE7),
                    ),
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        18,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================
// RESULT SUMMARY CARD
// =====================================

class _ResultSummaryCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final Color backgroundColor;

  const _ResultSummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.10),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
              color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 23,
              color: color,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight:
              FontWeight.w800,
              color: color,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight:
              FontWeight.w600,
              color: Color(
                0xFF657080,
              ),
            ),
          ),
        ],
      ),
    );
  }
}