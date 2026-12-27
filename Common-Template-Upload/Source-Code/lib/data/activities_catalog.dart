import '../models/strength_log.dart';

/// A concrete, checkable activity linking a character strength to study or work.
class StrengthActivity {
  final String id;
  final String title;
  final String description;
  final String strengthId;
  final LogContext context;
  final int minutes;

  const StrengthActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.strengthId,
    required this.context,
    required this.minutes,
  });
}

const List<StrengthActivity> kActivities = <StrengthActivity>[
  // Study activities
  StrengthActivity(
    id: 'study_creativity',
    title: 'Mind-map a chapter',
    description: 'Turn your lecture notes into a visual map with your own examples.',
    strengthId: 'creativity',
    context: LogContext.study,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'study_curiosity',
    title: 'Ask two "why" questions',
    description: 'Write two genuine questions about today’s topic and look up one answer.',
    strengthId: 'curiosity',
    context: LogContext.study,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'study_love_of_learning',
    title: 'Learn one extra example',
    description: 'Find a short article or video that deepens a concept from class.',
    strengthId: 'love_of_learning',
    context: LogContext.study,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'study_courage',
    title: 'Ask or answer in class',
    description: 'Raise your hand with a question or volunteer an answer today.',
    strengthId: 'courage',
    context: LogContext.study,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'study_perseverance',
    title: 'One focused study sprint',
    description: 'Work on your hardest assignment for one uninterrupted 25-minute block.',
    strengthId: 'perseverance',
    context: LogContext.study,
    minutes: 25,
  ),
  StrengthActivity(
    id: 'study_honesty',
    title: 'Audit your understanding',
    description: 'List what you truly know and the one topic you still need to review.',
    strengthId: 'honesty',
    context: LogContext.study,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'study_leadership',
    title: 'Run a mini study session',
    description: 'Set a clear agenda and lead a 30-minute review with classmates.',
    strengthId: 'leadership',
    context: LogContext.study,
    minutes: 30,
  ),
  StrengthActivity(
    id: 'study_teamwork',
    title: 'Teach a classmate',
    description: 'Explain one tricky idea to a peer and ask what still feels unclear.',
    strengthId: 'teamwork',
    context: LogContext.study,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'study_kindness',
    title: 'Send study encouragement',
    description: 'Send a supportive message to someone working toward the same goal.',
    strengthId: 'kindness',
    context: LogContext.study,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'study_gratitude',
    title: 'Three learning wins',
    description: 'Write down three small things that helped you learn this week.',
    strengthId: 'gratitude',
    context: LogContext.study,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'study_hope',
    title: 'Picture your next milestone',
    description: 'Define one realistic goal for this course and the first step toward it.',
    strengthId: 'hope',
    context: LogContext.study,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'study_self_control',
    title: 'Distraction-free hour',
    description: 'Put your phone away and protect one focused study hour.',
    strengthId: 'self_control',
    context: LogContext.study,
    minutes: 60,
  ),
  // Work activities
  StrengthActivity(
    id: 'work_creativity',
    title: 'Bring one fresh option',
    description: 'Add one original idea to a routine task or upcoming discussion.',
    strengthId: 'creativity',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'work_curiosity',
    title: 'Learn how a process works',
    description: 'Ask a colleague to walk you through a workflow you want to understand.',
    strengthId: 'curiosity',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'work_love_of_learning',
    title: 'Sharpen one work skill',
    description: 'Spend 20 minutes practising a tool or method that helps your team.',
    strengthId: 'love_of_learning',
    context: LogContext.work,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'work_courage',
    title: 'Speak up constructively',
    description: 'Share an honest opinion or volunteer for a stretch assignment.',
    strengthId: 'courage',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'work_perseverance',
    title: 'Close the last small step',
    description: 'Finish the final small piece of a task that has been waiting.',
    strengthId: 'perseverance',
    context: LogContext.work,
    minutes: 25,
  ),
  StrengthActivity(
    id: 'work_honesty',
    title: 'Give a transparent update',
    description: 'Share a clear status update, including any genuine risks or blockers.',
    strengthId: 'honesty',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'work_leadership',
    title: 'Own one next step',
    description: 'Take responsibility for a concrete action and communicate it to the team.',
    strengthId: 'leadership',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'work_teamwork',
    title: 'Unblock a teammate',
    description: 'Offer practical help on a colleague’s blocker before your next task.',
    strengthId: 'teamwork',
    context: LogContext.work,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'work_kindness',
    title: 'Give specific appreciation',
    description: 'Thank a colleague by name for something concrete they did this week.',
    strengthId: 'kindness',
    context: LogContext.work,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'work_gratitude',
    title: 'Name one team win',
    description: 'Start your next message or meeting by appreciating a shared win.',
    strengthId: 'gratitude',
    context: LogContext.work,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'work_hope',
    title: 'Reframe a setback',
    description: 'Turn a recent difficulty into one lesson and one next experiment.',
    strengthId: 'hope',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'work_self_control',
    title: 'Protect your first hour',
    description: 'Time-block your most important work before opening messages.',
    strengthId: 'self_control',
    context: LogContext.work,
    minutes: 60,
  ),
];

