import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Developer-only switches (#93). Ignored in release builds.
class DevFlags {
  DevFlags._();

  static const _unlockKey = 'dev_unlock_all';
  static bool _unlockAll = false;

  static bool get unlockAll => kDebugMode && _unlockAll;

  static Future<void> load() async {
    if (!kDebugMode) return;
    final prefs = await SharedPreferences.getInstance();
    _unlockAll = prefs.getBool(_unlockKey) ?? false;
  }

  static Future<void> setUnlockAll(bool value) async {
    _unlockAll = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_unlockKey, value);
  }
}
