import 'package:flutter_test/flutter_test.dart';
import 'package:strengthspotter/models/strength_log.dart';
import 'package:strengthspotter/services/reflection_service.dart';

void main() {
  group('ReflectionService', () {
    final DateTime wednesday = DateTime(2026, 12, 23);

    test('weekStart returns Monday', () {
      expect(ReflectionService.weekStart(wednesday), DateTime(2026, 12, 21));
    });

    test('filters logs to the current week and tallies by strength', () {
      final List<StrengthLog> logs = <StrengthLog>[
        StrengthLog(
          id: '1',
          date: '2026-12-21',
          strengthId: 'kindness',
          context: LogContext.work,
          activityTitle: 'Thank a colleague',
        ),
        StrengthLog(
          id: '2',
          date: '2026-12-22',
          strengthId: 'kindness',
          context: LogContext.study,
          activityTitle: 'Encourage a peer',
        ),
        StrengthLog(
          id: '3',
          date: '2026-12-15',
          strengthId: 'creativity',
          context: LogContext.study,
          activityTitle: 'Old week',
        ),
      ];
      final weekLogs = ReflectionService.logsForWeek(logs, wednesday);
      expect(weekLogs.length, 2);
      final tally = ReflectionService.tallyByStrength(weekLogs);
      expect(tally.first.key, 'kindness');
      expect(tally.first.value, 2);
    });

    test('counts consecutive active days as streak', () {
      final List<StrengthLog> logs = <StrengthLog>[
        StrengthLog(
          id: '1',
          date: '2026-12-21',
          strengthId: 'hope',
          context: LogContext.study,
          activityTitle: 'A',
        ),
        StrengthLog(
          id: '2',
          date: '2026-12-22',
          strengthId: 'hope',
          context: LogContext.study,
          activityTitle: 'B',
        ),
        StrengthLog(
          id: '3',
          date: '2026-12-23',
          strengthId: 'hope',
          context: LogContext.work,
          activityTitle: 'C',
        ),
      ];
      expect(ReflectionService.streakDays(logs, wednesday), 3);
    });

    test('returns a daily prompt and quote', () {
      expect(ReflectionService.dailyPrompt('creativity', wednesday),
          contains('Creativity'));
      expect(ReflectionService.dailyQuote(wednesday), isNotEmpty);
    });
  });
}
