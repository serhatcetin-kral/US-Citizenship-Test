class PracticeAnswer {
  final int questionId;
  final int uscisNumber;
  final String question;
  final List<String> correctAnswers;
  final List<String> selectedAnswers;
  final bool isCorrect;
  final int timeInSeconds;

  const PracticeAnswer({
    required this.questionId,
    required this.uscisNumber,
    required this.question,
    required this.correctAnswers,
    required this.selectedAnswers,
    required this.isCorrect,
    required this.timeInSeconds,
  });
}