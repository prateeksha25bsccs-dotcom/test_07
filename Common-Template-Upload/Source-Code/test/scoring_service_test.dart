import 'package:flutter_test/flutter_test.dart';
import 'package:strengthspotter/data/quiz_questions.dart';
import 'package:strengthspotter/data/strengths_catalog.dart';
import 'package:strengthspotter/services/scoring_service.dart';

void main() {
  group('ScoringService', () {
    test('returns normalized scores for all 12 strengths and Top 5', () {
      final Map<String, int> answers = <String, int>{
        for (final question in kQuizQuestions) question.strengthId: 3,
      };
      final result = ScoringService.scoreQuiz(answers);
      expect(result.scores.length, kStrengths.length);
      expect(result.scores.values.every((int v) => v == 50), isTrue);
      expect(result.topStrengthIds.length, 5);
      expect(result.topStrengthIds.take(5).toList(),
          kStrengths.take(5).map((s) => s.id).toList());
    });

    test('ranks highest answers at the top', () {
      final Map<String, int> answers = <String, int>{
        for (final question in kQuizQuestions) question.strengthId: 1,
      };
      answers['kindness'] = 5;
      answers['curiosity'] = 4;
      answers['gratitude'] = 4;
      answers['hope'] = 3;
      answers['creativity'] = 3;

      final result = ScoringService.scoreQuiz(answers);
      expect(result.scores['kindness'], 100);
      expect(result.scores['curiosity'], 75);
      expect(result.topStrengthIds.first, 'kindness');
      expect(result.topStrengthIds, containsAll(<String>['curiosity', 'gratitude']));
      final ranked = ScoringService.rankedScores(result);
      expect(ranked.first.key, 'kindness');
      expect(ranked.first.value, 100);
    });
  });
}
