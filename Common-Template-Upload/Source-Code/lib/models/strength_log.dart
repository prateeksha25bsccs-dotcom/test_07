enum LogContext { study, work, life }

extension LogContextX on LogContext {
  String get label => switch (this) {
        LogContext.study => 'Study',
        LogContext.work => 'Work',
        LogContext.life => 'Life',
      };

  static LogContext fromString(String value) => switch (value) {
        'work' => LogContext.work,
        'life' => LogContext.life,
        _ => LogContext.study,
      };
}

/// A recorded instance of using a character strength.
class StrengthLog {
  final String id;
  final String date; // yyyy-MM-dd
  final String strengthId;
  final LogContext context;
  final String activityTitle;
  final String note;

  const StrengthLog({
    required this.id,
    required this.date,
    required this.strengthId,
    required this.context,
    required this.activityTitle,
    this.note = '',
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'strengthId': strengthId,
        'context': context.name,
        'activityTitle': activityTitle,
        'note': note,
      };

  factory StrengthLog.fromJson(Map<String, dynamic> json) => StrengthLog(
        id: json['id'] as String,
        date: json['date'] as String,
        strengthId: json['strengthId'] as String,
        context: LogContextX.fromString(json['context'] as String),
        activityTitle: json['activityTitle'] as String,
        note: (json['note'] as String?) ?? '',
      );
}
