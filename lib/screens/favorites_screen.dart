import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/favorites_service.dart';
import '../services/question_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'question_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _loading = true;

  List<Question> _favoriteQuestions = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favoriteIds =
    await FavoritesService.getFavoriteIds();

    final allQuestions =
    await QuestionService.loadQuestions();

    final favoriteQuestions = allQuestions
        .where(
          (question) => favoriteIds.contains(question.id),
    )
        .toList();

    if (!mounted) return;

    setState(() {
      _favoriteQuestions = favoriteQuestions;
      _loading = false;
    });
  }

  Future<void> _removeFavorite(
      Question question,
      ) async {
    await FavoritesService.removeFavorite(question.id);

    if (!mounted) return;

    setState(() {
      _favoriteQuestions.removeWhere(
            (item) => item.id == question.id,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Removed from favorites'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _clearAllFavorites() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear Favorites'),
          content: const Text(
            'Are you sure you want to remove all favorite questions?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) return;

    await FavoritesService.clearFavorites();

    if (!mounted) return;

    setState(() {
      _favoriteQuestions.clear();
    });
  }

  Future<void> _openQuestion(int index) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionDetailScreen(
          questions: _favoriteQuestions,
          initialIndex: index,
        ),
      ),
    );

    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Favorites (${_favoriteQuestions.length})',
        ),
        centerTitle: true,
        actions: [
          if (!_loading && _favoriteQuestions.isNotEmpty)
            IconButton(
              onPressed: _clearAllFavorites,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear Favorites',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : _favoriteQuestions.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadFavorites,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount:
                _favoriteQuestions.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final question =
                  _favoriteQuestions[index];

                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      onTap: () {
                        _openQuestion(index);
                      },
                      leading: CircleAvatar(
                        child: Text(
                          'Q${question.uscisNumber}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Text(
                        question.question,
                        maxLines: 3,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        question.answers.join(', '),
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          _removeFavorite(question);
                        },
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                        tooltip:
                        'Remove from favorites',
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 82,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
            ),
            const SizedBox(height: 20),
            Text(
              'No Favorite Questions',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the heart icon while studying to save difficult questions here.',
              textAlign: TextAlign.center,
              style:
              Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}