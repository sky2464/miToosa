import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/content_provider.dart';
import 'package:mitoosa/data/active_session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a free game is a five-puzzle session (BL-42)', () {
    expect(ContentProvider.puzzlesPerSession, 5);
  });

  test('no active session by default', () async {
    expect(await const ActiveSessionRepository().load(), isNull);
  });

  test('save then load round-trips so a relaunch can resume', () async {
    const repo = ActiveSessionRepository();
    await repo.save(
      const ActiveSession(
        trackId: 'shapes',
        startLevelIndex: 5,
        currentLevelIndex: 7,
        difficultyName: 'medium',
        sessionXP: 12,
      ),
    );
    final s = await repo.load();
    expect(s, isNotNull);
    expect(s!.trackId, 'shapes');
    expect(s.startLevelIndex, 5);
    expect(s.currentLevelIndex, 7);
    expect(s.difficultyName, 'medium');
    expect(s.sessionXP, 12);
  });

  test('clear removes the session', () async {
    const repo = ActiveSessionRepository();
    await repo.save(
      const ActiveSession(
        trackId: 't',
        startLevelIndex: 0,
        currentLevelIndex: 1,
        difficultyName: 'easy',
        sessionXP: 0,
      ),
    );
    await repo.clear();
    expect(await repo.load(), isNull);
  });
}
