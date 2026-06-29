class Question {
  final int id;
  final String category;
  final String question;
  final List<String> answers;
  final bool stateSpecific;
  final String? stateKey;

  Question({
    required this.id,
    required this.category,
    required this.question,
    required this.answers,
    this.stateSpecific = false,
    this.stateKey,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      category: json['category'] ?? '',
      question: json['question'] ?? '',
      answers: List<String>.from(json['answers'] ?? []),
      stateSpecific: json['stateSpecific'] ?? false,
      stateKey: json['stateKey'],
    );
  }
}