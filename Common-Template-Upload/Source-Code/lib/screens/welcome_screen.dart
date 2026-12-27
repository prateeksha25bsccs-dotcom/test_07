import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Feature 1: attractive welcome / first-launch screen.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppPalette.heroGradient),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -90,
              right: -70,
              child: _GlowCircle(size: size.width * 0.55, color: AppPalette.lightBlue),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _GlowCircle(size: size.width * 0.6, color: AppPalette.deepPurple),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: size.height - 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppPalette.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppPalette.white.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.psychology_alt_rounded,
                              size: 40,
                              color: AppPalette.white,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Text(
                            'StrengthSpotter',
                            style: TextStyle(
                              color: AppPalette.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Discover your top character strengths and use them to flourish in study, work and everyday life.',
                            style: TextStyle(
                              color: AppPalette.white.withValues(alpha: 0.9),
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const _HighlightRow(
                            icon: Icons.quiz_rounded,
                            text: 'A short quiz reveals your Top 5 strengths',
                          ),
                          const SizedBox(height: 14),
                          const _HighlightRow(
                            icon: Icons.lightbulb_outline_rounded,
                            text: 'Daily prompts for study and work',
                          ),
                          const SizedBox(height: 14),
                          const _HighlightRow(
                            icon: Icons.calendar_month_rounded,
                            text: 'Weekly reflections that track real progress',
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      Column(
                        children: <Widget>[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                '/auth',
                                arguments: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppPalette.white,
                                foregroundColor: AppPalette.deepPurple,
                                padding: const EdgeInsets.symmetric(vertical: 17),
                              ),
                              child: const Text('Get started'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                '/auth',
                                arguments: false,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppPalette.white,
                                side: const BorderSide(
                                  color: AppPalette.white,
                                  width: 1.4,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('I already have an account'),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Grounded in Positive Psychology  •  Saved on your device',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppPalette.white.withValues(alpha: 0.78),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HighlightRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppPalette.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppPalette.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppPalette.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.2),
      ),
    );
  }
}
