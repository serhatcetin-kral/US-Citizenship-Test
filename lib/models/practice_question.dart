class PracticeQuestion {
  final int id;
  final int uscisNumber;
  final int category;
  final String question;
  final List<String> options;
  final List<String> correctAnswers;
  final bool multipleAnswers;
  final String explanation;

  const PracticeQuestion({
    required this.id,
    required this.uscisNumber,
    required this.category,
    required this.question,
    required this.options,
    required this.correctAnswers,
    required this.multipleAnswers,
    required this.explanation,
  });

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) {
    return PracticeQuestion(
      id: json['id'],
      uscisNumber: json['uscisNumber'],
      category: json['category'] ?? 0,
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswers: List<String>.from(json['correctAnswers']),
      multipleAnswers: json['multipleAnswers'] ?? false,
      explanation: json['explanation'] ?? '',
    );
  }
}