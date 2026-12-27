import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';
import '../models/user_snapshot.dart';

/// Offline-first persistence using SharedPreferences JSON blobs.
class LocalStorage {
  static const String kAccountsKey = 'strengthspotter_v1_accounts';
  static const String kSessionKey = 'strengthspotter_v1_session';
  static const String kOnboardingKey = 'strengthspotter_v1_onboarding_done';
  static String snapshotKey(String accountId) =>
      'strengthspotter_v1_data_$accountId';

  final SharedPreferences _prefs;

  const LocalStorage(this._prefs);

  static Future<LocalStorage> getInstance() async =>
      LocalStorage(await SharedPreferences.getInstance());

  List<UserAccount> loadAccounts() {
    final String? raw = _prefs.getString(kAccountsKey);
    if (raw == null || raw.isEmpty) return <UserAccount>[];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((dynamic e) => UserAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAccounts(List<UserAccount> accounts) =>
      _prefs.setString(
        kAccountsKey,
        jsonEncode(accounts.map((UserAccount a) => a.toJson()).toList()),
      );

  String? loadSessionAccountId() => _prefs.getString(kSessionKey);

  Future<void> saveSessionAccountId(String? id) async {
    if (id == null) {
      await _prefs.remove(kSessionKey);
    } else {
      await _prefs.setString(kSessionKey, id);
    }
  }

  bool loadOnboardingDone() => _prefs.getBool(kOnboardingKey) ?? false;

  Future<void> saveOnboardingDone(bool done) =>
      _prefs.setBool(kOnboardingKey, done);

  UserSnapshot loadSnapshot(String accountId) {
    final String? raw = _prefs.getString(snapshotKey(accountId));
    if (raw == null || raw.isEmpty) {
      return UserSnapshot(accountId: accountId);
    }
    return UserSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSnapshot(UserSnapshot snapshot) =>
      _prefs.setString(snapshotKey(snapshot.accountId), jsonEncode(snapshot.toJson()));

  Future<void> clearSnapshot(String accountId) =>
      _prefs.remove(snapshotKey(accountId));
}
