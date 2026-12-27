import '../data/strengths_catalog.dart';
import '../models/strength.dart';
import '../models/quiz_result.dart';

/// Turns 1..5 quiz answers into normalized 0..100 strength scores and Top 5.
class ScoringService {
  static QuizResult scoreQuiz(
    Map<String, int> answers, {
    DateTime? now,
    int topCount = 5,
  }) {
    final Map<String, int> scores = <String, int>{};
    for (final Strength strength in kStrengths) {
      final int answer = (answers[strength.id] ?? 1).clamp(1, 5);
      scores[strength.id] = ((answer - 1) * 25).round();
    }

    final List<String> ranked = List<String>.from(kStrengths.map((Strength s) => s.id))
      ..sort((String a, String b) {
        final int byScore = scores[b]!.compareTo(scores[a]!);
        if (byScore != 0) return byScore;
        return kStrengths.indexWhere((Strength s) => s.id == a)
            .compareTo(kStrengths.indexWhere((Strength s) => s.id == b));
      });

    return QuizResult(
      takenAt: now ?? DateTime.now(),
      scores: scores,
      topStrengthIds: ranked.take(topCount).toList(),
    );
  }

  /// Ordered (strength, score) pairs for a result, highest first.
  static List<MapEntry<String, int>> rankedScores(QuizResult result) {
    final List<MapEntry<String, int>> entries = result.scores.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) => b.value.compareTo(a.value));
    return entries;
  }
}
