import 'package:material_ui/material_ui.dart';

/// Feature 21: an unlockable achievement badge.
class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
  final String progressLabel;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
    required this.progressLabel,
  });
}
