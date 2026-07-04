import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionService {
  static Future<List<Question>> loadQuestions() async {
    final String jsonString =
    await rootBundle.loadString('assets/data/official/questions.json');

    final List<dynamic> jsonData = json.decode(jsonString);

    return jsonData
        .map((e) => Question.fromJson(e))
        .toList();
  }

  static Future<List<Question>> loadQuestionsByCategory(int categoryId) async {
    final questions = await loadQuestions();

    return questions
        .where((q) => q.category == categoryId)
        .toList();
  }

  static Future<Question?> getQuestionById(int id) async {
    final questions = await loadQuestions();

    try {
      return questions.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }
}