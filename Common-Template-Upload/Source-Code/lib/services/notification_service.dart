import 'package:flutter/services.dart';

/// Feature 22: optional daily reminder notifications via native Android
/// AlarmManager. Falls back safely on web/desktop and in widget tests.
class NotificationService {
  static const MethodChannel _channel = MethodChannel('strengthspotter/notifications');

  static Future<bool> requestPermission() async {
    try {
      final bool? granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setDailyReminder(int hour, int minute) async {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return false;
    try {
      final bool? ok = await _channel.invokeMethod<bool>('setDailyReminder', <String, int>{
        'hour': hour,
        'minute': minute,
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> cancelDailyReminder() async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>('cancelDailyReminder');
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> showTestNotification() async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>('showTestNotification');
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static String formatTime(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
