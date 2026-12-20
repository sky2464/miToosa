import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/analytics/analytics_sink.dart';
import '../../core/engine/game_mode_engine.dart';
import '../../core/engine/mode_analytics.dart';
import '../../core/models/puzzle.dart';
import '../../data/coin_wallet.dart';
import '../../data/cosmetics_store.dart';
import '../../data/league_store.dart';
import '../../data/season_store.dart';
import '../../core/engine/mission_engine.dart';
import '../../data/mission_store.dart';
import '../../data/mode_scores.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/confetti_burst.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/shape_renderer.dart';

/// Plays one run of a [GameMode] (daily, endless, sprint, practice).
class ModePlayScreen extends StatefulWidget {
  const ModePlayScreen({
    super.key,
    required this.mode,
    this.practiceRule,
    this.wallet,
    this.analytics,
  });

  /// Receives BL-43 events. Null disables reporting.
  final AnalyticsSink? analytics;

  /// Enables mission payouts and buying power-ups. Null disables both.
  final CoinWallet? wallet;

  final GameMode mode;
  final PuzzleRule? practiceRule;

  @override
  State<ModePlayScreen> createState() => _ModePlayScreenState();
}

class _ModePlayScreenState extends State<ModePlayScreen> {
  late GameModeSession _session;
  Timer? _timer;
  bool? _lastCorrect;
  bool _newBest = false;
  bool _saved = false;
  bool _ended = false;
  int _coinsEarned = 0;
  List<Color>? _confetti;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _session = GameModeSession(
      mode: widget.mode,
      practiceRule: widget.practiceRule,
    );
    _lastCorrect = null;
    _newBest = false;
    _saved = false;
    _ended = false;
    _coinsEarned = 0;
    _timer?.cancel();
    widget.analytics?.track(ModeAnalytics.modeStart(widget.mode));
    if (widget.mode == GameMode.sprint) {
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() => _session.tick(const Duration(milliseconds: 250)));
        if (_session.isOver) _finish();
      });
    }
  }

  Future<void> _finish() async {
    _timer?.cancel();
    if (_saved) return;
    _saved = true;
    final scores = await ModeScores.load();
    final best = await scores.record(widget.mode, _session.score);
    final sess = _session;
    final missions = await MissionStore.load();
    final before = {
      for (final m in await missions.current())
        if (m.isComplete) m.id,
    };
    final after = await missions.recordRun(
      RunSummary(
        correct: sess.correctCount,
        bestStreak: sess.bestStreak,
        correctWithoutPowerUps: sess.correctWithoutPowerUps,
        perfect:
            widget.mode == GameMode.daily &&
            sess.answeredCount >= GameModeSession.dailyPuzzleCount &&
            sess.correctCount == sess.answeredCount,
      ),
    );
    // Each mission id pays once, even if the device clock moves back.
    var earned = 0;
    if (widget.wallet != null) {
      earned = await missions.claimPayouts(after);
      if (earned > 0) await widget.wallet!.add(earned);
    }
    for (final m in after) {
      if (m.isComplete && !before.contains(m.id)) {
        widget.analytics?.track(
          ModeAnalytics.missionComplete(missionId: m.id, coins: m.coinReward),
        );
      }
    }
    widget.analytics?.track(
      ModeAnalytics.modeEnd(
        widget.mode,
        score: sess.score,
        correct: sess.correctCount,
        answered: sess.answeredCount,
      ),
    );
    if (widget.mode != GameMode.practice) {
      await (await SeasonStore.load()).addXp(sess.score);
      await (await LeagueStore.load()).addXp(sess.score);
    }
    final palette = (await CosmeticsStore.load()).equipped.colors;
    if (mounted) {
      setState(() {
        _coinsEarned = widget.wallet == null ? 0 : earned;
        _confetti = palette;
      });
    }
    if (mounted) setState(() => _newBest = best);
  }

  void _answer(PuzzleOption option) {
    final correct = _session.submit(option.id);
    setState(() => _lastCorrect = correct);
    if (_session.isOver) _finish();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _optionContent(PuzzleOption o) {
    if (o.label != null) {
      return Text(
        o.label!,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [for (final i in o.items) ShapeRenderer(item: i, size: 28)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _session;
    final theme = Theme.of(context);
    if (s.isOver || _ended) return _results(context);
    final p = s.currentPuzzle;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.title),
        actions: [
          if (widget.mode != GameMode.daily)
            TextButton(
              onPressed: () {
                setState(() => _ended = true);
                _finish();
              },
              child: const Text('Finish'),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Semantics(
                label: 'Score ${s.score}',
                child: Text(
                  '${s.score} pts',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        // Keeps question and answers together on wide screens, and scrolls
        // instead of overflowing on short ones.
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _statusRow(context),
                  const SizedBox(height: 16),
                  Text(
                    p.prompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  if (p.targetItems.isNotEmpty)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final i in p.targetItems)
                          ShapeRenderer(item: i, size: 44),
                      ],
                    ),
                  const SizedBox(height: 32),
                  if (_lastCorrect != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _lastCorrect! ? 'Correct!' : 'Not quite',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _lastCorrect! ? AP.emerald : AP.pink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  _powerUpBar(),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var i = 0; i < p.options.length; i++)
                        Semantics(
                          button: true,
                          label:
                              p.options[i].label ??
                              'Option ${i + 1}: ${p.options[i].items.map((e) => e.description).join(', ')}',
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 120,
                              minHeight: 64,
                            ),
                            child: OutlinedButton(
                              onPressed: () => _answer(p.options[i]),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: ExcludeSemantics(
                                  child: _optionContent(p.options[i]),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _powerUpBar() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    children: [
      for (final p in PowerUp.values)
        if (p != PowerUp.timeFreeze || _session.timeRemaining != null)
          _powerUpChip(p),
    ],
  );

  Widget _powerUpChip(PowerUp p) {
    final owned = _session.powerUps[p] ?? 0;
    final buyable = owned == 0 && widget.wallet != null;
    return ActionChip(
      label: Text(
        buyable ? '${p.title} · ${p.cost} coins' : '${p.title} ×$owned',
      ),
      onPressed: buyable
          ? () => _buy(p)
          : _session.canUse(p)
          ? () => setState(() => _session.use(p))
          : null,
    );
  }

  Future<void> _buy(PowerUp p) async {
    final session = _session;
    final ok = await widget.wallet!.spend(p.cost);
    if (!mounted) return;
    if (ok) {
      setState(() => session.grant(p));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not enough coins.')));
    }
  }

  Widget _statusRow(BuildContext context) {
    final s = _session;
    final parts = <String>[
      if (s.livesRemaining != null) '❤️ ${s.livesRemaining}',
      if (s.timeRemaining != null) '⏱ ${s.timeRemaining!.inSeconds}s',
      if (widget.mode == GameMode.daily)
        'Puzzle ${s.answeredCount + 1}/${GameModeSession.dailyPuzzleCount}',
      if (widget.mode == GameMode.sprint && s.combo > 1)
        '×${s.combo.toStringAsFixed(1)} combo',
      if (widget.mode == GameMode.practice) '${s.correctCount} correct',
    ];
    return Semantics(
      liveRegion: true,
      child: Text(
        parts.join('   '),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _results(BuildContext context) {
    final s = _session;
    final celebrate =
        s.score > 0 && (_newBest || s.correctCount >= s.answeredCount * 0.8);
    return Scaffold(
      appBar: AppBar(title: Text(widget.mode.title)),
      body: Stack(
        children: [
          if (celebrate)
            Positioned.fill(
              child: ConfettiBurst(key: ValueKey(_confetti), colors: _confetti),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${s.score} points',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.correctCount} of ${s.answeredCount} correct'
                    '${_newBest ? '  ·  New best!' : ''}'
                    '${_coinsEarned > 0 ? '  ·  +$_coinsEarned coins' : ''}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (widget.mode != GameMode.daily)
                    PrimaryButton(
                      fullWidth: true,
                      onPressed: () => setState(_start),
                      child: const Text('Play again'),
                    ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
