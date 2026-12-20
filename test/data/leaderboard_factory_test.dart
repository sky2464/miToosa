import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/games_services_leaderboard.dart';
import 'package:mitoosa/data/platform_leaderboard_config.dart';

void main() {
  test('flag is off by default', () {
    expect(kPlatformLeaderboardsEnabled, isFalse);
  });

  test('disabled service never submits', () async {
    final s = buildLeaderboardService(isOptedOut: () => false, enabled: false);
    expect(await s.submit(LeaderboardBoardIds.weeklyXp, 500), isFalse);
    expect(await s.show(LeaderboardBoardIds.weeklyXp), isFalse);
  });

  test('every board has an iOS and Android id', () {
    for (final ids in LeaderboardBoardIds.boards.values) {
      expect(ids.ios, isNotEmpty);
      expect(ids.android, isNotEmpty);
    }
  });
}
