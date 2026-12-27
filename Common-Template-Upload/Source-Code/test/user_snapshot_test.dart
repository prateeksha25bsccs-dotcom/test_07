import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:strengthspotter/models/quiz_result.dart';
import 'package:strengthspotter/models/strength_log.dart';
import 'package:strengthspotter/models/user_account.dart';
import 'package:strengthspotter/models/user_snapshot.dart';
import 'package:strengthspotter/models/weekly_reflection.dart';
import 'package:strengthspotter/services/scoring_service.dart';

void main() {
  test('UserAccount and UserSnapshot survive JSON round-trip', () {
    final UserAccount account = UserAccount.create(
      name: 'Grace Hopper',
      email: 'grace@example.com',
      password: 'compiler',
    );
    final UserAccount decodedAccount =
        UserAccount.fromJson(jsonDecode(jsonEncode(account.toJson())) as Map<String, dynamic>);
    expect(decodedAccount.email, account.email);
    expect(decodedAccount.verifyPassword('compiler'), isTrue);

    final UserSnapshot snapshot = UserSnapshot(
      accountId: account.id,
      quizResults: <QuizResult>[
        ScoringService.scoreQuiz(<String, int>{'gratitude': 5}, now: DateTime(2026, 12, 23)),
      ],
      logs: <StrengthLog>[
        StrengthLog(
          id: 'l1',
          date: '2026-12-23',
          strengthId: 'gratitude',
          context: LogContext.work,
          activityTitle: 'Thank a teammate',
        ),
      ],
      reflections: <WeeklyReflection>[
        WeeklyReflection(
          weekStart: '2026-12-21',
          wins: 'Used hope',
          challenge: 'Distractions',
          mood: 4,
          note: 'Good week',
          createdAt: DateTime(2026, 12, 23),
        ),
      ],
      completedActivityIds: <String>['work_gratitude'],
      themeMode: 'dark',
    );
    final UserSnapshot decoded =
        UserSnapshot.fromJson(jsonDecode(jsonEncode(snapshot.toJson())) as Map<String, dynamic>);
    expect(decoded.accountId, account.id);
    expect(decoded.latestQuiz?.topStrengthIds.first, 'gratitude');
    expect(decoded.logs.first.context, LogContext.work);
    expect(decoded.reflections.first.mood, 4);
    expect(decoded.completedActivityIds, <String>['work_gratitude']);
    expect(decoded.themeMode, 'dark');
  });
}
