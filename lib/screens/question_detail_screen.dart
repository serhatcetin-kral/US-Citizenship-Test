import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/question.dart';
import '../services/favorites_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/speech_settings_service.dart';
import '../services/study_progress_service.dart';


class QuestionDetailScreen extends StatefulWidget {
  final List<Question> questions;
  final int initialIndex;

  const QuestionDetailScreen({
    super.key,
    required this.questions,
    required this.initialIndex,
  });

  @override
  State<QuestionDetailScreen> createState() =>
      _QuestionDetailScreenState();
}

class _QuestionDetailScreenState
    extends State<QuestionDetailScreen> {
  late int _currentIndex;

  final FlutterTts _flutterTts = FlutterTts();

  bool _showAnswer = false;
  bool _isFavorite = false;
  bool _loadingFavorite = true;
  bool _isSpeaking = false;

  Question get _currentQuestion =>
      widget.questions[_currentIndex];

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;
    StudyProgressService.markQuestionStudied(
      _currentQuestion.id,
    );

    _initializeTextToSpeech();
    _loadFavoriteStatus();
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

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      await _stopSpeech();
      return;
    }

    final question = _currentQuestion;

    String textToSpeak = question.question;

    if (_showAnswer && question.answers.isNotEmpty) {
      textToSpeak += '. Answer. ${question.answers.join('. ')}';
    }
    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    await _flutterTts.setSpeechRate(speechRate);
    await _flutterTts.setPitch(speechPitch);
    final result = await _flutterTts.speak(textToSpeak);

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

  Future<void> _loadFavoriteStatus() async {
    final isFavorite = await FavoritesService.isFavorite(
      _currentQuestion.id,
    );

    if (!mounted) return;

    setState(() {
      _isFavorite = isFavorite;
      _loadingFavorite = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final newStatus =
    await FavoritesService.toggleFavorite(
      _currentQuestion.id,
    );

    if (!mounted) return;

    setState(() {
      _isFavorite = newStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus
              ? 'Added to favorites'
              : 'Removed from favorites',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex >= widget.questions.length - 1) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex++;
      _showAnswer = false;
      _loadingFavorite = true;
    });

    await StudyProgressService.markQuestionStudied(
      _currentQuestion.id,
    );

    _loadFavoriteStatus();
  }

  Future<void> _previousQuestion() async {
    if (_currentIndex <= 0) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex--;
      _showAnswer = false;
      _loadingFavorite = true;
    });

    await StudyProgressService.markQuestionStudied(
      _currentQuestion.id,
    );

    _loadFavoriteStatus();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question ${_currentIndex + 1} / '
              '${widget.questions.length}',
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed:
            _loadingFavorite ? null : _toggleFavorite,
            tooltip: _isFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
            icon: Icon(
              _isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: _isFavorite
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(24),
                      ),
                      child: InkWell(
                        borderRadius:
                        BorderRadius.circular(24),
                        onTap: () {
                          setState(() {
                            _showAnswer = !_showAnswer;
                          });
                        },
                        child: Padding(
                          padding:
                          const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                question.question,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              AnimatedSwitcher(
                                duration: const Duration(
                                  milliseconds: 250,
                                ),
                                child: _showAnswer
                                    ? Column(
                                  key: const ValueKey(
                                    'answer',
                                  ),
                                  children: [
                                    const Divider(),
                                    const SizedBox(
                                      height: 12,
                                    ),
                                    ...question.answers.map(
                                          (answer) =>
                                          Padding(
                                            padding:
                                            const EdgeInsets
                                                .only(
                                              bottom: 8,
                                            ),
                                            child: Text(
                                              answer,
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: Theme.of(
                                                context,
                                              )
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                color: Theme.of(
                                                  context,
                                                )
                                                    .colorScheme
                                                    .primary,
                                                fontWeight:
                                                FontWeight
                                                    .w700,
                                              ),
                                            ),
                                          ),
                                    ),
                                  ],
                                )
                                    : Text(
                                  'Tap the card to show the answer',
                                  key: const ValueKey(
                                    'instruction',
                                  ),
                                  textAlign:
                                  TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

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
                            : _showAnswer
                            ? 'Listen to Question and Answer'
                            : 'Listen to Question',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 50,
              child: BannerAdWidget(),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex == 0
                          ? null
                          : _previousQuestion,
                      icon: const Icon(
                        Icons.arrow_back,
                      ),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _currentIndex ==
                          widget.questions.length - 1
                          ? null
                          : _nextQuestion,
                      icon: const Icon(
                        Icons.arrow_forward,
                      ),
                      label: const Text('Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}