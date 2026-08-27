import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RepresentativeService {
  static const String _representativesPath =
      'assets/data/2025/representatives.json';

  static const String _selectedStateKey =
      'selected_state';

  static const String _selectedDistrictKey =
      'selected_district';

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
      Map<String, dynamic>.from(
        item,
      ),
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

  static Future<int?> getSelectedDistrict() async {
    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getInt(
      _selectedDistrictKey,
    );
  }

  // ==========================================
  // SAVE SELECTED DISTRICT
  // ==========================================

  static Future<void> saveSelectedDistrict(
      int district,
      ) async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setInt(
      _selectedDistrictKey,
      district,
    );
  }

  // ==========================================
  // CLEAR SELECTED DISTRICT
  // ==========================================

  static Future<void> clearSelectedDistrict() async {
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

  static Future<List<int>>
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

    final List<int> result = [];

    for (final item in districts) {
      final district =
      Map<String, dynamic>.from(
        item,
      );

      final districtNumber =
      int.tryParse(
        district['district']
            .toString(),
      );

      if (districtNumber != null) {
        result.add(
          districtNumber,
        );
      }
    }

    return result;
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
      Map<String, dynamic>.from(
        item,
      );

      final districtNumber =
      int.tryParse(
        district['district']
            .toString(),
      );

      if (districtNumber ==
          selectedDistrict) {
        final representative =
        district['representative'];

        if (representative is String &&
            representative
                .trim()
                .isNotEmpty) {
          return representative.trim();
        }
      }
    }

    return null;
  }
}