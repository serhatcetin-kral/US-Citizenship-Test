import 'package:flutter/material.dart';

import '../widgets/banner_ad_widget.dart';
import 'practice/practice_quiz_screen.dart';

class PracticeTestScreen extends StatelessWidget {
  const PracticeTestScreen({super.key});

  void _openPracticeTest(
      BuildContext context,
      int totalQuestions,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeQuizScreen(
          totalQuestions: totalQuestions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Practice Test',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  20,
                ),
                children: [
                  // ==================================
                  // HEADER
                  // ==================================

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0D47A1),
                          Color(0xFF1976D2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1565C0)
                              .withOpacity(0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                            ),
                          ),
                          child: const Icon(
                            Icons.fact_check_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),

                        const SizedBox(width: 17),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Choose Your Challenge',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              SizedBox(height: 6),

                              Text(
                                'Select a test based on how much time you have.',
                                style: TextStyle(
                                  color: Color(0xFFE5F0FF),
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Practice Modes',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF172B4D),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================
                  // QUICK
                  // ==================================

                  _testCard(
                    icon: Icons.bolt_rounded,
                    title: 'Quick Test',
                    questions: 10,
                    description:
                    'A fast practice session for a quick review.',
                    accentColor:
                    const Color(0xFF1565C0),
                    backgroundColor:
                    const Color(0xFFEAF3FF),
                    onTap: () {
                      _openPracticeTest(
                        context,
                        10,
                      );
                    },
                  ),

                  const SizedBox(height: 13),

                  // ==================================
                  // STANDARD
                  // ==================================

                  _testCard(
                    icon: Icons.school_rounded,
                    title: 'Standard Test',
                    questions: 20,
                    description:
                    'A balanced practice session for regular study.',
                    accentColor:
                    const Color(0xFF6A35C9),
                    backgroundColor:
                    const Color(0xFFF3EDFF),
                    onTap: () {
                      _openPracticeTest(
                        context,
                        20,
                      );
                    },
                  ),

                  const SizedBox(height: 13),

                  // ==================================
                  // CHALLENGE
                  // ==================================

                  _testCard(
                    icon: Icons.local_fire_department_rounded,
                    title: 'Challenge Test',
                    questions: 50,
                    description:
                    'A longer test to challenge your knowledge.',
                    accentColor:
                    const Color(0xFFE97818),
                    backgroundColor:
                    const Color(0xFFFFF1E6),
                    onTap: () {
                      _openPracticeTest(
                        context,
                        50,
                      );
                    },
                  ),

                  const SizedBox(height: 13),

                  // ==================================
                  // FULL TEST
                  // ==================================

                  _testCard(
                    icon: Icons.emoji_events_rounded,
                    title: 'Full USCIS Test',
                    questions: 128,
                    description:
                    'Practice with the complete set of civics questions.',
                    accentColor:
                    const Color(0xFF15945A),
                    backgroundColor:
                    const Color(0xFFE9F8EF),
                    onTap: () {
                      _openPracticeTest(
                        context,
                        128,
                      );
                    },
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),

            // ==================================
            // BANNER AD
            // ==================================

            const Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                4,
                12,
                8,
              ),
              child: BannerAdWidget(),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PRACTICE MODE CARD
  // ==========================================

  Widget _testCard({
    required IconData icon,
    required String title,
    required int questions,
    required String description,
    required Color accentColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accentColor.withOpacity(0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ICON

                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: accentColor,
                  ),
                ),

                const SizedBox(width: 15),

                // TEXT

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.11),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$questions Questions',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: Color(0xFF626B78),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // ARROW

                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: accentColor,
                    size: 25,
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