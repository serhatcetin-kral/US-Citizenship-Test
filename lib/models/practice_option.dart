class PracticeOption {
  final List<String> options;

  const PracticeOption({
    required this.options,
  });

  factory PracticeOption.fromJson(Map<String, dynamic> json) {
    return PracticeOption(
      options: List<String>.from(json['options']),
    );
  }
}