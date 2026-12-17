import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'player_progress.dart';

/// Integrity-hash helpers for [PlayerProgress] (HMAC-SHA256 over a stable payload).
extension PlayerProgressIntegrity on PlayerProgress {
  static String _sortedMapPayload(Map<String, int> m) {
    final keys = m.keys.toList()..sort();
    return keys.map((k) => '$k:${m[k]}').join(',');
  }

  static String _sortedStringMapPayload(Map<String, String> m) {
    final keys = m.keys.toList()..sort();
    return keys.map((k) => '$k:${m[k]}').join(',');
  }

  String calculateHash(String secretKey) {
    final parts = <String>[
      playerId,
      '$totalXP',
      '$coins',
      '$streakCount',
      '$bestStreak',
      _sortedMapPayload(levelStars),
      '$hearts',
      '$diamonds',
      adaptiveHistory.join(','),
      '${difficultyMode.index}',
      seenTutorialWorlds.join(','),
      '$streakFreezeCount',
      '$dailyRewardDay',
      streakMilestones.join(','),
      unlockedAchievements.join(','),
      _sortedMapPayload(achievementProgress),
      lastDailyRewardClaim?.toUtc().toIso8601String() ?? '',
      playHistory.map((d) => d.toUtc().toIso8601String()).join(','),
      '$dailyXP',
      dailyXPDate?.toUtc().toIso8601String() ?? '',
      _sortedMapPayload(levelXP),
      _sortedMapPayload(levelBestTime),
      _sortedStringMapPayload(levelBestDifficulty),
    ];
    final payload = parts.join('|');

    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(payload);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);
    return digest.toString();
  }

  bool isValid(String secretKey) {
    if (integrityHash == null) return true; // Migrating or new
    return integrityHash == calculateHash(secretKey);
  }
}
