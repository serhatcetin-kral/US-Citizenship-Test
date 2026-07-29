import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_store_service.dart';

class AppPromptService {
  static const String _launchCountKey = 'app_launch_count';
  static const String _reviewRequestedKey =
      'automatic_review_requested';

  static const String _completedTestsKey =
      'completed_practice_tests';
  static const String _shareCompletedKey =
      'automatic_share_completed';
  static const String _lastSharePromptKey =
      'last_share_prompt_date';

  static const int _reviewLaunchTarget = 5;
  static const int _shareTestTarget = 10;
  static const int _shareDelayDays = 14;

  /// Checks whether the automatic rating prompt should appear.
  static Future<void> checkReviewPrompt() async {
    final preferences =
    await SharedPreferences.getInstance();

    final alreadyRequested =
        preferences.getBool(_reviewRequestedKey) ?? false;

    if (alreadyRequested) {
      return;
    }

    final launchCount =
        (preferences.getInt(_launchCountKey) ?? 0) + 1;

    await preferences.setInt(
      _launchCountKey,
      launchCount,
    );

    if (launchCount < _reviewLaunchTarget) {
      return;
    }

    await preferences.setBool(
      _reviewRequestedKey,
      true,
    );

    await AppStoreService.requestReview();
  }

  /// Records a completed practice test and checks whether
  /// the Share App dialog should appear.
  static Future<void> recordCompletedPracticeTest(
      BuildContext context,
      ) async {
    final preferences =
    await SharedPreferences.getInstance();

    final shareCompleted =
        preferences.getBool(_shareCompletedKey) ?? false;

    if (shareCompleted) {
      return;
    }

    final completedTests =
        (preferences.getInt(_completedTestsKey) ?? 0) + 1;

    await preferences.setInt(
      _completedTestsKey,
      completedTests,
    );

    if (completedTests < _shareTestTarget) {
      return;
    }

    final lastPromptText =
    preferences.getString(_lastSharePromptKey);

    if (lastPromptText != null) {
      final lastPromptDate =
      DateTime.tryParse(lastPromptText);

      if (lastPromptDate != null) {
        final nextAllowedDate = lastPromptDate.add(
          const Duration(days: _shareDelayDays),
        );

        if (DateTime.now().isBefore(nextAllowedDate)) {
          return;
        }
      }
    }

    if (!context.mounted) {
      return;
    }

    await _showShareDialog(
      context,
      preferences,
    );
  }

  static Future<void> _showShareDialog(
      BuildContext context,
      SharedPreferences preferences,
      ) async {
    await preferences.setString(
      _lastSharePromptKey,
      DateTime.now().toIso8601String(),
    );

    if (!context.mounted) {
      return;
    }

    final shouldShare = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Enjoying the app?'),
          content: const Text(
            'Share US Citizenship Prep Master with '
                'friends or family who are preparing for '
                'the citizenship test.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Maybe Later'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share App'),
            ),
          ],
        );
      },
    );

    if (shouldShare != true) {
      return;
    }

    await AppStoreService.shareApp();

    await preferences.setBool(
      _shareCompletedKey,
      true,
    );
  }
}