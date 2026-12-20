import 'package:flutter/material.dart';

import '../../../core/content_provider.dart';
import '../../../data/player_progress.dart';
import '../../../theme/design_system.dart';
import '../../../theme/design_tokens.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/kinetic_progress_bar.dart';

/// Daily XP the "Daily goal" card counts toward.
const int kDailyXpGoal = 100;

/// Completed levels in [track] (levels with at least one star).
int completedLevels(PlayerProgress progress, TrackDefinition track) {
  return progress.levelStars.entries
      .where((e) => e.key.startsWith('${track.id}_') && e.value > 0)
      .length;
}

/// The track the player should pick up next: the in-progress track with the
/// most levels cleared, otherwise the first track not started yet. Null when
/// every track is complete or there are no tracks.
TrackDefinition? recommendedTrack(
  PlayerProgress progress,
  List<TrackDefinition> tracks,
) {
  TrackDefinition? best;
  var bestDone = 0;
  TrackDefinition? firstNew;
  for (final t in tracks) {
    final done = completedLevels(progress, t);
    if (done == 0) {
      firstNew ??= t;
    } else if (done < t.targetLevelCount && done > bestDone) {
      best = t;
      bestDone = done;
    }
  }
  return best ?? firstNew;
}

/// XP earned today, or 0 when the stored counter belongs to an earlier day.
int xpToday(PlayerProgress progress, DateTime now) {
  final d = progress.dailyXPDate;
  if (d == null) return 0;
  final sameDay =
      d.year == now.year && d.month == now.month && d.day == now.day;
  return sameDay ? progress.dailyXP : 0;
}

/// Seven booleans for the last seven days, oldest first, true when the player
/// played that day.
List<bool> playedLastSevenDays(PlayerProgress progress, DateTime now) {
  final played = {
    for (final d in progress.playHistory) DateTime(d.year, d.month, d.day),
  };
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (var i = 6; i >= 0; i--)
      played.contains(DateTime(today.year, today.month, today.day - i)),
  ];
}

/// Flat, quiet surface used across the redesigned home screen.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = GlassCard(
      borderRadius: AethericPulseDark.radiusCard,
      padding: padding,
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: card,
    );
  }
}

/// Seven-day activity strip: a dot per day, today highlighted.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.progress, required this.now});

  final PlayerProgress progress;
  final DateTime now;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    final days = playedLastSevenDays(progress, now);
    final activeCount = days.where((d) => d).length;
    return Semantics(
      container: true,
      label: 'Last seven days: played $activeCount of 7',
      child: ExcludeSemantics(
        child: SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('This week', style: theme.headlineMd())),
                  Text(
                    '$activeCount/7 days',
                    style: theme.label(color: theme.brandBlue),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++)
                    _DayDot(
                      letter:
                          _letters[DateTime(
                                now.year,
                                now.month,
                                now.day - (6 - i),
                              ).weekday -
                              1],
                      played: days[i],
                      isToday: i == 6,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.letter,
    required this.played,
    required this.isToday,
  });

  final String letter;
  final bool played;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: played ? theme.brandBlue : theme.dotPendingFill,
            border: Border.all(
              color: isToday ? theme.brandBlue : theme.dotPendingBorder,
              width: isToday ? 2 : 1,
            ),
          ),
          child: played
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          letter,
          style: theme.label(color: isToday ? theme.fg : theme.fgMuted),
        ),
      ],
    );
  }
}

/// Daily XP goal with a single progress bar.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key, required this.progress, required this.now});

  final PlayerProgress progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    final xp = xpToday(progress, now);
    final reached = xp >= kDailyXpGoal;
    return Semantics(
      container: true,
      label: reached
          ? 'Daily goal reached: $xp XP today'
          : 'Daily goal: $xp of $kDailyXpGoal XP today',
      child: ExcludeSemantics(
        child: SoftCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    reached ? Icons.emoji_events : Icons.flag_outlined,
                    size: 20,
                    color: reached ? AP.amber : theme.brandBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reached ? 'Daily goal reached' : 'Daily goal',
                      style: theme.headlineMd(),
                    ),
                  ),
                  Text(
                    '${xp.clamp(0, 9999)} / $kDailyXpGoal XP',
                    style: theme.label(color: theme.brandBlue),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              KineticProgressBar(value: xp / kDailyXpGoal, height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Pick up where you left off" card for [track].
class RecommendedTrackCard extends StatelessWidget {
  const RecommendedTrackCard({
    super.key,
    required this.track,
    required this.progress,
    required this.onTap,
  });

  final TrackDefinition track;
  final PlayerProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    final done = completedLevels(progress, track);
    final total = track.targetLevelCount;
    final started = done > 0;
    return Semantics(
      button: true,
      label:
          '${started ? 'Continue' : 'Try'} ${track.name}, $done of $total levels',
      excludeSemantics: true,
      child: SoftCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: theme.brandBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: track.iconAsset.isEmpty
                    ? Text(track.icon, style: const TextStyle(fontSize: 24))
                    : Image.asset(track.iconAsset, width: 30, height: 30),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    started ? 'Continue' : 'Try something new',
                    style: theme.label(color: theme.brandBlue),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.name,
                    style: theme.headlineMd(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  KineticProgressBar(
                    value: total == 0 ? 0 : done / total,
                    height: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: theme.fgMuted),
          ],
        ),
      ),
    );
  }
}

