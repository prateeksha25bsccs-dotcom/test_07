import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/activities_catalog.dart';
import '../data/daily_challenges.dart';
import '../models/achievement.dart';
import '../models/daily_challenge.dart';
import '../models/journal_entry.dart';
import '../models/quiz_result.dart';
import '../models/strength_log.dart';
import '../models/study_task.dart';
import '../models/user_account.dart';
import '../models/user_snapshot.dart';
import '../models/weekly_answers.dart';
import '../models/weekly_reflection.dart';
import '../services/achievement_service.dart';
import '../services/auth_service.dart';
import '../services/local_storage.dart';
import '../services/notification_service.dart';
import '../services/reflection_service.dart';
import '../services/scoring_service.dart';

/// Holds authentication, offline progress, settings and achievements for the app.
class AppController extends ChangeNotifier {
  LocalStorage? _storage;
  List<UserAccount> _accounts = <UserAccount>[];
  UserAccount? _currentUser;
  UserSnapshot _snapshot = const UserSnapshot(accountId: '');
  List<String> _recentlyUnlocked = <String>[];

  bool initialized = false;
  bool onboardingDone = false;

  LocalStorage get storage {
    final LocalStorage? value = _storage;
    if (value == null) throw StateError('AppController.init() must be called first.');
    return value;
  }

  List<UserAccount> get accounts => List<UserAccount>.unmodifiable(_accounts);
  UserAccount? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  UserSnapshot get snapshot => _snapshot;
  List<String> get recentlyUnlocked => List<String>.unmodifiable(_recentlyUnlocked);
  void consumeRecentlyUnlocked() => _recentlyUnlocked = <String>[];

  List<QuizResult> get quizResults => _snapshot.quizResults;
  QuizResult? get latestQuiz => _snapshot.latestQuiz;
  List<String> get topStrengthIds => _snapshot.topStrengthIds;
  List<StrengthLog> get logs => _snapshot.logs;
  List<WeeklyReflection> get reflections => _snapshot.reflections;
  List<String> get completedActivityIds => _snapshot.completedActivityIds;
  List<JournalEntry> get journalEntries => _snapshot.journalEntries;
  List<StudyTask> get studyTasks => _snapshot.studyTasks;
  List<WeeklyAnswers> get weeklyAnswers => _snapshot.weeklyAnswers;
  List<Achievement> get achievements => AchievementService.evaluate(_snapshot);
  int get unlockedBadgeCount => achievements.where((a) => a.unlocked).length;

