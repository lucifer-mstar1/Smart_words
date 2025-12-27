import 'dart:math';

import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import '../core/game_model.dart';
import '../l10n/app_localizations.dart';

class GameSummaryScreen extends StatefulWidget {
  const GameSummaryScreen({
    super.key,
    required this.game,
    required this.scoringEnabled,
    required this.words,
    required this.solved,
    required this.lost,
    required this.skips,
    required this.sees,
    required this.skippedAll,
    required this.replayBuilder,
  });

  final WordGameModel game;
  final bool scoringEnabled;

  final int words;
  final int solved;
  final int lost;
  final int skips;
  final int sees;
  final bool skippedAll;
  final WidgetBuilder replayBuilder;

  @override
  State<GameSummaryScreen> createState() => _GameSummaryScreenState();
}

class _GameSummaryScreenState extends State<GameSummaryScreen> {
  String _tr(AppLocalizations t, String key) {
    final lang = t.localeName.split('_').first;
    String pick({required String en, required String uz, required String ru}) {
      switch (lang) {
        case 'uz': return uz;
        case 'ru': return ru;
        default: return en;
      }
    }
    switch (key) {
      case 'results':
        return pick(en: 'Results', uz: 'Natijalar', ru: 'Результаты');
      case 'wordsTotal':
        return pick(en: 'Words', uz: 'Soʻzlar', ru: 'Слова');
      case 'solved':
        return pick(en: 'Solved', uz: 'Topildi', ru: 'Решено');
      case 'lost':
        return pick(en: 'Misses', uz: 'Xatolar', ru: 'Ошибки');
      case 'skips':
        return pick(en: 'Skips', uz: 'Oʻtkazib yuborildi', ru: 'Пропуски');
      case 'accuracy':
        return pick(en: 'Accuracy', uz: 'Aniqlik', ru: 'Точность');
      case 'backToGames':
        return pick(en: 'Back to games', uz: 'Oʻyinlar roʻyxati', ru: 'К играм');
      default:
        return key;
    }
  }
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    if (!widget.skippedAll && widget.solved > 0) {
      _confetti.play();
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final attempted = max(1, widget.solved + widget.lost + widget.skips);
    final accuracy = (widget.solved / attempted * 100).clamp(0, 100).round();
    final perfect = widget.skips == 0 && widget.sees == 0 && widget.lost == 0 && widget.solved == widget.words;

    String headline;
    String sub;
    String emoji;
    if (widget.skippedAll) {
      emoji = '😅';
      headline = t.gameOverTitle;
      sub = t.skippedAllSpeech;
    } else if (perfect) {
      emoji = '🔥';
      headline = t.perfectRunTitle;
      sub = t.perfectRunSpeech;
    } else if (widget.solved >= (widget.words * 0.7).ceil()) {
      emoji = '🥳';
      headline = 'Nice work!';
      sub = 'Your brain loves small wins. Keep the streak going 💪';
    } else {
      emoji = '🙂';
      headline = 'Good session!';
      sub = 'Progress > perfection. Tomorrow you’ll feel it easier 😄';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr(t, 'results')),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.08,
              numberOfParticles: 18,
              gravity: 0.25,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AnimatedScale(
                    scale: 1,
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.elasticOut,
                    child: Text(emoji, style: const TextStyle(fontSize: 54)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [BoxShadow(blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))],
                    ),
                    child: Text(
                      sub,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Expanded(
                    child: ListView(
                      children: [
                        _StatTile(label: _tr(t, 'wordsTotal'), value: widget.words.toString(), icon: Icons.library_books_outlined),
                        _StatTile(label: _tr(t, 'solved'), value: widget.solved.toString(), icon: Icons.check_circle_outline),
                        _StatTile(label: _tr(t, 'lost'), value: widget.lost.toString(), icon: Icons.warning_amber_outlined),
                        _StatTile(label: _tr(t, 'skips'), value: widget.skips.toString(), icon: Icons.fast_forward_outlined),
                        _StatTile(label: t.sees, value: widget.sees.toString(), icon: Icons.visibility_outlined),
                        _StatTile(label: _tr(t, 'accuracy'), value: '$accuracy%', icon: Icons.insights_outlined),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            'Tip: Make it tiny. 1 word now beats 10 words “later”. 🧠✨',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.home_outlined),
                          label: Text(_tr(t, 'backToGames')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: widget.replayBuilder,
                              ),
                            );
                          },
                          icon: const Icon(Icons.replay),
                          label: Text(t.playAgain),
                        ),
                      ),
                    ],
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

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))],
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ],
      ),
    );
  }
}