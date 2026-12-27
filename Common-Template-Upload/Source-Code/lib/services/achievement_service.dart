import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../models/user_snapshot.dart';
import '../models/weekly_answers.dart';

/// Feature 21: evaluates badges from the user's real saved progress.
class AchievementService {
  static List<Achievement> evaluate(UserSnapshot snapshot) {
    final int quizCount = snapshot.quizResults.length;
    final int logs = snapshot.logs.length;
    final int activities = snapshot.completedActivityIds.length;
    final int reflections = snapshot.reflections.length;
    final int answeredQuestions = snapshot.weeklyAnswers.fold<int>(
      0,
      (int sum, WeeklyAnswers a) => sum + a.answers.length,
    );
    final int challenges = snapshot.completedChallengeDates.length;
    final int journal = snapshot.journalEntries.length;
    final int doneTasks = snapshot.studyTasks.where((t) => t.done).length;
    final int streak = snapshot.logs.isEmpty ? 0 : _maxStreak(snapshot);

    return <Achievement>[
      Achievement(
        id: 'first_quiz',
        title: 'Self-Discoverer',
        description: 'Complete your first strengths quiz.',
        icon: Icons.quiz_rounded,
        unlocked: quizCount >= 1,
        progressLabel: '$quizCount / 1 quiz',
      ),
      Achievement(
        id: 'activity_starter',
        title: 'First Step',
        description: 'Complete your first strength activity.',
        icon: Icons.fitness_center_rounded,
        unlocked: activities >= 1 || logs >= 1,
        progressLabel: '$activities / 1 activity',
      ),
      Achievement(
        id: 'five_activities',
        title: 'Strength Builder',
        description: 'Complete 5 study or work strength activities.',
        icon: Icons.auto_awesome_rounded,
        unlocked: activities >= 5,
        progressLabel: '$activities / 5 activities',
      ),
      Achievement(
        id: 'challenge_champion',
        title: 'Daily Doer',
        description: 'Complete 3 personalised daily challenges.',
        icon: Icons.flag_rounded,
        unlocked: challenges >= 3,
        progressLabel: '$challenges / 3 challenges',
      ),
      Achievement(
        id: 'journal_voice',
        title: 'Reflective Voice',
        description: 'Write your first daily journal entry.',
        icon: Icons.menu_book_rounded,
        unlocked: journal >= 1,
        progressLabel: '$journal / 1 entry',
      ),
      Achievement(
        id: 'weekly_reflector',
        title: 'Weekly Thinker',
        description: 'Save 2 weekly reflections.',
        icon: Icons.edit_note_rounded,
        unlocked: reflections >= 2,
        progressLabel: '$reflections / 2 reflections',
      ),
      Achievement(
        id: 'deep_reflector',
        title: 'Growth Mindset',
        description: 'Answer 5 guided weekly reflection questions.',
        icon: Icons.psychology_alt_rounded,
        unlocked: answeredQuestions >= 5 || reflections >= 2,
        progressLabel: '$answeredQuestions / 5 answers',
      ),
      Achievement(
        id: 'study_planner',
        title: 'Purposeful Planner',
        description: 'Finish 3 strengths-based study tasks.',
        icon: Icons.school_rounded,
        unlocked: doneTasks >= 3,
        progressLabel: '$doneTasks / 3 tasks',
      ),
      Achievement(
        id: 'streak_three',
        title: 'On a Roll',
        description: 'Use a strength on 3 consecutive days.',
        icon: Icons.local_fire_department_rounded,
        unlocked: streak >= 3,
        progressLabel: '$streak / 3 days',
      ),
      Achievement(
        id: 'explorer',
        title: 'Strength Explorer',
        description: 'Log 15 strengths in action.',
        icon: Icons.explore_rounded,
        unlocked: logs >= 15,
        progressLabel: '$logs / 15 logs',
      ),
    ];
  }

  static List<String> newlyUnlockedIds(UserSnapshot snapshot) {
    final Set<String> known = snapshot.unlockedAchievementIds.toSet();
    return evaluate(snapshot)
        .where((Achievement a) => a.unlocked && !known.contains(a.id))
        .map((Achievement a) => a.id)
        .toList();
  }

  static int _maxStreak(UserSnapshot snapshot) {
    final Set<String> days = snapshot.logs.map((l) => l.date).toSet();
    if (days.isEmpty) return 0;
    final List<String> sorted = days.toList()..sort();
    int best = 1;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final DateTime? prev = DateTime.tryParse(sorted[i - 1]);
      final DateTime? next = DateTime.tryParse(sorted[i]);
      if (prev != null &&
          next != null &&
          next.difference(prev).inDays == 1) {
        current += 1;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }
}
