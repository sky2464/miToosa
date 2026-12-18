import 'package:flutter/foundation.dart';

/// Developer-only switches (#93). Ignored in release builds and never saved:
/// the flag lives in memory for one app run, so a dev unlock cannot leak into
/// a later session or a real player's progress (BL-57 AC-006, AC-007).
class DevFlags {
  DevFlags._();

  static bool _unlockAll = false;

  /// Pure rule: the flag only counts outside release builds.
  static bool resolve({required bool releaseMode, required bool flag}) =>
      !releaseMode && flag;

  static bool get unlockAll =>
      resolve(releaseMode: kReleaseMode, flag: _unlockAll);

  /// Kept so `main` need not change; there is nothing to load.
  static Future<void> load() async {}

  static Future<void> setUnlockAll(bool value) async {
    _unlockAll = value;
  }
}
