import '../models/quiz_question.dart';

const List<String> kLikertLabels = <String>[
  'Not like me',
  'A little like me',
  'Somewhat like me',
  'Mostly like me',
  'Very much like me',
];

/// 12 short items, one per character strength. Answers are 1..5.
const List<QuizQuestion> kQuizQuestions = <QuizQuestion>[
  QuizQuestion(
    id: 'q_creativity',
    strengthId: 'creativity',
    prompt: 'I enjoy coming up with new ways to solve familiar problems.',
  ),
  QuizQuestion(
    id: 'q_curiosity',
    strengthId: 'curiosity',
    prompt: 'I like to ask questions and explore topics that interest me.',
  ),
  QuizQuestion(
    id: 'q_love_of_learning',
    strengthId: 'love_of_learning',
    prompt: 'I feel motivated to keep learning and improving my skills.',
  ),
  QuizQuestion(
    id: 'q_courage',
    strengthId: 'courage',
    prompt: 'I speak up or take a step forward even when I feel unsure.',
  ),
  QuizQuestion(
    id: 'q_perseverance',
    strengthId: 'perseverance',
    prompt: 'I keep working on something important even when it gets difficult.',
  ),
  QuizQuestion(
    id: 'q_honesty',
    strengthId: 'honesty',
    prompt: 'I try to be truthful and follow through on what I promise.',
  ),
  QuizQuestion(
    id: 'q_leadership',
    strengthId: 'leadership',
    prompt: 'I am comfortable organising people and guiding a group toward a goal.',
  ),
  QuizQuestion(
    id: 'q_teamwork',
    strengthId: 'teamwork',
    prompt: 'I enjoy cooperating with others and sharing credit for success.',
  ),
  QuizQuestion(
    id: 'q_kindness',
    strengthId: 'kindness',
    prompt: 'I notice when others need support and try to help in a practical way.',
  ),
  QuizQuestion(
    id: 'q_gratitude',
    strengthId: 'gratitude',
    prompt: 'I regularly notice and appreciate the good things in my day.',
  ),
  QuizQuestion(
    id: 'q_hope',
    strengthId: 'hope',
    prompt: 'I expect to find a constructive path forward, even after a setback.',
  ),
  QuizQuestion(
    id: 'q_self_control',
    strengthId: 'self_control',
    prompt: 'I can stay focused and resist distractions when a goal matters to me.',
  ),
];
