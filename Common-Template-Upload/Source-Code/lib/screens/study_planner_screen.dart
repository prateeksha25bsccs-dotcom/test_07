import 'package:material_ui/material_ui.dart';

import '../data/strengths_catalog.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_chip.dart';

/// Feature 16: create study tasks intentionally linked to character strengths.
class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _minutes = TextEditingController(text: '25');
  String _strengthId = 'perseverance';
  DateTime? _dueDate;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Future<void> _addTask() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Give your study task a short title.');
      return;
    }
    final int minutes = int.tryParse(_minutes.text.trim()) ?? 25;
    final DateTime due = _dueDate ?? DateTime.now();
    final String dueIso =
        '${due.year.toString().padLeft(4, '0')}-'
        '${due.month.toString().padLeft(2, '0')}-'
        '${due.day.toString().padLeft(2, '0')}';
    final AppController controller = AppScope.of(context);
    await controller.addStudyTask(
      title: title,
      subject: _subject.text.trim(),
      dueDate: dueIso,
      strengthId: _strengthId,
      minutes: minutes.clamp(5, 240),
    );
    if (!mounted) return;
    _title.clear();
    _subject.clear();
    _minutes.text = '25';
    setState(() {
      _dueDate = null;
      _error = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Study task added to your planner.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final List<String> choices = controller.topStrengthIds.isEmpty
        ? kStrengths.map((s) => s.id).toList()
        : <String>[
            ...controller.topStrengthIds,
            for (final s in kStrengths)
              if (!controller.topStrengthIds.contains(s.id)) s.id,
          ];
    final int doneCount =
        controller.studyTasks.where((task) => task.done).length;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: 'Study Planner',
              subtitle: 'Plan with your character strengths',
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$doneCount of ${controller.studyTasks.length} tasks completed',
                    style: const TextStyle(
                      color: AppPalette.white,
                      fontWeight: FontWeight.w700,
                    ),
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
                      title: 'New strengths-based task',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _title,
                            decoration: const InputDecoration(
                              labelText: 'Task',
                              hintText: 'e.g. Draft literature review outline',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _subject,
                            decoration: const InputDecoration(
                              labelText: 'Subject or course (optional)',
                              hintText: 'e.g. Psychology 201',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickDate,
                                  icon: const Icon(Icons.calendar_today_outlined),
                                  label: Text(_dueDate == null
                                      ? 'Due today'
                                      : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 100,
                                child: TextField(
                                  controller: _minutes,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                      labelText: 'Minutes'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Which strength will you use?',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (final String id in choices.take(8))
                                ChoiceChip(
                                  label: Text(allStrengthName(id).split(' ').first),
                                  selected: _strengthId == id,
                                  selectedColor: AppPalette.purple,
                                  labelStyle: TextStyle(
                                    color: _strengthId == id
                                        ? AppPalette.white
                                        : null,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _strengthId = id),
                                ),
                            ],
                          ),
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: 10),
                            Text(_error!,
                                style: const TextStyle(color: Colors.redAccent)),
                          ],
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _addTask,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add to planner'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Your study tasks (${controller.studyTasks.length})',
                      child: controller.studyTasks.isEmpty
                          ? const Text(
                              'No tasks yet. Add one above and link it to a strength you want to practise.')
                          : Column(
                              children: <Widget>[
                                for (final task in controller.studyTasks) ...<Widget>[
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Checkbox(
                                      value: task.done,
                                      onChanged: (_) =>
                                          controller.toggleStudyTask(task.id),
                                    ),
                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        decoration: task.done
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 5),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: <Widget>[
                                          StrengthChip(
                                              strengthId: task.strengthId,
                                              compact: true),
                                          Text(
                                            '${task.minutes} min • Due ${task.dueDate}'
                                            '${task.subject.isEmpty ? '' : ' • ${task.subject}'}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: IconButton(
                                      onPressed: () =>
                                          controller.deleteStudyTask(task.id),
                                      icon: const Icon(Icons.delete_outline_rounded,
                                          size: 20),
                                      tooltip: 'Delete task',
                                    ),
                                  ),
                                  const Divider(height: 1),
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
