import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../services/speech_settings_service.dart';

class SpeechSettingsScreen extends StatefulWidget {
  const SpeechSettingsScreen({super.key});

  @override
  State<SpeechSettingsScreen> createState() =>
      _SpeechSettingsScreenState();
}

class _SpeechSettingsScreenState
    extends State<SpeechSettingsScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  double _speechRate =
      SpeechSettingsService.defaultSpeechRate;

  double _speechPitch =
      SpeechSettingsService.defaultSpeechPitch;

  bool _isLoading = true;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();

    _configureTts();
    _loadSettings();
  }

  Future<void> _configureTts() async {
    await _flutterTts.setLanguage('en-US');

    _flutterTts.setStartHandler(() {
      if (!mounted) return;

      setState(() {
        _isSpeaking = true;
      });
    });

    _flutterTts.setCompletionHandler(() {
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });
    });

    _flutterTts.setCancelHandler(() {
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });
    });

    _flutterTts.setErrorHandler((message) {
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Speech error: $message',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Future<void> _loadSettings() async {
    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    if (!mounted) return;

    setState(() {
      _speechRate = speechRate;
      _speechPitch = speechPitch;
      _isLoading = false;
    });
  }


  Future<void> _testSpeech() async {
    if (_isSpeaking) {
      await _flutterTts.stop();

      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });

      return;
    }

    await SpeechSettingsService.saveSpeechRate(_speechRate);
    await SpeechSettingsService.saveSpeechPitch(_speechPitch);

    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setPitch(_speechPitch);

    await _flutterTts.speak(
      'What is the supreme law of the land? '
          'The Constitution.',
    );
  }

  Future<void> _resetSettings() async {
    await _flutterTts.stop();
    await SpeechSettingsService.resetToDefaults();

    if (!mounted) return;

    setState(() {
      _speechRate =
          SpeechSettingsService.defaultSpeechRate;

      _speechPitch =
          SpeechSettingsService.defaultSpeechPitch;

      _isSpeaking = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Speech settings restored to default.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _speechSpeedLabel() {
    if (_speechRate <= 0.35) {
      return 'Slow';
    }

    if (_speechRate <= 0.50) {
      return 'Normal';
    }

    return 'Fast';
  }

  String _pitchLabel() {
    if (_speechPitch < 0.90) {
      return 'Low';
    }

    if (_speechPitch <= 1.10) {
      return 'Normal';
    }

    return 'High';
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
    Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.surface
        : const Color(0xFFF5F7FB);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Speech Settings',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: _resetSettings,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context)
                      .colorScheme
                      .primary,
                  Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                ],
              ),
              borderRadius:
              BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.record_voice_over_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Customize Speech',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Adjust how questions and answers are spoken.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple
                              .withValues(
                            alpha: 0.12,
                          ),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.speed_rounded,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Speech Speed',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                            Text(
                              _speechSpeedLabel(),
                              style: TextStyle(
                                color:
                                Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _speechRate
                            .toStringAsFixed(2),
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Slider(
                    value: _speechRate,
                    min: 0.25,
                    max: 0.70,
                    divisions: 9,
                    label: _speechSpeedLabel(),
                    onChanged: (value) async {
                      setState(() {
                        _speechRate = value;
                      });

                      await SpeechSettingsService.saveSpeechRate(value);
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        Text('Slow'),
                        Text('Fast'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.blue
                              .withValues(
                            alpha: 0.12,
                          ),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.graphic_eq_rounded,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Voice Pitch',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                            Text(
                              _pitchLabel(),
                              style: TextStyle(
                                color:
                                Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _speechPitch
                            .toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Slider(
                    value: _speechPitch,
                    min: 0.7,
                    max: 1.3,
                    divisions: 6,
                    label: _pitchLabel(),
                    onChanged: (value) async {
                      setState(() {
                        _speechPitch = value;
                      });

                      await SpeechSettingsService.saveSpeechPitch(value);
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        Text('Low'),
                        Text('High'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: _testSpeech,
              icon: Icon(
                _isSpeaking
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline,
              ),
              label: Text(
                _isSpeaking
                    ? 'Stop Test'
                    : 'Test Speech',
              ),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'These settings will be used when listening '
                'to questions and answers.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}