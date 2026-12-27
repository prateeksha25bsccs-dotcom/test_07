import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Feature 12: three introductory screens explaining how StrengthSpotter works.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  static const List<Map<String, String>> _slides = <Map<String, String>>[
    <String, String>{
      'icon': 'quiz',
      'title': 'Discover your Top 5',
      'body':
          'Answer 12 quick, thoughtful questions to reveal the character strengths that already shine in you.',
    },
    <String, String>{
      'icon': 'action',
      'title': 'Put strengths to work',
      'body':
          'Get a personalised daily challenge, study planner and workplace activities built around your strengths.',
    },
    <String, String>{
      'icon': 'grow',
      'title': 'See yourself grow',
      'body':
          'Journal daily, reflect each week, follow progress charts and unlock achievement badges as you go.',
    },
  ];

  IconData _iconFor(String key) => switch (key) {
        'quiz' => Icons.quiz_rounded,
        'action' => Icons.fitness_center_rounded,
        _ => Icons.trending_up_rounded,
      };

  Future<void> _finish() async {
    final AppController controller = AppScope.of(context);
    await controller.completeOnboarding();
    if (!mounted) return;
    await Navigator.of(context).pushNamedAndRemoveUntil<void>(
      controller.isSignedIn ? '/shell' : '/welcome',
      (Route<dynamic> _) => false,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppPalette.heroGradient),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: AppPalette.white),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: (int index) => setState(() => _index = index),
                  itemCount: _slides.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Map<String, String> slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              color: AppPalette.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(34),
                              border: Border.all(
                                color: AppPalette.white.withValues(alpha: 0.32),
                              ),
                            ),
                            child: Icon(
                              _iconFor(slide['icon']!),
                              size: 64,
                              color: AppPalette.white,
                            ),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            slide['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppPalette.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            slide['body']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppPalette.white.withValues(alpha: 0.9),
                              fontSize: 16,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 34),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (int i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _index == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _index == i
                                  ? AppPalette.white
                                  : AppPalette.white.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_index < _slides.length - 1) {
                            await _pages.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            await _finish();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.white,
                          foregroundColor: AppPalette.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                        ),
                        child: Text(_index == _slides.length - 1
                            ? 'Get started'
                            : 'Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
