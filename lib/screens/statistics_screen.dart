import 'package:flutter/material.dart';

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
  double _bestScore = 0;
  double _averageScore = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final statistics =
    await StatisticsService.getStatistics();

    final studiedQuestions =
    await StudyProgressService.getStudiedCount();

    if (!mounted) return;

    setState(() {
      _testsTaken = statistics['testsTaken'];
      _totalCorrect = statistics['totalCorrect'];
      _totalWrong = statistics['totalWrong'];
      _bestScore = statistics['bestScore'];
      _averageScore = statistics['averageScore'];

      _studiedQuestions = studiedQuestions;

      _loading = false;
    });
  }

  Future<void> _resetStatistics() async {
    final shouldReset =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset Statistics'),
          content: const Text(
            'Are you sure you want to delete all saved statistics?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await StatisticsService.resetStatistics();
    await _loadStatistics();
  }
  String _getPerformanceTitle(double accuracy) {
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

  String _getPerformanceMessage(double accuracy) {
    if (_testsTaken == 0) {
      return 'Complete a practice test to see your progress.';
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

  IconData _getPerformanceIcon(double accuracy) {
    if (_testsTaken == 0) {
      return Icons.flag_outlined;
    }

    if (accuracy >= 90) {
      return Icons.emoji_events;
    }

    if (accuracy >= 80) {
      return Icons.workspace_premium;
    }

    if (accuracy >= 70) {
      return Icons.military_tech;
    }

    return Icons.trending_up;
  }

  String _getPerformanceLevel(double accuracy) {
    if (_testsTaken == 0) {
      return 'No results yet';
    }

    if (accuracy >= 90) {
      return '🏆 USCIS Ready';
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


   @override
   Widget build(BuildContext context) {
    final totalAnswered =
        _totalCorrect + _totalWrong;

    final accuracy = totalAnswered == 0
        ? 0.0
        : (_totalCorrect / totalAnswered) * 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed:
            _loading ? null : _resetStatistics,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Statistics',
          ),
        ],
      ),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadStatistics,
              child: ListView(
                padding:
                const EdgeInsets.all(16),
                children: [
                  _buildProgressCard(
                    accuracy: accuracy,
                    totalAnswered:
                    totalAnswered,
                  ),
                  const SizedBox(height: 16),
                  _buildStudyProgressCard(),

                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: [

                      _buildStatisticCard(
                        title:
                        'Practice Tests',
                        value:
                        '$_testsTaken',
                        icon:
                        Icons.quiz_outlined,
                      ),
                      _buildStatisticCard(
                        title:
                        'Correct Answers',
                        value:
                        '$_totalCorrect',
                        icon:
                        Icons.check_circle_outline,
                      ),
                      _buildStatisticCard(
                        title:
                        'Wrong Answers',
                        value:
                        '$_totalWrong',
                        icon:
                        Icons.cancel_outlined,
                      ),
                      _buildStatisticCard(
                        title:
                        'Best Score',
                        value:
                        '${_bestScore.toStringAsFixed(0)}%',
                        icon:
                        Icons.emoji_events_outlined,
                      ),
                      _buildStatisticCard(
                        title:
                        'Average Score',
                        value:
                        '${_averageScore.toStringAsFixed(0)}%',
                        icon:
                        Icons.insights_outlined,
                      ),
                      _buildStatisticCard(
                        title:
                        'Questions Answered',
                        value:
                        '$totalAnswered',
                        icon:
                        Icons.format_list_numbered,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildSummaryCard(
                    accuracy: accuracy,
                  ),
                ],
              ),
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }
  Widget _buildStudyProgressCard() {
    const totalQuestions = 100;

    final progress =
    (_studiedQuestions / totalQuestions)
        .clamp(0.0, 1.0);

    final percentage =
    (progress * 100).round();

    final completed =
        _studiedQuestions >= totalQuestions;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .primaryContainer,
              child: Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.menu_book_rounded,
                size: 30,
                color: completed
                    ? Colors.green
                    : Theme.of(context)
                    .colorScheme
                    .primary,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Study Progress',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        '$percentage%',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          color: completed
                              ? Colors.green
                              : Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius:
                    BorderRadius.circular(20),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '$_studiedQuestions / '
                        '$totalQuestions questions studied',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildProgressCard({
    required double accuracy,
    required int totalAnswered,
  }) {
    final progress = (accuracy / 100).clamp(0.0, 1.0);

    final title = _getPerformanceTitle(accuracy);
    final message = _getPerformanceMessage(accuracy);
    final icon = _getPerformanceIcon(accuracy);
    final level = _getPerformanceLevel(accuracy);

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor:
              Theme.of(context).colorScheme.primary,
              child: Icon(
                icon,
                size: 38,
                color:
                Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              level,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                color:
                Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${accuracy.toStringAsFixed(0)}%',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              borderRadius: BorderRadius.circular(20),
            ),
            const SizedBox(height: 14),
            Text(
              '$totalAnswered questions answered',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSummaryCard({
    required double accuracy,
  }) {
    final remainingToNinety =
    accuracy >= 90 ? 0 : (90 - accuracy).ceil();

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              accuracy >= 90
                  ? Icons.verified
                  : Icons.lightbulb_outline,
              size: 34,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    accuracy >= 90
                        ? 'Strong Performance'
                        : 'Next Goal',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _testsTaken == 0
                        ? 'Complete your first practice test to begin tracking your progress.'
                        : accuracy >= 90
                        ? 'Excellent! Keep practicing regularly to maintain your high score.'
                        : 'Improve your overall accuracy by $remainingToNinety percentage points to become USCIS Ready.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildStatisticCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}