/// Feature 17: workplace development activities for teamwork, communication
/// and problem solving, all anchored in character strengths.
const List<StrengthActivity> kWorkplaceActivities = <StrengthActivity>[
  StrengthActivity(
    id: 'wp_teamwork_listen',
    title: 'Listen before proposing',
    description:
        'In your next team discussion, summarise one teammate’s point before adding your own.',
    strengthId: 'teamwork',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'wp_teamwork_share',
    title: 'Share credit out loud',
    description:
        'Name a specific contribution a colleague made in the last week and why it mattered.',
    strengthId: 'generosity',
    context: LogContext.work,
    minutes: 5,
  ),
  StrengthActivity(
    id: 'wp_teamwork_fairness',
    title: 'Balance the workload',
    description:
        'Check whether tasks are shared fairly and offer to take one small piece.',
    strengthId: 'fairness',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'wp_comm_clarity',
    title: 'Write a crystal-clear update',
    description:
        'Send a short status note with what is done, what is next and any real blocker.',
    strengthId: 'honesty',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'wp_comm_empathy',
    title: 'Check the room',
    description:
        'Notice who has not spoken yet and invite their perspective respectfully.',
    strengthId: 'social_intelligence',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'wp_comm_feedback',
    title: 'Give kind, useful feedback',
    description:
        'Offer one specific appreciation and one actionable suggestion to a teammate.',
    strengthId: 'kindness',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'wp_problem_reframe',
    title: 'Reframe a problem',
    description:
        'Write one stubborn team problem as a "How might we…?" question and list two options.',
    strengthId: 'creativity',
    context: LogContext.work,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'wp_problem_evidence',
    title: 'Separate facts from assumptions',
    description:
        'Make a two-column list for a current decision: what we know vs what we assume.',
    strengthId: 'judgment',
    context: LogContext.work,
    minutes: 20,
  ),
  StrengthActivity(
    id: 'wp_problem_owner',
    title: 'Own the next step',
    description:
        'Turn a vague team issue into one concrete action with an owner and a date.',
    strengthId: 'leadership',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'wp_problem_brave',
    title: 'Raise the quiet risk',
    description:
        'Respectfully voice one risk the team has been avoiding and suggest a small test.',
    strengthId: 'bravery',
    context: LogContext.work,
    minutes: 10,
  ),
  StrengthActivity(
    id: 'wp_problem_humility',
    title: 'Ask for a second view',
    description:
        'Ask someone with a different role how they would solve the same problem.',
    strengthId: 'humility',
    context: LogContext.work,
    minutes: 15,
  ),
  StrengthActivity(
    id: 'wp_teamwork_repair',
    title: 'Repair a small friction',
    description:
        'Clear up one misunderstanding early with a brief, generous message.',
    strengthId: 'forgiveness',
    context: LogContext.work,
    minutes: 10,
  ),
];

/// Feature 17: groups the workplace activities into three development areas.
const Map<String, String> kWorkplaceFocusAreas = <String, String>{
  'wp_teamwork_listen': 'Teamwork',
  'wp_teamwork_share': 'Teamwork',
  'wp_teamwork_fairness': 'Teamwork',
  'wp_teamwork_repair': 'Teamwork',
  'wp_comm_clarity': 'Communication',
  'wp_comm_empathy': 'Communication',
  'wp_comm_feedback': 'Communication',
  'wp_problem_reframe': 'Problem Solving',
  'wp_problem_evidence': 'Problem Solving',
  'wp_problem_owner': 'Problem Solving',
  'wp_problem_brave': 'Problem Solving',
  'wp_problem_humility': 'Problem Solving',
};

/// Every checkable activity in the app.
const List<StrengthActivity> kAllActivities = <StrengthActivity>[
  ...kActivities,
  ...kWorkplaceActivities,
];
