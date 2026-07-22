import 'package:shared_preferences/shared_preferences.dart';

class StatisticsService {
  static const String _testsTakenKey = 'tests_taken';
  static const String _totalCorrectKey = 'total_correct';
  static const String _totalWrongKey = 'total_wrong';
  static const String _bestScoreKey = 'best_score';
  static const String _totalScorePercentageKey =
      'total_score_percentage';

  static Future<void> saveQuizResult({
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final currentTestsTaken =
        prefs.getInt(_testsTakenKey) ?? 0;

    final currentCorrect =
        prefs.getInt(_totalCorrectKey) ?? 0;

    final currentWrong =
        prefs.getInt(_totalWrongKey) ?? 0;

    final currentBestScore =
        prefs.getDouble(_bestScoreKey) ?? 0;

    final currentTotalPercentage =
        prefs.getDouble(_totalScorePercentageKey) ?? 0;

    final wrongAnswers =
        totalQuestions - correctAnswers;

    final scorePercentage = totalQuestions == 0
        ? 0.0
        : (correctAnswers / totalQuestions) * 100;

    await prefs.setInt(
      _testsTakenKey,
      currentTestsTaken + 1,
    );

    await prefs.setInt(
      _totalCorrectKey,
      currentCorrect + correctAnswers,
    );

    await prefs.setInt(
      _totalWrongKey,
      currentWrong + wrongAnswers,
    );

    await prefs.setDouble(
      _totalScorePercentageKey,
      currentTotalPercentage + scorePercentage,
    );

    if (scorePercentage > currentBestScore) {
      await prefs.setDouble(
        _bestScoreKey,
        scorePercentage,
      );
    }
  }

  static Future<Map<String, dynamic>>
  getStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    final testsTaken =
        prefs.getInt(_testsTakenKey) ?? 0;

    final totalCorrect =
        prefs.getInt(_totalCorrectKey) ?? 0;

    final totalWrong =
        prefs.getInt(_totalWrongKey) ?? 0;

    final bestScore =
        prefs.getDouble(_bestScoreKey) ?? 0;

    final totalScorePercentage =
        prefs.getDouble(_totalScorePercentageKey) ?? 0;

    final averageScore = testsTaken == 0
        ? 0.0
        : totalScorePercentage / testsTaken;

    return {
      'testsTaken': testsTaken,
      'totalCorrect': totalCorrect,
      'totalWrong': totalWrong,
      'bestScore': bestScore,
      'averageScore': averageScore,
    };
  }

  static Future<void> resetStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_testsTakenKey);
    await prefs.remove(_totalCorrectKey);
    await prefs.remove(_totalWrongKey);
    await prefs.remove(_bestScoreKey);
    await prefs.remove(_totalScorePercentageKey);
  }
}