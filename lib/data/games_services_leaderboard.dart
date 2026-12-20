import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart';

import 'leaderboard_service.dart';
import 'platform_leaderboard_config.dart';

/// Game Center (iOS) and Google Play Games (Android) implementation of
/// [LeaderboardService]. Every call fails soft: a missing sign-in or an
/// unconfigured board returns false instead of throwing.
class GamesServicesLeaderboard implements LeaderboardService {
  bool _signedIn = false;

  Future<bool> _ensureSignedIn() async {
    if (_signedIn) return true;
    try {
      await GamesServices.signIn();
      _signedIn = await GamesServices.isSignedIn;
    } catch (e) {
      debugPrint('Games sign-in failed: $e');
    }
    return _signedIn;
  }

  @override
  Future<bool> submit(String boardId, int score) async {
    final ids = LeaderboardBoardIds.boards[boardId];
    if (ids == null || !await _ensureSignedIn()) return false;
    try {
      await GamesServices.submitScore(
        score: Score(
          androidLeaderboardID: ids.android,
          iOSLeaderboardID: ids.ios,
          value: score,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Leaderboard submit failed: $e');
      return false;
    }
  }

  @override
  Future<bool> show(String boardId) async {
    final ids = LeaderboardBoardIds.boards[boardId];
    if (ids == null || !await _ensureSignedIn()) return false;
    try {
      await GamesServices.showLeaderboards(
        iOSLeaderboardID: ids.ios,
        androidLeaderboardID: ids.android,
      );
      return true;
    } catch (e) {
      debugPrint('Leaderboard show failed: $e');
      return false;
    }
  }
}

/// The service the app should use: the platform one only when the flag is on.
LeaderboardService buildLeaderboardService({
  required bool Function() isOptedOut,
  bool? enabled,
}) {
  final on = enabled ?? kPlatformLeaderboardsEnabled;
  return GatedLeaderboardService(
    on ? GamesServicesLeaderboard() : const NoopLeaderboardService(),
    isOptedOut: isOptedOut,
  );
}
