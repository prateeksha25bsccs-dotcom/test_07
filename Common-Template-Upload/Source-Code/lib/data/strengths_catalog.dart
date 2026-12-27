import '../models/strength.dart';

const List<Strength> kStrengths = <Strength>[
  Strength(
    id: 'creativity',
    name: 'Creativity',
    category: 'Wisdom & Knowledge',
    description: 'Seeing familiar problems in fresh ways and generating original, useful ideas.',
    studyTip: 'Summarise a chapter as a mind map or teach it through a short story.',
    workTip: 'Bring one unconventional option to your next team brainstorm.',
    colorIndex: 0,
    example: 'Sketching three different ways to structure a presentation before choosing one.',
    benefits: 'Helps you solve stubborn problems and adapt when the obvious route fails.',
    realLifeApplications: 'In study — turn tough concepts into a visual metaphor or a question game.\nAt work — propose a small prototype instead of debating ideas endlessly.',
  ),
  Strength(
    id: 'curiosity',
    name: 'Curiosity',
    category: 'Wisdom & Knowledge',
    description: 'A genuine appetite to explore, ask questions and understand how things work.',
    studyTip: 'Write down two "why" questions before every lecture and seek the answers.',
    workTip: 'Ask a colleague to walk you through a process you have always wondered about.',
    colorIndex: 1,
    example: 'Following a "why" question about how a bill is calculated until you find the real answer.',
    benefits: 'Keeps learning fresh, strengthens curiosity-driven motivation and uncovers better questions.',
    realLifeApplications: 'In study — write two questions before each lecture and seek answers afterwards.\nAt work — ask about an unfamiliar workflow to spot improvements others missed.',
  ),
  Strength(
    id: 'love_of_learning',
    name: 'Love of Learning',
    category: 'Wisdom & Knowledge',
    description: 'Enjoying the steady practice of mastering new skills and deepening knowledge.',
    studyTip: 'Set a 20-minute daily skill session and track what you learn each day.',
    workTip: 'Choose one tool or method to study this week and share a tip with your team.',
    colorIndex: 10,
    example: 'Setting aside 20 minutes each day to practise a new language or coding skill.',
    benefits: 'Builds durable expertise and makes steady progress feel genuinely rewarding.',
    realLifeApplications: 'In study — schedule a short daily practice block and track what you master.\nAt work — pick one skill to develop this month and apply it on a real task.',
  ),
  Strength(
    id: 'courage',
    name: 'Courage',
    category: 'Courage',
    description: 'Taking thoughtful action even when the outcome is uncertain or uncomfortable.',
    studyTip: 'Raise your hand to answer or ask for feedback on a draft assignment.',
    workTip: 'Volunteer for a stretch task or voice a respectful, honest opinion in a meeting.',
    colorIndex: 8,
    example: 'Giving your first presentation even though your hands were shaking.',
    benefits: 'Builds confidence through action and expands what you believe you can handle.',
    realLifeApplications: 'In study — ask a question in class or submit a draft for feedback early.\nAt work — name a risk politely or volunteer to lead one small initiative.',
  ),
  Strength(
    id: 'perseverance',
    name: 'Perseverance',
    category: 'Courage',
    description: 'Staying committed to long-term goals and pushing through obstacles.',
    studyTip: 'Break a big assignment into 25-minute focused blocks and finish one today.',
    workTip: 'Keep a visible checklist for a multi-step project and celebrate each milestone.',
    colorIndex: 2,
    example: 'Finishing a difficult assignment by completing one 25-minute block each evening for a week.',
    benefits: 'Turns ambitious goals into reliable habits and reduces last-minute stress.',
    realLifeApplications: 'In study — break a big project into small dated milestones.\nAt work — keep a visible checklist and acknowledge each completed step.',
  ),
  Strength(
    id: 'honesty',
    name: 'Honesty',
    category: 'Justice',
    description: 'Acting with integrity, speaking truthfully and owning your commitments.',
    studyTip: 'Cite every source carefully and note what you truly understand versus what needs review.',
    workTip: 'Give a clear, kind status update about a deadline, including any real risks.',
    colorIndex: 5,
    example: 'Telling your group early that you need one more day rather than going silent.',
    benefits: 'Earns trust, prevents misunderstandings and makes collaboration safer.',
    realLifeApplications: 'In study — cite every source accurately and flag what you have not understood yet.\nAt work — share honest status updates with blockers and next steps.',
  ),
  Strength(
    id: 'leadership',
    name: 'Leadership',
    category: 'Justice',
    description: 'Guiding others toward a shared goal with confidence and responsibility.',
    studyTip: 'Organise a small study group and set a clear agenda for the session.',
    workTip: 'Take ownership of one next step in a project and invite others to contribute.',
    colorIndex: 6,
    example: 'Setting a clear agenda for a group project and making sure every voice is heard.',
    benefits: 'Moves teams from vague intentions to shared accountability and momentum.',
    realLifeApplications: 'In study — organise a study session with a clear agenda and shared roles.\nAt work — define one owner and one due date for every decision.',
  ),
  Strength(
    id: 'teamwork',
    name: 'Teamwork',
    category: 'Justice',
    description: 'Collaborating generously, listening well and valuing shared success.',
    studyTip: 'Swap explanation notes with a classmate and check each other’s understanding.',
    workTip: 'Offer help on a teammate’s blocker before starting your next task.',
    colorIndex: 11,
    example: 'Swapping explanation notes with a classmate so both of you understand the harder chapter.',
    benefits: 'Creates psychological safety and makes shared goals easier to reach.',
    realLifeApplications: 'In study — form a small review pair and check each other’s understanding.\nAt work — listen first, share credit and help remove a colleague’s blocker.',
  ),
  Strength(
    id: 'kindness',
    name: 'Kindness',
    category: 'Humanity',
    description: 'Showing warmth, empathy and practical care for the people around you.',
    studyTip: 'Send an encouraging message to a classmate who is struggling with the topic.',
    workTip: 'Thank a colleague specifically for something they did that helped you.',
    colorIndex: 3,
    example: 'Sending a short note of encouragement to a friend who was anxious about an exam.',
    benefits: 'Strengthens relationships, lifts mood and makes people more willing to support you.',
    realLifeApplications: 'In study — encourage a classmate who is struggling with the same topic.\nAt work — give specific appreciation alongside any constructive feedback.',
  ),
  Strength(
    id: 'gratitude',
    name: 'Gratitude',
    category: 'Transcendence',
    description: 'Noticing and appreciating the good in everyday experiences and other people.',
    studyTip: 'Write three things that helped you learn today, however small.',
    workTip: 'Start your next meeting by naming one thing you appreciate about the team.',
    colorIndex: 9,
    example: 'Writing down three small things that went well at the end of a demanding day.',
    benefits: 'Shifts attention toward what is working and protects mental well-being.',
    realLifeApplications: 'In study — note three things that helped you learn today.\nAt work — acknowledge a specific contribution before diving into problems.',
  ),
  Strength(
    id: 'hope',
    name: 'Hope & Optimism',
    category: 'Transcendence',
    description: 'Expecting good possibilities and focusing on what can be built next.',
    studyTip: 'Write one realistic best-case outcome for your current course and one step toward it.',
    workTip: 'Reframe a setback as a learning loop: what happened, what will I try next?',
    colorIndex: 7,
    example: 'Treating a low quiz score as a clear map of which topics to practise next.',
    benefits: 'Sustains motivation during setbacks and keeps you open to realistic possibilities.',
    realLifeApplications: 'In study — write one attainable goal for the course and the first step toward it.\nAt work — after a missed target, list what you learned and the next small test.',
  ),
  Strength(
    id: 'self_control',
    name: 'Self-Control',
    category: 'Temperance',
    description: 'Managing impulses, attention and habits in service of your longer-term goals.',
    studyTip: 'Put your phone in another room for one focused 25-minute study sprint.',
    workTip: 'Time-block your most important task for the first hour of the workday.',
    colorIndex: 4,
    example: 'Putting your phone in another room to finish a 25-minute focus session.',
    benefits: 'Protects attention, reduces regret and makes long-term goals much more achievable.',
    realLifeApplications: 'In study — remove distractions for one focused sprint before checking messages.\nAt work — protect your first hour for the task that matters most.',
  ),
];

