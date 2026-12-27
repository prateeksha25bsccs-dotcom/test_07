import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/notification_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';

/// Feature 24: profile editing, notification settings, data management and layout options.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _currentPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final AppController controller = AppScope.of(context);
    _name.text = controller.currentUser?.name ?? '';
    _email.text = controller.currentUser?.email ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final AppController controller = AppScope.of(context);
    final String? error = await controller.updateProfile(
      name: _name.text,
      email: _email.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Profile updated.'),
      ),
    );
  }

  Future<void> _changePassword() async {
    final AppController controller = AppScope.of(context);
    final String? error = await controller.changePassword(
      currentPassword: _currentPassword.text,
      newPassword: _newPassword.text,
    );
    if (!mounted) return;
    if (error == null) {
      _currentPassword.clear();
      _newPassword.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Password updated.')),
    );
  }

  Future<void> _pickReminderTime() async {
    final AppController controller = AppScope.of(context);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: controller.snapshot.reminderHour,
        minute: controller.snapshot.reminderMinute,
      ),
    );
    if (picked == null || !mounted) return;
    final bool ok = await controller.setReminders(
      true,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Daily reminder set for ${picked.format(context)}.'
            : 'Notification permission was not granted.'),
      ),
    );
  }

  void _showExport(BuildContext context, AppController controller) {
    final String json = controller.exportData();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Export your data'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(json, style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data copied to clipboard.')),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, AppController controller) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Clear progress?'),
        content: const Text(
          'Removes quiz results, activities, journal, planner, challenges and reflections '
          'for this account. Your settings and sign-in stay intact.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.clearProgress();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Progress cleared.')),
                );
              }
            },
            child: const Text('Clear progress'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, AppController controller) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'Permanently removes this account and all its saved data from this device. '
          'This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await controller.deleteAccount();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                await Navigator.of(context).pushNamedAndRemoveUntil<void>(
                  '/welcome',
                  (Route<dynamic> _) => false,
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final bool reminders = controller.snapshot.remindersEnabled;
    final String reminderTime = NotificationService.formatTime(
      controller.snapshot.reminderHour,
      controller.snapshot.reminderMinute,
    );

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const GradientHeader(
              title: 'Settings & Privacy',
              subtitle: 'Your profile, reminders, layout and data',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionCard(
                      title: 'Profile',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _name,
                            decoration: const InputDecoration(labelText: 'Full name'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(labelText: 'Email'),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _saveProfile,
                            icon: const Icon(Icons.person_outline_rounded),
                            label: const Text('Save profile'),
                          ),
                          const SizedBox(height: 20),
                          const Divider(height: 1),
                          const SizedBox(height: 16),
                          const Text('Change password',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _currentPassword,
                            obscureText: true,
                            decoration: const InputDecoration(
                                labelText: 'Current password'),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _newPassword,
                            obscureText: true,
                            decoration: const InputDecoration(
                                labelText: 'New password (6+ characters)'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _changePassword,
                            child: const Text('Update password'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Daily reminder notifications',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Enable daily reminder'),
                            subtitle: Text(
                              reminders
                                  ? 'A gentle nudge around $reminderTime every day'
                                  : 'Off — turn on when you want a daily prompt',
                            ),
                            value: reminders,
                            onChanged: (bool value) async {
                              final bool ok = await controller.setReminders(value);
                              if (!context.mounted) return;
                              if (!ok && value) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Notification permission was not granted.'),
                                  ),
                                );
                              }
                            },
                          ),
                          if (reminders) ...<Widget>[
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickReminderTime,
                                    icon: const Icon(Icons.schedule_rounded),
                                    label: Text('Time: $reminderTime'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filledTonal(
                                  onPressed: () async {
                                    final bool ok =
                                        await controller.sendTestReminder();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(ok
                                              ? 'Test notification sent.'
                                              : 'Notifications are available on Android.'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.notifications_active_rounded),
                                  tooltip: 'Send test notification',
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Layout & appearance',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const Text('Theme',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          SegmentedButton<ThemeMode>(
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system, label: Text('System')),
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light, label: Text('Light')),
                              ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark, label: Text('Dark')),
                            ],
                            selected: <ThemeMode>{controller.themeMode},
                            onSelectionChanged: (Set<ThemeMode> selection) =>
                                controller.setThemeMode(selection.first),
                          ),
                          const SizedBox(height: 16),
                          const Text('Card density',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          SegmentedButton<String>(
                            segments: const <ButtonSegment<String>>[
                              ButtonSegment<String>(
                                  value: 'comfortable', label: Text('Comfortable')),
                              ButtonSegment<String>(
                                  value: 'compact', label: Text('Compact')),
                            ],
                            selected: <String>{controller.snapshot.layoutDensity},
                            onSelectionChanged: (Set<String> selection) =>
                                controller.setLayoutDensity(selection.first),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Data & privacy',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const Text(
                            'All accounts, quiz results, journal entries and progress are '
                            'stored privately on this device. Nothing is uploaded.',
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              OutlinedButton.icon(
                                onPressed: () => _showExport(context, controller),
                                icon: const Icon(Icons.download_outlined),
                                label: const Text('Export data'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _confirmClear(context, controller),
                                icon: const Icon(Icons.delete_sweep_outlined),
                                label: const Text('Clear progress'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _confirmDeleteAccount(context, controller),
                                icon: const Icon(Icons.person_remove_outlined),
                                label: const Text('Delete account'),
                              ),
                            ],
                          ),
                        ],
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
