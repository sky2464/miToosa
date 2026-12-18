import 'package:flutter/material.dart';

import '../../core/engine/game_mode_engine.dart';
import '../../core/models/puzzle.dart';
import '../../data/mode_scores.dart';
import 'mode_play_screen.dart';

/// Lists the standalone play modes with personal bests.
class ModeSelectScreen extends StatefulWidget {
  const ModeSelectScreen({super.key});

  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> {
  ModeScores? _scores;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final s = await ModeScores.load();
    if (mounted) setState(() => _scores = s);
  }

  Future<void> _open(GameMode mode) async {
    PuzzleRule? rule;
    if (mode == GameMode.practice) {
      rule = await _pickRule();
      if (rule == null) return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ModePlayScreen(mode: mode, practiceRule: rule),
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
      appBar: AppBar(title: const Text('Game modes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
