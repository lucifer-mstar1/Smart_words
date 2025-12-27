import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/game_model.dart';
import '../core/storage.dart';
import '../l10n/app_localizations.dart';
import 'game_editor_screen.dart';
import 'game_screen.dart';
import 'language_screen.dart';
import 'widgets/wallet_bar.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final storage = Storage();

  List<WordGameModel> games = [];
  Set<String> played = {};

  DateTime? _lastBack;

  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final g = await storage.loadGames(_lang);
    final p = await storage.loadPlayedGameIds();
    if (!mounted) return;
    setState(() {
      games = g;
      played = p;
    });
  }

  Future<void> _save() async {
    await storage.saveGames(_lang, games);
  }

  Future<bool> _onBack() async {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return false;
    }

    final now = DateTime.now();
    if (_lastBack == null ||
        now.difference(_lastBack!) > const Duration(seconds: 2)) {
      _lastBack = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Press back again to exit 👋')),
      );
      return false;
    }

    SystemNavigator.pop();
    return true;
  }

  Future<void> _addGame(AppLocalizations t) async {
    final created = await Navigator.push<WordGameModel>(
      context,
      MaterialPageRoute(builder: (_) => GameEditorScreen(lang: _lang)),
    );
    if (created == null) return;
    setState(() => games.insert(0, created));
    await _save();
  }

  Future<void> _editGame(WordGameModel game) async {
    final updated = await Navigator.push<WordGameModel>(
      context,
      MaterialPageRoute(
        builder: (_) => GameEditorScreen(lang: _lang, existing: game),
      ),
    );
    if (updated == null) return;

    final idx = games.indexWhere((g) => g.id == game.id);
    if (idx >= 0) {
      setState(() => games[idx] = updated);
      await _save();
    }
  }

  Future<void> _deleteGame(AppLocalizations t, WordGameModel game) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteGameTitle),
        content: Text(t.deleteGameBody(game.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );

    if (ok != true) return;

    setState(() => games.removeWhere((g) => g.id == game.id));
    await _save();
  }

  Future<void> _playGame(AppLocalizations t, WordGameModel game) async {
    if (game.entries.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.needWords)));
      return;
    }

    final scoringEnabled = !played.contains(game.id);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(game: game, scoringEnabled: scoringEnabled),
      ),
    );

    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return WillPopScope(
      onWillPop: _onBack,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.yourGames),
          centerTitle: true,
          actions: const [WalletBar()],
          leading: Tooltip(
            message: t.changeLanguage,
            child: IconButton(
              icon: const Icon(Icons.language),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LanguageScreen()),
                );
              },
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _addGame(t),
          icon: const Icon(Icons.add),
          label: Text(t.addGame),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: games.isEmpty
                ? Center(
                    child: Text(
                      t.noGamesYet,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: games.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final g = games[i];
                      final already = played.contains(g.id);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 18,
                              offset: Offset(0, 10),
                              color: Color(0x14000000),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.wordsCount(g.entries.length),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => _editGame(g),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  onPressed: () => _deleteGame(t, g),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () => _playGame(t, g),
                                  child: Text(
                                    already ? t.playAgain : t.play,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
