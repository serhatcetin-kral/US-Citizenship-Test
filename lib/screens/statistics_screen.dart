import 'package:flutter/material.dart';

import '../services/question_service.dart';
import '../services/statistics_service.dart';
import '../services/study_progress_service.dart';
import '../widgets/banner_ad_widget.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() =>
      _StatisticsScreenState();
}

class _StatisticsScreenState
    extends State<StatisticsScreen> {
  bool _loading = true;

  int _testsTaken = 0;
  int _totalCorrect = 0;
  int _totalWrong = 0;

  int _studiedQuestions = 0;
  int _totalStudyQuestions = 0;

  double _bestScore = 0;
  double _averageScore = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  // ==========================================
  // LOAD STATISTICS
  // ==========================================

  Future<void> _loadStatistics() async {
    final statistics =
    await StatisticsService.getStatistics();

    final studiedQuestions =
    await StudyProgressService.getStudiedCount();

    final questions =
    await QuestionService.loadQuestions();

    if (!mounted) return;

    setState(() {
      _testsTaken = statistics['testsTaken'];
      _totalCorrect = statistics['totalCorrect'];
      _totalWrong = statistics['totalWrong'];

      _bestScore = statistics['bestScore'];
      _averageScore = statistics['averageScore'];

      _studiedQuestions = studiedQuestions;
      _totalStudyQuestions = questions.length;

      _loading = false;
    });
  }

  // ==========================================
  // RESET
  // ==========================================

  Future<void> _resetStatistics() async {
    final shouldReset =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Reset Statistics',
          ),
          content: const Text(
            'Are you sure you want to delete all saved statistics?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Reset',
              ),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) {
      return;
    }

    await StatisticsService.resetStatistics();

    await _loadStatistics();
  }

  // ==========================================
  // PERFORMANCE TEXT
  // ==========================================

  String _getPerformanceTitle(
      double accuracy,
      ) {
    if (_testsTaken == 0) {
      return 'Start Practicing';
    }

    if (accuracy >= 90) {
      return 'Excellent!';
    }

    if (accuracy >= 80) {
      return 'Great Work!';
    }

    if (accuracy >= 70) {
      return 'Good Progress';
    }

    if (accuracy >= 60) {
      return 'Keep Improving';
    }

    return 'Keep Practicing';
  }

  String _getPerformanceMessage(
      double accuracy,
      ) {
    if (_testsTaken == 0) {
      return 'Complete a practice test to begin tracking your progress.';
    }

    if (accuracy >= 90) {
      return 'You are showing excellent citizenship test knowledge.';
    }

    if (accuracy >= 80) {
      return 'You are getting very close to strong test readiness.';
    }

    if (accuracy >= 70) {
      return 'You are making good progress. Keep reviewing missed questions.';
    }

    if (accuracy >= 60) {
      return 'Continue practicing to improve your accuracy.';
    }

    return 'Review the study and flashcard sections, then try again.';
  }

  IconData _getPerformanceIcon(
      double accuracy,
      ) {
    if (_testsTaken == 0) {
      return Icons.flag_rounded;
    }

    if (accuracy >= 90) {
      return Icons.emoji_events_rounded;
    }

    if (accuracy >= 80) {
      return Icons.workspace_premium_rounded;
    }

    if (accuracy >= 70) {
      return Icons.military_tech_rounded;
    }

    return Icons.trending_up_rounded;
  }

  String _getPerformanceLevel(
      double accuracy,
      ) {
    if (_testsTaken == 0) {
      return 'No results yet';
    }

    if (accuracy >= 90) {
      return '🏆 Excellent Progress';
    }

    if (accuracy >= 80) {
      return '⭐ Excellent';
    }

    if (accuracy >= 70) {
      return '👍 Good Progress';
    }

    if (accuracy >= 60) {
      return '📘 Keep Learning';
    }

    return '📚 More Practice Needed';
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final totalAnswered =
        _totalCorrect + _totalWrong;

    final accuracy = totalAnswered == 0
        ? 0.0
        : (_totalCorrect / totalAnswered) *
        100;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF6F8FC),

      appBar: AppBar(
        title: const Text(
          'Statistics',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        backgroundColor:
        const Color(0xFFF6F8FC),
        surfaceTintColor:
        Colors.transparent,
        actions: [
          IconButton(
            onPressed:
            _loading
                ? null
                : _resetStatistics,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            tooltip:
            'Reset Statistics',
          ),
        ],
      ),

      body: _loading
          ? const Center(
        child:
        CircularProgressIndicator(),
      )
          : Column(
        children: [
          Expanded(
            child:
            RefreshIndicator(
              onRefresh:
              _loadStatistics,
              child: ListView(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  16,
                  10,
                  16,
                  24,
                ),
                children: [
                  // ==========================
                  // PERFORMANCE
                  // ==========================

                  _buildProgressCard(
                    accuracy:
                    accuracy,
                    totalAnswered:
                    totalAnswered,
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  // ==========================
                  // STUDY PROGRESS
                  // ==========================

                  _buildStudyProgressCard(),

                  const SizedBox(
                    height: 22,
                  ),

                  const Text(
                    'Practice Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w800,
                      color:
                      Color(
                        0xFF172B4D,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  // ==========================
                  // STAT GRID
                  // ==========================

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    crossAxisSpacing:
                    12,
                    mainAxisSpacing:
                    12,
                    childAspectRatio:
                    1.05,
                    children: [
                      _buildStatisticCard(
                        title:
                        'Practice Tests',
                        value:
                        '$_testsTaken',
                        icon:
                        Icons
                            .quiz_rounded,
                        accentColor:
                        const Color(
                          0xFF1565C0,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFEAF3FF,
                        ),
                      ),

                      _buildStatisticCard(
                        title:
                        'Correct Answers',
                        value:
                        '$_totalCorrect',
                        icon:
                        Icons
                            .check_circle_rounded,
                        accentColor:
                        const Color(
                          0xFF15945A,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFE9F8EF,
                        ),
                      ),

                      _buildStatisticCard(
                        title:
                        'Wrong Answers',
                        value:
                        '$_totalWrong',
                        icon:
                        Icons
                            .cancel_rounded,
                        accentColor:
                        const Color(
                          0xFFE5394F,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFFFECEF,
                        ),
                      ),

                      _buildStatisticCard(
                        title:
                        'Best Score',
                        value:
                        '${_bestScore.toStringAsFixed(0)}%',
                        icon:
                        Icons
                            .emoji_events_rounded,
                        accentColor:
                        const Color(
                          0xFFE58A00,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFFFF5DF,
                        ),
                      ),

                      _buildStatisticCard(
                        title:
                        'Average Score',
                        value:
                        '${_averageScore.toStringAsFixed(0)}%',
                        icon:
                        Icons
                            .insights_rounded,
                        accentColor:
                        const Color(
                          0xFF6A35C9,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFF3EDFF,
                        ),
                      ),

                      _buildStatisticCard(
                        title:
                        'Questions Answered',
                        value:
                        '$totalAnswered',
                        icon:
                        Icons
                            .format_list_numbered_rounded,
                        accentColor:
                        const Color(
                          0xFF00838F,
                        ),
                        backgroundColor:
                        const Color(
                          0xFFE5F7F8,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // ==========================
                  // NEXT GOAL
                  // ==========================

                  _buildSummaryCard(
                    accuracy:
                    accuracy,
                  ),
                ],
              ),
            ),
          ),

          const SafeArea(
            top: false,
            child: Padding(
              padding:
              EdgeInsets
                  .fromLTRB(
                12,
                4,
                12,
                8,
              ),
              child:
              BannerAdWidget(),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PERFORMANCE CARD
  // ==========================================

  Widget _buildProgressCard({
    required double accuracy,
    required int totalAnswered,
  }) {
    final progress =
    (accuracy / 100)
        .clamp(
      0.0,
      1.0,
    );

    final title =
    _getPerformanceTitle(
      accuracy,
    );

    final message =
    _getPerformanceMessage(
      accuracy,
    );

    final icon =
    _getPerformanceIcon(
      accuracy,
    );

    final level =
    _getPerformanceLevel(
      accuracy,
    );

    return Container(
      width:
      double.infinity,
      padding:
      const EdgeInsets.all(
        22,
      ),
      decoration:
      BoxDecoration(
        gradient:
        const LinearGradient(
          begin:
          Alignment.topLeft,
          end:
          Alignment.bottomRight,
          colors: [
            Color(
              0xFF0D47A1,
            ),
            Color(
              0xFF1976D2,
            ),
          ],
        ),
        borderRadius:
        BorderRadius.circular(
          28,
        ),
        boxShadow: [
          BoxShadow(
            color:
            const Color(
              0xFF1565C0,
            ).withOpacity(
              0.20,
            ),
            blurRadius: 20,
            offset:
            const Offset(
              0,
              8,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration:
            BoxDecoration(
              color:
              Colors.white
                  .withOpacity(
                0.16,
              ),
              shape:
              BoxShape.circle,
              border:
              Border.all(
                color:
                Colors.white
                    .withOpacity(
                  0.22,
                ),
              ),
            ),
            child: Icon(
              icon,
              size: 40,
              color:
              Colors.white,
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          Text(
            title,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 27,
              fontWeight:
              FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          Text(
            level,
            style:
            const TextStyle(
              color:
              Color(
                0xFFE6F0FF,
              ),
              fontSize: 15,
              fontWeight:
              FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          Text(
            '${accuracy.toStringAsFixed(0)}%',
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 48,
              height: 1,
              fontWeight:
              FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 15,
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
              minHeight: 11,
              backgroundColor:
              Colors.white
                  .withOpacity(
                0.18,
              ),
              valueColor:
              const AlwaysStoppedAnimation<
                  Color>(
                Colors.white,
              ),
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          Container(
            padding:
            const EdgeInsets
                .symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration:
            BoxDecoration(
              color:
              Colors.white
                  .withOpacity(
                0.14,
              ),
              borderRadius:
              BorderRadius
                  .circular(
                30,
              ),
            ),
            child: Text(
              '$totalAnswered questions answered',
              style:
              const TextStyle(
                color:
                Colors.white,
                fontSize: 14,
                fontWeight:
                FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          Text(
            message,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color:
              Color(
                0xFFEAF2FF,
              ),
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STUDY PROGRESS CARD
  // ==========================================

  Widget _buildStudyProgressCard() {
    final totalQuestions =
        _totalStudyQuestions;

    final progress =
    totalQuestions == 0
        ? 0.0
        : (_studiedQuestions /
        totalQuestions)
        .clamp(
      0.0,
      1.0,
    );

    final percentage =
    (progress * 100)
        .round();

    final completed =
        totalQuestions > 0 &&
            _studiedQuestions >=
                totalQuestions;

    return Container(
      width:
      double.infinity,
      padding:
      const EdgeInsets.all(
        20,
      ),
      decoration:
      BoxDecoration(
        gradient:
        const LinearGradient(
          begin:
          Alignment.topLeft,
          end:
          Alignment.bottomRight,
          colors: [
            Color(
              0xFFF0F6FF,
            ),
            Color(
              0xFFE2EEFF,
            ),
          ],
        ),
        borderRadius:
        BorderRadius.circular(
          24,
        ),
        border:
        Border.all(
          color:
          const Color(
            0xFFC7DCF7,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration:
            const BoxDecoration(
              color:
              Color(
                0xFFD6E8FF,
              ),
              shape:
              BoxShape.circle,
            ),
            child: Icon(
              completed
                  ? Icons
                  .check_circle_rounded
                  : Icons
                  .menu_book_rounded,
              size: 34,
              color:
              completed
                  ? const Color(
                0xFF15945A,
              )
                  : const Color(
                0xFF1565C0,
              ),
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Study Progress',
                        style:
                        TextStyle(
                          fontSize:
                          18,
                          fontWeight:
                          FontWeight
                              .w800,
                          color:
                          Color(
                            0xFF172B4D,
                          ),
                        ),
                      ),
                    ),

                    Text(
                      '$percentage%',
                      style:
                      TextStyle(
                        fontSize: 17,
                        fontWeight:
                        FontWeight
                            .w800,
                        color:
                        completed
                            ? const Color(
                          0xFF15945A,
                        )
                            : const Color(
                          0xFF1565C0,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 11,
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
                      0xFFCFE0F5,
                    ),
                    valueColor:
                    AlwaysStoppedAnimation<
                        Color>(
                      completed
                          ? const Color(
                        0xFF15945A,
                      )
                          : const Color(
                        0xFF1565C0,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 9,
                ),

                Text(
                  '$_studiedQuestions / '
                      '$totalQuestions questions studied',
                  style:
                  const TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight
                        .w600,
                    color:
                    Color(
                      0xFF536176,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STATISTIC CARD
  // ==========================================

  Widget _buildStatisticCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
    required Color backgroundColor,
  }) {
    return Container(
      padding:
      const EdgeInsets.all(
        15,
      ),
      decoration:
      BoxDecoration(
        color:
        backgroundColor,
        borderRadius:
        BorderRadius.circular(
          22,
        ),
        border:
        Border.all(
          color:
          accentColor
              .withOpacity(
            0.12,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color:
            accentColor
                .withOpacity(
              0.06,
            ),
            blurRadius: 10,
            offset:
            const Offset(
              0,
              4,
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment
            .center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration:
            BoxDecoration(
              color:
              accentColor
                  .withOpacity(
                0.12,
              ),
              shape:
              BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 27,
              color:
              accentColor,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            value,
            style:
            TextStyle(
              fontSize: 27,
              fontWeight:
              FontWeight.w900,
              color:
              accentColor,
            ),
          ),

          const SizedBox(
            height: 3,
          ),

          Text(
            title,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              fontSize: 13.5,
              height: 1.25,
              fontWeight:
              FontWeight.w600,
              color:
              Color(
                0xFF536176,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SUMMARY / NEXT GOAL
  // ==========================================

  Widget _buildSummaryCard({
    required double accuracy,
  }) {
    final remainingToNinety =
    accuracy >= 90
        ? 0
        : (90 - accuracy)
        .ceil();

    final strongPerformance =
        accuracy >= 90;

    return Container(
      width:
      double.infinity,
      padding:
      const EdgeInsets.all(
        18,
      ),
      decoration:
      BoxDecoration(
        color:
        strongPerformance
            ? const Color(
          0xFFE9F8EF,
        )
            : const Color(
          0xFFFFF7E6,
        ),
        borderRadius:
        BorderRadius.circular(
          22,
        ),
        border:
        Border.all(
          color:
          strongPerformance
              ? const Color(
            0xFFBFE8CF,
          )
              : const Color(
            0xFFFFD99B,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment
            .start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration:
            BoxDecoration(
              color:
              strongPerformance
                  ? const Color(
                0xFFD4F0DF,
              )
                  : const Color(
                0xFFFFEBCB,
              ),
              shape:
              BoxShape.circle,
            ),
            child: Icon(
              strongPerformance
                  ? Icons
                  .verified_rounded
                  : Icons
                  .lightbulb_rounded,
              color:
              strongPerformance
                  ? const Color(
                0xFF15945A,
              )
                  : const Color(
                0xFFE58A00,
              ),
              size: 28,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Text(
                  strongPerformance
                      ? 'Strong Performance'
                      : 'Next Goal',
                  style:
                  const TextStyle(
                    fontSize: 18,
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
                  height: 7,
                ),

                Text(
                  _testsTaken == 0
                      ? 'Complete your first practice test to begin tracking your progress.'
                      : strongPerformance
                      ? 'Excellent! Keep practicing regularly to maintain your high score.'
                      : 'Improve your overall accuracy by '
                      '$remainingToNinety percentage points '
                      'to reach your 90% practice goal.',
                  style:
                  const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color:
                    Color(
                      0xFF536176,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}