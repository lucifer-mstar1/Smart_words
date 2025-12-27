import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../core/game_model.dart';
import '../core/storage.dart';
import '../core/word_entry.dart';
import '../core/word_game.dart';
import '../l10n/app_localizations.dart';
import '../wallet_scope.dart';
import 'game_summary_screen.dart';
import 'widgets/rich_md_text.dart';
import 'widgets/wallet_bar.dart';

/// Game play for a single user-created game.
///
/// Key rules:
/// - 1 word = 1 round
/// - words appear once per game session (shuffled)
/// - "See" reveals exactly ONE unknown letter; max 3 per round
/// - unlimited skips, but skipping costs score (when scoringEnabled)
/// - replaying a game later is allowed, but scoringEnabled=false (practice)
class GameScreen extends StatefulWidget {
  const GameScreen(
      {super.key, required this.game, required this.scoringEnabled});

  final WordGameModel game;
  final bool scoringEnabled;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final Storage storage = Storage();
  final TextEditingController input = TextEditingController();

  late final AnimationController shake;
  late final ConfettiController confetti;

  late final List<WordEntry> entries =
      List<WordEntry>.from(widget.game.entries);
  late final List<int> order = List<int>.generate(entries.length, (i) => i)
    ..shuffle();

  int orderIndex = 0; // 0..order.length
  WordRound? round;

  // per-round cap
  int seesUsedThisRound = 0;

  // per-game stats
  int totalSkips = 0;
  int totalSees = 0;
  int wordsSolved = 0;
  int wordsLost = 0;

  bool gameFinished = false;

  // UI: score toast + round transition
  _ScoreToast? toast;
  Timer? _autoNextTimer;

  // Show the "Result" box for a short moment.
  bool _showResult = false;

  // config
  // Wrong attempts per word ("tries"):
  // user can try (word length + 5) times, as requested.
  final bool useStars = false;

