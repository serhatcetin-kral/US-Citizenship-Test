import 'dart:convert';

import 'package:flutter/services.dart';

class CurrentOfficialsService {
  static const String _path =
      'assets/data/2025/current_officials.json';

  static Future<Map<String, dynamic>>
  _loadData() async {
    final jsonString =
    await rootBundle.loadString(_path);

    final decoded = json.decode(jsonString);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'current_officials.json must contain an object.',
      );
    }

    return decoded;
  }

  static Future<String?> getPresident() async {
    final data = await _loadData();

    return data['president'] as String?;
  }

  static Future<String?>
  getVicePresident() async {
    final data = await _loadData();

    return data['vicePresident'] as String?;
  }

  static Future<String?> getSpeaker() async {
    final data = await _loadData();

    return data['speaker'] as String?;
  }

  static Future<String?>
  getChiefJustice() async {
    final data = await _loadData();

    return data['chiefJustice'] as String?;
  }

  static Future<String?>
  getLastUpdated() async {
    final data = await _loadData();

    return data['lastUpdated'] as String?;
  }

  static Future<String?>
  getAnswerByKey(
      String key,
      ) async {
    final data = await _loadData();

    final value = data[key];

    if (value is String &&
        value.trim().isNotEmpty) {
      return value;
    }

    return null;
  }
}