/// 12 additional VIA-inspired strengths that complete the 24-strength library.
/// The quiz continues to score the original 12 so saved quiz results stay valid.
const List<Strength> kExtraLibraryStrengths = <Strength>[
  Strength(
    id: 'judgment',
    name: 'Judgment & Critical Thinking',
    category: 'Wisdom & Knowledge',
    description: 'Weighing evidence carefully and making sound, balanced decisions.',
    studyTip: 'Compare two sources on the same claim before writing your conclusion.',
    workTip: 'List the pros, cons and evidence behind a recommendation before deciding.',
    colorIndex: 1,
    example: 'Checking the data behind a headline before sharing it with your study group.',
    benefits: 'Reduces avoidable mistakes and builds trust in your judgement.',
    realLifeApplications:
        'Study — Evaluate arguments in essays with evidence rather than first impressions.\n'
        'Work — Structure a decision review with facts, risks and trade-offs.',
  ),
  Strength(
    id: 'perspective',
    name: 'Perspective',
    category: 'Wisdom & Knowledge',
    description: 'Stepping back to see the bigger picture and give wise advice to others.',
    studyTip: 'Explain how this week’s topic connects to something you learned last term.',
    workTip: 'Ask "how will this look a month from now?" during a tense discussion.',
    colorIndex: 10,
    example: 'Helping a friend reframe a failed exam as a clear study-plan adjustment.',
    benefits: 'Calms stress and turns setbacks into useful, long-term learning.',
    realLifeApplications:
        'Study — Map a course’s themes into one big picture before exams.\n'
        'Work — Offer a calm, longer-term view when a team feels stuck.',
  ),
  Strength(
    id: 'humility',
    name: 'Humility',
    category: 'Temperance',
    description: 'Letting your strengths speak for themselves without needing the spotlight.',
    studyTip: 'Ask a classmate to critique your draft and genuinely listen first.',
    workTip: 'Credit teammates openly and say "I don’t know yet, let’s find out."',
    colorIndex: 5,
    example: 'Acknowledging a colleague’s better solution in a meeting you led.',
    benefits: 'Makes collaboration easier and keeps you open to continuous learning.',
    realLifeApplications:
        'Study — Seek feedback before you think your work is finished.\n'
        'Work — Share credit and stay curious about other viewpoints.',
  ),
  Strength(
    id: 'bravery',
    name: 'Bravery',
    category: 'Courage',
    description: 'Facing difficulty, uncertainty or discomfort with steady resolve.',
    studyTip: 'Start the assignment you have been avoiding with just five minutes.',
    workTip: 'Raise a legitimate concern respectfully even when it feels awkward.',
    colorIndex: 8,
    example: 'Giving a first presentation despite feeling nervous.',
    benefits: 'Builds confidence through action and expands what you believe you can do.',
    realLifeApplications:
        'Study — Attempt a challenging practice problem before checking the answer.\n'
        'Work — Speak up for an ethical or practical concern early.',
  ),
  Strength(
    id: 'fairness',
    name: 'Fairness',
    category: 'Justice',
    description: 'Treating people impartially and making decisions that feel just to everyone.',
    studyTip: 'Give every group member an equal chance to present their ideas.',
    workTip: 'Use clear, shared criteria when dividing tasks or evaluating options.',
    colorIndex: 11,
    example: 'Rotating who takes notes and who presents in a project group.',
    benefits: 'Creates psychological safety and stronger, more durable teamwork.',
    realLifeApplications:
        'Study — Set fair turn-taking rules for a study group.\n'
        'Work — Document objective criteria before assigning opportunities.',
  ),
  Strength(
    id: 'social_intelligence',
    name: 'Social Intelligence',
    category: 'Humanity',
    description: 'Reading social cues and understanding what helps others feel at ease.',
    studyTip: 'Notice who is quiet in a group discussion and invite their view.',
    workTip: 'Adapt your message to your audience and check for understanding.',
    colorIndex: 3,
    example: 'Realising a teammate is overloaded and offering to take one small task.',
    benefits: 'Strengthens relationships and makes communication more effective.',
    realLifeApplications:
        'Study — Pair with someone who learns differently and adapt your explanation.\n'
        'Work — Read the room in meetings and follow up thoughtfully.',
  ),
  Strength(
    id: 'forgiveness',
    name: 'Forgiveness',
    category: 'Humanity',
    description: 'Letting go of resentment and giving people room to learn and repair.',
    studyTip: 'Treat a poor group contribution as a chance to clarify expectations.',
    workTip: 'Address mistakes with curiosity and a forward-looking plan.',
    colorIndex: 6,
    example: 'Accepting a sincere apology from a teammate and moving on together.',
    benefits: 'Protects your mental well-being and keeps relationships intact.',
    realLifeApplications:
        'Study — Reset after a disagreement without carrying grudges into the next task.\n'
        'Work — Focus on the fix rather than repeatedly reliving the mistake.',
  ),
  Strength(
    id: 'prudence',
    name: 'Prudence',
    category: 'Temperance',
    description: 'Planning carefully and choosing wisely rather than acting on impulse.',
    studyTip: 'Draft a realistic revision timetable before the exam week arrives.',
    workTip: 'Identify the one risk in a plan and prepare a simple backup.',
    colorIndex: 4,
    example: 'Saving part of a budget before making a big purchase.',
    benefits: 'Prevents avoidable stress and makes goals much more reliable.',
    realLifeApplications:
        'Study — Break a term’s readings into weekly milestones.\n'
        'Work — Double-check deadlines and dependencies before committing.',
  ),
  Strength(
    id: 'zest',
    name: 'Zest',
    category: 'Courage',
    description: 'Approaching everyday tasks with energy, enthusiasm and curiosity.',
    studyTip: 'Begin a revision session with one quick, enjoyable question.',
    workTip: 'Bring positive energy to a routine meeting with one constructive idea.',
    colorIndex: 9,
    example: 'Turning a dull review session into a friendly quiz with classmates.',
    benefits: 'Sustains motivation and makes challenging work feel lighter.',
    realLifeApplications:
        'Study — Use active, playful methods instead of passive rereading.\n'
        'Work — Model optimism when a project hits a slow patch.',
  ),
  Strength(
    id: 'appreciation_of_beauty',
    name: 'Appreciation of Beauty & Excellence',
    category: 'Transcendence',
    description: 'Noticing craft, elegance and excellence in the world around you.',
    studyTip: 'Find one elegant idea in a subject and note why it works so well.',
    workTip: 'Recognise a colleague’s exceptionally clean work and say why it helped.',
    colorIndex: 2,
    example: 'Pausing to admire a well-designed diagram or a beautifully written paragraph.',
    benefits: 'Lifts mood, sharpens taste and inspires higher-quality work.',
    realLifeApplications:
        'Study — Notice patterns and elegance in a solution, not just the answer.\n'
        'Work — Give specific praise for excellence to raise team standards.',
  ),
  Strength(
    id: 'humor',
    name: 'Humor',
    category: 'Humanity',
    description: 'Finding lightness in difficulty and bringing harmless playfulness to others.',
    studyTip: 'Create a light-hearted mnemonic to remember a tricky concept.',
    workTip: 'Use a kind, appropriate joke to ease tension without mocking anyone.',
    colorIndex: 7,
    example: 'Breaking the ice before a group presentation with a friendly, self-deprecating line.',
    benefits: 'Eases tension, builds rapport and keeps perspective during stress.',
    realLifeApplications:
        'Study — Make a playful memory cue for a hard-to-recall formula.\n'
        'Work — Lighten a long workshop while staying respectful and inclusive.',
  ),
  Strength(
    id: 'generosity',
    name: 'Generosity',
    category: 'Humanity',
    description: 'Giving your time, knowledge or encouragement freely without keeping score.',
    studyTip: 'Share your summary notes with a classmate who missed a lecture.',
    workTip: 'Offer to take on a small unglamorous task that helps the whole team.',
    colorIndex: 0,
    example: 'Spending fifteen minutes explaining a concept to a new teammate.',
    benefits: 'Builds reciprocity, belonging and a stronger support network.',
    realLifeApplications:
        'Study — Form a reciprocal note-sharing habit with peers.\n'
        'Work — Volunteer your expertise when someone is stuck.',
  ),
];

