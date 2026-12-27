import 'journal_entry.dart';
import 'quiz_result.dart';
import 'strength_log.dart';
import 'study_task.dart';
import 'weekly_answers.dart';
import 'weekly_reflection.dart';

/// All progress for a single registered user, persisted offline.
/// Newer fields are optional so snapshots saved by earlier versions load safely.
class UserSnapshot {
  final String accountId;
  final List<QuizResult> quizResults;
  final List<StrengthLog> logs;
  final List<WeeklyReflection> reflections;
  final List<String> completedActivityIds;
  final String themeMode; // 'system', 'light', 'dark'
  final List<JournalEntry> journalEntries;
  final List<StudyTask> studyTasks;
  final List<WeeklyAnswers> weeklyAnswers;
  final List<String> completedChallengeDates; // 'strengthId|yyyy-MM-dd'
  final List<String> unlockedAchievementIds;
  final bool onboardingDone;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String layoutDensity; // 'comfortable' or 'compact'

  const UserSnapshot({
    required this.accountId,
    this.quizResults = const <QuizResult>[],
    this.logs = const <StrengthLog>[],
    this.reflections = const <WeeklyReflection>[],
    this.completedActivityIds = const <String>[],
    this.themeMode = 'system',
    this.journalEntries = const <JournalEntry>[],
    this.studyTasks = const <StudyTask>[],
    this.weeklyAnswers = const <WeeklyAnswers>[],
    this.completedChallengeDates = const <String>[],
    this.unlockedAchievementIds = const <String>[],
    this.onboardingDone = false,
    this.remindersEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.layoutDensity = 'comfortable',
  });

  QuizResult? get latestQuiz =>
      quizResults.isEmpty ? null : quizResults.last;

  List<String> get topStrengthIds => latestQuiz?.topStrengthIds ?? const <String>[];

  UserSnapshot copyWith({
    List<QuizResult>? quizResults,
    List<StrengthLog>? logs,
    List<WeeklyReflection>? reflections,
    List<String>? completedActivityIds,
    String? themeMode,
    List<JournalEntry>? journalEntries,
    List<StudyTask>? studyTasks,
    List<WeeklyAnswers>? weeklyAnswers,
    List<String>? completedChallengeDates,
    List<String>? unlockedAchievementIds,
    bool? onboardingDone,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? layoutDensity,
  }) =>
      UserSnapshot(
        accountId: accountId,
        quizResults: quizResults ?? this.quizResults,
        logs: logs ?? this.logs,
        reflections: reflections ?? this.reflections,
        completedActivityIds: completedActivityIds ?? this.completedActivityIds,
        themeMode: themeMode ?? this.themeMode,
        journalEntries: journalEntries ?? this.journalEntries,
        studyTasks: studyTasks ?? this.studyTasks,
        weeklyAnswers: weeklyAnswers ?? this.weeklyAnswers,
        completedChallengeDates:
            completedChallengeDates ?? this.completedChallengeDates,
        unlockedAchievementIds:
            unlockedAchievementIds ?? this.unlockedAchievementIds,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        remindersEnabled: remindersEnabled ?? this.remindersEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        layoutDensity: layoutDensity ?? this.layoutDensity,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'accountId': accountId,
        'quizResults': quizResults.map((QuizResult r) => r.toJson()).toList(),
        'logs': logs.map((StrengthLog l) => l.toJson()).toList(),
        'reflections': reflections.map((WeeklyReflection r) => r.toJson()).toList(),
        'completedActivityIds': completedActivityIds,
        'themeMode': themeMode,
        'journalEntries': journalEntries.map((JournalEntry j) => j.toJson()).toList(),
        'studyTasks': studyTasks.map((StudyTask t) => t.toJson()).toList(),
        'weeklyAnswers': weeklyAnswers.map((WeeklyAnswers a) => a.toJson()).toList(),
        'completedChallengeDates': completedChallengeDates,
        'unlockedAchievementIds': unlockedAchievementIds,
        'onboardingDone': onboardingDone,
        'remindersEnabled': remindersEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'layoutDensity': layoutDensity,
      };

  factory UserSnapshot.fromJson(Map<String, dynamic> json) => UserSnapshot(
        accountId: json['accountId'] as String,
        quizResults: (json['quizResults'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => QuizResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        logs: (json['logs'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => StrengthLog.fromJson(e as Map<String, dynamic>))
            .toList(),
        reflections: (json['reflections'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => WeeklyReflection.fromJson(e as Map<String, dynamic>))
            .toList(),
        completedActivityIds: List<String>.from(
          json['completedActivityIds'] as List<dynamic>? ?? <dynamic>[],
        ),
        themeMode: (json['themeMode'] as String?) ?? 'system',
        journalEntries: (json['journalEntries'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => JournalEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        studyTasks: (json['studyTasks'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => StudyTask.fromJson(e as Map<String, dynamic>))
            .toList(),
        weeklyAnswers: (json['weeklyAnswers'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => WeeklyAnswers.fromJson(e as Map<String, dynamic>))
            .toList(),
        completedChallengeDates: List<String>.from(
          json['completedChallengeDates'] as List<dynamic>? ?? <dynamic>[],
        ),
        unlockedAchievementIds: List<String>.from(
          json['unlockedAchievementIds'] as List<dynamic>? ?? <dynamic>[],
        ),
        onboardingDone: (json['onboardingDone'] as bool?) ?? false,
        remindersEnabled: (json['remindersEnabled'] as bool?) ?? false,
        reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 9,
        reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
        layoutDensity: (json['layoutDensity'] as String?) ?? 'comfortable',
      );
}
