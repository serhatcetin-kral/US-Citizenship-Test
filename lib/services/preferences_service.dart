import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static Future<void> saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('language') ?? 'en';
  }

  static Future<void> saveState(String state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('state', state);
  }

  static Future<String> getState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('state') ?? '';
  }

  static Future<void> saveLastQuestion(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_question', index);
  }

  static Future<int> getLastQuestion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('last_question') ?? 0;
  }

  static Future<void> saveProgress(int progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('progress', progress);
  }

  static Future<int> getProgress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('progress') ?? 0;
  }
}