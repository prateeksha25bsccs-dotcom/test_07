/// Feature 15: a personalised daily challenge based on a user's Top 5 strengths.
class DailyChallenge {
  final String id;
  final String strengthId;
  final String title;
  final String description;
  final int minutes;
  final String context; // 'study' or 'work'
  final String date;

  const DailyChallenge({
    required this.id,
    required this.strengthId,
    required this.title,
    required this.description,
    required this.minutes,
    required this.context,
    required this.date,
  });
}
