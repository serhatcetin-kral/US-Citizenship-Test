import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/flash_card.dart';
import '../services/speech_settings_service.dart';
import '../services/study_progress_service.dart';
class FlashCardScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const FlashCardScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<FlashCardScreen> createState() =>
      _FlashCardScreenState();
}

class _FlashCardScreenState
    extends State<FlashCardScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  List<Question> _questions = [];

  int _currentIndex = 0;

  bool _loading = true;
  bool _isSpeaking = false;
  bool _showingQuestion = true;

  @override
  void initState() {
    super.initState();

    _initializeTextToSpeech();
    _loadQuestions();
  }

  Future<void> _initializeTextToSpeech() async {
    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(speechRate);
    await _flutterTts.setPitch(speechPitch);
    await _flutterTts.setVolume(1.0);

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
            'Speech could not start: $message',
          ),
        ),
      );
    });
  }

  Future<void> _loadQuestions() async {
    final questions =
    await QuestionService.loadQuestionsByCategory(
      widget.categoryId,
    );

    if (!mounted) return;

    setState(() {
      _questions = questions;
      _loading = false;
    });
    if (_questions.isNotEmpty) {
      await StudyProgressService.markQuestionStudied(
        _questions[_currentIndex].id,
      );
    }
  }

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      await _stopSpeech();
      return;
    }

    final question = _questions[_currentIndex];

    final textToSpeak = _showingQuestion
        ? question.question
        : 'Answer. ${question.answers.join('. ')}';
    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    await _flutterTts.setSpeechRate(speechRate);
    await _flutterTts.setPitch(speechPitch);
    final result =
    await _flutterTts.speak(textToSpeak);

    if (result != 1 && mounted) {
      setState(() {
        _isSpeaking = false;
      });
    }
  }

  Future<void> _stopSpeech() async {
    await _flutterTts.stop();

    if (!mounted) return;

    setState(() {
      _isSpeaking = false;
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex >= _questions.length - 1) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex++;
      _showingQuestion = true;
    });
    await StudyProgressService.markQuestionStudied(
      _questions[_currentIndex].id,
    );
  }

  Future<void> _previousQuestion() async {
    if (_currentIndex <= 0) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex--;
      _showingQuestion = true;
    });
    await StudyProgressService.markQuestionStudied(
      _questions[_currentIndex].id,
    );
  }

  void _handleCardSideChanged(bool showingQuestion) {
    if (_isSpeaking) {
      _stopSpeech();
    }

    setState(() {
      _showingQuestion = showingQuestion;
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.categoryName),
        ),
        body: const Center(
          child: Text('No questions found.'),
        ),
      );
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16,
          ),
          child: Column(
            children: [
              Text(
                '${_currentIndex + 1} / '
                    '${_questions.length}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) /
                      _questions.length,
                  minHeight: 8,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '${(((_currentIndex + 1) /
                    _questions.length) *
                    100).round()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: FlashCard(
                  key: ValueKey(question.id),
                  question: question.question,
                  answers: question.answers,
                  onSideChanged: _handleCardSideChanged,
                ),
              ),

              const SizedBox(height: 12),

              FilledButton.tonalIcon(
                onPressed: _toggleSpeech,
                icon: Icon(
                  _isSpeaking
                      ? Icons.stop_circle_outlined
                      : Icons.volume_up_outlined,
                ),
                label: Text(
                  _isSpeaking
                      ? 'Stop'
                      : _showingQuestion
                      ? 'Listen to Question'
                      : 'Listen to Answer',
                ),
              ),

              const SizedBox(height: 12),

              const SizedBox(
                height: 50,
                child: BannerAdWidget(),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: OutlinedButton.icon(
                        onPressed: _currentIndex == 0
                            ? null
                            : _previousQuestion,
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                        ),
                        label: const Text(
                          'Previous',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                        style:
                        OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: FilledButton.icon(
                        onPressed: _currentIndex <
                            _questions.length - 1
                            ? _nextQuestion
                            : null,
                        icon: const Icon(
                          Icons.arrow_forward_ios,
                        ),
                        label: const Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}