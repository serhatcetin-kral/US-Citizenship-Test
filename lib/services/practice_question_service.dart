import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/practice_question.dart';

class PracticeQuestionService {
  static Future<List<PracticeQuestion>> loadQuestions() async {
    final data = await rootBundle.loadString(
      'assets/data/practice_questions.json',
    );

    final List jsonResult = json.decode(data);

    return jsonResult
        .map((e) => PracticeQuestion.fromJson(e))
        .toList();
  }
}