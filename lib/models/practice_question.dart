class PracticeQuestion {
  final int id;
  final int category;
  final String question;
  final List<String> options;
  final List<String> answers;

  const PracticeQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.answers,
  });

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) {
    return PracticeQuestion(
      id: json['id'],
      category: json['category'],
      question: json['question'],
      options: List<String>.from(json['options']),
      answers: List<String>.from(json['answers']),
    );
  }
}