import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionService {
  static const String _questionsPath =
      'assets/data/2025/questions.json';

  static Future<List<Question>> loadQuestions() async {
    final String jsonString =
    await rootBundle.loadString(_questionsPath);

    final dynamic decoded = json.decode(jsonString);

    if (decoded is! List) {
      throw const FormatException(
        'Questions JSON must contain a list.',
      );
    }

    return decoded
        .map(
          (item) => Question.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  static Future<List<Question>>
  loadQuestionsByCategory(
      int categoryId,
      ) async {
    final questions = await loadQuestions();

    return questions
        .where(
          (question) =>
      question.category == categoryId,
    )
        .toList();
  }

  static Future<Question?> getQuestionById(
      int id,
      ) async {
    final questions = await loadQuestions();

    try {
      return questions.firstWhere(
            (question) => question.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<int> getQuestionCount() async {
    final questions = await loadQuestions();

    return questions.length;
  }

  static Future<List<Question>>
  loadSpecial65_20Questions() async {
    final questions = await loadQuestions();

    return questions
        .where(
          (question) =>
      question.special65_20,
    )
        .toList();
  }
}