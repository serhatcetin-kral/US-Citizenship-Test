import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionService {
  static Future<List<Question>> loadQuestions() async {
    final String data = await rootBundle.loadString(
      'assets/data/citizenship_questions.json',
    );

    final List jsonResult = json.decode(data);

    return jsonResult
        .map((e) => Question.fromJson(e))
        .toList();
  }
}