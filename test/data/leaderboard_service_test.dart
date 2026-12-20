import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/leaderboard_entry.dart';
import 'package:mitoosa/data/leaderboard_service.dart';

class _Recording implements LeaderboardService {
  final sent = <int>[];
  @override
  Future<bool> submit(String boardId, int score) async {
    sent.add(score);
    return true;
  }

  @override
  Future<bool> show(String boardId) async => true;
}

void main() {
  test('valid scores are forwarded', () async {
    final inner = _Recording();
    final s = GatedLeaderboardService(inner, isOptedOut: () => false);
    expect(await s.submit('weekly', 500), isTrue);
    expect(inner.sent, [500]);
  });

  test('invalid scores are rejected', () async {
    final inner = _Recording();
    final s = GatedLeaderboardService(inner, isOptedOut: () => false);
    expect(await s.submit('weekly', 0), isFalse);
    expect(await s.submit('weekly', kMaxLeaderboardScore + 1), isFalse);
    expect(inner.sent, isEmpty);
  });

  test('opt-out blocks submit and show', () async {
    final inner = _Recording();
    final s = GatedLeaderboardService(inner, isOptedOut: () => true);
    expect(await s.submit('weekly', 500), isFalse);
    expect(await s.show('weekly'), isFalse);
    expect(inner.sent, isEmpty);
  });

  test('noop service reports unavailable', () async {
    const s = NoopLeaderboardService();
    expect(await s.submit('weekly', 500), isFalse);
    expect(await s.show('weekly'), isFalse);
  });
}
