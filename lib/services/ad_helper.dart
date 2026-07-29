import 'dart:io';

class AdHelper {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Test for now
    }

    if (Platform.isIOS) {
      return 'ca-app-pub-6282915034498194/4362285949'; // Real iOS Banner
    }

    throw UnsupportedError('Unsupported platform');
  }
}