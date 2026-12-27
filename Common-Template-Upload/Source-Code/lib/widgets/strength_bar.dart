import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Animated horizontal bar for quiz scores or weekly usage counts.
class StrengthBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;
  final String? suffix;

  const StrengthBar({
    super.key,
    required this.label,
    required this.value,
    required this.maxValue,
    this.color = AppPalette.purple,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio = maxValue <= 0 ? 0 : (value / maxValue).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              suffix ?? '$value',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 9,
            backgroundColor: color.withValues(alpha: 0.14),
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }
}
