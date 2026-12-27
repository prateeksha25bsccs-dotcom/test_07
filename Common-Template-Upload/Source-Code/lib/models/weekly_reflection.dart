/// A guided weekly reflection entry.
class WeeklyReflection {
  final String weekStart; // yyyy-MM-dd (Monday)
  final String wins;
  final String challenge;
  final int mood; // 1..5
  final String note;
  final DateTime createdAt;

  const WeeklyReflection({
    required this.weekStart,
    required this.wins,
    required this.challenge,
    required this.mood,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'weekStart': weekStart,
        'wins': wins,
        'challenge': challenge,
        'mood': mood,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WeeklyReflection.fromJson(Map<String, dynamic> json) => WeeklyReflection(
        weekStart: json['weekStart'] as String,
        wins: json['wins'] as String,
        challenge: json['challenge'] as String,
        mood: (json['mood'] as num).toInt(),
        note: (json['note'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
