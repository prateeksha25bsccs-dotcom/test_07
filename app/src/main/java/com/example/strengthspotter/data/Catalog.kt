package com.example.strengthspotter.data

/** Static, offline catalogue seeded into Room on first launch. */
object Catalog {

    private var accentCounter = 0

    val strengths: List<CharacterStrengthEntity> = listOf(
        s("creativity", "Creativity", "Wisdom & Knowledge",
            "Finding original, useful ways to express ideas and solve problems.",
            "Helps you adapt when plans change and produce work that stands out.",
            "You redesign a dull group presentation into an interactive story that the class remembers.",
            "Brainstorm three different formats before choosing how to study a topic.",
            "Propose a fresh workflow that removes a repeated bottleneck for your team.",
            "Set a 10-minute timer to generate 3 new approaches before choosing one."),
        s("curiosity", "Curiosity", "Wisdom & Knowledge",
            "A genuine appetite to explore, ask questions and learn how things work.",
            "Keeps learning enjoyable and opens doors to new skills and perspectives.",
            "You ask why a historical event happened instead of memorising only dates.",
            "Turn each chapter heading into a question you want answered before reading.",
            "Ask a colleague to walk you through a process you have never tried before."),
        s("judgement", "Critical Thinking", "Wisdom & Knowledge",
            "Weighing evidence carefully and forming balanced, well-reasoned conclusions.",
            "Reduces avoidable mistakes and builds trust in your decisions.",
            "You check two independent sources before sharing a surprising statistic.",
            "Compare competing explanations for a concept and note the strongest evidence.",
            "List the assumptions behind a proposal before approving it."),
        s("love-of-learning", "Love of Learning", "Wisdom & Knowledge",
            "Actively seeking mastery, depth and new knowledge over time.",
            "Compounds your skills and gives you resilience in changing fields.",
            "You voluntarily finish an extra practice set because the topic fascinates you.",
            "Schedule a 20-minute 'deep dive' after each lecture into one idea you want to master.",
            "Pick one skill to improve deliberately each month and track what you learn."),
        s("perspective", "Perspective", "Wisdom & Knowledge",
            "Seeing the bigger picture and making sense of experiences with maturity.",
            "Helps you stay calm under pressure and give wiser advice to others.",
            "After a disagreement, you can explain the other person's view fairly.",
            "Connect a new theory to something you already experienced in real life.",
            "Frame a project setback as data that improves the next iteration."),
        s("wisdom", "Wisdom", "Wisdom & Knowledge",
            "Using experience and reflection to make sound choices about what matters.",
            "Guides long-term decisions and helps others navigate uncertainty.",
            "You pause before reacting and choose a response you will respect tomorrow.",
            "End each study week by writing what worked and what you would change.",
            "Offer a practical lesson from your own experience when a teammate is stuck."),
        s("bravery", "Bravery", "Courage",
            "Acting on your values even when there is risk, uncertainty or discomfort.",
            "Lets you speak up, try new paths and grow beyond your comfort zone.",
            "You volunteer to present in front of the class despite feeling nervous.",
            "Attempt the hardest problem first instead of saving it for last.",
            "Raise a concern respectfully in a meeting when others stay silent."),
        s("persistence", "Persistence", "Courage",
            "Continuing steadily toward a goal despite obstacles or slow progress.",
            "Turns effort into mastery and keeps commitments when motivation fades.",
            "You revise a difficult essay three times until the argument is clear.",
            "Keep a fixed daily study block even on days you feel uninspired.",
            "Follow up on a tricky task until it is genuinely resolved, not just parked."),
        s("honesty", "Honesty", "Courage",
            "Representing yourself and facts truthfully, with integrity.",
            "Builds credibility and makes collaboration simpler and safer.",
            "You tell your study group you did not understand the section instead of pretending.",
            "Write down what you actually know before checking the answer key.",
            "Give an accurate status update even when the news is not ideal."),
        s("zest", "Zest", "Courage",
            "Approaching life and work with energy, enthusiasm and a sense of adventure.",
            "Makes routine tasks lighter and lifts the people around you.",
            "You bring genuine excitement to a team project from day one.",
            "Start a study session with a short, upbeat goal you can celebrate.",
            "Volunteer for an initiative that lets you bring fresh energy to the team."),
        s("kindness", "Kindness", "Humanity",
            "Showing warmth, care and practical concern for other people's wellbeing.",
            "Strengthens relationships and creates a supportive environment.",
            "You notice a classmate is overwhelmed and offer to review notes together.",
            "Explain a tough concept patiently to a peer without making them feel rushed.",
            "Send a sincere thank-you to someone whose help made your work easier."),
        s("love", "Love", "Humanity",
            "Valuing close relationships and giving and receiving affection openly.",
            "Provides emotional grounding and a sense of belonging.",
            "You make time to check in with a friend who has been having a hard week.",
            "Study with someone you care about and celebrate each other's wins.",
            "Invest in a mentoring relationship by showing up consistently for a colleague."),
        s("social-intelligence", "Social Intelligence", "Humanity",
            "Reading social cues sensitively and responding appropriately to others.",
            "Helps you collaborate smoothly and defuse tension before it grows.",
            "You notice a teammate has gone quiet and gently invite their input.",
            "Form a study group where every member gets a role that suits them.",
            "Adapt your message to the audience instead of using the same script for everyone."),
        s("fairness", "Fairness", "Justice",
            "Treating people impartially and making decisions based on clear principles.",
            "Creates trust, reduces conflict and makes teams feel safe.",
            "You make sure credit is shared equally after a group assignment.",
            "Give every topic in your revision plan a fair share of time.",
            "Use transparent criteria when dividing work or evaluating options."),
        s("leadership", "Leadership", "Justice",
            "Guiding a group toward a shared goal while encouraging everyone to contribute.",
            "Turns scattered effort into coordinated, confident action.",
            "You step up to organise your class project and keep deadlines realistic.",
            "Lead a peer study circle by setting an agenda and inviting questions.",
            "Clarify roles and next steps at the end of a team meeting."),
        s("teamwork", "Teamwork", "Justice",
            "Working cooperatively, sharing credit and valuing the strengths of others.",
            "Produces better outcomes than solo effort and builds camaraderie.",
            "You pair your careful note-taking with a friend's strong presenting skills.",
            "Trade explanation duties in a study group so everyone teaches and learns.",
            "Ask what a teammate needs from you before starting a shared deliverable."),
        s("forgiveness", "Forgiveness", "Temperance",
            "Letting go of resentment after a mistake while still learning from it.",
            "Frees mental energy and keeps relationships repairable.",
            "When a group member misses a deadline, you focus on the fix rather than blame.",
            "After a bad mock test, you move forward with a revised plan instead of self-criticism.",
            "Offer a clean restart after a misunderstanding at work."),
        s("humility", "Humility", "Temperance",
            "Staying modest about achievements and open to learning from anyone.",
            "Makes feedback easier to hear and keeps you coachable.",
            "You give credit to your teammates and openly ask for improvement tips.",
            "Keep a 'what I still need to learn' list beside your study notes.",
            "Ask a junior colleague for their perspective without defensiveness."),
        s("prudence", "Prudence", "Temperance",
            "Pausing to consider consequences before acting or speaking.",
            "Prevents unnecessary risks and protects long-term goals.",
            "You double-check a submission before the deadline instead of rushing.",
            "Plan your exam revision backwards from the test date with buffer days.",
            "Weigh the trade-offs of a promising idea before committing resources."),
        s("self-regulation", "Self-Regulation", "Temperance",
            "Managing impulses, emotions and attention to stay aligned with your goals.",
            "Makes consistent progress possible even when distractions abound.",
            "You put your phone away during a focused 45-minute study block.",
            "Use a simple timer and short breaks to keep your attention steady.",
            "Pause before replying to a frustrating message and draft a calm response."),
        s("appreciation-of-beauty", "Appreciation of Beauty", "Transcendence",
            "Noticing and savouring excellence, elegance and beauty in everyday life.",
            "Restores perspective and turns ordinary moments into sources of uplift.",
            "You pause to admire the design of a building on your way to class.",
            "Take a short walk between study blocks and notice one beautiful detail.",
            "Bring care and craft to a presentation so the work itself feels polished."),
        s("gratitude", "Gratitude", "Transcendence",
            "Noticing and appreciating the good in everyday experiences and other people.",
            "Boosts wellbeing, strengthens bonds and counters negativity bias.",
            "You write three things that helped you learn today, however small.",
            "Start your next meeting by naming one thing you appreciate about the team.",
            "Keep a short end-of-week note of people and opportunities you are thankful for."),
        s("hope", "Hope", "Transcendence",
            "Expecting good possibilities and working actively toward a better future.",
            "Sustains motivation through uncertainty and setbacks.",
            "Even after a poor grade, you map out concrete steps for the next attempt.",
            "Write one specific, achievable aim at the start of each study week.",
            "Share a realistic, optimistic picture of what a project can become."),
        s("humor", "Humor", "Transcendence",
            "Finding light, playfulness and gentle wit in difficult or ordinary moments.",
            "Eases tension, builds rapport and helps you bounce back from stress.",
            "You use a light-hearted remark to help your group relax before an exam.",
            "Make a quirky mnemonic to remember a tricky list of terms.",
            "Break the ice in a tense meeting with kind, inclusive good humour."),
    )

