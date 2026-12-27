import 'package:material_ui/material_ui.dart';

import '../data/strengths_catalog.dart';
import '../models/strength.dart';
import '../theme/app_theme.dart';

/// Compact pill badge showing a character strength.
class StrengthChip extends StatelessWidget {
  final String strengthId;
  final bool compact;
  final VoidCallback? onTap;

  const StrengthChip({
    super.key,
    required this.strengthId,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Strength? strength = strengthById(strengthId);
    final Color color = strength == null
        ? AppPalette.purple
        : AppPalette.strengthColors[strength.colorIndex % AppPalette.strengthColors.length];
    final Widget chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 13,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.auto_awesome_rounded, size: compact ? 13 : 15, color: color),
          const SizedBox(width: 6),
          Text(
            strength?.name ?? strengthId,
            style: TextStyle(
              color: color,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(999), child: chip);
  }
}
