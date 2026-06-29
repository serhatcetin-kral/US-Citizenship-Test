class StateInfo {
  final String state;
  final String abbreviation;
  final String capital;
  final String governor;
  final List<String> senators;
  final String lastUpdated;

  StateInfo({
    required this.state,
    required this.abbreviation,
    required this.capital,
    required this.governor,
    required this.senators,
    required this.lastUpdated,
  });

  factory StateInfo.fromJson(Map<String, dynamic> json) {
    return StateInfo(
      state: json['state'] ?? '',
      abbreviation: json['abbreviation'] ?? '',
      capital: json['capital'] ?? '',
      governor: json['governor'] ?? '',
      senators: List<String>.from(json['senators'] ?? []),
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }
}