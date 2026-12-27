import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';

/// Feature 18: daily journal for experiences, thoughts and achievements.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _experience = TextEditingController();
  final TextEditingController _thoughts = TextEditingController();
  final TextEditingController _achievement = TextEditingController();
  int _mood = 4;

  @override
  void dispose() {
    _title.dispose();
    _experience.dispose();
    _thoughts.dispose();
    _achievement.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppController controller = AppScope.of(context);
    if (_experience.text.trim().isEmpty &&
        _thoughts.text.trim().isEmpty &&
        _achievement.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write at least one line before saving.')),
      );
      return;
    }
    await controller.addJournalEntry(
      title: _title.text,
      experience: _experience.text,
      thoughts: _thoughts.text,
      achievement: _achievement.text,
      mood: _mood,
    );
    if (!mounted) return;
    _title.clear();
    _experience.clear();
    _thoughts.clear();
    _achievement.clear();
    setState(() => _mood = 4);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Journal entry saved privately on your device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const GradientHeader(
              title: 'Daily Journal',
              subtitle: 'Capture experiences, thoughts and small wins',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionCard(
                      title: 'Write today’s entry',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _title,
                            decoration: const InputDecoration(
                                labelText: 'Title (optional)',
                                hintText: 'A moment worth remembering…'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _experience,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'What happened today?',
                              hintText: 'Describe a study, work or personal experience…',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _thoughts,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'What did you think or feel?',
                              hintText: 'Your reflections, ideas or lessons…',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _achievement,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'One achievement, however small',
                              hintText: 'Something you are proud of today…',
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('How was your day?',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              for (int i = 1; i <= 5; i++)
                                _MoodChip(
                                  value: i,
                                  selected: _mood == i,
                                  onTap: () => setState(() => _mood = i),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save journal entry'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Past entries (${controller.journalEntries.length})',
                      child: controller.journalEntries.isEmpty
                          ? const Text(
                              'Your journal entries will appear here. Only you can see them on this device.')
                          : Column(
                              children: <Widget>[
                                for (final entry in controller.journalEntries) ...<Widget>[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: AppPalette.purple.withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                entry.title.isEmpty
                                                    ? entry.date
                                                    : entry.title,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w800),
                                              ),
                                            ),
                                            Text('Mood ${entry.mood}/5',
                                                style: const TextStyle(
                                                    color: AppPalette.purple,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 12)),
                                            IconButton(
                                              onPressed: () =>
                                                  controller.deleteJournalEntry(
                                                      entry.id),
                                              icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  size: 19),
                                              tooltip: 'Delete entry',
                                            ),
                                          ],
                                        ),
                                        if (entry.experience.isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 6),
                                          Text('Experience: ${entry.experience}'),
                                        ],
                                        if (entry.thoughts.isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 6),
                                          Text('Thoughts: ${entry.thoughts}'),
                                        ],
                                        if (entry.achievement.isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 6),
                                          Text('Achievement: ${entry.achievement}',
                                              style: const TextStyle(
                                                  color: AppPalette.blue,
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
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

class _MoodChip extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _MoodChip({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 48,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.purple.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: selected ? AppPalette.purple : Colors.transparent),
          ),
          child: Icon(
            <IconData>[
              Icons.sentiment_very_dissatisfied_rounded,
              Icons.sentiment_dissatisfied_rounded,
              Icons.sentiment_neutral_rounded,
              Icons.sentiment_satisfied_rounded,
              Icons.sentiment_very_satisfied_rounded,
            ][value - 1],
            color: selected ? AppPalette.purple : Colors.grey.shade400,
            size: 26,
          ),
        ),
      );
}
