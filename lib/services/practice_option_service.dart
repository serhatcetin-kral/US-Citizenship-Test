// lib/services/practice_option_service.dart

import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/practice_option.dart';

class PracticeOptionService {
  static Future<Map<int, PracticeOption>> loadOptions() async {
    final String jsonString = await rootBundle.loadString(
      'assets/data/practice/options.json',
    );

    final List<dynamic> jsonData = json.decode(jsonString);

    final Map<int, PracticeOption> options = {};

    for (final item in jsonData) {
      options[item['id']] = PracticeOption.fromJson(item);
    }

    return options;
  }
}