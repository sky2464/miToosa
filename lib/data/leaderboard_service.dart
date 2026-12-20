import 'leaderboard_entry.dart';

/// Platform leaderboard seam (#87): Game Center on iOS, Play Games on
/// Android. A plugin-backed implementation plugs in behind this interface
/// once the store-side boards exist (BL-22); until then [NoopLeaderboardService]
/// keeps the app working with no network or native setup.
abstract class LeaderboardService {
  /// Submits [score] to [boardId]. Returns true only when it was sent.
  Future<bool> submit(String boardId, int score);

  /// Opens the platform leaderboard UI. Returns false when unavailable.
  Future<bool> show(String boardId);
}

class NoopLeaderboardService implements LeaderboardService {
  const NoopLeaderboardService();

  @override
  Future<bool> submit(String boardId, int score) async => false;

  @override
  Future<bool> show(String boardId) async => false;
}

/// Wraps a platform service so every score is validated and the player's
/// opt-out is respected before anything leaves the device.
class GatedLeaderboardService implements LeaderboardService {
  GatedLeaderboardService(this._inner, {required this.isOptedOut});

  final LeaderboardService _inner;
  final bool Function() isOptedOut;

  static bool isValidScore(int score) =>
      score > 0 && score <= kMaxLeaderboardScore;

  @override
  Future<bool> submit(String boardId, int score) async {
    if (isOptedOut() || !isValidScore(score)) return false;
    return _inner.submit(boardId, score);
  }

  @override
  Future<bool> show(String boardId) async =>
      isOptedOut() ? false : _inner.show(boardId);
}
