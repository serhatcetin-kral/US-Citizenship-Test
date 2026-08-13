import 'package:shared_preferences/shared_preferences.dart';

class SpeechSettingsService {
  static const String _speechRateKey = 'speech_rate';
  static const String _speechPitchKey = 'speech_pitch';

  static const double defaultSpeechRate = 0.45;
  static const double defaultSpeechPitch = 1.0;

  static Future<double> getSpeechRate() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(_speechRateKey) ??
        defaultSpeechRate;
  }

  static Future<void> saveSpeechRate(
      double speechRate,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _speechRateKey,
      speechRate,
    );
  }

  static Future<double> getSpeechPitch() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(_speechPitchKey) ??
        defaultSpeechPitch;
  }

  static Future<void> saveSpeechPitch(
      double speechPitch,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _speechPitchKey,
      speechPitch,
    );
  }

  static Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _speechRateKey,
      defaultSpeechRate,
    );

    await prefs.setDouble(
      _speechPitchKey,
      defaultSpeechPitch,
    );
  }
}