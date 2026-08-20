import '../models/question.dart';

import 'current_officials_service.dart';
import 'representative_service.dart';
import 'state_official_service.dart';

class QuestionAnswerService {
  // ==========================================
  // GET FINAL ANSWERS FOR A QUESTION
  // ==========================================

  static Future<List<String>> getAnswers(
      Question question,
      ) async {
    // ------------------------------------------
    // 1. NORMAL STATIC QUESTION
    // ------------------------------------------

    if (question.stateKey == null ||
        question.stateKey!.trim().isEmpty) {
      return question.answers;
    }

    final key = question.stateKey!;

    // ------------------------------------------
    // 2. STATE / LOCAL QUESTIONS
    // ------------------------------------------

    if (_isStateKey(key)) {
      final answers =
      await StateOfficialService.getAnswersByKey(
        key,
      );

      if (answers.isNotEmpty) {
        return answers;
      }

      return question.answers;
    }

    // ------------------------------------------
    // 3. CURRENT NATIONAL OFFICIALS
    // ------------------------------------------

    if (_isNationalOfficialKey(key)) {
      final answer =
      await CurrentOfficialsService.getAnswerByKey(
        key,
      );

      if (answer != null &&
          answer.trim().isNotEmpty) {
        return [answer];
      }

      return question.answers;
    }

    // ------------------------------------------
    // 4. U.S. REPRESENTATIVE
    // ------------------------------------------

    if (key == 'representative') {
      final representative =
      await RepresentativeService
          .getRepresentative();

      if (representative != null &&
          representative.trim().isNotEmpty) {
        return [representative];
      }

      return question.answers;
    }

    // ------------------------------------------
    // FALLBACK
    // ------------------------------------------

    return question.answers;
  }

  // ==========================================
  // CHECK IF QUESTION HAS DYNAMIC ANSWER
  // ==========================================

  static bool hasDynamicAnswer(
      Question question,
      ) {
    final key = question.stateKey;

    if (key == null || key.isEmpty) {
      return false;
    }

    return _isStateKey(key) ||
        _isNationalOfficialKey(key) ||
        key == 'representative';
  }

  // ==========================================
  // CHECK IF DISTRICT IS REQUIRED
  // ==========================================

  static bool requiresCongressionalDistrict(
      Question question,
      ) {
    return question.stateKey ==
        'representative';
  }

  // ==========================================
  // STATE / LOCAL KEYS
  // ==========================================

  static bool _isStateKey(
      String key,
      ) {
    return key == 'governor' ||
        key == 'senators' ||
        key == 'capital';
  }

  // ==========================================
  // NATIONAL CURRENT OFFICIAL KEYS
  // ==========================================

  static bool _isNationalOfficialKey(
      String key,
      ) {
    return key == 'president' ||
        key == 'vicePresident' ||
        key == 'speaker' ||
        key == 'chiefJustice';
  }
}