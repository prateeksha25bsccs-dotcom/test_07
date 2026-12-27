/// Feature 18: a private daily journal entry.
class JournalEntry {
  final String id;
  final String date;
  final String title;
  final String experience;
  final String thoughts;
  final String achievement;
  final int mood;
  final DateTime createdAt;

  const JournalEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.experience,
    required this.thoughts,
    required this.achievement,
    required this.mood,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'title': title,
        'experience': experience,
        'thoughts': thoughts,
        'achievement': achievement,
        'mood': mood,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        date: json['date'] as String,
        title: (json['title'] as String?) ?? '',
        experience: (json['experience'] as String?) ?? '',
        thoughts: (json['thoughts'] as String?) ?? '',
        achievement: (json['achievement'] as String?) ?? '',
        mood: (json['mood'] as num?)?.toInt() ?? 4,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
