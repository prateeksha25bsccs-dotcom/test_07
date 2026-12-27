import 'package:material_ui/material_ui.dart';

import '../data/activities_catalog.dart';
import '../models/strength.dart';
import '../models/strength_log.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';

/// Feature 14: meaning, benefits, examples and real-life applications of a strength.
class StrengthDetailScreen extends StatelessWidget {
  final Strength strength;

  const StrengthDetailScreen({super.key, required this.strength});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final Color color = AppPalette.strengthColors[
        strength.colorIndex % AppPalette.strengthColors.length];
    final List<StrengthActivity> related = kAllActivities
        .where((StrengthActivity a) => a.strengthId == strength.id)
        .toList();
    final bool isTopStrength = controller.topStrengthIds.contains(strength.id);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: strength.name,
              subtitle: strength.category,
              trailing: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close_rounded, color: AppPalette.white),
                tooltip: 'Close',
              ),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppPalette.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.auto_awesome_rounded,
                              color: AppPalette.white, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            isTopStrength ? 'In your Top 5' : 'Library strength',
                            style: const TextStyle(
                              color: AppPalette.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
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
                    SectionCard(
                      title: 'What it means',
                      child: Text(
                        strength.description,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.55,
                            ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Why it helps',
                      child: Text(
                        strength.displayBenefits,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Real-life example',
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(Icons.lightbulb_outline_rounded, color: color),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                strength.displayExample,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Apply it in real life',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strength.displayApplications,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  height: 1.55,
                                ),
                          ),
                          const SizedBox(height: 14),
                          _TipTile(
                            icon: Icons.school_outlined,
                            label: 'In study',
                            text: strength.studyTip,
                            color: AppPalette.blue,
                          ),
                          const SizedBox(height: 10),
                          _TipTile(
                            icon: Icons.work_outline_rounded,
                            label: 'At work',
                            text: strength.workTip,
                            color: color,
                          ),
                        ],
                      ),
                    ),
                    if (related.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 14),
                      SectionCard(
                        title: 'Try an activity for this strength',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final StrengthActivity activity in related)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  activity.context == LogContext.study
                                      ? Icons.school_outlined
                                      : Icons.work_outline_rounded,
                                  color: color,
                                ),
                                title: Text(activity.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(activity.description),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () async {
                                  await controller.toggleActivity(activity);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          controller.isActivityCompleted(activity.id)
                                              ? 'Logged! Well done.'
                                              : 'Removed from your log.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await controller.logStrength(
                          strengthId: strength.id,
                          context: DateTime.now().weekday.isEven
                              ? LogContext.study
                              : LogContext.work,
                          activityTitle: 'Used ${strength.name} today',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Saved! You used this strength today.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('I used this strength today'),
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

class _TipTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color color;

  const _TipTile({
    required this.icon,
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium,
                children: <TextSpan>[
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      );
}
