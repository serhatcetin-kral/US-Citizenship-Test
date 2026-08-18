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
      appBar: AppBar(
        title: const Text(
          'Practice Test',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Choose a test',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Select a practice mode based on how much time you have.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _testCard(
                    context: context,
                    icon: Icons.bolt_rounded,
                    title: 'Quick Test',
                    subtitle: '10 Questions',
                    description:
                    'A fast practice session for a quick review.',
                    onTap: () {
                      _openPracticeTest(context, 10);
                    },
                  ),

                  const SizedBox(height: 14),

                  _testCard(
                    context: context,
                    icon: Icons.school_rounded,
                    title: 'Standard Test',
                    subtitle: '20 Questions',
                    description:
                    'A balanced practice session for regular study.',
                    onTap: () {
                      _openPracticeTest(context, 20);
                    },
                  ),

                  const SizedBox(height: 14),

                  _testCard(
                    context: context,
                    icon: Icons.emoji_events_rounded,
                    title: 'Challenge Test',
                    subtitle: '50 Questions',
                    description:
                    'A longer test to challenge your knowledge.',
                    onTap: () {
                      _openPracticeTest(context, 50);
                    },
                  ),

                  const SizedBox(height: 14),

                  _testCard(
                    context: context,
                    icon: Icons.flag_rounded,
                    title: 'Full USCIS Test',
                    subtitle: '100 Questions',
                    description:
                    'Practice with the complete set of civics questions.',
                    onTap: () {
                      _openPracticeTest(context, 100);
                    },
                  ),
                ],
              ),
            ),

            const Center(
              child: BannerAdWidget(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _testCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required VoidCallback onTap,
  }) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  size: 31,
                  color: colorScheme.primary,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.chevron_right_rounded,
                size: 30,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}