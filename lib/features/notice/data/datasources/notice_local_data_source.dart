import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the read flag of every notice the user has changed, so read state
/// survives an app restart even though the mock server starts fresh.
class NoticeLocalDataSource {
  NoticeLocalDataSource(this._prefs);

  static const storageKey = 'notice_read_flags';

  final SharedPreferences _prefs;

  Map<String, bool> readFlags() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (id, value) => MapEntry(id, value == true),
      );
    } on FormatException {
      return {};
    }
  }

  Future<void> saveReadFlags(Map<String, bool> updates) async {
    final flags = readFlags()..addAll(updates);
    await _prefs.setString(storageKey, jsonEncode(flags));
  }
}
