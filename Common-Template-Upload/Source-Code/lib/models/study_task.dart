/// Feature 16: a study task intentionally linked to a character strength.
class StudyTask {
  final String id;
  final String title;
  final String subject;
  final String dueDate;
  final String strengthId;
  final int minutes;
  final bool done;
  final DateTime createdAt;

  const StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.strengthId,
    required this.minutes,
    required this.done,
    required this.createdAt,
  });

  StudyTask copyWith({bool? done}) => StudyTask(
        id: id,
        title: title,
        subject: subject,
        dueDate: dueDate,
        strengthId: strengthId,
        minutes: minutes,
        done: done ?? this.done,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subject': subject,
        'dueDate': dueDate,
        'strengthId': strengthId,
        'minutes': minutes,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
        id: json['id'] as String,
        title: (json['title'] as String?) ?? '',
        subject: (json['subject'] as String?) ?? '',
        dueDate: (json['dueDate'] as String?) ?? '',
        strengthId: (json['strengthId'] as String?) ?? 'perseverance',
        minutes: (json['minutes'] as num?)?.toInt() ?? 25,
        done: (json['done'] as bool?) ?? false,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
