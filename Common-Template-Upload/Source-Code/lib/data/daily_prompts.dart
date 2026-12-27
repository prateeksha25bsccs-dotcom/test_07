/// Rotating motivational lines and strength-specific daily prompts.
const List<String> kMotivationalQuotes = <String>[
  'Small, strengths-based actions build lasting well-being.',
  'What you practise grows — start with what is already strong in you.',
  'Progress is made one intentional choice at a time.',
  'Using a strength in a new place turns everyday work into meaning.',
  'Notice what energises you, then give it a small job today.',
  'Your character strengths are tools you can carry into any room.',
  'A little consistency beats a burst of motivation.',
  'Growth begins when you use what you already have with intention.',
];

const Map<String, List<String>> kStrengthPrompts = <String, List<String>>{
  'creativity': <String>[
    'Use Creativity in study: turn today’s key idea into a quick sketch or metaphor.',
    'Use Creativity at work: suggest one fresh angle on a routine task.',
    'Use Creativity: solve one small problem with a method you have never tried.',
  ],
  'curiosity': <String>[
    'Use Curiosity in study: ask one "why" question about today’s topic and chase the answer.',
    'Use Curiosity at work: ask a colleague how a process really works behind the scenes.',
    'Use Curiosity: spend five minutes exploring a question unrelated to your to-do list.',
  ],
  'love_of_learning': <String>[
    'Use Love of Learning in study: add one extra example to your notes from a new source.',
    'Use Love of Learning at work: spend 15 minutes learning a skill that helps your team.',
    'Use Love of Learning: write down one new thing you learned today and why it matters.',
  ],
  'courage': <String>[
    'Use Courage in study: ask the question you have been hesitant to raise in class.',
    'Use Courage at work: share one honest idea or ask for feedback on your work.',
    'Use Courage: take the first small step on a task you have been putting off.',
  ],
  'perseverance': <String>[
    'Use Perseverance in study: complete one focused 25-minute block on a hard topic.',
    'Use Perseverance at work: finish the smallest remaining step of a long project.',
    'Use Perseverance: continue for ten more minutes when you first feel like stopping.',
  ],
  'honesty': <String>[
    'Use Honesty in study: mark the one concept you do not fully understand and review it.',
    'Use Honesty at work: give a clear, kind update on what is done and what is at risk.',
    'Use Honesty: acknowledge one mistake and name what you will do differently.',
  ],
  'leadership': <String>[
    'Use Leadership in study: set a clear 30-minute plan for a study group or peer session.',
    'Use Leadership at work: take ownership of one next step and make it visible to others.',
    'Use Leadership: help one person feel clear about their goal for the day.',
  ],
  'teamwork': <String>[
    'Use Teamwork in study: explain a tricky concept to a classmate and check their understanding.',
    'Use Teamwork at work: offer to unblock a teammate before starting your next task.',
    'Use Teamwork: ask someone for their view before finalising a shared decision.',
  ],
  'kindness': <String>[
    'Use Kindness in study: send an encouraging note to someone who is finding the course tough.',
    'Use Kindness at work: give a specific, sincere thank-you to a colleague today.',
    'Use Kindness: do one small helpful act for someone without expecting anything back.',
  ],
  'gratitude': <String>[
    'Use Gratitude in study: list three things that supported your learning this week.',
    'Use Gratitude at work: name one thing you appreciate about a teammate in your next message.',
    'Use Gratitude: pause for a minute and notice one good moment from today.',
  ],
  'hope': <String>[
    'Use Hope in study: picture finishing your current course and write one step toward it.',
    'Use Hope at work: reframe a recent setback into one concrete lesson and next move.',
    'Use Hope: identify one realistic opportunity opening up for you this month.',
  ],
  'self_control': <String>[
    'Use Self-Control in study: silence notifications for one uninterrupted study sprint.',
    'Use Self-Control at work: protect the first hour for your single most important task.',
    'Use Self-Control: pause before an impulse decision and choose the option aligned with your goal.',
  ],
};

String promptForStrength(String strengthId, DateTime date) {
  final List<String>? prompts = kStrengthPrompts[strengthId];
  if (prompts == null || prompts.isEmpty) {
    return 'Choose one of your top strengths and use it in a small way today.';
  }
  return prompts[date.day % prompts.length];
}

String quoteForDate(DateTime date) =>
    kMotivationalQuotes[(date.year + date.month + date.day) % kMotivationalQuotes.length];
