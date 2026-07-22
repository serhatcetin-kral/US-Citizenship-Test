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
        title: const Text('Practice Test'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _testCard(
                    icon: Icons.bolt,
                    title: 'Quick Test',
                    subtitle: '10 Questions',
                    onTap: () {
                      _openPracticeTest(context, 10);
                    },
                  ),
                  const SizedBox(height: 16),
                  _testCard(
                    icon: Icons.school,
                    title: 'Standard Test',
                    subtitle: '20 Questions',
                    onTap: () {
                      _openPracticeTest(context, 20);
                    },
                  ),
                  const SizedBox(height: 16),
                  _testCard(
                    icon: Icons.emoji_events,
                    title: 'Challenge Test',
                    subtitle: '50 Questions',
                    onTap: () {
                      _openPracticeTest(context, 50);
                    },
                  ),
                  const SizedBox(height: 16),
                  _testCard(
                    icon: Icons.flag,
                    title: 'Full USCIS Test',
                    subtitle: '100 Questions',
                    onTap: () {
                      _openPracticeTest(context, 100);
                    },
                  ),
                ],
              ),
            ),

            // Banner ad stays at the bottom of the screen.
            const Center(
              child: BannerAdWidget(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _testCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 22,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 42,
                color: Colors.blue,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}