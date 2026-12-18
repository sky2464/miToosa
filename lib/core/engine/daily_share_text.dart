/// Spoiler-free share text for a finished daily challenge (BL-56 task 2.2).
///
/// Shows only which of the five puzzles were solved, never the puzzles or
/// their answers, so friends who have not played yet are not spoiled.
String dailyShareText({
  required DateTime date,
  required List<bool> results,
  required int score,
}) {
  final day =
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  final squares = results.map((ok) => ok ? '🟩' : '⬛').join();
  final solved = results.where((ok) => ok).length;
  return 'miToosa daily $day\n$squares  $solved/${results.length} · $score pts';
}
