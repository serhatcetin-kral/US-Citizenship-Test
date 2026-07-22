import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 30),
            CircleAvatar(
              radius: 48,
              backgroundColor:
              Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.account_balance,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'US Citizenship Test',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Version 1.0.0',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(
              'Prepare for the United States naturalization interview '
                  'with official-style civics questions, flash cards, '
                  'practice tests, favorites, and progress tracking.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Important Notice'),
                subtitle: const Text(
                  'This app is not affiliated with or endorsed by USCIS '
                      'or the United States government.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}