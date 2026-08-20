class Question {
  final int id;
  final int uscisNumber;
  final int category;

  final String question;
  final List<String> answers;
  final List<String> options;

  final bool multipleAnswers;

  // Number of answers USCIS expects.
  // Normal questions default to 1.
  final int requiredAnswerCount;

  final bool stateSpecific;
  final String? stateKey;

  // Supports both test versions.
  final String testVersion;

  // Useful for 2025 organization.
  final String? subcategory;

  // Marks special 65/20 questions.
  final bool special65_20;

  const Question({
    required this.id,
    required this.uscisNumber,
    required this.category,
    required this.question,
    required this.answers,
    required this.options,
    required this.multipleAnswers,
    required this.requiredAnswerCount,
    required this.stateSpecific,
    this.stateKey,
    this.testVersion = '2008',
    this.subcategory,
    this.special65_20 = false,
  });

  factory Question.fromJson(
      Map<String, dynamic> json,
      ) {
    final bool multipleAnswers =
        json['multipleAnswers'] ?? false;

    return Question(
      id: json['id'] ?? 0,

      uscisNumber:
      json['uscisNumber'] ?? 0,

      category:
      json['category'] ?? 0,

      question:
      json['question'] ?? '',

      answers:
      List<String>.from(
        json['answers'] ?? [],
      ),

      options:
      List<String>.from(
        json['options'] ?? [],
      ),

      multipleAnswers:
      multipleAnswers,

      requiredAnswerCount:
      json['requiredAnswerCount'] ??
          1,

      stateSpecific:
      json['stateSpecific'] ??
          false,

      stateKey:
      json['stateKey'],

      testVersion:
      json['testVersion'] ??
          '2008',

      subcategory:
      json['subcategory'],

      special65_20:
      json['special65_20'] ??
          false,
    );
  }
}