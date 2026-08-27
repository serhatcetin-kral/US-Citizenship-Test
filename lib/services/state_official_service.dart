import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StateOfficialService {
  static const String _stateOfficialsPath =
      'assets/data/2025/state_officials.json';

  static const String _stateInfoPath =
      'assets/data/official/state.json';

  static const String _selectedStateKey =
      'selected_state';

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
  // LOAD STATE OFFICIALS
  // ==========================================

  static Future<List<Map<String, dynamic>>>
  _loadStateOfficials() async {
    final jsonString =
    await rootBundle.loadString(
      _stateOfficialsPath,
    );

    final decoded = json.decode(jsonString);

    if (decoded is! List) {
      throw const FormatException(
        'state_officials.json must contain a list.',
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
  // LOAD STATE INFO
  // ==========================================

  static Future<List<Map<String, dynamic>>>
  _loadStateInfo() async {
    final jsonString =
    await rootBundle.loadString(
      _stateInfoPath,
    );

    final decoded = json.decode(jsonString);

    if (decoded is! List) {
      throw const FormatException(
        'state.json must contain a list.',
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
  // FIND SELECTED STATE OFFICIAL RECORD
  // ==========================================

  static Future<Map<String, dynamic>?>
  _getSelectedStateOfficialRecord() async {
    final selectedState =
    await getSelectedState();

    if (selectedState == null) {
      return null;
    }

    final officials =
    await _loadStateOfficials();

    try {
      return officials.firstWhere(
            (state) =>
        state['name'] == selectedState,
      );
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // FIND SELECTED STATE INFO RECORD
  // ==========================================

  static Future<Map<String, dynamic>?>
  _getSelectedStateInfoRecord() async {
    final selectedState =
    await getSelectedState();

    if (selectedState == null) {
      return null;
    }

    final states =
    await _loadStateInfo();

    try {
      return states.firstWhere(
            (state) =>
        state['name'] == selectedState,
      );
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // GOVERNOR
  // ==========================================

  static Future<String?> getGovernor() async {
    final state =
    await _getSelectedStateOfficialRecord();

    if (state == null) {
      return null;
    }

    final governor = state['governor'];

    if (governor is String &&
        governor.trim().isNotEmpty) {
      return governor;
    }

    return null;
  }

  // ==========================================
  // SENATORS
  // ==========================================

  static Future<List<String>>
  getSenators() async {
    final state =
    await _getSelectedStateOfficialRecord();

    if (state == null) {
      return [];
    }

    final senators = state['senators'];

    if (senators is List) {
      return senators
          .whereType<String>()
          .where(
            (name) =>
        name.trim().isNotEmpty,
      )
          .toList();
    }

    return [];
  }

  // ==========================================
  // CAPITAL
  // ==========================================

  static Future<String?> getCapital() async {
    final state =
    await _getSelectedStateInfoRecord();

    if (state == null) {
      return null;
    }

    final capital = state['capital'];

    if (capital is String &&
        capital.trim().isNotEmpty) {
      return capital;
    }

    return null;
  }

  // ==========================================
  // GENERIC ANSWER BY KEY
  // ==========================================

  static Future<List<String>>
  getAnswersByKey(
      String key,
      ) async {
    switch (key) {
      case 'governor':
        final governor =
        await getGovernor();

        return governor == null
            ? []
            : [governor];

      case 'senators':
        return getSenators();

      case 'capital':
        final capital =
        await getCapital();

        return capital == null
            ? []
            : [capital];

      default:
        return [];
    }
  }
}