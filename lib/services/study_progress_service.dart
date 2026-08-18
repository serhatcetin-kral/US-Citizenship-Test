import 'package:shared_preferences/shared_preferences.dart';

class StudyProgressService {
  static const String _studiedQuestionsKey =
      'studied_question_ids';

  static Future<Set<int>> getStudiedQuestionIds() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> storedIds =
        prefs.getStringList(_studiedQuestionsKey) ?? [];

    return storedIds
        .map((id) => int.tryParse(id))
        .whereType<int>()
        .toSet();
  }

  static Future<void> markQuestionStudied(
      int questionId) async {
    final prefs = await SharedPreferences.getInstance();

    final studiedIds =
    await getStudiedQuestionIds();

    studiedIds.add(questionId);

    await prefs.setStringList(
      _studiedQuestionsKey,
      studiedIds.map((id) => id.toString()).toList(),
    );
  }

  static Future<bool> isQuestionStudied(
      int questionId) async {
    final studiedIds =
    await getStudiedQuestionIds();

    return studiedIds.contains(questionId);
  }

  static Future<int> getStudiedCount() async {
    final studiedIds =
    await getStudiedQuestionIds();

    return studiedIds.length;
  }

  static Future<void> resetStudyProgress() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_studiedQuestionsKey);
  }
}