    private fun s(
        id: String, name: String, category: String, meaning: String, benefits: String,
        example: String, study: String, work: String,
        improvement: String = "",
    ) = CharacterStrengthEntity(
        id = id, name = name, category = category, meaning = meaning, benefits = benefits,
        example = example, studyApplication = study, workApplication = work,
        improvementSuggestion = improvement,
        accentIndex = (accentCounter++) % 3,
    )

    val motivationalQuotes: List<String> = listOf(
        "Small strengths, used daily, become a strong life.",
        "What you practice grows. Practice the strength you want to see.",
        "Progress is not loud — it is consistent.",
        "Your best qualities are tools. Use one today.",
        "Confidence grows when you act on what you already have.",
        "A kind action can change the mood of a whole day.",
        "Courage is taking one honest step, even while unsure.",
        "Reflection turns experience into wisdom.",
    )

    val improvementSuggestions: Map<String, String> = mapOf(
        "creativity" to "Set a 10-minute timer to generate 3 new approaches before choosing one.",
        "curiosity" to "Ask one 'why' and one 'how' question in your next lesson or meeting.",
        "judgement" to "Before deciding, list one fact for and one fact against your first idea.",
        "love-of-learning" to "Pick a micro-topic and teach yourself one useful thing about it today.",
        "perspective" to "When stuck, write the situation from another person's point of view.",
        "wisdom" to "End the day by noting one choice you made well and why.",
        "bravery" to "Do one small task you've been avoiding and celebrate finishing it.",
        "persistence" to "Break a hard task into a 15-minute step and complete just that step.",
        "honesty" to "Practice a clear, respectful sentence for something you need to say.",
        "zest" to "Start your next task with music, movement, or a clear energising goal.",
        "kindness" to "Do one helpful act that costs little time but matters to someone else.",
        "love" to "Send a genuine check-in message to someone important to you.",
        "social-intelligence" to "Pause and notice one emotion in the room before you respond.",
        "fairness" to "Make one decision today using the same rule you would want for everyone.",
        "leadership" to "Clarify the next step and invite one person to own it with you.",
        "teamwork" to "Ask a teammate what support would make their work easier right now.",
        "forgiveness" to "Name the lesson from a mistake, then let the self-blame go.",
        "humility" to "Ask for feedback and listen without defending yourself.",
        "prudence" to "Before acting, take one minute to consider the likely consequence.",
        "self-regulation" to "Remove one distraction before starting your next focused block.",
        "appreciation-of-beauty" to "Notice one beautiful or well-made thing and pause for 20 seconds.",
        "gratitude" to "Write down three specific things you appreciate before bed.",
        "hope" to "Write one realistic next step toward something you want.",
        "humor" to "Lighten a stressful moment with gentle, kind humour.",
    )

