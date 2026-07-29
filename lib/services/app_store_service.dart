import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppStoreService {
  AppStoreService._();

  static final InAppReview _inAppReview = InAppReview.instance;

  static const String _appleAppId = '6795189771';

  static const String _appStoreUrl =
      'https://apps.apple.com/app/id$_appleAppId';

  static const String _appStoreReviewUrl =
      'https://apps.apple.com/app/id$_appleAppId?action=write-review';

  /// Use for an occasional automatic review request.
  static Future<void> requestReview() async {
    try {
      final bool available = await _inAppReview.isAvailable();

      if (available) {
        await _inAppReview.requestReview();
      } else {
        await openReviewPage();
      }
    } catch (error) {
      debugPrint('Review request error: $error');
      await openReviewPage();
    }
  }

  /// Use for the permanent "Rate App" button in Settings.
  static Future<void> openReviewPage() async {
    try {
      final Uri url = Uri.parse(_appStoreReviewUrl);

      final bool opened = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        debugPrint('Could not open App Store review page.');
      }
    } catch (error) {
      debugPrint('App Store review page error: $error');
    }
  }

  /// Use for the permanent "Share App" button.
  static Future<void> shareApp() async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'US Citizenship Prep Master',
          text: '''
Prepare for the U.S. citizenship test with official civics questions, flashcards, practice tests, favorites, and progress statistics.

Download US Citizenship Prep Master:
$_appStoreUrl
''',
        ),
      );
    } catch (error) {
      debugPrint('Share app error: $error');
    }
  }
}