import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/question.dart';
import '../services/favorites_service.dart';
import '../services/question_answer_service.dart';
import '../services/speech_settings_service.dart';
import '../services/study_progress_service.dart';
import '../widgets/banner_ad_widget.dart';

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
  final ScrollController _scrollController =
  ScrollController();
  bool _showAnswer = false;

  bool _isFavorite = false;
  bool _loadingFavorite = true;

  bool _isSpeaking = false;

  // ==========================================
  // RESOLVED ANSWERS
  // ==========================================

  List<String> _resolvedAnswers = [];

  bool _loadingAnswers = true;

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

    _loadResolvedAnswers();
  }

  // ==========================================
  // LOAD FINAL ANSWERS
  // ==========================================

  Future<void> _loadResolvedAnswers() async {
    if (mounted) {
      setState(() {
        _loadingAnswers = true;
      });
    }

    try {
      final answers =
      await QuestionAnswerService.getAnswers(
        _currentQuestion,
      );

      if (!mounted) return;

      setState(() {
        _resolvedAnswers = answers;
        _loadingAnswers = false;
      });
    } catch (error) {
      debugPrint(
        'Question answer loading error: $error',
      );

      if (!mounted) return;

      setState(() {
        // Fall back to static answers if
        // dynamic data cannot be loaded.
        _resolvedAnswers =
            _currentQuestion.answers;

        _loadingAnswers = false;
      });
    }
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

    await _flutterTts.setSpeechRate(
      speechRate,
    );

    await _flutterTts.setPitch(
      speechPitch,
    );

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

    String textToSpeak =
        question.question;

    if (_showAnswer &&
        _resolvedAnswers.isNotEmpty) {
      textToSpeak +=
      '. Answer. ${_resolvedAnswers.join('. ')}';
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
  // FAVORITES
  // ==========================================

  Future<void> _loadFavoriteStatus() async {
    final isFavorite =
    await FavoritesService.isFavorite(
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

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          newStatus
              ? 'Added to favorites'
              : 'Removed from favorites',
        ),
        duration:
        const Duration(seconds: 1),
      ),
    );
  }

  // ==========================================
  // NEXT QUESTION
  // ==========================================

  Future<void> _nextQuestion() async {
    if (_currentIndex >=
        widget.questions.length - 1) {
      return;
    }

    await _stopSpeech();

    if (!mounted) return;

    setState(() {
      _currentIndex++;

      _showAnswer = false;

      _loadingFavorite = true;

      _loadingAnswers = true;

      _resolvedAnswers = [];
    });

    await StudyProgressService
        .markQuestionStudied(
      _currentQuestion.id,
    );

    await Future.wait([
      _loadFavoriteStatus(),
      _loadResolvedAnswers(),
    ]);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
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

      _showAnswer = false;

      _loadingFavorite = true;

      _loadingAnswers = true;

      _resolvedAnswers = [];
    });

    await StudyProgressService
        .markQuestionStudied(
      _currentQuestion.id,
    );

    await Future.wait([
      _loadFavoriteStatus(),
      _loadResolvedAnswers(),
    ]);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================
  // MISSING DYNAMIC ANSWER MESSAGE
  // ==========================================

  String _missingAnswerMessage(
      Question question,
      ) {
    if (question.stateKey ==
        'representative') {
      return 'Select your congressional district to see your current U.S. representative.';
    }

    if (question.stateKey ==
        'governor' ||
        question.stateKey ==
            'senators' ||
        question.stateKey ==
            'capital') {
      return 'Current answer is not available for your selected state.';
    }

    if (question.stateKey != null) {
      return 'Current official information is not available.';
    }

    return 'Answer not available.';
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;

    final progress =
        (_currentIndex + 1) /
            widget.questions.length;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Study',
          style: TextStyle(
            fontWeight:
            FontWeight.w800,
          ),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            onPressed:
            _loadingFavorite
                ? null
                : _toggleFavorite,
            tooltip: _isFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons
                  .favorite_border_rounded,
              color: _isFavorite
                  ? const Color(
                0xFFE5394F,
              )
                  : null,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
              SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  32,
                ),
                child: Column(
                  children: [
                    // =========================
                    // PROGRESS
                    // =========================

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
                              0xFFEAF3FF,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              30,
                            ),
                          ),
                          child: Text(
                            'Question ${_currentIndex + 1} of ${widget.questions.length}',
                            style:
                            const TextStyle(
                              fontSize: 13,
                              fontWeight:
                              FontWeight
                                  .w700,
                              color: Color(
                                0xFF1565C0,
                              ),
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          '${(progress * 100).round()}%',
                          style:
                          const TextStyle(
                            fontSize: 14,
                            fontWeight:
                            FontWeight
                                .w800,
                            color: Color(
                              0xFF1565C0,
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
                          0xFFE2E8F0,
                        ),
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Color(
                            0xFF1565C0,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    // =========================
                    // QUESTION CARD
                    // =========================

                    Material(
                      color:
                      Colors.transparent,
                      child: InkWell(
                        borderRadius:
                        BorderRadius
                            .circular(
                          26,
                        ),
                        onTap: () async {
                          await _stopSpeech();

                          if (!mounted) return;

                          final bool willShowAnswer =
                          !_showAnswer;

                          setState(() {
                            _showAnswer = willShowAnswer;
                          });

                          if (willShowAnswer) {
                            await Future<void>.delayed(
                              const Duration(milliseconds: 300),
                            );

                            if (!mounted ||
                                !_scrollController.hasClients) {
                              return;
                            }

                            await _scrollController.animateTo(
                              _scrollController
                                  .position
                                  .maxScrollExtent,
                              duration:
                              const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                        child:
                        AnimatedContainer(
                          duration:
                          const Duration(
                            milliseconds: 250,
                          ),
                          width:
                          double.infinity,
                          padding:
                          const EdgeInsets
                              .all(
                            22,
                          ),
                          decoration:
                          BoxDecoration(
                            color:
                            _showAnswer
                                ? const Color(
                              0xFFF1F8FF,
                            )
                                : Colors
                                .white,
                            borderRadius:
                            BorderRadius
                                .circular(
                              26,
                            ),
                            border:
                            Border.all(
                              color:
                              _showAnswer
                                  ? const Color(
                                0xFF8BBCEB,
                              )
                                  : const Color(
                                0xFFE3E8EF,
                              ),
                              width:
                              _showAnswer
                                  ? 1.5
                                  : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors
                                    .black
                                    .withOpacity(
                                  0.045,
                                ),
                                blurRadius:
                                16,
                                offset:
                                const Offset(
                                  0,
                                  6,
                                ),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration:
                                const BoxDecoration(
                                  color:
                                  Color(
                                    0xFFEAF3FF,
                                  ),
                                  shape:
                                  BoxShape
                                      .circle,
                                ),
                                child:
                                const Icon(
                                  Icons
                                      .menu_book_rounded,
                                  color:
                                  Color(
                                    0xFF1565C0,
                                  ),
                                  size: 27,
                                ),
                              ),

                              const SizedBox(
                                height: 16,
                              ),

                              const Text(
                                'CIVICS QUESTION',
                                style:
                                TextStyle(
                                  fontSize:
                                  12,
                                  letterSpacing:
                                  1.1,
                                  fontWeight:
                                  FontWeight
                                      .w800,
                                  color:
                                  Color(
                                    0xFF1565C0,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Text(
                                question
                                    .question,
                                textAlign:
                                TextAlign
                                    .center,
                                style:
                                const TextStyle(
                                  fontSize:
                                  22,
                                  height: 1.35,
                                  fontWeight:
                                  FontWeight
                                      .w800,
                                  color:
                                  Color(
                                    0xFF172B4D,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 20,
                              ),

                              AnimatedSwitcher(
                                duration:
                                const Duration(
                                  milliseconds:
                                  250,
                                ),
                                child:
                                _showAnswer
                                    ? _buildAnswerArea(
                                  question,
                                )
                                    : _buildRevealButton(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    // =========================
                    // LISTEN
                    // =========================

                    SizedBox(
                      width:
                      double.infinity,
                      height: 54,
                      child:
                      FilledButton
                          .tonalIcon(
                        onPressed:
                        _toggleSpeech,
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
                              : _showAnswer
                              ? 'Listen to Question & Answer'
                              : 'Listen to Question',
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
                            0xFFEAF3FF,
                          ),
                          foregroundColor:
                          _isSpeaking
                              ? const Color(
                            0xFFE5394F,
                          )
                              : const Color(
                            0xFF1565C0,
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

            // =========================
            // BOTTOM
            // =========================

            Container(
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
              padding:
              const EdgeInsets
                  .fromLTRB(
                16,
                7,
                16,
                12,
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
                          _currentIndex ==
                              widget
                                  .questions
                                  .length -
                                  1
                              ? null
                              : _nextQuestion,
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
                              0xFF1565C0,
                            ),
                            foregroundColor:
                            Colors
                                .white,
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

  // ==========================================
  // ANSWER AREA
  // ==========================================

  Widget _buildAnswerArea(
      Question question,
      ) {
    if (_loadingAnswers) {
      return const Padding(
        key: ValueKey(
          'loading-answer',
        ),
        padding:
        EdgeInsets.symmetric(
          vertical: 24,
        ),
        child:
        CircularProgressIndicator(),
      );
    }

    return Column(
      key: const ValueKey(
        'answer',
      ),
      children: [
        Container(
          width: double.infinity,
          height: 1,
          color: const Color(
            0xFFD7E6F5,
          ),
        ),

        const SizedBox(height: 18),

        const Row(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons
                  .check_circle_rounded,
              color:
              Color(0xFF15945A),
              size: 24,
            ),

            SizedBox(width: 8),

            Text(
              'ANSWER',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1,
                fontWeight:
                FontWeight.w800,
                color:
                Color(0xFF15945A),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (_resolvedAnswers.isEmpty)
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.all(
              14,
            ),
            decoration:
            BoxDecoration(
              color:
              const Color(
                0xFFFFF7E6,
              ),
              borderRadius:
              BorderRadius.circular(
                16,
              ),
            ),
            child: Text(
              _missingAnswerMessage(
                question,
              ),
              textAlign:
              TextAlign.center,
              style:
              const TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight:
                FontWeight.w600,
                color:
                Color(
                  0xFF8A5A16,
                ),
              ),
            ),
          )
        else
          ..._resolvedAnswers.map(
                (answer) => Padding(
              padding:
              const EdgeInsets
                  .only(
                bottom: 9,
              ),
              child: Text(
                answer,
                textAlign:
                TextAlign.center,
                style:
                const TextStyle(
                  fontSize: 19,
                  height: 1.35,
                  fontWeight:
                  FontWeight.w700,
                  color:
                  Color(
                    0xFF117443,
                  ),
                ),
              ),
            ),
          ),

        const SizedBox(height: 6),

        const Text(
          'Tap card to hide answer',
          style: TextStyle(
            fontSize: 12,
            color:
            Color(0xFF8A94A3),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // REVEAL ANSWER BUTTON
  // ==========================================

  Widget _buildRevealButton() {
    return Container(
      key: const ValueKey(
        'instruction',
      ),
      padding:
      const EdgeInsets
          .symmetric(
        horizontal: 16,
        vertical: 11,
      ),
      decoration:
      BoxDecoration(
        color:
        const Color(
          0xFFFFF7E6,
        ),
        borderRadius:
        BorderRadius.circular(
          30,
        ),
      ),
      child: const Row(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          Icon(
            Icons
                .touch_app_rounded,
            size: 19,
            color:
            Color(0xFFB7791F),
          ),

          SizedBox(width: 7),

          Flexible(
            child: Text(
              'Tap to reveal answer',
              textAlign:
              TextAlign.center,
              style:
              TextStyle(
                fontSize: 13,
                fontWeight:
                FontWeight.w700,
                color:
                Color(
                  0xFF8A5A16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}