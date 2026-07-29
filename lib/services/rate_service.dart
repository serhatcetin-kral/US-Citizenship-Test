import 'package:in_app_review/in_app_review.dart';

class RateService {
  static final InAppReview _review = InAppReview.instance;

  static Future<void> rateApp() async {
    if (await _review.isAvailable()) {
      _review.requestReview();
    }
  }
}