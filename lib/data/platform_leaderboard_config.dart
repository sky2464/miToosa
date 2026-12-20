/// Platform leaderboards (#87) are off until the boards exist in App Store
/// Connect and Play Console. Enable with
/// `--dart-define=PLATFORM_LEADERBOARDS=true`.
const bool kPlatformLeaderboardsEnabled = bool.fromEnvironment(
  'PLATFORM_LEADERBOARDS',
);

/// Placeholder board IDs. Replace with the real identifiers once created
/// (see docs/PLATFORM-LEADERBOARDS-SETUP.md).
class LeaderboardBoardIds {
  const LeaderboardBoardIds._();

  static const String weeklyXp = 'REPLACE_ME_WEEKLY_XP';

  static const Map<String, ({String ios, String android})> boards = {
    weeklyXp: (
      ios: 'com.chicademy.mitoosa.leaderboard.weekly_xp',
      android: 'REPLACE_ME_PLAY_GAMES_LEADERBOARD_ID',
    ),
  };
}
