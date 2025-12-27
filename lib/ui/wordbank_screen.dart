import 'package:flutter/material.dart';

import '../core/game_model.dart';
import '../core/storage.dart';
import '../core/word_entry.dart';
import '../l10n/app_localizations.dart';
import 'game_screen.dart';
import 'widgets/wallet_bar.dart';

class WordBankScreen extends StatefulWidget {
  const WordBankScreen({super.key});

  @override
  State<WordBankScreen> createState() => _WordBankScreenState();
}

class _WordBankScreenState extends State<WordBankScreen> {
  final storage = Storage();
  final wordCtrl = TextEditingController();
  final defCtrl = TextEditingController();

  List<WordEntry> entries = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    wordCtrl.dispose();
    defCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final loaded = await storage.loadWordEntries();
    if (!mounted) return;
    setState(() => entries = loaded);
  }

  Future<void> _save() async {
    await storage.saveWordEntries(entries);
  }

  int _wordCount(String s) {
    final parts = s.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty);
    return parts.length;
  }

  void _addEntry(AppLocalizations t) {
    final w = wordCtrl.text.trim();
    final d = defCtrl.text.trim();

    if (w.isEmpty) return;
    if (w.length > 24) return;

    final wc = _wordCount(d);
    if (wc < 3 || wc > 75) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.invalidDefinition(3, 75))),
      );
      return;
    }

    if (entries.any((x) => x.word.toLowerCase() == w.toLowerCase())) return;

    wordCtrl.clear();
    defCtrl.clear();

    setState(() => entries.add(WordEntry(word: w, definition: d)));
    _save();
  }

  void _removeEntry(WordEntry e) {
    setState(() => entries.remove(e));
    _save();
  }

  bool get _hasMissingDefinitions =>
      entries.any((e) => e.definition.trim().isEmpty);

  WordGameModel _makeTempGame(String lang) {
    return WordGameModel(
      id: 'wordbank_$lang',
      name: 'Word Bank',
      lang: lang,
      entries: List<WordEntry>.from(entries),
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.yourWords),
        centerTitle: true,
        actions: const [WalletBar()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: wordCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: t.addWordHint,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: defCtrl,
                minLines: 2,
                maxLines: 4,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addEntry(t),
                decoration: InputDecoration(
                  hintText: t.addDefinitionHint,
                  helperText: t.definitionRules(3, 75),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _addEntry(t),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(t.add),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final e = entries[i];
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
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.word,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  e.definition.isEmpty
                                      ? t.definitionMissing
                                      : e.definition,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeEntry(e),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  if (entries.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.needWords)),
                    );
                    return;
                  }
                  if (_hasMissingDefinitions) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.needDefinitions)),
                    );
                    return;
                  }

                  final game = _makeTempGame(lang);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(
                        game: game,
                        scoringEnabled: true,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  t.startGame,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