/// All 24 character strengths for the library, search and detail screens.
const List<Strength> kAllStrengths = <Strength>[
  ...kStrengths,
  ...kExtraLibraryStrengths,
];

const List<String> kVirtueCategories = <String>[
  'Wisdom & Knowledge',
  'Courage',
  'Justice',
  'Humanity',
  'Temperance',
  'Transcendence',
];

Strength? strengthById(String id) {
  for (final Strength strength in kStrengths) {
    if (strength.id == id) return strength;
  }
  return allStrengthById(id);
}

Strength? allStrengthById(String id) {
  for (final Strength strength in kAllStrengths) {
    if (strength.id == id) return strength;
  }
  return null;
}

String strengthName(String id) => strengthById(id)?.name ?? allStrengthName(id);

String allStrengthName(String id) => allStrengthById(id)?.name ?? id;

/// Case-insensitive search over name, category, description and tips.
List<Strength> searchStrengths(String query, {String category = 'All'}) {
  final String needle = query.trim().toLowerCase();
  return kAllStrengths.where((Strength strength) {
    if (category != 'All' && strength.category != category) return false;
    if (needle.isEmpty) return true;
    return '${strength.name} ${strength.category} ${strength.description} '
            '${strength.studyTip} ${strength.workTip} ${strength.example}'
        .toLowerCase()
        .contains(needle);
  }).toList();
}
