import 'package:flutter/material.dart';

import '../../core/engine/game_mode_engine.dart';
import '../../core/models/puzzle.dart';
import '../../core/engine/mission_engine.dart';
import '../../data/coin_wallet.dart';
import '../../data/mission_store.dart';
import '../../data/mode_scores.dart';
import 'mode_play_screen.dart';
import '../../core/analytics/analytics_sink.dart';
import '../../data/free_game_gate.dart';
import 'rewards_screen.dart';

/// Lists the standalone play modes with personal bests.
class ModeSelectScreen extends StatefulWidget {
  const ModeSelectScreen({super.key, this.wallet, this.gate, this.analytics});

  final CoinWallet? wallet;

  /// Charges one free game per endless or sprint run. Null means free play.
  final FreeGameGate? gate;

  /// Receives BL-43 mode and mission events. Null disables reporting.
  final AnalyticsSink? analytics;

  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> {
  ModeScores? _scores;
  List<Mission> _missions = const [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final s = await ModeScores.load();
    final m = await (await MissionStore.load()).current();
    if (mounted) {
      setState(() {
        _scores = s;
        _missions = m;
      });
    }
  }

  Future<void> _open(GameMode mode) async {
    PuzzleRule? rule;
    if (mode == GameMode.practice) {
      rule = await _pickRule();
      if (rule == null) return;
    }
    if (!mounted) return;
    if ((mode == GameMode.endless || mode == GameMode.sprint) &&
        widget.gate != null &&
        !await widget.gate!.consume()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No free games left today. Practice is always free.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ModePlayScreen(
          mode: mode,
          practiceRule: rule,
          wallet: widget.wallet,
          analytics: widget.analytics,
        ),
      ),
    );
    await _reload();
  }

  Future<PuzzleRule?> _pickRule() => showModalBottomSheet<PuzzleRule>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      builder: (ctx, controller) => ListView(
        controller: controller,
        children: [
          const ListTile(title: Text('Choose a puzzle type')),
          for (final r in PuzzleRule.values)
            ListTile(title: Text(r.name), onTap: () => Navigator.pop(ctx, r)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scores = _scores;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game modes'),
        actions: [
          if (widget.wallet != null)
            IconButton(
              tooltip: 'Rewards and store',
              icon: const Icon(Icons.card_giftcard),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RewardsScreen(wallet: widget.wallet!),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_missions.isNotEmpty) ...[
            Text('Missions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final m in _missions)
              Semantics(
                label:
                    '${m.title}: ${m.description}, ${m.progress} of ${m.target}'
                    '${m.isComplete ? ', complete' : ''}',
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      m.isComplete
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                    title: Text(m.weekly ? '${m.title} (weekly)' : m.title),
                    subtitle: Text('${m.description} · ${m.coinReward} coins'),
                    trailing: Text('${m.progress}/${m.target}'),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Modes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
          ],
          for (final m in GameMode.values)
            Card(
              child: ListTile(
                title: Text(m.title),
                subtitle: Text(
                  scores == null
                      ? m.description
                      : switch (m) {
                          GameMode.daily =>
                            scores.dailyDone()
                                ? 'Done for today · best ${scores.best(m)}'
                                : '${m.description} Best ${scores.best(m)}',
                          GameMode.practice => m.description,
                          _ => '${m.description} Best ${scores.best(m)}',
                        },
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(m),
              ),
            ),
        ],
      ),
    );
  }
}
