import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strengthspotter/app/strength_spotter_app.dart';
import 'package:strengthspotter/data/activities_catalog.dart';
import 'package:strengthspotter/data/daily_challenges.dart';
import 'package:strengthspotter/data/strengths_catalog.dart';
import 'package:strengthspotter/data/weekly_questions.dart';
import 'package:strengthspotter/models/journal_entry.dart';
import 'package:strengthspotter/models/quiz_result.dart';
import 'package:strengthspotter/models/strength_log.dart';
import 'package:strengthspotter/models/user_snapshot.dart';
import 'package:strengthspotter/screens/achievements_screen.dart';
import 'package:strengthspotter/screens/daily_challenges_screen.dart';
import 'package:strengthspotter/screens/journal_screen.dart';
import 'package:strengthspotter/screens/progress_charts_screen.dart';
import 'package:strengthspotter/screens/settings_screen.dart';
import 'package:strengthspotter/screens/strength_detail_screen.dart';
import 'package:strengthspotter/screens/strengths_screen.dart';
import 'package:strengthspotter/screens/study_planner_screen.dart';
import 'package:strengthspotter/services/achievement_service.dart';
import 'package:strengthspotter/state/app_controller.dart';
import 'package:strengthspotter/state/app_scope.dart';

Future<AppController> _signedInController() async {
  final AppController controller = AppController();
  await controller.init();
  final String? error = await controller.register(
    name: 'Grace Hopper',
    email: 'grace@example.com',
    password: 'password123',
  );
  expect(error, isNull);
  return controller;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Catalogues (features 13, 17, 19, 23)', () {
    test('24 unique strengths across 6 virtue categories with full details', () {
      expect(kAllStrengths.length, 24);
      expect(kStrengths.length, 12);
      expect(kVirtueCategories.length, 6);
      expect(
        kAllStrengths.map((s) => s.id).toSet().length,
        24,
      );
      for (final strength in kAllStrengths) {
        expect(kVirtueCategories, contains(strength.category));
        expect(strength.displayExample, isNotEmpty);
        expect(strength.displayBenefits, isNotEmpty);
        expect(strength.displayApplications, isNotEmpty);
      }
      expect(searchStrengths('kind').length, greaterThan(0));
      expect(searchStrengths('', category: 'Courage').length, 4);
      expect(searchStrengths('zzzznotastrength'), isEmpty);
    });

    test('workplace activities cover teamwork, communication and problem solving', () {
      expect(kWorkplaceActivities.length, 12);
      expect(kAllActivities.length, kActivities.length + kWorkplaceActivities.length);
      expect(
        kWorkplaceFocusAreas.values.toSet(),
        <String>{'Teamwork', 'Communication', 'Problem Solving'},
      );
      for (final activity in kWorkplaceActivities) {
        expect(kWorkplaceFocusAreas[activity.id], isNotNull);
        expect(allStrengthById(activity.strengthId), isNotNull);
      }
    });

    test('weekly questions are available', () {
      expect(kWeeklyQuestions.length, 5);
    });
  });

  group('Daily challenges and badges (features 15, 21)', () {
    test('challenges are deterministic and personalised to Top 5', () {
      final DateTime day = DateTime(2026, 12, 24);
      final List<String> top = <String>['creativity', 'kindness', 'hope'];
      final first = DailyChallenges.forStrengths(top, day);
      final second = DailyChallenges.forStrengths(top, day);
      expect(first.length, 3);
      expect(first.map((c) => c.title), second.map((c) => c.title));
      expect(first.every((c) => top.contains(c.strengthId)), isTrue);
      expect(first.every((c) => c.minutes > 0), isTrue);
      expect(first.every((c) => c.date == '2026-12-24'), isTrue);
      expect(DailyChallenges.forStrengths(const <String>[], day).length, 3);
    });

    test('badges unlock only from real saved progress', () {
      const UserSnapshot empty = UserSnapshot(accountId: 'a');
      expect(
        AchievementService.evaluate(empty).where((b) => b.unlocked).length,
        0,
      );

      final UserSnapshot active = empty.copyWith(
        quizResults: <QuizResult>[],
        logs: <StrengthLog>[
          StrengthLog(
            id: '1',
            date: '2026-12-22',
            strengthId: 'kindness',
            context: LogContext.study,
            activityTitle: 'Helped a classmate',
          ),
          StrengthLog(
            id: '2',
            date: '2026-12-23',
            strengthId: 'kindness',
            context: LogContext.work,
            activityTitle: 'Thanked a teammate',
          ),
          StrengthLog(
            id: '3',
            date: '2026-12-24',
            strengthId: 'honesty',
            context: LogContext.work,
            activityTitle: 'Shared status',
          ),
        ],
        completedChallengeDates: <String>['a', 'b', 'c'],
        journalEntries: <JournalEntry>[
          JournalEntry(
            id: 'j1',
            date: '2026-12-24',
            title: 'Good day',
            experience: 'Used kindness',
            thoughts: 'Felt good',
            achievement: 'Helped a friend',
            mood: 5,
            createdAt: DateTime(2026, 12, 24),
          ),
        ],
      );
      final List<String> unlocked = AchievementService.evaluate(active)
          .where((b) => b.unlocked)
          .map((b) => b.id)
          .toList();
      expect(unlocked, contains('activity_starter'));
      expect(unlocked, contains('challenge_champion'));
      expect(unlocked, contains('journal_voice'));
      expect(unlocked, contains('streak_three'));
      expect(unlocked, isNot(contains('study_planner')));
    });
  });

  group('Persistence and controller (features 16, 18, 24)', () {
    test('legacy snapshot JSON loads with new fields at defaults', () {
      const String legacy = '{"accountId":"abc","quizResults":[],"logs":[],'
          '"reflections":[],"completedActivityIds":[],"themeMode":"system"}';
      final UserSnapshot snapshot = UserSnapshot.fromJson(
        jsonDecode(legacy) as Map<String, dynamic>,
      );
      expect(snapshot.accountId, 'abc');
      expect(snapshot.journalEntries, isEmpty);
      expect(snapshot.studyTasks, isEmpty);
      expect(snapshot.remindersEnabled, isFalse);
      expect(snapshot.layoutDensity, 'comfortable');
    });

    test('study planner, journal, weekly answers, profile and export persist',
        () async {
      final AppController controller = await _signedInController();
      await controller.addStudyTask(
        title: 'Draft outline',
        subject: 'Psychology',
        dueDate: '2026-12-30',
        strengthId: 'perseverance',
        minutes: 25,
      );
      expect(controller.studyTasks.length, 1);
      await controller.toggleStudyTask(controller.studyTasks.first.id);
      expect(controller.studyTasks.first.done, isTrue);
      expect(controller.logs.length, 1);

      await controller.addJournalEntry(
        title: 'Good day',
        experience: 'Finished a chapter',
        thoughts: 'Felt focused',
        achievement: '25-minute sprint',
        mood: 5,
      );
      expect(controller.journalEntries.length, 1);

      await controller.saveWeeklyAnswers(<String, String>{
        'strength_used': 'Perseverance',
        'proud_moment': 'Started the draft',
      });
      expect(controller.weeklyAnswers.length, 1);
      expect(controller.weeklyAnswers.first.answers.length, 2);

      expect(
        await controller.updateProfile(name: 'Grace B. Hopper'),
        isNull,
      );
      expect(controller.currentUser?.name, 'Grace B. Hopper');

      final String exported = controller.exportData();
      expect(exported, contains('Draft outline'));
      expect(exported, contains('Good day'));
      expect(exported, contains('StrengthSpotter'));

      await controller.setLayoutDensity('compact');
      expect(controller.snapshot.layoutDensity, 'compact');
      await controller.clearProgress();
      expect(controller.studyTasks, isEmpty);
      expect(controller.journalEntries, isEmpty);
      expect(controller.snapshot.layoutDensity, 'compact');
      expect(controller.isSignedIn, isTrue);

      await controller.deleteAccount();
      expect(controller.isSignedIn, isFalse);
    });
  });

  group('Screen widgets (features 13-24)', () {
    testWidgets('library search opens strength detail view',
        (WidgetTester tester) async {
      final AppController controller = await _signedInController();
      await tester.pumpWidget(
        AppScope(
          controller: controller,
          child: const MaterialApp(home: StrengthsScreen()),
        ),
      );
      expect(find.text('24 character strengths across 6 virtue categories'),
          findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Gratitude');
      await tester.pumpAndSettle();
      expect(find.text('Gratitude'), findsWidgets);
      final Finder cardTitle = find.byWidgetPredicate(
        (Widget w) => w is Text && w.data == 'Gratitude',
      );
      await tester.ensureVisible(cardTitle);
      await tester.tap(cardTitle);
      await tester.pumpAndSettle();
      expect(find.text('What it means'), findsOneWidget);
      expect(find.text('Why it helps'), findsOneWidget);
      expect(find.text('Apply it in real life'), findsOneWidget);
      expect(find.text('I used this strength today'), findsOneWidget);
    });

    testWidgets('detail view renders for every library strength',
        (WidgetTester tester) async {
      final AppController controller = await _signedInController();
      for (final strength in kAllStrengths) {
        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              home: StrengthDetailScreen(strength: strength),
            ),
          ),
        );
        expect(find.text('What it means'), findsOneWidget,
            reason: 'Detail view failed for ${strength.id}');
      }
    });

    testWidgets('new feature screens render without errors',
        (WidgetTester tester) async {
      final AppController controller = await _signedInController();
      final List<Widget> screens = <Widget>[
        const DailyChallengesScreen(),
        const StudyPlannerScreen(),
        const JournalScreen(),
        const ProgressChartsScreen(),
        const AchievementsScreen(),
        const SettingsScreen(),
      ];
      for (final Widget screen in screens) {
        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'Exception on ${screen.runtimeType}');
      }
    });

    testWidgets('full app flow reaches new screens via Dashboard toolkit',
        (WidgetTester tester) async {
      final AppController controller = AppController();
      await controller.init();
      await controller.completeOnboarding();
      await controller.register(
        name: 'Alan Turing',
        email: 'alan@example.com',
        password: 'password123',
      );
      await tester.pumpWidget(StrengthSpotterApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 2400));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text("Today's personalised challenge"), findsOneWidget);
      expect(find.text('Explore StrengthSpotter'), findsOneWidget);

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('Your toolkit'), findsOneWidget);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -1600),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Achievements'));
      await tester.pumpAndSettle();
      expect(find.text('Your badge collection'), findsOneWidget);
    });
  });
}
