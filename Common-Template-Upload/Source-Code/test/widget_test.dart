import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strengthspotter/app/strength_spotter_app.dart';
import 'package:strengthspotter/state/app_controller.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('welcome, register, home and strengths quiz flow',
      (WidgetTester tester) async {
    final AppController controller = AppController();
    await controller.init();
    await tester.pumpWidget(StrengthSpotterApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('StrengthSpotter'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    // Feature 11 & 12: splash -> onboarding -> welcome
    expect(find.text('Discover your Top 5'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Put strengths to work'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('See yourself grow'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Ada Lovelace');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(controller.currentUser?.name, 'Ada Lovelace');
    expect(find.textContaining('Hello, Ada'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Start quiz'));
    await tester.pumpAndSettle();

    for (int i = 0; i < 12; i++) {
      final Finder option = find.text('Mostly like me');
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      final Finder next = find.widgetWithText(
        ElevatedButton,
        i == 11 ? 'See my strengths' : 'Next',
      );
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    expect(find.text('Your Top 5 Strengths'), findsOneWidget);
    expect(controller.latestQuiz?.topStrengthIds.length, 5);
  });
}
