import 'package:shared_preferences/shared_preferences.dart';
class AppPromptPreferences {
  static const String _hasRatedKey = 'has_rated_app';
  static const String _lastRatePromptKey = 'last_rate_prompt';
  static const String _lastSharePromptKey = 'last_share_prompt';

  static Future<bool> shouldShowRatePrompt() async {
    final prefs = await SharedPreferences.getInstance();

    final hasRated = prefs.getBool(_hasRatedKey) ?? false;

    // Never show automatically again after Rate Now.
    if (hasRated) {
      return false;
    }

    final savedDate = prefs.getString(_lastRatePromptKey);

    if (savedDate == null) {
      return true;
    }

    final lastPromptDate = DateTime.tryParse(savedDate);

    if (lastPromptDate == null) {
      return true;
    }

    return DateTime.now().difference(lastPromptDate).inDays >= 30;
  }

  static Future<void> saveRatePromptDate() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _lastRatePromptKey,
      DateTime.now().toIso8601String(),
    );
  }

  static Future<void> markAppAsRated() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_hasRatedKey, true);
    await saveRatePromptDate();
  }

  static Future<bool> shouldShowSharePrompt() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDate = prefs.getString(_lastSharePromptKey);

    if (savedDate == null) {
      return true;
    }

    final lastPromptDate = DateTime.tryParse(savedDate);

    if (lastPromptDate == null) {
      return true;
    }

    return DateTime.now().difference(lastPromptDate).inDays >= 7;
  }

  static Future<void> saveSharePromptDate() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _lastSharePromptKey,
      DateTime.now().toIso8601String(),
    );
  }
}