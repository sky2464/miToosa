import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/player_progress.dart';
import '../../data/player_progress_provider.dart';
import '../../theme/design_system.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/stat_pill.dart';
import '../../widgets/weekly_bars.dart';
import '../achievements/achievements_screen.dart';
import '../engagement/daily_reward_controller.dart';
import '../engagement/daily_reward_prompt.dart';
import '../streak/streak_calendar_screen.dart';

/// Progress screen — XP hero, recent performance, weekly activity, achievements.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(playerProgressProvider);
    return progressAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AethericPulseDark.brandBlue),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error loading progress',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      data: (progress) => _ProgressBody(progress: progress),
    );
  }
}

class _ProgressBody extends ConsumerWidget {
  final PlayerProgress progress;
  const _ProgressBody({required this.progress});

  /// Days played in the last 7 (index 6 = today), taken from saved play
  /// history only: 1 if the player played that day, otherwise 0. No XP is
  /// estimated, so every bar traces to a recorded session.
  List<int> _deriveWeeklyActivity() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final byDay = List<int>.filled(7, 0);
    for (final d in progress.playHistory) {
      final diff = todayDate
          .difference(DateTime(d.year, d.month, d.day))
          .inDays;
      if (diff >= 0 && diff < 7) {
        byDay[6 - diff] = 1;
      }
    }
    return byDay;
  }

  List<AchievementData> _buildAchievements() {
    final unlocked = progress.unlockedAchievements.toSet();
    final prog = progress.achievementProgress;
    final defs = [
      ('novice_mind', 'Novice mind', 'Complete your first puzzle', 1),
      ('focus_master', 'Focus master', '15 perfect runs', 15),
      ('memory_marvel', 'Memory marvel', 'Beat Memory Lab level 25', 25),
      ('logic_legend', 'Logic legend', '30 logic puzzles, no hints', 30),
      ('daily_spark', 'Daily spark', '7-day streak', 7),
      ('ultimate_brain', 'Ultimate brain', 'All tracks at level 20+', 23),
    ];
    return defs.map((d) {
      final (id, name, sub, total) = d;
      return AchievementData(
        id: id,
        name: name,
        subtitle: sub,
        unlocked: unlocked.contains(id),
        progress: prog[id] ?? 0,
        total: total,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = progress.totalXP;
    final daily = DailyRewardController(progress: progress);
    final level = (xp ~/ 1000) + 1;
    final levelXp = xp % 1000;
    final levelPct = levelXp / 10.0; // 0–100
    final totalStars = progress.levelStars.values.fold<int>(0, (a, b) => a + b);
    final history = progress.adaptiveHistory;
    final avgStars = history.isEmpty
        ? 0.0
        : history.reduce((a, b) => a + b) / history.length;
    final weekly = _deriveWeeklyActivity();
    final daysPlayed = weekly.fold<int>(0, (a, b) => a + b);
    final achievements = _buildAchievements();
    final unlockedCount = achievements.where((a) => a.unlocked).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
      children: [
        // ── XP Hero ───────────────────────────────────────────────────────
        GlassCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              ProgressRing(
                percent: levelPct,
                size: 132,
                strokeWidth: 10,
                centerChild: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShaderMask(
                        shaderCallback: (r) => AP.gradPrimary.createShader(r),
                        child: Text(
                          '$xp',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                            height: 1.0,
                            letterSpacing: -0.84,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('TOTAL XP', style: AP.eyebrow()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('PILOT RANK', style: AP.eyebrow()),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'Lv ',
                          style: AP.headlineMd().copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        ShaderMask(
                          shaderCallback: (r) => AP.gradPrimary.createShader(r),
                          child: Text(
                            '$level',
                            style: AP.headlineMd().copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${1000 - levelXp} XP to level ${level + 1}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: AP.fgMeta,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: (levelPct / 100).clamp(0.0, 1.0),
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AP.gradPrimary,
                            borderRadius: BorderRadius.circular(3),
                            boxShadow: [
                              BoxShadow(
                                color: AP.blueLight.withValues(alpha: 0.6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        // BL-08 Economy Messaging Clarity:
                        // explicit units + Semantics labels so players
                        // understand what each stat means without tapping.
                        Semantics(
                          label:
                              'Daily streak: ${progress.streakCount} day${progress.streakCount == 1 ? '' : 's'}',
                          child: StatPill(
                            icon: const Icon(Icons.local_fire_department),
                            label: '${progress.streakCount} day',
                            tint: StatPillTint.orange,
                          ),
                        ),
                        Semantics(
                          label: 'Total stars earned: $totalStars',
                          child: StatPill(
                            icon: const Icon(Icons.star),
                            label: '$totalStars ★',
                            tint: StatPillTint.purple,
                          ),
                        ),
                        Semantics(
                          label:
                              '${progress.freeGamesRemaining} of 25 daily sessions remaining. Resets at midnight.',
                          child: StatPill(
                            icon: const Icon(Icons.bolt),
                            label: '${progress.freeGamesRemaining}/25',
                            tint: StatPillTint.amber,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Engagement (BL-35) ────────────────────────────────────────────
        GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              _EngagementNavRow(
                icon: Icons.card_giftcard_outlined,
                title: 'Daily rewards',
                subtitle: daily.canClaim
                    ? 'Reward ready — day ${daily.highlightDay}'
                    : 'Claimed for today',
                onTap: () =>
                    showDailyRewardSheet(context, ref: ref, progress: progress),
              ),
              const Divider(height: 1, indent: 56),
              _EngagementNavRow(
                icon: Icons.local_fire_department_outlined,
                title: 'Streak calendar',
                subtitle:
                    '${progress.streakCount} day streak · best ${progress.bestStreak}',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StreakCalendarScreen(
                        streakCount: progress.streakCount,
                        bestStreak: progress.bestStreak,
                        playHistory: progress.playHistory,
                        streakFreezeCount: progress.streakFreezeCount,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 56),
              _EngagementNavRow(
                icon: Icons.emoji_events_outlined,
                title: 'Achievements',
                subtitle: '$unlockedCount of ${achievements.length} unlocked',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AchievementsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Recent performance (recorded results only) ────────────────────
        GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent performance',
                style: AP.headlineMd().copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              if (history.isEmpty)
                const Text(
                  'Complete levels to build your history.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AP.fgMeta,
                  ),
                )
              else
                Semantics(
                  label:
                      'Average ${avgStars.toStringAsFixed(1)} stars over your last ${history.length} levels',
                  child: Row(
                    children: [
                      Text(
                        avgStars.toStringAsFixed(1),
                        style: AP.headlineMd().copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'average stars over your last ${history.length} level${history.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AP.fgMeta,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Weekly bars ───────────────────────────────────────────────────
        GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'This week',
                    style: AP.headlineMd().copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$daysPlayed',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AP.amber,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Text(
                        '/7 days',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: AP.fgMeta,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WeeklyBars(dailyXp: weekly),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Milestones / achievements ─────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Milestones',
              style: AP.headlineMd().copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$unlockedCount of ${achievements.length} unlocked',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: AP.fgMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.78,
          ),
          itemCount: achievements.length,
          itemBuilder: (_, i) => AchievementCard(a: achievements[i]),
        ),
      ],
    );
  }
}

class _EngagementNavRow extends StatelessWidget {
  const _EngagementNavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AethericPulseDark.minTapTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: AP.blueLight),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AP.headlineMd().copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: AP.fgMeta,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AP.fgMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
