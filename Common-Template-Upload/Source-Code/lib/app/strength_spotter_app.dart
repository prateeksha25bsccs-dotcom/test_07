import 'package:material_ui/material_ui.dart';

import '../screens/achievements_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/daily_challenges_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/progress_charts_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/strengths_screen.dart';
import '../screens/study_planner_screen.dart';
import '../screens/welcome_screen.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

class StrengthSpotterApp extends StatelessWidget {
  final AppController controller;

  const StrengthSpotterApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, Widget? _) => MaterialApp(
          title: 'StrengthSpotter',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: controller.themeMode,
          home: const SplashScreen(),
          routes: <String, WidgetBuilder>{
            '/onboarding': (BuildContext context) => const OnboardingScreen(),
            '/welcome': (BuildContext context) => const WelcomeScreen(),
            '/auth': (BuildContext context) => const AuthScreen(),
            '/shell': (BuildContext context) => const ShellScreen(),
            '/challenges': (BuildContext context) => const DailyChallengesScreen(),
            '/planner': (BuildContext context) => const StudyPlannerScreen(),
            '/journal': (BuildContext context) => const JournalScreen(),
            '/charts': (BuildContext context) => const ProgressChartsScreen(),
            '/achievements': (BuildContext context) => const AchievementsScreen(),
            '/strengths': (BuildContext context) => const StrengthsScreen(),
            '/settings': (BuildContext context) => const SettingsScreen(),
          },
        ),
      ),
    );
  }
}
