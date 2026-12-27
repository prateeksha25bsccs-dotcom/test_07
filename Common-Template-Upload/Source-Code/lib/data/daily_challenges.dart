import '../models/daily_challenge.dart';
import '../services/reflection_service.dart';

/// Feature 15: deterministic daily challenges personalised to the user's Top 5.
/// Each day picks 3 challenges rotating across the user's strongest strengths.
class DailyChallenges {
  static const List<Map<String, dynamic>> _templates = <Map<String, dynamic>>[
    <String, dynamic>{
      'min': 5,
      'context': 'study',
      'title': 'Spark one curious question',
      'description':
          'Write one genuine "why" question about what you are studying and spend five minutes finding an answer.',
    },
    <String, dynamic>{
      'min': 15,
      'context': 'study',
      'title': 'Build a focused study block',
      'description':
          'Set a 15-minute timer, silence distractions and complete one concrete piece of your next assignment.',
    },
    <String, dynamic>{
      'min': 10,
      'context': 'work',
      'title': 'Share one thoughtful appreciation',
      'description':
          'Thank a classmate or colleague by name for something specific they did that helped you.',
    },
    <String, dynamic>{
      'min': 10,
      'context': 'work',
      'title': 'Make one brave contribution',
      'description':
          'Offer an honest idea, question or helpful status update in your next conversation or meeting.',
    },
    <String, dynamic>{
      'min': 10,
      'context': 'study',
      'title': 'Translate a strength into a plan',
      'description':
          'Write down one small step for tomorrow where this strength can make a real difference.',
    },
    <String, dynamic>{
      'min': 20,
      'context': 'work',
      'title': 'Collaborate on one blocker',
      'description':
          'Ask someone what is slowing them down and offer one practical thing you can do to help.',
    },
  ];

  static String challengeKey(String strengthId, DateTime date) =>
      '$strengthId|${ReflectionService.formatDate(date)}';

  static List<DailyChallenge> forStrengths(
    List<String> topStrengthIds,
    DateTime date,
  ) {
    final List<String> strengths = topStrengthIds.isEmpty
        ? const <String>['gratitude', 'curiosity', 'perseverance']
        : topStrengthIds.take(5).toList();
    final int daySeed = date.year * 10000 + date.month * 100 + date.day;

    return List<DailyChallenge>.generate(3, (int i) {
      final String strengthId = strengths[(daySeed + i) % strengths.length];
      final Map<String, dynamic> template =
          _templates[(daySeed + i * 2) % _templates.length];
      return DailyChallenge(
        id: '${ReflectionService.formatDate(date)}_$i',
        strengthId: strengthId,
        title: template['title'] as String,
        description: template['description'] as String,
        minutes: template['min'] as int,
        context: template['context'] as String,
        date: ReflectionService.formatDate(date),
      );
    });
  }
}
