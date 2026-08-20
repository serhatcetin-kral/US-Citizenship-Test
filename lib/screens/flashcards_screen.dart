import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/flash_card.dart';
import '../services/speech_settings_service.dart';
import '../services/study_progress_service.dart';
import '../services/question_answer_service.dart';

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

class _FlashCardScreenState extends State<FlashCardScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  List<Question> _questions = [];

  List<String> _resolvedAnswers = [];

  int _currentIndex = 0;

  bool _loading = true;
  bool _loadingAnswers = true;
  bool _isSpeaking = false;
  bool _showingQuestion = true;

  @override
  void initState() {
    super.initState();

    _initializeTextToSpeech();
    _loadQuestions();
  }

  // ==========================================
  // TEXT TO SPEECH
  // ==========================================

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

  // ==========================================
  // LOAD QUESTIONS
  // ==========================================

  Future<void> _loadQuestions() async {
    try {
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

        await _loadResolvedAnswers();
      }
    } catch (error) {
      debugPrint(
        'Flashcard loading error: $error',
      );

      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    }
  }

  // ==========================================
  // LOAD FINAL / DYNAMIC ANSWERS
  // ==========================================

  Future<void> _loadResolvedAnswers() async {
    if (_questions.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        _loadingAnswers = true;
      });
    }

    try {
      final answers =
      await QuestionAnswerService.getAnswers(
        _questions[_currentIndex],
      );

      if (!mounted) return;

      setState(() {
        _resolvedAnswers = answers;
        _loadingAnswers = false;
      });
    } catch (error) {
      debugPrint(
        'Flashcard answer loading error: $error',
      );

      if (!mounted) return;

      setState(() {
        _resolvedAnswers =
            _questions[_currentIndex].answers;

        _loadingAnswers = false;
      });
    }
  }

  // ==========================================
  // SPEECH
  // ==========================================

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      await _stopSpeech();
      return;
    }

    if (_questions.isEmpty) {
      return;
    }

    final question =
    _questions[_currentIndex];

    final String textToSpeak;

    if (_showingQuestion) {
      textToSpeak = question.question;
    } else {
      if (_loadingAnswers) {
        return;
      }

      if (_resolvedAnswers.isNotEmpty) {
        textToSpeak =
        'Answer. ${_resolvedAnswers.join('. ')}';
      } else {
        textToSpeak =
        'Current answer information is not available.';
      }
    }

    final speechRate =
    await SpeechSettingsService.getSpeechRate();

    final speechPitch =
    await SpeechSettingsService.getSpeechPitch();

    await _flutterTts.setSpeechRate(
      speechRate,
    );

    await _flutterTts.setPitch(
      speechPitch,
    );

    final result =
    await _flutterTts.speak(
      textToSpeak,
    );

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

  // ==========================================
  // NEXT QUESTION
  // ==========================================

  Future<void> _nextQuestion() async {
    if (_currentIndex >=
        _questions.length - 1) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex++;
      _showingQuestion = true;

      _resolvedAnswers = [];
      _loadingAnswers = true;
    });

    await StudyProgressService.markQuestionStudied(
      _questions[_currentIndex].id,
    );

    await _loadResolvedAnswers();
  }

  // ==========================================
  // PREVIOUS QUESTION
  // ==========================================

  Future<void> _previousQuestion() async {
    if (_currentIndex <= 0) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex--;
      _showingQuestion = true;

      _resolvedAnswers = [];
      _loadingAnswers = true;
    });

    await StudyProgressService.markQuestionStudied(
      _questions[_currentIndex].id,
    );

    await _loadResolvedAnswers();
  }

  // ==========================================
  // CARD SIDE
  // ==========================================

  void _handleCardSideChanged(
      bool showingQuestion,
      ) {
    if (_isSpeaking) {
      _stopSpeech();
    }

    if (!mounted) return;

    setState(() {
      _showingQuestion =
          showingQuestion;
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor:
        Color(0xFFF7F9FC),
        body: Center(
          child:
          CircularProgressIndicator(),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.categoryName,
          ),
        ),
        body: const Center(
          child: Text(
            'No questions found.',
          ),
        ),
      );
    }

    final question =
    _questions[_currentIndex];

    final progress =
        (_currentIndex + 1) /
            _questions.length;

    final percentage =
    (progress * 100).round();

    final flashCardAnswers =
    _loadingAnswers
        ? const [
      'Loading answer...',
    ]
        : _resolvedAnswers.isNotEmpty
        ? _resolvedAnswers
        : const [
      'Current answer is not available.',
    ];

    return Scaffold(
      backgroundColor:
      const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: Text(
          widget.categoryName,
          style: const TextStyle(
            fontWeight:
            FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
              SingleChildScrollView(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  16,
                  12,
                  16,
                  18,
                ),
                child: Column(
                  children: [
                    // ==========================
                    // PROGRESS
                    // ==========================

                    Row(
                      children: [
                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration:
                          BoxDecoration(
                            color:
                            const Color(
                              0xFFFFF1E6,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              30,
                            ),
                          ),
                          child: Text(
                            'Card ${_currentIndex + 1} of ${_questions.length}',
                            style:
                            const TextStyle(
                              fontSize: 13,
                              fontWeight:
                              FontWeight
                                  .w700,
                              color: Color(
                                0xFFE97818,
                              ),
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          '$percentage%',
                          style:
                          const TextStyle(
                            fontSize: 14,
                            fontWeight:
                            FontWeight
                                .w800,
                            color: Color(
                              0xFFE97818,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ClipRRect(
                      borderRadius:
                      BorderRadius
                          .circular(
                        20,
                      ),
                      child:
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 9,
                        backgroundColor:
                        const Color(
                          0xFFF2E4D7,
                        ),
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Color(
                            0xFFE97818,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // ==========================
                    // SIDE LABEL
                    // ==========================

                    AnimatedContainer(
                      duration:
                      const Duration(
                        milliseconds: 200,
                      ),
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        _showingQuestion
                            ? const Color(
                          0xFFEAF3FF,
                        )
                            : const Color(
                          0xFFE9F8EF,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          30,
                        ),
                      ),
                      child: Row(
                        mainAxisSize:
                        MainAxisSize.min,
                        children: [
                          Icon(
                            _showingQuestion
                                ? Icons
                                .help_outline_rounded
                                : Icons
                                .check_circle_outline_rounded,
                            size: 18,
                            color:
                            _showingQuestion
                                ? const Color(
                              0xFF1565C0,
                            )
                                : const Color(
                              0xFF15945A,
                            ),
                          ),

                          const SizedBox(
                            width: 6,
                          ),

                          Text(
                            _showingQuestion
                                ? 'QUESTION'
                                : 'ANSWER',
                            style:
                            TextStyle(
                              fontSize: 12,
                              fontWeight:
                              FontWeight
                                  .w800,
                              letterSpacing:
                              0.8,
                              color:
                              _showingQuestion
                                  ? const Color(
                                0xFF1565C0,
                              )
                                  : const Color(
                                0xFF15945A,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==========================
                    // FLASH CARD
                    // ==========================

                    SizedBox(
                      height: 360,
                      child: FlashCard(
                        key: ValueKey(
                          question.id,
                        ),
                        question:
                        question.question,
                        answers:
                        flashCardAnswers,
                        onSideChanged:
                        _handleCardSideChanged,
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    // ==========================
                    // FLIP TIP
                    // ==========================

                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration:
                      BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius
                            .circular(
                          30,
                        ),
                        border: Border.all(
                          color:
                          const Color(
                            0xFFE3E8EF,
                          ),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize:
                        MainAxisSize.min,
                        children: [
                          Icon(
                            Icons
                                .touch_app_rounded,
                            size: 18,
                            color:
                            Color(
                              0xFF7B8794,
                            ),
                          ),

                          SizedBox(
                            width: 6,
                          ),

                          Text(
                            'Tap the card to flip',
                            style:
                            TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                              FontWeight
                                  .w600,
                              color:
                              Color(
                                0xFF657080,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    // ==========================
                    // SPEECH
                    // ==========================

                    SizedBox(
                      width:
                      double.infinity,
                      height: 54,
                      child:
                      FilledButton
                          .tonalIcon(
                        onPressed:
                        _loadingAnswers &&
                            !_showingQuestion
                            ? null
                            : _toggleSpeech,
                        icon: Icon(
                          _isSpeaking
                              ? Icons
                              .stop_circle_rounded
                              : Icons
                              .volume_up_rounded,
                        ),
                        label: Text(
                          _isSpeaking
                              ? 'Stop Speaking'
                              : _showingQuestion
                              ? 'Listen to Question'
                              : 'Listen to Answer',
                          style:
                          const TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight
                                .w700,
                          ),
                        ),
                        style:
                        FilledButton
                            .styleFrom(
                          backgroundColor:
                          _isSpeaking
                              ? const Color(
                            0xFFFFECEF,
                          )
                              : const Color(
                            0xFFFFF1E6,
                          ),
                          foregroundColor:
                          _isSpeaking
                              ? const Color(
                            0xFFE5394F,
                          )
                              : const Color(
                            0xFFE97818,
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==========================
            // BOTTOM AREA
            // ==========================

            Container(
              padding:
              const EdgeInsets
                  .fromLTRB(
                16,
                7,
                16,
                12,
              ),
              decoration:
              const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color:
                    Color(
                      0xFFE8EDF2,
                    ),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 50,
                    child:
                    BannerAdWidget(),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child:
                        OutlinedButton
                            .icon(
                          onPressed:
                          _currentIndex ==
                              0
                              ? null
                              : _previousQuestion,
                          icon:
                          const Icon(
                            Icons
                                .arrow_back_rounded,
                          ),
                          label:
                          const Text(
                            'Previous',
                          ),
                          style:
                          OutlinedButton
                              .styleFrom(
                            minimumSize:
                            const Size(
                              0,
                              54,
                            ),
                            foregroundColor:
                            const Color(
                              0xFF435064,
                            ),
                            side:
                            const BorderSide(
                              color:
                              Color(
                                0xFFD8DEE7,
                              ),
                            ),
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                17,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child:
                        FilledButton
                            .icon(
                          onPressed:
                          _currentIndex <
                              _questions
                                  .length -
                                  1
                              ? _nextQuestion
                              : null,
                          icon:
                          const Icon(
                            Icons
                                .arrow_forward_rounded,
                          ),
                          label:
                          const Text(
                            'Next',
                          ),
                          style:
                          FilledButton
                              .styleFrom(
                            minimumSize:
                            const Size(
                              0,
                              54,
                            ),
                            backgroundColor:
                            const Color(
                              0xFFE97818,
                            ),
                            foregroundColor:
                            Colors.white,
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                17,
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
          ],
        ),
      ),
    );
  }
}