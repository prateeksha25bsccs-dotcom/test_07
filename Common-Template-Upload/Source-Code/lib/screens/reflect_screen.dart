import 'package:material_ui/material_ui.dart';

import '../data/strengths_catalog.dart';
import '../data/weekly_questions.dart';
import '../services/reflection_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_bar.dart';
import '../widgets/strength_chip.dart';
import 'journal_screen.dart';
import 'progress_charts_screen.dart';

/// Features 9 & 19: weekly reflection, guided questions and strengths report.
class ReflectScreen extends StatefulWidget {
  const ReflectScreen({super.key});

  @override
  State<ReflectScreen> createState() => _ReflectScreenState();
}

class _ReflectScreenState extends State<ReflectScreen> {
  final TextEditingController _winsController = TextEditingController();
  final TextEditingController _challengeController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final Map<String, TextEditingController> _questionControllers =
      <String, TextEditingController>{
    for (final Map<String, String> q in kWeeklyQuestions)
      q['id']!: TextEditingController(),
  };
  int _mood = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final AppController controller = AppScope.of(context);
      final String week = ReflectionService.formatDate(
        ReflectionService.weekStart(DateTime.now()),
      );
      for (final previous in controller.weeklyAnswers) {
        if (previous.weekStart != week) continue;
        for (final MapEntry<String, String> entry in previous.answers.entries) {
          _questionControllers[entry.key]?.text = entry.value;
        }
      }
    });
  }

  @override
  void dispose() {
    _winsController.dispose();
    _challengeController.dispose();
    _noteController.dispose();
    for (final TextEditingController c in _questionControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveAnswers() async {
    final AppController controller = AppScope.of(context);
    final Map<String, String> answers = <String, String>{
      for (final MapEntry<String, TextEditingController> entry
          in _questionControllers.entries)
        if (entry.value.text.trim().isNotEmpty)
          entry.key: entry.value.text.trim(),
    };
    if (answers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Answer at least one question to save.')),
      );
      return;
    }
    await controller.saveWeeklyAnswers(answers);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Weekly reflection questions saved.')),
    );
  }

  Future<void> _save() async {
    final AppController controller = AppScope.of(context);
    await controller.saveReflection(
      wins: _winsController.text.isEmpty
          ? 'Used my strengths in small ways this week.'
          : _winsController.text,
      challenge: _challengeController.text,
      mood: _mood,
      note: _noteController.text,
    );
    if (!mounted) return;
    _winsController.clear();
    _challengeController.clear();
    _noteController.clear();
    setState(() => _mood = 4);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Weekly reflection saved. Nice work!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final DateTime now = DateTime.now();
    final DateTime weekStart = ReflectionService.weekStart(now);
    final DateTime weekEnd = weekStart.add(const Duration(days: 6));
    final List<MapEntry<String, int>> tally = ReflectionService.tallyByStrength(
      ReflectionService.logsForWeek(controller.logs, now),
    );
    final int maxCount = tally.isEmpty ? 1 : tally.first.value;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: 'Weekly Reflection',
              subtitle:
                  'Week of ${weekStart.day}/${weekStart.month} – ${weekEnd.day}/${weekEnd.month}',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionCard(
                      title: 'Most-used strengths this week',
                      trailing: StrengthChip(
                        strengthId: tally.isEmpty ? 'gratitude' : tally.first.key,
                        compact: true,
                      ),
                      child: tally.isEmpty
                          ? const EmptyState(
                              icon: Icons.bar_chart_rounded,
                              title: 'No strength logs yet',
                              message:
                                  'Complete a study or work activity to see your most-used strengths here.',
                            )
                          : Column(
                              children: <Widget>[
                                for (final MapEntry<String, int> entry in tally.take(5)) ...<Widget>[
                                  StrengthBar(
                                    label: strengthName(entry.key),
                                    value: entry.value,
                                    maxValue: maxCount,
                                    color: AppPalette.blue,
                                    suffix: '${entry.value}x',
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Reflect on your week',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _winsController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'What went well?',
                              hintText: 'A moment you used a strength well…',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _challengeController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'What felt challenging?',
                              hintText: 'Where could a strength help next week?',
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'How did your week feel?',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              for (int i = 1; i <= 5; i++)
                                _MoodButton(
                                  value: i,
                                  selected: _mood == i,
                                  onTap: () => setState(() => _mood = i),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _noteController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'One note for next week (optional)',
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save reflection'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Guided weekly questions',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Use these prompts to understand how your strengths shaped your week.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          for (final Map<String, String> q in kWeeklyQuestions) ...<Widget>[
                            TextField(
                              controller: _questionControllers[q['id']],
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: q['question'],
                                hintText: q['hint'],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          ElevatedButton.icon(
                            onPressed: _saveAnswers,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save answers'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'More ways to reflect',
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.menu_book_rounded,
                                color: AppPalette.purple),
                            title: const Text('Daily journal'),
                            subtitle: const Text(
                                'Record experiences, thoughts and achievements'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const JournalScreen(),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.show_chart_rounded,
                                color: AppPalette.blue),
                            title: const Text('Progress charts'),
                            subtitle: const Text('Weekly and monthly visual reports'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const ProgressChartsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Past reflections (${controller.reflections.length})',
                      child: controller.reflections.isEmpty
                          ? Text(
                              'Your saved weekly reflections will appear here.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: <Widget>[
                                for (final reflection in controller.reflections)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: 0.07),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              Text(
                                                'Week of ${reflection.weekStart}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w800),
                                              ),
                                              const Spacer(),
                                              Text(
                                                'Mood ${reflection.mood}/5',
                                                style: TextStyle(
                                                  color: AppPalette.purple,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text('Win: ${reflection.wins}'),
                                          if (reflection.challenge.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Text(
                                                  'Challenge: ${reflection.challenge}'),
                                            ),
                                          if (reflection.note.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Text('Note: ${reflection.note}'),
                                            ),
                                        ],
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

class _MoodButton extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _MoodButton({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppPalette.purple : Colors.grey.shade400;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 50,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppPalette.purple.withValues(alpha: 0.14) : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppPalette.purple : Colors.transparent),
        ),
        child: Icon(
          <IconData>[
            Icons.sentiment_very_dissatisfied_rounded,
            Icons.sentiment_dissatisfied_rounded,
            Icons.sentiment_neutral_rounded,
            Icons.sentiment_satisfied_rounded,
            Icons.sentiment_very_satisfied_rounded,
          ][value - 1],
          color: color,
          size: 28,
        ),
      ),
    );
  }
}
