/// Feature 19: structured answers to weekly reflection questions.
class WeeklyAnswers {
  final String weekStart;
  final Map<String, String> answers;
  final DateTime createdAt;

  const WeeklyAnswers({
    required this.weekStart,
    required this.answers,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'weekStart': weekStart,
        'answers': answers,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WeeklyAnswers.fromJson(Map<String, dynamic> json) => WeeklyAnswers(
        weekStart: json['weekStart'] as String,
        answers: Map<String, String>.from(
          (json['answers'] as Map<dynamic, dynamic>? ?? <dynamic, dynamic>{})
              .map((dynamic key, dynamic value) =>
                  MapEntry(key.toString(), value.toString())),
        ),
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
