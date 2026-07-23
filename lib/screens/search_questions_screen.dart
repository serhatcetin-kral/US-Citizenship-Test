import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'question_detail_screen.dart';

class SearchQuestionsScreen extends StatefulWidget {
  const SearchQuestionsScreen({super.key});

  @override
  State<SearchQuestionsScreen> createState() =>
      _SearchQuestionsScreenState();
}

class _SearchQuestionsScreenState
    extends State<SearchQuestionsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  List<Question> _allQuestions = [];
  List<Question> _filteredQuestions = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions = await QuestionService.loadQuestions();

      if (!mounted) return;

      setState(() {
        _allQuestions = questions;
        _filteredQuestions = questions;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Search questions error: $error');

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Questions could not be loaded.'),
        ),
      );
    }
  }

  void _searchQuestions(String value) {
    final query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredQuestions = _allQuestions;
        return;
      }

      _filteredQuestions = _allQuestions.where((question) {
        final questionText = question.question.toLowerCase();

        final answersText =
        question.answers.join(' ').toLowerCase();

        return questionText.contains(query) ||
            answersText.contains(query);
      }).toList();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchQuestions('');
    FocusScope.of(context).unfocus();
  }

  void _openQuestion(Question selectedQuestion) {
    final index = _allQuestions.indexWhere(
          (question) => question.id == selectedQuestion.id,
    );

    if (index == -1) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionDetailScreen(
          questions: _allQuestions,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Questions'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                12,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _searchQuestions,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText:
                  'Search questions or answers...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon:
                  _searchController.text.isEmpty
                      ? null
                      : IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.clear),
                  ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            if (!_loading)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_filteredQuestions.length} questions found',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            Expanded(
              child: _loading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : _filteredQuestions.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                padding:
                const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  16,
                ),
                itemCount:
                _filteredQuestions.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final question =
                  _filteredQuestions[index];

                  return _buildQuestionCard(
                    question,
                  );
                },
              ),
            ),

            const SizedBox(
              height: 50,
              child: BannerAdWidget(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(Question question) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openQuestion(question),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Q${question.uscisNumber}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context)
                        .colorScheme
                        .onPrimaryContainer,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.question,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      question.answers.join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.chevron_right,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 70,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No questions found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching with a different word.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}