import '../models/question.dart';
import 'option_generator.dart';

class PracticeEngine {

  final List<Question> questions;

  int currentIndex = 0;

  int correct = 0;
  int incorrect = 0;

  PracticeEngine(this.questions);

  Question get currentQuestion =>
      questions[currentIndex];

  List<String> get currentOptions =>
      OptionGenerator.generateOptions(
        currentQuestion,
        questions,
      );

  bool checkAnswer(String answer) {

    final isCorrect =
    currentQuestion.answers.contains(answer);

    if (isCorrect) {
      correct++;
    } else {
      incorrect++;
    }

    return isCorrect;
  }

  bool nextQuestion() {

    if (currentIndex >= questions.length - 1) {
      return false;
    }

    currentIndex++;

    return true;
  }

}