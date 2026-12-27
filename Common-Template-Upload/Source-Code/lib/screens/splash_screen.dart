import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Feature 11: animated splash screen with the StrengthSpotter logo.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();

  late final Animation<double> _logoScale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.15, 0.8, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_navigateAfterSplash());
  }

  Future<void> _navigateAfterSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    final AppController controller = AppScope.of(context);
    final String route = !controller.onboardingDone
        ? '/onboarding'
        : controller.isSignedIn
            ? '/shell'
            : '/welcome';
    await Navigator.of(context).pushNamedAndRemoveUntil<void>(
      route,
      (Route<dynamic> _) => false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppPalette.heroGradient),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(
              top: -100,
              right: -80,
              child: _CircleGlow(size: 260, color: AppPalette.lightBlue),
            ),
            Positioned(
              bottom: -120,
              left: -90,
              child: _CircleGlow(size: 300, color: AppPalette.deepPurple),
            ),
            FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: AppPalette.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: AppPalette.white.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppPalette.deepPurple.withValues(alpha: 0.35),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 62,
                        color: AppPalette.white,
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'StrengthSpotter',
                      style: TextStyle(
                        color: AppPalette.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Discover • Practise • Flourish',
                      style: TextStyle(
                        color: AppPalette.white.withValues(alpha: 0.9),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 42),
                    SizedBox(
                      width: 36,
                      height: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppPalette.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _CircleGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.18),
        ),
      );
}
