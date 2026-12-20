/// Weekly XP leagues (#88). Local-only: the player is ranked against
/// deterministic bots until server leaderboards exist.
enum LeagueTier { bronze, silver, gold, platinum, diamond, master }

enum LeagueOutcome { promoted, stayed, demoted }

class LeagueStanding {
  const LeagueStanding({
    required this.name,
    required this.xp,
    required this.isPlayer,
  });
  final String name;
  final int xp;
  final bool isPlayer;
}

class LeagueEngine {
  const LeagueEngine._();

  static const int leagueSize = 10;
  static const int promoteCount = 3;
  static const int demoteCount = 3;

  /// Monday of [d]'s week as `yyyy-mm-dd`.
  static String weekId(DateTime d) {
    final monday = DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-'
        '${monday.day.toString().padLeft(2, '0')}';
  }

  /// Deterministic bot XP for slot [index] (0..8) in [tier] during [week].
  static int botXp(LeagueTier tier, String week, int index) {
    var h = week.hashCode ^ (tier.index * 7919) ^ (index * 104729);
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    final base = 200 + tier.index * 150;
    return base + h % (base + 400);
  }

  /// Standings sorted by XP descending. Ties rank the player ahead of bots.
  static List<LeagueStanding> standings(
    LeagueTier tier,
    String week,
    int playerXp,
  ) {
    final all = <LeagueStanding>[
      LeagueStanding(name: 'You', xp: playerXp, isPlayer: true),
      for (var i = 0; i < leagueSize - 1; i++)
        LeagueStanding(
          name: 'Bot ${i + 1}',
          xp: botXp(tier, week, i),
          isPlayer: false,
        ),
    ];
    final ranked = [...all];
    ranked.sort((a, b) {
      final c = b.xp.compareTo(a.xp);
      if (c != 0) return c;
      return a.isPlayer == b.isPlayer ? 0 : (a.isPlayer ? -1 : 1);
    });
    return ranked;
  }

  /// 1-based rank of the player.
  static int rank(LeagueTier tier, String week, int playerXp) =>
      standings(tier, week, playerXp).indexWhere((s) => s.isPlayer) + 1;

  /// A player with no XP never moves up, and Bronze never demotes.
  static LeagueOutcome outcome(LeagueTier tier, String week, int playerXp) {
    final r = rank(tier, week, playerXp);
    if (r <= promoteCount && playerXp > 0 && tier != LeagueTier.master) {
      return LeagueOutcome.promoted;
    }
    if (r > leagueSize - demoteCount && tier != LeagueTier.bronze) {
      return LeagueOutcome.demoted;
    }
    return LeagueOutcome.stayed;
  }

  static LeagueTier next(LeagueTier tier, LeagueOutcome o) {
    final i = switch (o) {
      LeagueOutcome.promoted => tier.index + 1,
      LeagueOutcome.demoted => tier.index - 1,
      LeagueOutcome.stayed => tier.index,
    };
    return LeagueTier.values[i.clamp(0, LeagueTier.values.length - 1)];
  }
}
