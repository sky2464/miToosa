import 'dart:convert';

/// A themed realm that groups several tracks (ported from iToosa's worlds).
///
/// Realms unlock linearly: realm N+1 opens once realm N is cleared. Players
/// with existing progress in a realm are never locked out of it.
class Realm {
  const Realm({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.trackIds,
  });

  final String id;
  final String name;
  final String subtitle;
  final String icon;
  final List<String> trackIds;

  factory Realm.fromJson(Map<String, dynamic> json) => Realm(
    id: json['id'] as String,
    name: json['name'] as String,
    subtitle: json['subtitle'] as String,
    icon: json['icon'] as String? ?? '🧩',
    trackIds: List<String>.from(json['trackIds'] as List),
  );
}

class RealmCatalog {
  RealmCatalog(this.realms);

  /// Levels a player must complete in every track of a realm to clear it.
  static const int clearLevelsPerTrack = 3;

  final List<Realm> realms;

  factory RealmCatalog.parse(String jsonString) => RealmCatalog([
    for (final e in jsonDecode(jsonString) as List)
      Realm.fromJson(e as Map<String, dynamic>),
  ]);

  Realm? realmForTrack(String trackId) {
    for (final r in realms) {
      if (r.trackIds.contains(trackId)) return r;
    }
    return null;
  }

  /// Every track id must appear in exactly one realm.
  void validate(Iterable<String> allTrackIds) {
    final seen = <String>{};
    final errors = <String>[];
    for (final r in realms) {
      for (final t in r.trackIds) {
        if (!seen.add(t)) errors.add('track $t is in more than one realm');
      }
    }
    for (final t in allTrackIds) {
      if (!seen.contains(t)) errors.add('track $t is not in any realm');
    }
    for (final t in seen) {
      if (!allTrackIds.contains(t)) errors.add('unknown track $t in realms');
    }
    if (errors.isNotEmpty) throw FormatException(errors.join('; '));
  }

  static int _completed(Map<String, int> levelStars, String trackId) =>
      levelStars.entries
          .where((e) => e.key.startsWith('${trackId}_') && e.value > 0)
          .length;

  bool isCleared(Realm realm, Map<String, int> levelStars) => realm.trackIds
      .every((t) => _completed(levelStars, t) >= clearLevelsPerTrack);

  /// Fraction (0–1) of the realm's clear requirement that is done.
  double clearProgress(Realm realm, Map<String, int> levelStars) {
    final need = realm.trackIds.length * clearLevelsPerTrack;
    final have = realm.trackIds.fold<int>(
      0,
      (sum, t) =>
          sum + _completed(levelStars, t).clamp(0, clearLevelsPerTrack).toInt(),
    );
    return need == 0 ? 1 : have / need;
  }

  bool isUnlocked(Realm realm, Map<String, int> levelStars) {
    final i = realms.indexOf(realm);
    if (i <= 0) return true;
    if (isCleared(realms[i - 1], levelStars)) return true;
    // Grandfather existing progress.
    return realm.trackIds.any((t) => _completed(levelStars, t) > 0);
  }
}
