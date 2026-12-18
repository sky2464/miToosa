import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/daily_share_text.dart';

void main() {
  test('share text shows results only and no puzzle content', () {
    final text = dailyShareText(
      date: DateTime(2026, 12, 8),
      results: [true, true, false, true, true],
      score: 40,
    );
    expect(text, 'miToosa daily 2026-12-08\n🟩🟩⬛🟩🟩  4/5 · 40 pts');
  });
}
