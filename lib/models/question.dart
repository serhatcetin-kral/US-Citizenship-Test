class Question {
  final int id;
  final int uscisNumber;
  final int category;
  final String question;
  final List<String> answers;
  final bool multipleAnswers;
  final bool stateSpecific;
  final String? stateKey;

  const Question({
    required this.id,
    required this.uscisNumber,
    required this.category,
    required this.question,
    required this.answers,
    required this.multipleAnswers,
    required this.stateSpecific,
    this.stateKey,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] ?? 0,
      uscisNumber: json['uscisNumber'] ?? 0,
      category: json['category'] ?? 0,
      question: json['question'] ?? '',
      answers: List<String>.from(json['answers'] ?? []),
      multipleAnswers: json['multipleAnswers'] ?? false,
      stateSpecific: json['stateSpecific'] ?? false,
      stateKey: json['stateKey'],
    );
  }
}