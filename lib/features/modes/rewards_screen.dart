import 'package:flutter/material.dart';

import '../../data/coin_wallet.dart';
import '../../core/engine/league_engine.dart';
import '../../data/cosmetics_store.dart';
import '../../data/league_store.dart';
import '../../data/season_store.dart';

/// Season reward track and the coin store.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key, required this.wallet});
  final CoinWallet wallet;

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  SeasonStore? _season;
  CosmeticsStore? _cosmetics;
  int _coins = 0;
  int _xp = 0;
  LeagueStore? _league;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final season = await SeasonStore.load();
    final cosmetics = await CosmeticsStore.load();
    final xp = await season.xp();
    final league = await LeagueStore.load();
    await league.roll();
    final coins = await widget.wallet.balance();
    if (!mounted) return;
    setState(() {
      _season = season;
      _league = league;
      _cosmetics = cosmetics;
      _xp = xp;
      _coins = coins;
    });
  }

  Future<void> _claim(int tier) async {
    final coins = await _season!.claim(tier);
    if (coins > 0) await widget.wallet.add(coins);
    await _reload();
  }

  Future<void> _select(Cosmetic item) async {
    final store = _cosmetics!;
    if (!await store.buy(item, widget.wallet)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not enough coins.')));
      return;
    }
    await store.equip(item);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final season = _season;
    final cosmetics = _cosmetics;
    final titles = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: season == null || cosmetics == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('🪙 $_coins coins', style: titles),
                const SizedBox(height: 16),
                Text('Season track · $_xp XP this month', style: titles),
                for (var t = 1; t <= SeasonStore.tierCount; t++)
                  ListTile(
                    title: Text('Tier $t · ${t * SeasonStore.xpPerTier} XP'),
                    subtitle: Text('${SeasonStore.rewardForTier(t)} coins'),
                    trailing: season.claimed.contains(t)
                        ? const Text('Claimed')
                        : FilledButton(
                            onPressed: _xp >= t * SeasonStore.xpPerTier
                                ? () => _claim(t)
                                : null,
                            child: const Text('Claim'),
                          ),
                  ),
                const SizedBox(height: 16),
                Text('Store', style: titles),
                for (final c in CosmeticsStore.catalogue)
                  ListTile(
                    title: Text(c.name),
                    subtitle: Text(
                      cosmetics.owned.contains(c.id)
                          ? 'Owned'
                          : '${c.price} coins',
                    ),
                    trailing: cosmetics.equippedId == c.id
                        ? const Icon(Icons.check_circle)
                        : TextButton(
                            onPressed: () => _select(c),
                            child: Text(
                              cosmetics.owned.contains(c.id) ? 'Use' : 'Buy',
                            ),
                          ),
                  ),
                if (_league != null) ...[
                  const SizedBox(height: 16),
                  ..._leagueSection(titles),
                ],
              ],
            ),
    );
  }

  List<Widget> _leagueSection(TextStyle? titles) {
    final league = _league!;
    final tier = league.tier;
    final week = LeagueEngine.weekId(DateTime.now());
    final rows = LeagueEngine.standings(tier, week, league.weeklyXp);
    final name = tier.name[0].toUpperCase() + tier.name.substring(1);
    return [
      Text('$name league · ${league.weeklyXp} XP this week', style: titles),
      Text(
        'Top ${LeagueEngine.promoteCount} move up, bottom '
        '${LeagueEngine.demoteCount} move down at week end.',
      ),
      for (var i = 0; i < rows.length; i++)
        ListTile(
          dense: true,
          leading: Text('${i + 1}'),
          title: Text(
            rows[i].name,
            style: rows[i].isPlayer
                ? const TextStyle(fontWeight: FontWeight.bold)
                : null,
          ),
          trailing: Text('${rows[i].xp} XP'),
        ),
    ];
  }
}
