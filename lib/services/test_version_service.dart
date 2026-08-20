import 'package:shared_preferences/shared_preferences.dart';

class TestVersionService {
  static const String version2008 = '2008';
  static const String version2025 = '2025';

  static const String _testVersionKey =
      'selected_civics_test_version';

  static Future<String> getSelectedVersion() async {
    final prefs =
    await SharedPreferences.getInstance();
    return prefs.getString(_testVersionKey) ??
        version2008;
  }

  static Future<void> setSelectedVersion(
      String version,
      ) async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      _testVersionKey,
      version,
    );
  }

  static Future<bool> is2025Test() async {
    final version =
    await getSelectedVersion();

    return version == version2025;
  }

  static Future<bool> is2008Test() async {
    final version =
    await getSelectedVersion();

    return version == version2008;
  }

  static Future<void> reset() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.remove(
      _testVersionKey,
    );
  }
}