/// Four quick-access mode tiles. Each opens the mode picker.
class QuickModes extends StatelessWidget {
  const QuickModes({super.key, required this.onOpen});

  final VoidCallback onOpen;

  static const _modes = [
    (Icons.today_outlined, 'Daily'),
    (Icons.all_inclusive, 'Endless'),
    (Icons.timer_outlined, 'Sprint'),
    (Icons.fitness_center, 'Practice'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    return Semantics(
      button: true,
      label: 'Game modes: daily challenge, endless, sprint and practice',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < _modes.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpen,
                child: GlassCard(
                  borderRadius: AethericPulseDark.radiusCard,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    children: [
                      Icon(_modes[i].$1, color: theme.brandBlue, size: 24),
                      const SizedBox(height: 6),
                      Text(
                        _modes[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.label(color: theme.fg),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small section title used between home blocks.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: theme.headlineMd()),
    );
  }
}

/// Share of levels cleared per track category (0.0 to 1.0), only for
/// categories that have tracks.
Map<String, double> skillBreakdown(
  PlayerProgress progress,
  List<TrackDefinition> tracks,
) {
  final done = <String, int>{};
  final total = <String, int>{};
  for (final t in tracks) {
    final c = t.category.toLowerCase();
    done[c] = (done[c] ?? 0) + completedLevels(progress, t);
    total[c] = (total[c] ?? 0) + t.targetLevelCount;
  }
  return {
    for (final c in total.keys)
      if (total[c]! > 0) c: ((done[c] ?? 0) / total[c]!).clamp(0.0, 1.0),
  };
}

/// Player level with XP bar, stars earned and levels solved.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key, required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    final level = progress.totalXP ~/ 1000 + 1;
    final levelXp = progress.totalXP % 1000;
    final stars = progress.levelStars.values.fold<int>(0, (a, b) => a + b);
    final solved = progress.levelStars.values.where((v) => v > 0).length;
    return Semantics(
      container: true,
      label:
          'Level $level, $levelXp of 1000 XP. $stars stars earned, $solved solved.',
      child: ExcludeSemantics(
        child: SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Level $level', style: theme.headlineMd()),
                  ),
                  Flexible(
                    child: Text(
                      '$levelXp / 1000 XP',
                      style: theme.label(color: theme.fgMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              KineticProgressBar(value: levelXp / 1000, height: 6),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.star, size: 18, color: AP.amber),
                          ),
                        ),
                        TextSpan(text: '$stars stars earned'),
                      ],
                    ),
                    style: theme.label(color: AP.amber),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(
                              Icons.check_circle,
                              size: 18,
                              color: AP.emerald,
                            ),
                          ),
                        ),
                        TextSpan(text: '$solved solved'),
                      ],
                    ),
                    style: theme.label(color: AP.emerald),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Per-skill completion bars with strongest and focus-on summary. Hidden
/// until the player has cleared at least one level.
class SkillBreakdownCard extends StatelessWidget {
  const SkillBreakdownCard({
    super.key,
    required this.progress,
    required this.tracks,
  });

  final PlayerProgress progress;
  final List<TrackDefinition> tracks;

  static String _title(String c) =>
      c.isEmpty ? c : c[0].toUpperCase() + c.substring(1);

  @override
  Widget build(BuildContext context) {
    final theme = APTheme.of(context);
    final data = skillBreakdown(progress, tracks);
    if (data.length < 2 || data.values.every((v) => v == 0)) {
      return const SizedBox.shrink();
    }
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final strongest = entries.first;
    final focus = entries.last;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Skills', style: theme.headlineMd()),
          const SizedBox(height: 4),
          Text(
            'Strongest: ${_title(strongest.key)} · Focus on: ${_title(focus.key)}',
            style: theme.label(color: theme.fgMuted),
          ),
          const SizedBox(height: 12),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 76,
                    child: Text(
                      _title(e.key),
                      style: theme.label(color: theme.fg),
                    ),
                  ),
                  Expanded(
                    child: KineticProgressBar(value: e.value, height: 6),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${(e.value * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: theme.label(color: theme.fgMuted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
