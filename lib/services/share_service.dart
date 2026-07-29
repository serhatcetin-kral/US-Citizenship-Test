import 'package:share_plus/share_plus.dart';

class ShareService {
  static Future<void> shareApp() async {
    SharePlus.instance.share(
      ShareParams(
        text:
        'Prepare for the US Citizenship Test with study questions, flashcards and practice exams!\n\nDownload the app today!',
      ),
    );
  }
}