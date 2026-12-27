import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/strengths_catalog.dart';
import '../models/strength_log.dart';
import '../services/reflection_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_bar.dart';
import '../widgets/strength_chip.dart';
import 'achievements_screen.dart';
import 'daily_challenges_screen.dart';
import 'journal_screen.dart';
import 'progress_charts_screen.dart';
import 'quiz_result_screen.dart';
import 'settings_screen.dart';
import 'study_planner_screen.dart';

/// Feature 10: personal dashboard with quiz results and progress reports.
class DashboardScreen extends StatelessWidget {
  final void Function(int index) onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final String name = controller.currentUser?.name ?? 'Friend';
    final int studyCount = controller.logs
        .where((l) => l.context == LogContext.study)
        .length;
    final int workCount = controller.logs
        .where((l) => l.context == LogContext.work)
        .length;
    final List<MapEntry<String, int>> weeklyTally = ReflectionService.tallyByStrength(
      ReflectionService.logsForWeek(controller.logs, DateTime.now()),
    );
    final int maxWeekly = weeklyTally.isEmpty ? 1 : weeklyTally.first.value;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: 'My Dashboard',
              subtitle: '$name  •  Progress saved on this device',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      final ThemeMode next = switch (controller.themeMode) {
                        ThemeMode.system => ThemeMode.light,
                        ThemeMode.light => ThemeMode.dark,
                        ThemeMode.dark => ThemeMode.system,
                      };
                      controller.setThemeMode(next);
                    },
                    icon: Icon(
                      controller.themeMode == ThemeMode.dark
                          ? Icons.dark_mode_rounded
                          : controller.themeMode == ThemeMode.light
                              ? Icons.light_mode_rounded
                              : Icons.brightness_auto_rounded,
                      color: AppPalette.white,
                    ),
                    tooltip: 'Change theme',
                  ),
                  IconButton(
                    onPressed: () => _confirmSignOut(context, controller),
                    icon: const Icon(Icons.logout_rounded, color: AppPalette.white),
                    tooltip: 'Sign out',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionCard(
                      title: 'Your Top 5 strengths',
                      trailing: TextButton(
                        onPressed: () => controller.latestQuiz == null
                            ? onNavigate(1)
                            : Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => QuizResultScreen(
                                    onNavigate: onNavigate,
                                  ),
                                ),
                              ),
                        child: Text(controller.latestQuiz == null ? 'Take quiz' : 'Details'),
                      ),
                      child: controller.latestQuiz == null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text('Complete the quiz to see your strengths profile.'),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => onNavigate(1),
                                  child: const Text('Start strengths quiz'),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                for (int i = 0;
                                    i < controller.latestQuiz!.topStrengthIds.length;
                                    i++) ...<Widget>[
                                  StrengthBar(
                                    label:
                                        '#${i + 1}  ${strengthName(controller.latestQuiz!.topStrengthIds[i])}',
                                    value:
                                        controller.latestQuiz!.scores[controller
                                                .latestQuiz!.topStrengthIds[i]] ??
                                            0,
                                    maxValue: 100,
                                    color: AppPalette.strengthColors[i %
                                        AppPalette.strengthColors.length],
                                    suffix: '${controller.latestQuiz!.scores[controller
                                                .latestQuiz!.topStrengthIds[i]] ?? 0}%',
                                  ),
                                  const SizedBox(height: 11),
                                ],
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Last quiz: '
                                    '${controller.latestQuiz!.takenAt.day}/${controller.latestQuiz!.takenAt.month}/${controller.latestQuiz!.takenAt.year}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Progress report',
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.55,
                        children: <Widget>[
                          _MetricTile(
                              icon: Icons.check_circle_rounded,
                              label: 'Strength logs',
                              value: '${controller.logs.length}',
                              color: AppPalette.purple),
                          _MetricTile(
                              icon: Icons.school_outlined,
                              label: 'Study actions',
                              value: '$studyCount',
                              color: AppPalette.blue),
                          _MetricTile(
                              icon: Icons.work_outline_rounded,
                              label: 'Work actions',
                              value: '$workCount',
                              color: Colors.teal),
                          _MetricTile(
                              icon: Icons.local_fire_department_rounded,
                              label: 'Day streak',
                              value: '${controller.streakDays}',
                              color: Colors.orange),
                          _MetricTile(
                              icon: Icons.edit_note_rounded,
                              label: 'Reflections',
                              value: '${controller.reflections.length}',
                              color: Colors.indigo),
                          _MetricTile(
                              icon: Icons.quiz_outlined,
                              label: 'Quizzes taken',
                              value: '${controller.quizResults.length}',
                              color: Colors.pink),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Most-used strengths this week',
                      child: weeklyTally.isEmpty
                          ? Text(
                              'No activity logs this week yet. Head to Activities to get started.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: <Widget>[
                                for (final MapEntry<String, int> entry
                                    in weeklyTally.take(5)) ...<Widget>[
                                  StrengthBar(
                                    label: strengthName(entry.key),
                                    value: entry.value,
                                    maxValue: maxWeekly,
                                    color: AppPalette.blue,
                                    suffix: '${entry.value}x',
                                  ),
                                  const SizedBox(height: 11),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Quiz history (${controller.quizResults.length})',
                      child: controller.quizResults.isEmpty
                          ? const EmptyState(
                              icon: Icons.history_rounded,
                              title: 'No quiz history',
                              message: 'Your completed quizzes will be listed here.',
                            )
                          : Column(
                              children: <Widget>[
                                for (final result
                                    in controller.quizResults.reversed) ...<Widget>[
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.quiz_rounded,
                                        color: AppPalette.purple),
                                    title: Text(
                                      '${result.takenAt.day}/${result.takenAt.month}/${result.takenAt.year}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Wrap(
                                      spacing: 5,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        for (final String id
                                            in result.topStrengthIds.take(3))
                                          StrengthChip(
                                              strengthId: id, compact: true),
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 1),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Your toolkit',
                      child: Column(
                        children: <Widget>[
                          _ToolTile(
                            icon: Icons.flag_rounded,
                            color: AppPalette.purple,
                            title: 'Daily challenges',
                            subtitle: 'Personalised from your Top 5 strengths',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyChallengesScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          _ToolTile(
                            icon: Icons.school_outlined,
                            color: AppPalette.blue,
                            title: 'Study planner',
                            subtitle: '${controller.studyTasks.length} strengths-based tasks',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const StudyPlannerScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          _ToolTile(
                            icon: Icons.menu_book_rounded,
                            color: Colors.teal,
                            title: 'Daily journal',
                            subtitle: '${controller.journalEntries.length} private entries',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const JournalScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          _ToolTile(
                            icon: Icons.show_chart_rounded,
                            color: Colors.indigo,
                            title: 'Progress charts',
                            subtitle: 'Weekly and monthly trends',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const ProgressChartsScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          _ToolTile(
                            icon: Icons.emoji_events_rounded,
                            color: Colors.amber,
                            title: 'Achievements',
                            subtitle:
                                '${controller.unlockedBadgeCount} badges unlocked',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const AchievementsScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          _ToolTile(
                            icon: Icons.settings_outlined,
                            color: AppPalette.purple,
                            title: 'Settings & privacy',
                            subtitle: 'Profile, reminders, data and layout',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Appearance & data',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const Text('Theme',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          SegmentedButton<ThemeMode>(
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system, label: Text('System')),
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light, label: Text('Light')),
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark, label: Text('Dark')),
                            ],
                            selected: <ThemeMode>{controller.themeMode},
                            onSelectionChanged: (Set<ThemeMode> selection) =>
                                controller.setThemeMode(selection.first),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              OutlinedButton.icon(
                                onPressed: () => _showExport(context, controller),
                                icon: const Icon(Icons.share_outlined),
                                label: const Text('Export data'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _confirmClear(context, controller),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Clear progress'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () => _confirmSignOut(context, controller),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign out'),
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

  void _showExport(BuildContext context, AppController controller) {
    final String json = controller.exportData();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Your data'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(json, style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Progress copied to clipboard.')),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, AppController controller) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Clear progress?'),
        content: const Text(
          'This removes your quiz results, activity logs and reflections from this device. '
          'Your account stays signed in.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.clearProgress();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AppController controller) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your progress is saved on this device and will be here when you sign back in.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.signOut();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil<void>(
                  '/welcome',
                  (Route<dynamic> _) => false,
                );
              }
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      );
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  )),
        ],
      ),
    );
  }
}
