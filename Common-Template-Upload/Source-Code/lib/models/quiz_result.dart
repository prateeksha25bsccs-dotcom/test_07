/// Snapshot of one completed strengths quiz.
class QuizResult {
  final DateTime takenAt;
  final Map<String, int> scores; // strengthId -> normalized 0..100
  final List<String> topStrengthIds;

  const QuizResult({
    required this.takenAt,
    required this.scores,
    required this.topStrengthIds,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'takenAt': takenAt.toIso8601String(),
        'scores': scores,
        'topStrengthIds': topStrengthIds,
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        takenAt: DateTime.parse(json['takenAt'] as String),
        scores: (json['scores'] as Map<String, dynamic>).map(
          (String key, dynamic value) => MapEntry<String, int>(key, (value as num).toInt()),
        ),
        topStrengthIds: List<String>.from(json['topStrengthIds'] as List<dynamic>),
      );
}
