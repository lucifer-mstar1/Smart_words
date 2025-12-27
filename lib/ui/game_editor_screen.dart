import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../core/game_model.dart';
import '../core/word_entry.dart';

class GameEditorScreen extends StatefulWidget {
  const GameEditorScreen({super.key, required this.lang, this.existing});

  final String lang;
  final WordGameModel? existing;

  @override
  State<GameEditorScreen> createState() => _GameEditorScreenState();
}

class _GameEditorScreenState extends State<GameEditorScreen> {
  final nameCtrl = TextEditingController();
  final wordCtrl = TextEditingController();
  final defCtrl = TextEditingController();

  late List<WordEntry> entries;

  AppLocalizations get t => AppLocalizations.of(context);

  static const int _minDefWords = 3;
  static const int _maxDefWords = 75;
  static const int _maxWordLen = 24;

  @override
  void initState() {
    super.initState();
    nameCtrl.text = widget.existing?.name ?? '';
    entries = List<WordEntry>.from(widget.existing?.entries ?? const <WordEntry>[]);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    wordCtrl.dispose();
    defCtrl.dispose();
    super.dispose();
  }

  int _wordCount(String s) {
    final parts = s.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty);
    return parts.length;
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _addWord() {
    final w = wordCtrl.text.trim();
    final d = defCtrl.text.trim();

    if (w.isEmpty) return;
    if (w.length > _maxWordLen) {
      _snack(t.wordTooLong(_maxWordLen));
      return;
    }

    final wc = _wordCount(d);
    if (wc < _minDefWords || wc > _maxDefWords) {
      _snack(t.invalidDefinition(_minDefWords, _maxDefWords));
      return;
    }

    if (entries.any((e) => e.word.toLowerCase() == w.toLowerCase())) {
      _snack(t.wordAlreadyExists);
      return;
    }

    setState(() => entries.add(WordEntry(word: w, definition: d)));
    wordCtrl.clear();
    defCtrl.clear();
  }

  void _removeWord(WordEntry e) {
    setState(() => entries.remove(e));
  }

  void _save() {
    if (entries.isEmpty) {
      _snack(t.needWords);
      return;
    }
    if (entries.any((e) => e.definition.trim().isEmpty)) {
      _snack(t.needDefinitions);
      return;
    }

    final name = nameCtrl.text.trim().isEmpty ? t.untitledGame : nameCtrl.text.trim();
    final id = widget.existing?.id ?? 'game_${DateTime.now().millisecondsSinceEpoch}';
    final model = WordGameModel(id: id, name: name, lang: widget.lang, entries: entries);
    Navigator.pop(context, model);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? t.newGame : t.editGame),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: t.gameNameHint,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: wordCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: t.addWordHint,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: defCtrl,
                minLines: 2,
                maxLines: 4,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addWord(),
                decoration: InputDecoration(
                  hintText: t.addDefinitionHint,
                  helperText: t.definitionRules(_minDefWords, _maxDefWords),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _addWord,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(t.add),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: entries.isEmpty
                    ? Center(child: Text(t.needWords))
                    : ListView.separated(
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
                                BoxShadow(blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000)),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(e.word, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                                      const SizedBox(height: 6),
                                      Text(e.definition, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                IconButton(onPressed: () => _removeWord(e), icon: const Icon(Icons.delete_outline)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(t.saveGame, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