    val strengthsWithSuggestions: List<CharacterStrengthEntity> = strengths.map {
        it.copy(improvementSuggestion = improvementSuggestions[it.id] ?: "Use this strength in one small action today.")
    }
    val strengthById: Map<String, CharacterStrengthEntity> = strengthsWithSuggestions.associateBy { it.id }

    val categories: List<String> = listOf(
        "Wisdom & Knowledge", "Courage", "Humanity", "Justice", "Temperance", "Transcendence",
    )

    private val firstPersonStatements: Map<String, String> = mapOf(
        "creativity" to "I find fresh ways to explain or build something.",
        "curiosity" to "I naturally ask questions to understand how things work.",
        "judgement" to "I check the evidence before accepting a claim.",
        "love-of-learning" to "I enjoy going deeper than the minimum required.",
        "perspective" to "I can see a situation from more than one angle.",
        "wisdom" to "I pause and draw on experience before deciding.",
        "bravery" to "I speak up or try something even when it feels risky.",
        "persistence" to "I keep working steadily when progress is slow.",
        "honesty" to "I prefer being straightforward even when it is awkward.",
        "zest" to "I bring energy and enthusiasm to new tasks.",
        "kindness" to "I look for small ways to make someone's day easier.",
        "love" to "I invest time and care in the people close to me.",
        "social-intelligence" to "I notice how others feel and adapt to it.",
        "fairness" to "I make sure everyone is treated consistently and justly.",
        "leadership" to "I organise people around a clear shared goal.",
        "teamwork" to "I enjoy combining my strengths with other people's.",
        "forgiveness" to "I let go of grudges and focus on moving forward.",
        "humility" to "I am comfortable admitting what I do not yet know.",
        "prudence" to "I think through consequences before I commit.",
        "self-regulation" to "I can stay focused and manage my impulses.",
        "appreciation-of-beauty" to "I notice craft, elegance and beauty around me.",
        "gratitude" to "I regularly notice and appreciate the good in my day.",
        "hope" to "I believe effort can make tomorrow better.",
        "humor" to "I use warmth and playfulness to ease tension.",
    )

