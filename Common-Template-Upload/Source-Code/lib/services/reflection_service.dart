import '../data/daily_prompts.dart';
import '../models/strength_log.dart';

/// Weekly tallies, streaks and daily prompt selection.
class ReflectionService {
  static String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Monday of the ISO week containing [date].
  static DateTime weekStart(DateTime date) {
    final DateTime local = DateTime(date.year, date.month, date.day);
    return local.subtract(Duration(days: local.weekday - 1));
  }

  static bool isSameWeek(String isoDate, DateTime reference) {
    final DateTime? parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return false;
    final DateTime start = weekStart(reference);
    final DateTime end = start.add(const Duration(days: 7));
    return !parsed.isBefore(start) && parsed.isBefore(end);
  }

  static List<StrengthLog> logsForWeek(List<StrengthLog> logs, DateTime reference) =>
      logs.where((StrengthLog log) => isSameWeek(log.date, reference)).toList();

  /// strengthId -> count, sorted by count descending then catalog order.
  static List<MapEntry<String, int>> tallyByStrength(List<StrengthLog> logs) {
    final Map<String, int> counts = <String, int>{};
    for (final StrengthLog log in logs) {
      counts[log.strengthId] = (counts[log.strengthId] ?? 0) + 1;
    }
    final List<MapEntry<String, int>> entries = counts.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) {
        final int byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });
    return entries;
  }

  /// Consecutive days ending today (or yesterday) with at least one log.
  static int streakDays(List<StrengthLog> logs, DateTime now) {
    final Set<String> activeDays = logs.map((StrengthLog l) => l.date).toSet();
    int streak = 0;
    DateTime cursor = DateTime(now.year, now.month, now.day);
    if (!activeDays.contains(formatDate(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (activeDays.contains(formatDate(cursor))) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String dailyPrompt(String? topStrengthId, DateTime now) {
    final String id = topStrengthId ?? 'gratitude';
    return promptForStrength(id, now);
  }

  static String dailyQuote(DateTime now) => quoteForDate(now);
}
