import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/practice_option.dart';

class PracticeOptionService {
  static const String _optionsPath =
      'assets/data/2025/practice/options.json';

  static Future<Map<int, PracticeOption>>
  loadOptions() async {
    final String jsonString =
    await rootBundle.loadString(
      _optionsPath,
    );

    final dynamic decoded =
    json.decode(jsonString);

    if (decoded is! List) {
      throw const FormatException(
        'Practice options JSON must contain a list.',
      );
    }

    final Map<int, PracticeOption> optionsMap = {};

    for (final item in decoded) {
      final data =
      Map<String, dynamic>.from(item);

      final int questionId =
          data['questionId'] ??
              data['id'] ??
              0;

      if (questionId <= 0) {
        continue;
      }

      optionsMap[questionId] =
          PracticeOption.fromJson(data);
    }

    return optionsMap;
  }
}