    private val questionPrompts: List<String> = listOf(
        "When you meet a new challenge, which response feels most like you?",
        "During a busy week, what helps you stay true to yourself?",
        "What do you naturally bring to a group project?",
        "When something goes wrong, what is your first instinct?",
        "How do you usually approach an unfamiliar topic?",
        "What makes a good day feel genuinely rewarding?",
        "When a discussion gets heated, what do you tend to do?",
        "If a goal takes longer than expected, what keeps you going?",
        "What do people most often appreciate about working with you?",
        "When you have free time to learn something, what draws you in?",
        "How do you handle a mistake you made?",
        "What do you look for in a team mate?",
        "When you are preparing for an important test, what comes naturally?",
        "How do you react when a friend shares a problem?",
        "What helps you feel connected to other people?",
        "When a decision affects a whole group, what matters most to you?",
        "Who usually steps forward when a plan needs coordination?",
        "What do you do when someone lets you down?",
        "Before sending an important message, what do you usually consider?",
        "How do you keep yourself on track when distractions appear?",
        "What lifts your mood during an ordinary day?",
        "How do you mark a small win at the end of a long day?",
        "When plans are uncertain, what keeps you moving forward?",
        "What do you bring to a tense room that helps everyone breathe?",
        "When you reflect on a good week, what matters most to you?",
    )

    /** 24 forced-choice questions; each of the 24 strengths is the lead option once. */
    val questions: List<QuizQuestionEntity> = questionPrompts.mapIndexed { index, prompt ->
        val lead = strengths[(index * 7) % strengths.size].id
        val pool = strengths.map { it.id }.filter { it != lead }
        val picked = LinkedHashSet<String>()
        picked.add(lead)
        var cursor = (index * 5 + 1) % pool.size
        while (picked.size < 4) {
            picked.add(pool[cursor])
            cursor = (cursor + 3) % pool.size
        }
        val options = picked.toList().shuffled(seed = index * 31 + 7)
        QuizQuestionEntity(
            id = index + 1,
            prompt = prompt,
            optionsCsv = options.joinToString("|") { firstPersonStatements[it] ?: it },
            strengthIdsCsv = options.joinToString("|"),
            category = lead,
        )
    }

