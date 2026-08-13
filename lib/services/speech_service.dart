import 'package:flutter_tts/flutter_tts.dart';

import 'speech_settings_service.dart';

class SpeechService {
  static final FlutterTts _flutterTts = FlutterTts();

  static Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    await _flutterTts.stop();

    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(speechRate);
    await _flutterTts.setPitch(speechPitch);

    await _flutterTts.speak(text);
  }

  static Future<void> stop() async {
    await _flutterTts.stop();
  }
}
