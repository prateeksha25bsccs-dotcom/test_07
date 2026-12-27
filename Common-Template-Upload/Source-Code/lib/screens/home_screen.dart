import 'package:material_ui/material_ui.dart';

import '../data/daily_challenges.dart';
import '../models/daily_challenge.dart';
import '../models/strength_log.dart';
import '../services/reflection_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_chip.dart';
import 'achievements_screen.dart';
import 'daily_challenges_screen.dart';
import 'journal_screen.dart';
import 'progress_charts_screen.dart';
import 'quiz_result_screen.dart';
import 'settings_screen.dart';
import 'strengths_screen.dart';
import 'study_planner_screen.dart';

/// Features 1 & 6: attractive home page with daily motivational and strength prompts.
class HomeScreen extends StatelessWidget {
  final void Function(int index) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final DateTime now = DateTime.now();
    final String firstName = (controller.currentUser?.name ?? 'Friend').split(' ').first;
    final String quote = ReflectionService.dailyQuote(now);
    final String? topStrength = controller.topStrengthIds.isEmpty
        ? null
        : controller.topStrengthIds.first;
    final String prompt = ReflectionService.dailyPrompt(topStrength, now);
    final LogContext promptContext = now.weekday.isEven ? LogContext.study : LogContext.work;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: 'Hello, $firstName 👋',
              subtitle: 'Small strengths-based steps, every day',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.local_fire_department_rounded,
                        color: Colors.amber, size: 18),
                    const SizedBox(width: 5),
                    Text(
                      '${controller.streakDays}d',
                      style: const TextStyle(
                        color: AppPalette.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.format_quote_rounded,
                          color: AppPalette.white, size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '“$quote”',
                          style: const TextStyle(
                            color: AppPalette.white,
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionCard(
                      title: "Today's strength prompt",
                      trailing: topStrength == null
                          ? null
                          : StrengthChip(strengthId: topStrength, compact: true),
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            prompt,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await controller.logStrength(
                                    strengthId: topStrength ?? 'gratitude',
                                    context: promptContext,
                                    activityTitle: 'Daily strength prompt',
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Logged! Your progress was saved.'),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                                label: const Text('I used this today'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => onNavigate(2),
                                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                                label: const Text('More activities'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _TodayChallengeCard(),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Your Top 5 strengths',
                      trailing: TextButton(
                        onPressed: () => controller.latestQuiz == null
                            ? onNavigate(1)
                            : Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => QuizResultScreen(onNavigate: onNavigate),
                                ),
                              ),
                        child: Text(controller.latestQuiz == null ? 'Take quiz' : 'View all'),
                      ),
                      child: controller.topStrengthIds.isEmpty
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Take the short 12-question quiz to uncover your Top 5 character strengths and personalise every prompt.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  onPressed: () => onNavigate(1),
                                  icon: const Icon(Icons.quiz_rounded),
                                  label: const Text('Start strengths quiz'),
                                ),
                              ],
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final String id in controller.topStrengthIds)
                                  StrengthChip(
                                    strengthId: id,
                                    onTap: () => Navigator.of(context).push<void>(
                                      MaterialPageRoute<void>(
                                        builder: (_) => QuizResultScreen(onNavigate: onNavigate),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Quick actions',
                      child: Column(
                        children: <Widget>[
                          _QuickAction(
                            icon: Icons.quiz_rounded,
                            color: AppPalette.purple,
                            title: controller.latestQuiz == null
                                ? 'Discover your strengths'
                                : 'Retake the strengths quiz',
                            subtitle: '12 quick questions, instant Top 5 results',
                            onTap: () => onNavigate(1),
                          ),
                          const Divider(height: 1),
                          _QuickAction(
                            icon: Icons.school_outlined,
                            color: AppPalette.blue,
                            title: 'Study & work activities',
                            subtitle: 'Practical ways to use each strength',
                            onTap: () => onNavigate(2),
                          ),
                          const Divider(height: 1),
                          _QuickAction(
                            icon: Icons.calendar_today_outlined,
                            color: Colors.teal,
                            title: 'Weekly reflection',
                            subtitle: 'See which strengths you used most',
                            onTap: () => onNavigate(3),
                          ),
                          const Divider(height: 1),
                          _QuickAction(
                            icon: Icons.category_outlined,
                            color: Colors.indigo,
                            title: 'Explore all 24 strengths',
                            subtitle: 'Library, search, details and examples',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const StrengthsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Explore StrengthSpotter',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          _FeatureChip(
                            icon: Icons.flag_rounded,
                            label: 'Daily challenges',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyChallengesScreen(),
                              ),
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.school_rounded,
                            label: 'Study planner',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const StudyPlannerScreen(),
                              ),
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.menu_book_rounded,
                            label: 'Daily journal',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const JournalScreen(),
                              ),
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.show_chart_rounded,
                            label: 'Progress charts',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const ProgressChartsScreen(),
                              ),
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.emoji_events_rounded,
                            label: 'Achievements',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const AchievementsScreen(),
                              ),
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.settings_outlined,
                            label: 'Settings',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayChallengeCard extends StatelessWidget {
  const _TodayChallengeCard();

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final DateTime now = DateTime.now();
    final List<DailyChallenge> challenges =
        DailyChallenges.forStrengths(controller.topStrengthIds, now);
    final DailyChallenge first = challenges.first;
    final bool done = controller.isChallengeCompleted(
      DailyChallenges.challengeKey(first.strengthId, now),
    );

    return SectionCard(
      title: "Today's personalised challenge",
      trailing: TextButton(
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const DailyChallengesScreen(),
          ),
        ),
        child: const Text('All 3'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.flag_rounded, color: AppPalette.purple, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  first.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(first.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              StrengthChip(strengthId: first.strengthId, compact: true),
              if (done)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.check_circle_rounded, color: Colors.green, size: 19),
                    SizedBox(width: 4),
                    Text('Completed',
                        style: TextStyle(
                            color: Colors.green, fontWeight: FontWeight.w700)),
                  ],
                )
              else
                ElevatedButton(
                  onPressed: () async {
                    await controller.completeChallenge(first);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Challenge complete! Well done.')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10)),
                  child: const Text('Mark done'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppPalette.purple),
      label: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      backgroundColor: AppPalette.softLavender,
      onPressed: onTap,
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
