import 'package:shared_preferences/shared_preferences.dart';

import '../core/content/realm_catalog.dart';

/// Remembers which cleared realms the player has already been congratulated
/// for. First run with no record silently marks existing clears as seen, so
/// players with old progress are not spammed.
class RealmCelebrations {
  RealmCelebrations(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'realms_celebrated';

  static Future<RealmCelebrations> load() async =>
      RealmCelebrations(await SharedPreferences.getInstance());

  /// Realms cleared now that have not been celebrated yet. Marks them seen
  /// only through [markCelebrated]; the very first call just seeds the set.
  Future<List<Realm>> pending(
    RealmCatalog catalog,
    Map<String, int> levelStars,
  ) async {
    final cleared = [
      for (final r in catalog.realms)
        if (catalog.isCleared(r, levelStars)) r,
    ];
    final seen = _prefs.getStringList(_key);
    if (seen == null) {
      await _prefs.setStringList(_key, [for (final r in cleared) r.id]);
      return const [];
    }
    return [
      for (final r in cleared)
        if (!seen.contains(r.id)) r,
    ];
  }

  Future<void> markCelebrated(Realm realm) async {
    final seen = _prefs.getStringList(_key) ?? <String>[];
    if (!seen.contains(realm.id)) {
      await _prefs.setStringList(_key, [...seen, realm.id]);
    }
  }
}
