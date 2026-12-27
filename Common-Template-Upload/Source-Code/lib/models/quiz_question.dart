/// A short Likert-scale quiz item mapped to one character strength.
class QuizQuestion {
  final String id;
  final String prompt;
  final String strengthId;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.strengthId,
  });
}
