import '../models/question.dart';

class OptionGenerator {
  static List<String> generateOptions(
      Question currentQuestion,
      List<Question> allQuestions,
      ) {
    final Set<String> options = {};

    // First official answer
    if (currentQuestion.answers.isNotEmpty) {
      options.add(currentQuestion.answers.first);
    }

    final List<String> wrongAnswers = [];

    for (final question in allQuestions) {
      if (question.id == currentQuestion.id) continue;

      if (question.answers.isEmpty) continue;

      wrongAnswers.add(question.answers.first);
    }

    wrongAnswers.shuffle();

    while (options.length < 4 && wrongAnswers.isNotEmpty) {
      options.add(wrongAnswers.removeAt(0));
    }

    final result = options.toList();
    result.shuffle();

    return result;
  }
}