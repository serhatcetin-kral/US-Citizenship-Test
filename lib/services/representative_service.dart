import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RepresentativeService {
  static const String _representativesPath =
      'assets/data/2025/representatives.json';

  static const String _selectedStateKey =
      'selected_state';

  static const String _selectedDistrictKey =
      'selected_congressional_district';

  // ==========================================
  // LOAD REPRESENTATIVES DATA
  // ==========================================

  static Future<List<Map<String, dynamic>>>
  _loadRepresentatives() async {
    final jsonString =
    await rootBundle.loadString(
      _representativesPath,
    );

    final decoded =
    json.decode(jsonString);

    if (decoded is! List) {
      throw const FormatException(
        'representatives.json must contain a list.',
      );
    }

    return decoded
        .map(
          (item) =>
      Map<String, dynamic>.from(item),
    )
        .toList();
  }

  // ==========================================
  // GET SELECTED STATE
  // ==========================================

  static Future<String?> getSelectedState() async {
    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString(
      _selectedStateKey,
    );
  }

  // ==========================================
  // GET SELECTED DISTRICT
  // ==========================================

  static Future<String?>
  getSelectedDistrict() async {
    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString(
      _selectedDistrictKey,
    );
  }

  // ==========================================
  // SAVE SELECTED DISTRICT
  // ==========================================

  static Future<void> saveSelectedDistrict(
      String district,
      ) async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      _selectedDistrictKey,
      district,
    );
  }

  // ==========================================
  // CLEAR DISTRICT
  // Useful when user changes state
  // ==========================================

  static Future<void>
  clearSelectedDistrict() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.remove(
      _selectedDistrictKey,
    );
  }

  // ==========================================
  // GET STATE REPRESENTATIVE RECORD
  // ==========================================

  static Future<Map<String, dynamic>?>
  _getStateRecord() async {
    final selectedState =
    await getSelectedState();

    if (selectedState == null) {
      return null;
    }

    final data =
    await _loadRepresentatives();

    try {
      return data.firstWhere(
            (state) =>
        state['name'] == selectedState,
      );
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // GET AVAILABLE DISTRICTS
  // ==========================================

  static Future<List<String>>
  getAvailableDistricts() async {
    final state =
    await _getStateRecord();

    if (state == null) {
      return [];
    }

    final districts =
    state['districts'];

    if (districts is! List) {
      return [];
    }

    return districts.map((item) {
      final district =
      Map<String, dynamic>.from(item);

      return district['district']
          .toString();
    }).toList();
  }

  // ==========================================
  // GET REPRESENTATIVE
  // ==========================================

  static Future<String?>
  getRepresentative() async {
    final state =
    await _getStateRecord();

    final selectedDistrict =
    await getSelectedDistrict();

    if (state == null ||
        selectedDistrict == null) {
      return null;
    }

    final districts =
    state['districts'];

    if (districts is! List) {
      return null;
    }

    for (final item in districts) {
      final district =
      Map<String, dynamic>.from(item);

      if (district['district'].toString() ==
          selectedDistrict) {
        final representative =
        district['representative'];

        if (representative is String &&
            representative
                .trim()
                .isNotEmpty) {
          return representative;
        }
      }
    }

    return null;
  }
}