    /** Deterministic shuffle so the quiz is stable across reinstalls and tests. */
    private fun <T> List<T>.shuffled(seed: Int): List<T> {
        val rnd = java.util.Random(seed.toLong())
        return toMutableList().also { list ->
            for (i in list.size - 1 downTo 1) {
                val j = rnd.nextInt(i + 1)
                val tmp = list[i]
                list[i] = list[j]
                list[j] = tmp
            }
        }
    }

    val prompts: List<DailyPromptEntity> = listOf(
        p(1, "creativity", "Sketch a different route", "Study a topic by drawing a quick mind map instead of rereading notes.", "Study"),
        p(2, "curiosity", "Ask one better question", "Turn today's first heading into a question before you start reading.", "Study"),
        p(3, "judgement", "Check the source", "Find one piece of evidence that challenges what you just read.", "Study"),
        p(4, "love-of-learning", "Go 10 minutes deeper", "Spend ten extra minutes on the idea that interested you most today.", "Study"),
        p(5, "perspective", "Switch viewpoints", "Explain today's key idea as if you were teaching a beginner.", "Study"),
        p(6, "wisdom", "Learn from last week", "Choose one study habit from last week to keep and one to drop.", "Study"),
        p(7, "bravery", "Tackle the hard one first", "Start your session with the question you have been avoiding.", "Study"),
        p(8, "persistence", "One more focused block", "Add a short 15-minute review block to lock in today's learning.", "Study"),
        p(9, "honesty", "Name the gap", "Write down the one concept you still do not understand and ask about it.", "Study"),
        p(10, "zest", "Make it lively", "Turn three key terms into a quick, energetic quiz for yourself.", "Study"),
        p(11, "kindness", "Study together", "Offer to explain a tricky topic to someone who is stuck.", "Study"),
        p(12, "love", "Share the load", "Invite a friend to review with you so you can support each other.", "Study"),
        p(13, "social-intelligence", "Read the room", "Check who in your study group is quiet and invite their thoughts.", "Study"),
        p(14, "fairness", "Balance your plan", "Give every subject in your revision timetable an equal slot today.", "Study"),
        p(15, "leadership", "Set the agenda", "Write a three-point agenda before your next group study session.", "Study"),
        p(16, "teamwork", "Trade strengths", "Ask a peer to quiz you while you explain their hardest question.", "Study"),
        p(17, "forgiveness", "Reset after a slip", "Treat a distraction as a reset point, not a ruined session.", "Study"),
        p(18, "humility", "Ask for feedback", "Ask a classmate to point out one thing you could explain more clearly.", "Study"),
        p(19, "prudence", "Plan backwards", "Map today's tasks against your next deadline with a buffer.", "Study"),
        p(20, "self-regulation", "Protect one block", "Put your phone away for one uninterrupted 30-minute study block.", "Study"),
        p(21, "appreciation-of-beauty", "Notice craft", "Take a short walk and notice one well-made thing before studying.", "Wellbeing"),
        p(22, "gratitude", "Three good things", "Write three things that helped you learn today, however small.", "Wellbeing"),
        p(23, "hope", "Picture the finish", "Write one specific, achievable aim for the end of this week.", "Wellbeing"),
        p(24, "humor", "Make it memorable", "Invent a playful mnemonic for one list you need to remember.", "Wellbeing"),
        p(25, "teamwork", "Start with appreciation", "Open your next meeting by naming one thing you value about the team.", "Work"),
        p(26, "social-intelligence", "Summarise to align", "End a work discussion with a two-sentence summary of agreed actions.", "Work"),
        p(27, "judgement", "Frame the real problem", "Rewrite today's toughest issue as one clear, testable question.", "Work"),
        p(28, "creativity", "Propose a second option", "Bring an alternative approach to a routine work decision.", "Work"),
        p(29, "persistence", "Close the loop", "Follow up on one open item until it is genuinely finished.", "Work"),
        p(30, "self-regulation", "One thing at a time", "Pick a single priority before opening your inbox today.", "Work"),
    )

