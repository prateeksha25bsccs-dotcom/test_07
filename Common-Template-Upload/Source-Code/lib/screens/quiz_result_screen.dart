import 'package:material_ui/material_ui.dart';

import '../data/strengths_catalog.dart';
import '../models/quiz_result.dart';
import '../models/strength.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/gradient_header.dart';
import '../widgets/strength_bar.dart';
import '../widgets/strength_chip.dart';
import 'strength_detail_screen.dart';
import 'strengths_screen.dart';

/// Features 4 & 5: Top 5 strengths with descriptions, study and work tips.
class QuizResultScreen extends StatelessWidget {
  final void Function(int index)? onNavigate;

  const QuizResultScreen({super.key, this.onNavigate});

  void _goToTab(BuildContext context, int index) {
    final void Function(int)? navigate = onNavigate;
    if (navigate == null) return;
    Navigator.of(context).pop();
    navigate(index);
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final QuizResult? result = controller.latestQuiz;

    return Scaffold(
      body: result == null
          ? SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const GradientHeader(
                    title: 'Your Top 5 strengths',
                    subtitle: 'Results appear after your quiz',
                  ),
                  EmptyState(
                    icon: Icons.quiz_rounded,
                    title: 'No quiz results yet',
                    message: 'Complete the 12-question strengths quiz to reveal your Top 5 character strengths.',
                    action: ElevatedButton.icon(
                      onPressed: () => _goToTab(context, 1),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Take the quiz'),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GradientHeader(
                    title: 'Your Top 5 Strengths',
                    subtitle:
                        'Measured on ${_formatDate(result.takenAt)}  •  Tap a strength for details',
                    trailing: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: AppPalette.white),
                      tooltip: 'Close',
                    ),
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          for (final String id in result.topStrengthIds.take(3))
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: StrengthChip(strengthId: id, compact: true),
                            ),
                        ],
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
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Strength profile',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Scores show how strongly each strength showed up in your answers.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 18),
                                  for (int i = 0; i < result.topStrengthIds.length; i++) ...<Widget>[
                                    _ResultRow(
                                      rank: i + 1,
                                      strengthId: result.topStrengthIds[i],
                                      score: result.scores[result.topStrengthIds[i]] ?? 0,
                                    ),
                                    if (i < result.topStrengthIds.length - 1)
                                      const SizedBox(height: 14),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Explore each strength',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  for (final String id in result.topStrengthIds)
                                    _StrengthDetailTile(strengthId: id),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: () => _goToTab(context, 2),
                            icon: const Icon(Icons.fitness_center_rounded),
                            label: const Text('Put these strengths into action'),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const StrengthsScreen(),
                                    ),
                                  ),
                                  icon: const Icon(Icons.category_outlined),
                                  label: const Text('All 24 strengths'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () => _goToTab(context, 1),
                            child: const Text('Retake the quiz'),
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

  static String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}

class _ResultRow extends StatelessWidget {
  final int rank;
  final String strengthId;
  final int score;

  const _ResultRow({
    required this.rank,
    required this.strengthId,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final Strength? strength = strengthById(strengthId);
    final Color color = strength == null
        ? AppPalette.purple
        : AppPalette.strengthColors[strength.colorIndex % AppPalette.strengthColors.length];
    return Row(
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Text('#$rank',
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StrengthBar(
            label: strengthName(strengthId),
            value: score,
            maxValue: 100,
            color: color,
            suffix: '$score%',
          ),
        ),
      ],
    );
  }
}

class _StrengthDetailTile extends StatelessWidget {
  final String strengthId;

  const _StrengthDetailTile({required this.strengthId});

  @override
  Widget build(BuildContext context) {
    final Strength? strength = strengthById(strengthId);
    if (strength == null) return const SizedBox.shrink();
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
      title: Text(
        strength.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(strength.category),
      children: <Widget>[
        Text(strength.description, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 10),
        _TipLine(icon: Icons.school_outlined, label: 'In study', text: strength.studyTip),
        const SizedBox(height: 8),
        _TipLine(icon: Icons.work_outline_rounded, label: 'At work', text: strength.workTip),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => StrengthDetailScreen(strength: strength),
              ),
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Full strength details'),
          ),
        ),
      ],
    );
  }
}

class _TipLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;

  const _TipLine({
    required this.icon,
    required this.label,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: AppPalette.purple),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: <TextSpan>[
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
