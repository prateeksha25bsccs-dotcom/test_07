/// One of the VIA-inspired character strengths.
/// The first 12 powers the quiz; the full library contains 24 strengths.
class Strength {
  final String id;
  final String name;
  final String category;
  final String description;
  final String studyTip;
  final String workTip;
  final int colorIndex;
  final String example;
  final String benefits;
  final String realLifeApplications;

  const Strength({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.studyTip,
    required this.workTip,
    required this.colorIndex,
    this.example = '',
    this.benefits = '',
    this.realLifeApplications = '',
  });

  String get displayExample =>
      example.isEmpty ? 'Study: $studyTip  •  Work: $workTip' : example;

  String get displayBenefits =>
      benefits.isEmpty
          ? 'Leaning on $name helps you $description'
          : benefits;

  String get displayApplications =>
      realLifeApplications.isEmpty
          ? 'In study — $studyTip\nAt work — $workTip'
          : realLifeApplications;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'studyTip': studyTip,
        'workTip': workTip,
        'colorIndex': colorIndex,
        'example': example,
        'benefits': benefits,
        'realLifeApplications': realLifeApplications,
      };
}