    private fun p(id: Int, strengthId: String, title: String, message: String, context: String) =
        DailyPromptEntity(id, strengthId, title, message, context)

    val studyActivities: List<ActivityEntity> = listOf(
        a("st-1", "study", "Focus", "curiosity", "Question-First Reading",
            "Convert a chapter into curiosity-driven questions before reading a single paragraph.",
            "Skim headings|Write one 'why' or 'how' question per heading|Read to answer your questions|Note what surprised you", 20),
        a("st-2", "study", "Focus", "self-regulation", "Distraction-Free Sprint",
            "Protect one focused block with a clear, small finish line.",
            "Set a 30-minute timer|Put your phone in another room|Define one specific output|Take a five-minute break", 30),
        a("st-3", "study", "Focus", "love-of-learning", "Deep-Dive Hour",
            "Go beyond the syllabus on one idea that genuinely interests you.",
            "Pick one concept|Find one extra explanation|Write three new insights|Share one with a peer", 45),
        a("st-4", "study", "Understanding", "judgement", "Evidence Check",
            "Test a claim against real evidence instead of accepting it at face value.",
            "Write down the claim|Find two sources|Compare their evidence|Record your conclusion", 25),
        a("st-5", "study", "Understanding", "perspective", "Teach It Backwards",
            "Explain a concept in plain language to reveal gaps in understanding.",
            "Pick one tricky idea|Explain it aloud simply|Mark where you hesitated|Review just those gaps", 20),
        a("st-6", "study", "Understanding", "wisdom", "Weekly Study Debrief",
            "Reflect on what worked so next week's effort is smarter.",
            "List completed tasks|Note two effective habits|Note one obstacle|Choose one adjustment", 20),
        a("st-7", "study", "Confidence", "bravery", "Hardest-First Drill",
            "Begin with the problem you most want to avoid and build confidence from there.",
            "Choose the hardest question|Attempt it before notes|Write your first step|Review the solution calmly", 25),
        a("st-8", "study", "Confidence", "persistence", "Revision Ladder",
            "Build steady mastery with short, repeated retrieval sessions.",
            "Split topic into three parts|Quiz yourself on part one|Repeat tomorrow|Add one part each day", 30),
        a("st-9", "study", "Collaboration", "kindness", "Peer Explanation",
            "Help a classmate understand a hard topic while strengthening your own recall.",
            "Pair with a peer|Each picks one concept|Explain patiently|Swap roles and thank each other", 30),
        a("st-10", "study", "Collaboration", "teamwork", "Strength-Swap Study Group",
            "Divide study roles so every member contributes from their strengths.",
            "List each person's strength|Assign roles|Set a shared checkpoint|Celebrate the finished outline", 40),
        a("st-11", "study", "Collaboration", "leadership", "Agenda-Led Review",
            "Lead a short, purposeful review session with clear outcomes.",
            "Write a three-item agenda|Timebox each item|Invite every voice|End with next steps", 35),
        a("st-12", "study", "Wellbeing", "gratitude", "Three Good Study Things",
            "Close your session by noticing what helped you learn today.",
            "Name one helpful resource|Name one supportive person|Name one thing you understood|Write them down", 10),
    )

