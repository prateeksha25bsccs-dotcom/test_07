import 'package:material_ui/material_ui.dart';

import '../data/quiz_questions.dart';
import '../models/quiz_question.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_chip.dart';
import 'quiz_result_screen.dart';

/// Feature 3: interactive 12-question character strengths quiz.
class QuizScreen extends StatefulWidget {
  final void Function(int index) onNavigate;

  const QuizScreen({super.key, required this.onNavigate});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _started = false;
  int _index = 0;
  final Map<String, int> _answers = <String, int>{};

  void _start() => setState(() {
        _started = true;
        _index = 0;
        _answers.clear();
      });

  Future<void> _finish() async {
    final AppController controller = AppScope.of(context);
    await controller.submitQuiz(Map<String, int>.from(_answers));
    if (!mounted) return;
    setState(() {
      _started = false;
      _index = 0;
      _answers.clear();
    });
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(onNavigate: widget.onNavigate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    if (!_started) return _buildIntro(context, controller);
    return _buildQuestion(context);
  }

  Widget _buildIntro(BuildContext context, AppController controller) {
    final bool hasResult = controller.latestQuiz != null;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const GradientHeader(
              title: 'Discover your strengths',
              subtitle: 'Positive psychology, in 12 quick questions',
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _IntroBadge(icon: Icons.timer_outlined, label: '2 minutes'),
                    SizedBox(width: 10),
                    _IntroBadge(icon: Icons.quiz_outlined, label: '12 questions'),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  children: <Widget>[
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            hasResult ? 'Ready for a fresh check-in?' : 'How it works',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            hasResult
                                ? 'Your character strengths can grow with practice. Retake the quiz to see how your profile has shifted since your last attempt.'
                                : 'For each statement, choose how much it sounds like you — from "Not like me" to "Very much like me". Your answers reveal your Top 5 character strengths, with practical ideas for study and work.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
                          ),
                          const SizedBox(height: 18),
                          if (hasResult && controller.latestQuiz != null)
                            Wrap(
                              spacing: 8,
                              children: <Widget>[
                                for (final String id in controller.latestQuiz!.topStrengthIds)
                                  StrengthChip(strengthId: id, compact: true),
                              ],
                            ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _start,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(hasResult ? 'Retake quiz' : 'Start quiz'),
                            ),
                          ),
                          if (hasResult) ...<Widget>[
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => QuizResultScreen(onNavigate: widget.onNavigate),
                                  ),
                                ),
                                child: const Text('View last results'),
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

  Widget _buildQuestion(BuildContext context) {
    final QuizQuestion question = kQuizQuestions[_index];
    final double progress = (_index + 1) / kQuizQuestions.length;
    final int? selected = _answers[question.strengthId];
    final bool isLast = _index == kQuizQuestions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1} of ${kQuizQuestions.length}'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Exit quiz',
          onPressed: () => setState(() {
            _started = false;
            _answers.clear();
          }),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  color: AppPalette.violet,
                  backgroundColor: AppPalette.softLavender,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 26),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppPalette.purple, size: 28),
                      const SizedBox(height: 14),
                      Text(
                        question.prompt,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                      ),
                      const SizedBox(height: 22),
                      for (int i = 0; i < kLikertLabels.length; i++) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _OptionButton(
                            label: kLikertLabels[i],
                            value: i + 1,
                            selected: selected == i + 1,
                            onTap: () => setState(
                              () => _answers[question.strengthId] = i + 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _index == 0
                        ? null
                        : () => setState(() => _index -= 1),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: selected == null
                        ? null
                        : isLast
                            ? _finish
                            : () => setState(() => _index += 1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(isLast ? 'See my strengths' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : scheme.surfaceContainerLowest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline.withValues(alpha: 0.25),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? scheme.primary : scheme.surfaceContainerHighest,
              ),
              child: Text(
                '$value',
                style: TextStyle(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected) Icon(Icons.check_circle_rounded, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

class _IntroBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _IntroBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppPalette.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppPalette.white, size: 16),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: AppPalette.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
