import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/favorites_service.dart';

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

  bool _showAnswer = false;
  bool _isFavorite = false;
  bool _loadingFavorite = true;

  Question get _currentQuestion =>
      widget.questions[_currentIndex];

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;
    _loadFavoriteStatus();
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

  void _nextQuestion() {
    if (_currentIndex >= widget.questions.length - 1) {
      return;
    }

    setState(() {
      _currentIndex++;
      _showAnswer = false;
      _loadingFavorite = true;
    });

    _loadFavoriteStatus();
  }

  void _previousQuestion() {
    if (_currentIndex <= 0) {
      return;
    }

    setState(() {
      _currentIndex--;
      _showAnswer = false;
      _loadingFavorite = true;
    });

    _loadFavoriteStatus();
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
      body: Column(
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
                                        (answer) => Padding(
                                      padding:
                                      const EdgeInsets
                                          .only(
                                        bottom: 8,
                                      ),
                                      child: Text(
                                        answer,
                                        textAlign:
                                        TextAlign.center,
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
                ],
              ),
            ),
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
    );
  }
}