  AppLocalizations get t => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    shake = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420));
    confetti = ConfettiController(duration: const Duration(seconds: 2));
    _startNextRound();
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    input.dispose();
    shake.dispose();
    confetti.dispose();
    super.dispose();
  }

  bool get _allWordsConsumed => orderIndex >= order.length;

  Future<void> _startNextRound() async {
    _autoNextTimer?.cancel();
    _showResult = false;

    if (entries.isEmpty) return;

    if (_allWordsConsumed) {
      await _finishGame(skippedAll: totalSkips >= entries.length);
      return;
    }

    final entry = entries[order[orderIndex]];
    orderIndex++;

    final wordLen = entry.word.trim().length;
    final tries = (wordLen <= 0 ? 1 : wordLen) + 5; // ✅ requested

    round = WordRound(entry: entry, maxWrong: tries, useStars: useStars);
    seesUsedThisRound = 0;

    if (mounted) setState(() {});
  }

  Future<void> _showToast(_ScoreToast t0) async {
    setState(() => toast = t0);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (mounted) setState(() => toast = null);
  }

  String _normalizeGuess(String s) => s.trim();

  Future<void> _submit() async {
    if (gameFinished || round == null) return;
    if (_showResult) return;

    final raw = _normalizeGuess(input.text);
    if (raw.isEmpty) return;

    input.clear();

    final guess = raw;
    bool ok;

    if (guess.length > 1) {
      ok = round!.guessWholeWord(guess);
    } else {
      ok = round!.guessLetter(guess);
    }

    if (mounted) setState(() {});

    if (!ok && !round!.finished) {
      shake.forward(from: 0);
      return;
    }

    if (!round!.finished) return;

    await _handleRoundEnd();
  }

  Future<void> _handleRoundEnd() async {
    if (round == null) return;
    if (_showResult) return;

    final wallet = WalletScope.of(context);

    setState(() => _showResult = true);

    if (round!.won) {
      wordsSolved++;
      confetti.play();

      if (widget.scoringEnabled) {
        final reset = await wallet.addScore(10);
        await _showToast(_ScoreToast.plus(10));
        if (reset && mounted) _motivateDialog();
      } else {
        await _showToast(_ScoreToast.neutral(t.practiceMode));
      }
    } else {
      wordsLost++;

      if (widget.scoringEnabled) {
        final reset = await wallet.addScore(-10);
        await _showToast(_ScoreToast.minus(10));
        if (reset && mounted) _motivateDialog();
      } else {
        await _showToast(_ScoreToast.neutral(t.practiceMode));
      }
    }

    // Auto-advance (smooth), but still allow user to tap "Next".
    _autoNextTimer?.cancel();
    _autoNextTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (gameFinished) return;
      _next();
    });
  }

  Future<void> _skip() async {
    if (round == null || gameFinished) return;
    if (_showResult) return;

    try {
      totalSkips++;

      if (widget.scoringEnabled) {
        final wallet = WalletScope.of(context);
        final reset = await wallet.addScore(-5);
        await _showToast(_ScoreToast.minus(5));
        if (reset && mounted) _motivateDialog();
      } else {
        await _showToast(_ScoreToast.neutral(t.practiceMode));
      }

      await _startNextRound();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Skip failed: $e')),
      );
    }
  }

  Future<void> _see() async {
    if (round == null || gameFinished) return;
    if (_showResult) return;
    if (seesUsedThisRound >= 3) return;

    try {
      // wallet check
      if (widget.scoringEnabled) {
        final wallet = WalletScope.of(context);
        final ok = await wallet.consumeSee();
        if (!ok) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.noSeesLeft)),
          );
          return;
        }
      }

      seesUsedThisRound++;
      totalSees++;

      final revealed = round!.revealOneUnknown();
      if (revealed != null) {
        await _showToast(_ScoreToast.reveal(revealed));
      }

      if (mounted) setState(() {});

      // If "see" completed the word
      if (round!.finished) {
        await _handleRoundEnd();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('See failed: $e')),
      );
    }
  }

  Future<void> _next() async {
    if (gameFinished) return;
    _autoNextTimer?.cancel();

    if (_allWordsConsumed) {
      await _finishGame(skippedAll: totalSkips >= entries.length);
      return;
    }

    await _startNextRound();
  }

  Future<void> _finishGame({bool skippedAll = false}) async {
    if (gameFinished) return;
    gameFinished = true;
    _autoNextTimer?.cancel();

    if (widget.scoringEnabled) {
      final played = await storage.loadPlayedGameIds();
      played.add(widget.game.id);
      await storage.savePlayedGameIds(played);
    }

    await storage.appendGameHistory({
      'gameId': widget.game.id,
      'gameName': widget.game.name,
      'lang': widget.game.lang,
      'scoringEnabled': widget.scoringEnabled,
      'words': entries.length,
      'solved': wordsSolved,
      'lost': wordsLost,
      'skips': totalSkips,
      'sees': totalSees,
      'skippedAll': skippedAll,
      'at': DateTime.now().toIso8601String(),
    });

    if (!mounted) return;

    if (skippedAll) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(t.gameOverTitle),
          content: RichMdText(t.skippedAllSpeech),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text(t.ok))
          ],
        ),
      );
    } else if (widget.scoringEnabled && totalSkips == 0 && totalSees == 0) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(t.perfectRunTitle),
          content: RichMdText(t.perfectRunSpeech),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text(t.ok))
          ],
        ),
      );
    }

    if (!mounted) return;

    // Show a Duolingo-like summary screen instead of instantly popping.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameSummaryScreen(
          game: widget.game,
          scoringEnabled: widget.scoringEnabled,
          words: entries.length,
          solved: wordsSolved,
          lost: wordsLost,
          skips: totalSkips,
          sees: totalSees,
          skippedAll: skippedAll,
          replayBuilder: (_) => GameScreen(
              game: widget.game, scoringEnabled: widget.scoringEnabled),
        ),
      ),
    );
  }

  void _motivateDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.motivateTitle),
        content: RichMdText(t.motivateBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.ok))
        ],
      ),
    );
  }

  Future<bool> _confirmExit() async {
    if (gameFinished) return true;

    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.leaveGameTitle),
        content: Text(t.leaveGameBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.leave)),
        ],
      ),
    );

    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (round == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final heartsLeft =
        (round!.maxWrong - round!.wrong).clamp(0, round!.maxWrong);
    final progress =
        entries.isEmpty ? 0.0 : (orderIndex / entries.length).clamp(0.0, 1.0);

    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.roundOf(orderIndex, entries.length)),
          centerTitle: true,
          actions: const [WalletBar()],
        ),
        body: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: confetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.06,
                numberOfParticles: 18,
                gravity: 0.25,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _Hud(
                      hearts: heartsLeft,
                      maxHearts: round!.maxWrong,
                      seesLeft: 3 - seesUsedThisRound,
                      progress: progress,
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Center(
                        child: AnimatedBuilder(
                          animation: shake,
                          builder: (context, child) {
                            final dx = (1 - (shake.value - 0.5).abs() * 2) * 12;
                            return Transform.translate(
                                offset: Offset(dx, 0), child: child);
                          },
                          child: _DuoBuddy(
                            state: _showResult
                                ? (round!.won
                                    ? _BuddyState.win
                                    : _BuddyState.lose)
                                : _BuddyState.idle,
                          ),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _MaskedWord(
                        key: ValueKey('w_${round!.word}_${round!.masked()}'),
                        text: round!.masked(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _DefinitionBox(
                        key: ValueKey('d_${round!.word}'),
                        definition: round!.definition,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!_showResult) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: input,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: t.enterLetter,
                                filled: true,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(t.check),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _skip,
                              icon: const Icon(Icons.fast_forward_outlined),
                              label: Text(t.skip),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: seesUsedThisRound >= 3 ? null : _see,
                              icon: const Icon(Icons.visibility_outlined),
                              label: Text(t.see),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      _ResultBox(
                        title: round!.won ? t.youWin : t.youLose,
                        subtitle: t.wordWas(round!.word),
                        primary: _allWordsConsumed ? t.finish : t.nextRound,
                        onPrimary: _next,
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            if (toast != null) _ToastOverlay(toast: toast!),
          ],
        ),
      ),
    );
  }
}

