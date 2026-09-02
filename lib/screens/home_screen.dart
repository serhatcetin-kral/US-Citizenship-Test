import 'package:flutter/material.dart';

import '../services/statistics_service.dart';
import '../services/study_progress_service.dart';
import '../widgets/banner_ad_widget.dart';

import 'favorites_screen.dart';
import 'flash_card_category_screen.dart';
import 'practice_test_screen.dart';
import 'search_questions_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'study_screen.dart';
import 'test_guide_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _studiedQuestions = 0;
  int _testsTaken = 0;
  double _bestScore = 0;

  bool _loadingProgress = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final studiedQuestions =
    await StudyProgressService.getStudiedCount();

    final statistics =
    await StatisticsService.getStatistics();

    if (!mounted) return;

    setState(() {
      _studiedQuestions = studiedQuestions;
      _testsTaken = statistics['testsTaken'];
      _bestScore = statistics['bestScore'];

      _loadingProgress = false;
    });
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final studyProgress =
    (_studiedQuestions / 100).clamp(0.0, 1.0);

    final studyPercentage =
    (studyProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'US Citizenship Test',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProgress,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              16,
              12,
              16,
              16,
            ),
            children: [
              // =====================================
              // HERO IMAGE
              // =====================================

              ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Image.asset(
                  'assets/images/citizenship_home_header.png',
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 22),

              // =====================================
              // YOUR PROGRESS TITLE
              // =====================================

              const Text(
                'Your Progress',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 12),

              // =====================================
              // PROGRESS CARD
              // =====================================

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFE8EDF4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _loadingProgress
                    ? const SizedBox(
                  height: 110,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
                    : Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _ProgressStat(
                            icon:
                            Icons.auto_stories_rounded,
                            title: 'Studied',
                            value:
                            '$_studiedQuestions / 100',
                            color:
                            const Color(0xFF1565C0),
                          ),
                        ),

                        _progressDivider(),

                        Expanded(
                          child: _ProgressStat(
                            icon:
                            Icons.fact_check_rounded,
                            title: 'Tests',
                            value: '$_testsTaken',
                            color:
                            const Color(0xFF6A35C9),
                          ),
                        ),

                        _progressDivider(),

                        Expanded(
                          child: _ProgressStat(
                            icon:
                            Icons.emoji_events_rounded,
                            title: 'Best',
                            value:
                            '${_bestScore.toStringAsFixed(0)}%',
                            color:
                            const Color(0xFF15945A),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Row(
                      children: [
                        const Text(
                          'Study Progress',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF566273),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          '$studyPercentage%',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 9),

                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: studyProgress,
                        minHeight: 10,
                        backgroundColor:
                        const Color(0xFFE7EEF8),
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Color(0xFF1565C0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // =====================================
              // LEARN & PRACTICE TITLE
              // =====================================

              const Text(
                'Learn & Practice',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 14),

              // =====================================
              // FEATURE GRID
              // =====================================

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.0,
                children: [
                  _buildCard(
                    icon: Icons.auto_stories_rounded,
                    title: 'Study',
                    subtitle: 'Learn all questions',
                    page: const StudyScreen(),
                    accentColor:
                    const Color(0xFF1565C0),
                    backgroundColor:
                    const Color(0xFFEAF3FF),
                  ),

                  _buildCard(
                    icon: Icons.fact_check_rounded,
                    title: 'Practice Test',
                    subtitle: 'Test your knowledge',
                    page:
                    const PracticeTestScreen(),
                    accentColor:
                    const Color(0xFF6A35C9),
                    backgroundColor:
                    const Color(0xFFF3EDFF),
                  ),

                  _buildCard(
                    icon: Icons.style_rounded,
                    title: 'Flash Cards',
                    subtitle: 'Quick review',
                    page:
                    const FlashCardCategoryScreen(),
                    accentColor:
                    const Color(0xFFE97818),
                    backgroundColor:
                    const Color(0xFFFFF1E6),
                  ),

                  _buildCard(
                    icon:
                    Icons.manage_search_rounded,
                    title: 'Search',
                    subtitle: 'Find a question',
                    page:
                    const SearchQuestionsScreen(),
                    accentColor:
                    const Color(0xFF00838F),
                    backgroundColor:
                    const Color(0xFFE8F7F8),
                  ),

                  _buildCard(
                    icon:
                    Icons.favorite_rounded,
                    title: 'Favorites',
                    subtitle: 'Saved questions',
                    page:
                    const FavoritesScreen(),
                    accentColor:
                    const Color(0xFFE5394F),
                    backgroundColor:
                    const Color(0xFFFFECEF),
                  ),

                  _buildCard(
                    icon:
                    Icons.trending_up_rounded,
                    title: 'Statistics',
                    subtitle: 'Track progress',
                    page:
                    const StatisticsScreen(),
                    accentColor:
                    const Color(0xFF15945A),
                    backgroundColor:
                    const Color(0xFFE9F8EF),
                  ),

                  _buildCard(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    subtitle: 'Customize app',
                    page: const SettingsScreen(),
                    accentColor: const Color(0xFFB7791F),
                    backgroundColor: const Color(0xFFFFF7E6),
                  ),
                  _buildCard(
                    icon: Icons.school_rounded,
                    title: 'Test Guide',
                    subtitle: 'Know what to expect',
                    page: const TestGuideScreen(),
                    accentColor: const Color(0xFF8E5AA7),
                    backgroundColor: const Color(0xFFF6EDFA),
                  ),
                ],
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),

      // =====================================
      // BANNER AD
      // =====================================

      bottomNavigationBar: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            6,
            12,
            8,
          ),
          child: BannerAdWidget(),
        ),
      ),
    );
  }

  // =====================================
  // PROGRESS DIVIDER
  // =====================================

  Widget _progressDivider() {
    return Container(
      width: 1,
      height: 62,
      color: const Color(0xFFE6EAF0),
    );
  }

  // =====================================
  // FEATURE CARD
  // =====================================

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
    required Color accentColor,
    required Color backgroundColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accentColor.withOpacity(0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openPage(page),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 25,
                    color: accentColor,
                  ),
                ),

                Center(
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color:
                          accentColor.withOpacity(0.11),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 38,
                          color: accentColor,
                        ),
                      ),

                      const SizedBox(height: 13),

                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          color: Color(0xFF626B78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================
// PROGRESS STAT
// =====================================

class _ProgressStat extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _ProgressStat({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withOpacity(0.11),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 25,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF7A7F87),
          ),
        ),
      ],
    );
  }
}