  ThemeMode get themeMode => switch (_snapshot.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  int get streakDays => ReflectionService.streakDays(_snapshot.logs, DateTime.now());

  Future<void> init() async {
    if (initialized) return;
    _storage = await LocalStorage.getInstance();
    _accounts = storage.loadAccounts();
    onboardingDone = storage.loadOnboardingDone();
    final String? sessionId = storage.loadSessionAccountId();
    if (sessionId != null) {
      for (final UserAccount account in _accounts) {
        if (account.id == sessionId) {
          _currentUser = account;
          _snapshot = storage.loadSnapshot(account.id);
          break;
        }
      }
    }
    // Existing users with saved progress skip onboarding automatically.
    if (_snapshot.quizResults.isNotEmpty ||
        _snapshot.logs.isNotEmpty ||
        _snapshot.completedActivityIds.isNotEmpty) {
      onboardingDone = true;
    }
    initialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    _syncAchievements();
    await storage.saveSnapshot(_snapshot);
    notifyListeners();
  }

  void _syncAchievements() {
    final List<String> newBadges =
        AchievementService.newlyUnlockedIds(_snapshot);
    if (newBadges.isEmpty) return;
    _recentlyUnlocked = <String>[..._recentlyUnlocked, ...newBadges];
    _snapshot = _snapshot.copyWith(
      unlockedAchievementIds: <String>[..._snapshot.unlockedAchievementIds, ...newBadges],
    );
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String? error = AuthService.register(
      name: name,
      email: email,
      password: password,
      existingAccounts: _accounts,
    );
    if (error != null) return error;

    final UserAccount account = UserAccount.create(
      name: name,
      email: email,
      password: password,
    );
    _accounts = <UserAccount>[..._accounts, account];
    await storage.saveAccounts(_accounts);
    await _signInAccount(account);
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final UserAccount? account = AuthService.authenticate(
      email: email,
      password: password,
      accounts: _accounts,
    );
    if (account == null) return 'Incorrect email or password.';
    await _signInAccount(account);
    return null;
  }

  Future<void> _signInAccount(UserAccount account) async {
    _currentUser = account;
    _snapshot = storage.loadSnapshot(account.id);
    await storage.saveSessionAccountId(account.id);
    notifyListeners();
  }

  Future<void> signOut() async {
    await storage.saveSessionAccountId(null);
    _currentUser = null;
    _snapshot = const UserSnapshot(accountId: '');
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Feature 3 & 4: quiz
  // ---------------------------------------------------------------------------
  Future<void> submitQuiz(Map<String, int> answers) async {
    final UserAccount? user = _currentUser;
    if (user == null) return;
    final QuizResult result = ScoringService.scoreQuiz(answers);
    _snapshot = _snapshot.copyWith(
      quizResults: <QuizResult>[..._snapshot.quizResults, result],
    );
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Features 6, 7, 8, 17: strength logs and activities
  // ---------------------------------------------------------------------------
  Future<void> logStrength({
    required String strengthId,
    required LogContext context,
    required String activityTitle,
    String note = '',
  }) async {
    final UserAccount? user = _currentUser;
    if (user == null) return;
    final StrengthLog log = StrengthLog(
      id: 'l_${DateTime.now().microsecondsSinceEpoch}',
      date: ReflectionService.formatDate(DateTime.now()),
      strengthId: strengthId,
      context: context,
      activityTitle: activityTitle,
      note: note,
    );
    _snapshot = _snapshot.copyWith(logs: <StrengthLog>[..._snapshot.logs, log]);
    await _persist();
  }

  bool isActivityCompleted(String activityId) =>
      _snapshot.completedActivityIds.contains(activityId);

  Future<void> toggleActivity(StrengthActivity activity) async {
    final bool done = isActivityCompleted(activity.id);
    if (done) {
      final List<String> ids = List<String>.from(_snapshot.completedActivityIds)
        ..remove(activity.id);
      final List<StrengthLog> logs = _snapshot.logs.where((StrengthLog log) {
        final bool match = log.activityTitle == activity.title &&
            log.strengthId == activity.strengthId &&
            log.context == activity.context;
        return !match;
      }).toList();
      _snapshot = _snapshot.copyWith(completedActivityIds: ids, logs: logs);
      await _persist();
    } else {
      final List<String> ids = <String>[..._snapshot.completedActivityIds, activity.id];
      _snapshot = _snapshot.copyWith(completedActivityIds: ids);
      await logStrength(
        strengthId: activity.strengthId,
        context: activity.context,
        activityTitle: activity.title,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Feature 9 & 19: weekly reflection
  // ---------------------------------------------------------------------------
  Future<void> saveReflection({
    required String wins,
    required String challenge,
    required int mood,
    required String note,
  }) async {
    final String week = ReflectionService.formatDate(
      ReflectionService.weekStart(DateTime.now()),
    );
    final WeeklyReflection entry = WeeklyReflection(
      weekStart: week,
      wins: wins.trim(),
      challenge: challenge.trim(),
      mood: mood.clamp(1, 5),
      note: note.trim(),
      createdAt: DateTime.now(),
    );
    final List<WeeklyReflection> others = _snapshot.reflections
        .where((WeeklyReflection r) => r.weekStart != week)
        .toList();
    _snapshot = _snapshot.copyWith(
      reflections: <WeeklyReflection>[...others, entry]
        ..sort((WeeklyReflection a, WeeklyReflection b) =>
            b.createdAt.compareTo(a.createdAt)),
    );
    await _persist();
  }

  Future<void> saveWeeklyAnswers(Map<String, String> answers) async {
    final String week = ReflectionService.formatDate(
      ReflectionService.weekStart(DateTime.now()),
    );
    final Map<String, String> merged = <String, String>{
      for (final WeeklyAnswers previous in _snapshot.weeklyAnswers)
        if (previous.weekStart == week) ...previous.answers,
      ...answers,
    };
    final List<WeeklyAnswers> others = _snapshot.weeklyAnswers
        .where((WeeklyAnswers a) => a.weekStart != week)
        .toList();
    _snapshot = _snapshot.copyWith(
      weeklyAnswers: <WeeklyAnswers>[
        ...others,
        WeeklyAnswers(weekStart: week, answers: merged, createdAt: DateTime.now()),
      ],
    );
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Feature 12: onboarding
  // ---------------------------------------------------------------------------
  Future<void> completeOnboarding() async {
    onboardingDone = true;
    _snapshot = _snapshot.copyWith(onboardingDone: true);
    await storage.saveOnboardingDone(true);
    if (_currentUser != null) {
      await storage.saveSnapshot(_snapshot);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Feature 15: personalised daily challenges
  // ---------------------------------------------------------------------------
  bool isChallengeCompleted(String key) =>
      _snapshot.completedChallengeDates.contains(key);

  Future<void> completeChallenge(DailyChallenge challenge) async {
    final String key = DailyChallenges.challengeKey(
      challenge.strengthId,
      DateTime.tryParse(challenge.date) ?? DateTime.now(),
    );
    if (isChallengeCompleted(key)) return;
    _snapshot = _snapshot.copyWith(
      completedChallengeDates: <String>[..._snapshot.completedChallengeDates, key],
    );
    await logStrength(
      strengthId: challenge.strengthId,
      context: challenge.context == 'study' ? LogContext.study : LogContext.work,
      activityTitle: challenge.title,
      note: 'Daily challenge',
    );
  }

  // ---------------------------------------------------------------------------
  // Feature 16: strengths-based study planner
  // ---------------------------------------------------------------------------
  Future<void> addStudyTask({
    required String title,
    required String subject,
    required String dueDate,
    required String strengthId,
    required int minutes,
  }) async {
    final StudyTask task = StudyTask(
      id: 't_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      subject: subject.trim(),
      dueDate: dueDate,
      strengthId: strengthId,
      minutes: minutes,
      done: false,
      createdAt: DateTime.now(),
    );
    _snapshot = _snapshot.copyWith(
      studyTasks: <StudyTask>[task, ..._snapshot.studyTasks],
    );
    await _persist();
  }

  Future<void> toggleStudyTask(String id) async {
    StudyTask? toggled;
    final List<StudyTask> updated = _snapshot.studyTasks.map((StudyTask task) {
      if (task.id != id) return task;
      toggled = task.copyWith(done: !task.done);
      return toggled!;
    }).toList();
    _snapshot = _snapshot.copyWith(studyTasks: updated);
    final StudyTask? target = toggled;
    if (target != null && target.done) {
      await logStrength(
        strengthId: target.strengthId,
        context: LogContext.study,
        activityTitle: target.title,
        note: 'Study planner task',
      );
    } else {
      await _persist();
    }
  }

  Future<void> deleteStudyTask(String id) async {
    _snapshot = _snapshot.copyWith(
      studyTasks: _snapshot.studyTasks.where((t) => t.id != id).toList(),
    );
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Feature 18: daily journal
  // ---------------------------------------------------------------------------
  Future<void> addJournalEntry({
    required String title,
    required String experience,
    required String thoughts,
    required String achievement,
    required int mood,
  }) async {
    final JournalEntry entry = JournalEntry(
      id: 'j_${DateTime.now().microsecondsSinceEpoch}',
      date: ReflectionService.formatDate(DateTime.now()),
      title: title.trim(),
      experience: experience.trim(),
      thoughts: thoughts.trim(),
      achievement: achievement.trim(),
      mood: mood.clamp(1, 5),
      createdAt: DateTime.now(),
    );
    _snapshot = _snapshot.copyWith(
      journalEntries: <JournalEntry>[entry, ..._snapshot.journalEntries],
    );
    await _persist();
  }

  Future<void> deleteJournalEntry(String id) async {
    _snapshot = _snapshot.copyWith(
      journalEntries: _snapshot.journalEntries.where((j) => j.id != id).toList(),
    );
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Feature 22: reminders
  // ---------------------------------------------------------------------------
  Future<bool> setReminders(bool enabled, {int? hour, int? minute}) async {
    final int h = hour ?? _snapshot.reminderHour;
    final int m = minute ?? _snapshot.reminderMinute;
    bool nativeOk = true;
    if (enabled) {
      nativeOk = await NotificationService.requestPermission();
      if (nativeOk) {
        nativeOk = await NotificationService.setDailyReminder(h, m);
      }
    } else {
      await NotificationService.cancelDailyReminder();
    }
    if (!nativeOk && enabled) return false;
    _snapshot = _snapshot.copyWith(
      remindersEnabled: enabled,
      reminderHour: h,
      reminderMinute: m,
    );
    await storage.saveSnapshot(_snapshot);
    notifyListeners();
    return true;
  }

  Future<bool> sendTestReminder() => NotificationService.showTestNotification();

  // ---------------------------------------------------------------------------
  // Feature 24: profile, privacy and layout settings
  // ---------------------------------------------------------------------------
  Future<String?> updateProfile({String? name, String? email}) async {
    final UserAccount? user = _currentUser;
    if (user == null) return 'Please sign in first.';
    final String nextName = (name ?? user.name).trim();
    final String nextEmail = (email ?? user.email).trim().toLowerCase();
    final String? nameError = AuthService.validateName(nextName);
    if (nameError != null) return nameError;
    final String? emailError = AuthService.validateEmail(nextEmail);
    if (emailError != null) return emailError;
    if (nextEmail != user.email &&
        _accounts.any((a) => a.id != user.id && a.email == nextEmail)) {
      return 'That email is already registered.';
    }

    final UserAccount updated = UserAccount(
      id: user.id,
      name: nextName,
      email: nextEmail,
      salt: user.salt,
      passwordHash: user.passwordHash,
      createdAt: user.createdAt,
    );
    _accounts = _accounts
        .map((UserAccount a) => a.id == user.id ? updated : a)
        .toList();
    _currentUser = updated;
    await storage.saveAccounts(_accounts);
    notifyListeners();
    return null;
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final UserAccount? user = _currentUser;
    if (user == null) return 'Please sign in first.';
    if (!user.verifyPassword(currentPassword)) {
      return 'Current password is incorrect.';
    }
    final String? error = AuthService.validatePassword(newPassword);
    if (error != null) return error;
    final UserAccount updated = UserAccount(
      id: user.id,
      name: user.name,
      email: user.email,
      salt: user.salt,
      passwordHash: UserAccount.hashPassword(newPassword, user.salt),
      createdAt: user.createdAt,
    );
    _accounts = _accounts
        .map((UserAccount a) => a.id == user.id ? updated : a)
        .toList();
    _currentUser = updated;
    await storage.saveAccounts(_accounts);
    notifyListeners();
    return null;
  }

  Future<void> deleteAccount() async {
    final UserAccount? user = _currentUser;
    if (user == null) return;
    await NotificationService.cancelDailyReminder();
    await storage.clearSnapshot(user.id);
    _accounts = _accounts.where((a) => a.id != user.id).toList();
    await storage.saveAccounts(_accounts);
    await storage.saveSessionAccountId(null);
    _currentUser = null;
    _snapshot = const UserSnapshot(accountId: '');
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final String value = switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        };
    _snapshot = _snapshot.copyWith(themeMode: value);
    await storage.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> setLayoutDensity(String value) async {
    _snapshot = _snapshot.copyWith(
      layoutDensity: value == 'compact' ? 'compact' : 'comfortable',
    );
    await storage.saveSnapshot(_snapshot);
    notifyListeners();
  }

  Future<void> clearProgress() async {
    final UserAccount? user = _currentUser;
    if (user == null) return;
    await storage.clearSnapshot(user.id);
    // Preserve preferences so clearing progress does not surprise the user.
    _snapshot = UserSnapshot(
      accountId: user.id,
      onboardingDone: true,
      themeMode: _snapshot.themeMode,
      remindersEnabled: _snapshot.remindersEnabled,
      reminderHour: _snapshot.reminderHour,
      reminderMinute: _snapshot.reminderMinute,
      layoutDensity: _snapshot.layoutDensity,
    );
    await storage.saveSnapshot(_snapshot);
    notifyListeners();
  }

  String exportData() => const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
        'app': 'StrengthSpotter',
        'exportedAt': DateTime.now().toIso8601String(),
        'account': _currentUser == null
            ? null
            : <String, dynamic>{
                'name': _currentUser!.name,
                'email': _currentUser!.email,
                'createdAt': _currentUser!.createdAt.toIso8601String(),
              },
        'progress': _snapshot.toJson(),
        'achievements': achievements
            .where((Achievement a) => a.unlocked)
            .map((Achievement a) => a.title)
            .toList(),
      });
}
