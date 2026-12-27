import 'package:material_ui/material_ui.dart';

import '../data/daily_challenges.dart';
import '../data/strengths_catalog.dart';
import '../models/daily_challenge.dart';
import '../models/strength.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/strength_chip.dart';
import 'strength_detail_screen.dart';

/// Feature 15: personalised daily challenges based on the user's Top 5 strengths.
class DailyChallengesScreen extends StatelessWidget {
  const DailyChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final DateTime now = DateTime.now();
    final List<DailyChallenge> challenges =
        DailyChallenges.forStrengths(controller.topStrengthIds, now);
    final int completedToday = challenges
        .where((DailyChallenge c) =>
            controller.isChallengeCompleted(
                DailyChallenges.challengeKey(c.strengthId, now)))
        .length;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: "Today's Challenges",
              subtitle: 'Personalised from your Top 5 strengths • '
                  '${now.day}/${now.month}/${now.year}',
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.flag_rounded,
                          color: AppPalette.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$completedToday of ${challenges.length} challenges completed',
                        style: const TextStyle(
                          color: AppPalette.white,
                          fontWeight: FontWeight.w700,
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
                    Text(
                      controller.topStrengthIds.isEmpty
                          ? 'Take the quiz to personalise these challenges to your Top 5 strengths. '
                              'Here are three gentle starter challenges for today.'
                          : 'Small, strengths-based actions you can finish today.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    for (final DailyChallenge challenge in challenges) ...<Widget>[
                      _ChallengeCard(challenge: challenge),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'New challenges appear every day and are saved to your progress report.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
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

class _ChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;

  const _ChallengeCard({required this.challenge});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final bool done = controller.isChallengeCompleted(
      DailyChallenges.challengeKey(challenge.strengthId, DateTime.tryParse(challenge.date) ?? DateTime.now()),
    );
    final Strength? strength = allStrengthById(challenge.strengthId);
    final Color color = strength == null
        ? AppPalette.purple
        : AppPalette.strengthColors[
            strength.colorIndex % AppPalette.strengthColors.length];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.flag_rounded, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        challenge.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      const SizedBox(height: 4),
                      StrengthChip(
                          strengthId: challenge.strengthId, compact: true),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(challenge.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(challenge.context == 'study'
                    ? Icons.school_outlined
                    : Icons.work_outline_rounded,
                    size: 16, color: AppPalette.blue),
                const SizedBox(width: 5),
                Text('${challenge.minutes} min • ${challenge.context}',
                    style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                if (done)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.check_circle_rounded,
                          color: Colors.green, size: 20),
                      SizedBox(width: 5),
                      Text('Done',
                          style: TextStyle(
                              color: Colors.green, fontWeight: FontWeight.w700)),
                    ],
                  )
                else
                  ElevatedButton(
                    onPressed: () async {
                      await controller.completeChallenge(challenge);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Challenge complete! Saved to your progress.'),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10)),
                    child: const Text('Complete'),
                  ),
              ],
            ),
            if (strength != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => StrengthDetailScreen(strength: strength),
                    ),
                  ),
                  child: Text('About ${strength.name}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