    val workActivities: List<ActivityEntity> = listOf(
        a("wk-1", "work", "Teamwork", "teamwork", "Strength Map Check-In",
            "Align a team by naming the strengths each person brings to the current task.",
            "List the deliverable|Ask each member for their top strength|Assign matching roles|Confirm shared ownership", 30),
        a("wk-2", "work", "Teamwork", "fairness", "Credit & Clarity Review",
            "Make sure responsibilities and recognition are distributed fairly.",
            "List all tasks|Check who owns each|Balance uneven loads|Acknowledge contributions publicly", 25),
        a("wk-3", "work", "Teamwork", "kindness", "Helpful Handoff",
            "Make the next person's work easier with a thoughtful handoff note.",
            "Summarise what is done|Flag open risks|Share useful context|Offer a quick walkthrough", 15),
        a("wk-4", "work", "Teamwork", "social-intelligence", "Quiet Voice Invitation",
            "Draw out perspectives that might otherwise be missed in a meeting.",
            "Notice who has not spoken|Invite their view specifically|Listen without interrupting|Build on their point", 15),
        a("wk-5", "work", "Communication", "communication", "Two-Sentence Alignment",
            "End every discussion with a crisp summary of decisions and owners.",
            "Capture the decision|Name each owner|Note the deadline|Send the summary in writing", 10),
        a("wk-6", "work", "Communication", "honesty", "Clear Status Update",
            "Share an accurate status, including blockers, without sugar-coating.",
            "State what is complete|State what is pending|Name the blocker|Ask for a specific decision", 15),
        a("wk-7", "work", "Communication", "humility", "Feedback Request",
            "Actively seek one concrete improvement suggestion from a colleague.",
            "Choose a recent piece of work|Ask one specific question|Listen without defending|Pick one change to try", 20),
        a("wk-8", "work", "Communication", "leadership", "Role & Goal Kickoff",
            "Start a shared task with a shared picture of success.",
            "Define the outcome|Agree on criteria|Assign roles|Set the next checkpoint", 25),
        a("wk-9", "work", "Problem Solving", "problem-solving", "Problem Framing Canvas",
            "Turn a vague workplace issue into a clear, solvable statement.",
            "Describe the symptom|Ask 'why' three times|Define the real problem|List two testable options", 30),
        a("wk-10", "work", "Problem Solving", "judgement", "Assumption Audit",
            "Surface hidden assumptions before committing to a solution.",
            "List your proposed solution|Write its assumptions|Mark the riskiest one|Design a quick check", 25),
        a("wk-11", "work", "Problem Solving", "creativity", "Third-Option Brainstorm",
            "Generate alternatives when a choice feels like a binary trap.",
            "Write options A and B|Ask what a third path could be|Sketch one wild idea|Combine the best parts", 20),
        a("wk-12", "work", "Problem Solving", "prudence", "Pre-Mortem Review",
            "Imagine a project has failed and identify what to prevent now.",
            "Picture the failure six months ahead|List three likely causes|Pick the top risk|Add one safeguard", 30),
    )

    val activities: List<ActivityEntity> = studyActivities + workActivities

    private fun a(
        id: String, kind: String, focus: String, strengthId: String, title: String,
        description: String, steps: String, minutes: Int,
    ) = ActivityEntity(id, kind, focus, strengthId, title, description, steps, minutes)

    val badges: List<BadgeDef> = listOf(
        BadgeDef("first_quiz", "Self-Discoverer", "Complete your first strengths quiz", Icons.Quiz),
        BadgeDef("five_activities", "Strength in Action", "Complete 5 study or work activities", Icons.Target),
        BadgeDef("weekly_reflection", "Reflection Habit", "Save your first weekly reflection", Icons.Reflect),
        BadgeDef("seven_day_streak", "Seven-Day Spark", "Stay active on 7 different days", Icons.Flame),
        BadgeDef("balanced_builder", "Study & Work Balance", "Complete at least one study and one work activity", Icons.Balance),
        BadgeDef("top_strength_user", "True to Your Top 5", "Use one of your Top 5 strengths in 3 activities", Icons.Star),
        BadgeDef("goal_crusher", "Daily Goal Crusher", "Reach your daily goal 3 times", Icons.Check),
        BadgeDef("persistent_learner", "Curious Mind", "Take 3 quizzes to see how your strengths evolve", Icons.Book),
    )

    val weeklyReflectionQuestions: List<String> = listOf(
        "Which strengths did you use most this week?",
        "Where did a strength help you in study or work?",
        "What was one moment you are proud of?",
        "What would you like to try differently next week?",
    )
}

data class BadgeDef(val id: String, val title: String, val description: String, val icon: String)

object Icons {
    const val Quiz = "quiz"
    const val Target = "target"
    const val Reflect = "reflect"
    const val Flame = "flame"
    const val Balance = "balance"
    const val Star = "star"
    const val Check = "check"
    const val Book = "book"
}