enum _BuddyState { idle, win, lose }

/// Lightweight, smooth "Duolingo-like" buddy animation without external assets.
class _DuoBuddy extends StatefulWidget {
  const _DuoBuddy({required this.state});
  final _BuddyState state;

  @override
  State<_DuoBuddy> createState() => _DuoBuddyState();
}

class _DuoBuddyState extends State<_DuoBuddy>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (emoji, label) = switch (widget.state) {
      _BuddyState.idle => ('🙂', 'Ready'),
      _BuddyState.win => ('🥳', 'Nice!'),
      _BuddyState.lose => ('😵', 'Oops'),
    };

    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final bob = (c.value - 0.5);
        final dy = widget.state == _BuddyState.idle ? bob * 16 : bob * 8;
        final scale =
            widget.state == _BuddyState.win ? 1.0 + bob.abs() * 0.08 : 1.0;
        final tilt = widget.state == _BuddyState.lose ? bob * 0.08 : 0.0;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: tilt,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                        blurRadius: 18,
                        offset: Offset(0, 10),
                        color: Color(0x14000000))
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 78)),
                      const SizedBox(height: 10),
                      Text(label,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({
    required this.hearts,
    required this.maxHearts,
    required this.seesLeft,
    required this.progress,
  });

  final int hearts;
  final int maxHearts;
  final int seesLeft;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Pill(label: t.hearts, value: '$hearts/$maxHearts'),
              const SizedBox(width: 10),
              _Pill(label: t.see, value: '$seesLeft/3'),
            ],
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              t.madeWithCredit,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(value: progress, minHeight: 10),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _MaskedWord extends StatelessWidget {
  const _MaskedWord({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontSize: 26, letterSpacing: 2, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _DefinitionBox extends StatelessWidget {
  const _DefinitionBox({super.key, required this.definition});
  final String definition;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.definition,
              style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(definition),
        ],
      ),
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox(
      {required this.title,
      required this.subtitle,
      required this.primary,
      required this.onPrimary});

  final String title;
  final String subtitle;
  final String primary;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))
        ],
      ),
      child: Column(
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onPrimary,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(primary),
          ),
        ],
      ),
    );
  }
}

enum _ToastKind { plus, minus, reveal, neutral }

class _ScoreToast {
  const _ScoreToast(this.kind, this.text);
  final _ToastKind kind;
  final String text;

  factory _ScoreToast.plus(int n) => _ScoreToast(_ToastKind.plus, '+$n');
  factory _ScoreToast.minus(int n) => _ScoreToast(_ToastKind.minus, '-$n');
  factory _ScoreToast.reveal(String letter) =>
      _ScoreToast(_ToastKind.reveal, letter.toUpperCase());
  factory _ScoreToast.neutral(String msg) =>
      _ScoreToast(_ToastKind.neutral, msg);
}

class _ToastOverlay extends StatefulWidget {
  const _ToastOverlay({required this.toast});
  final _ScoreToast toast;

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPlus = widget.toast.kind == _ToastKind.plus;
    final isNeutral = widget.toast.kind == _ToastKind.neutral;

    final icon = widget.toast.kind == _ToastKind.reveal
        ? Icons.visibility
        : isPlus
            ? Icons.savings
            : isNeutral
                ? Icons.auto_awesome
                : Icons.sentiment_dissatisfied;

    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: c,
            builder: (context, _) {
              final dy = (1 - c.value) * 24;
              final opacity = c.value < 0.85
                  ? 1.0
                  : (1 - (c.value - 0.85) / 0.15).clamp(0.0, 1.0);
              final scale = 0.92 + (c.value.clamp(0.0, 0.25) / 0.25) * 0.08;

              return Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(0, -dy),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                              blurRadius: 18,
                              offset: Offset(0, 10),
                              color: Color(0x14000000))
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon),
                          const SizedBox(width: 10),
                          Text(widget.toast.text,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
