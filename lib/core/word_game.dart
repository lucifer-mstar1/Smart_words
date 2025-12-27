import 'dart:math';

import 'storage.dart';
import 'word_entry.dart';

class WordRound {
  WordRound({
    required this.entry,
    required this.maxWrong,
    this.useStars = false,
  });

  final WordEntry entry;
  final int maxWrong;
  final bool useStars;

  final Set<String> guessed = {};
  int wrong = 0;
  bool finished = false;
  bool won = false;

  String get word => entry.word;
  String get definition => entry.definition;


  bool _isGuessableChar(String ch) {
    if (ch.isEmpty) return false;
    // Letters in most scripts: upper != lower
    final isLetter = ch.toUpperCase() != ch.toLowerCase();
    final isDigit = RegExp(r'\d').hasMatch(ch);
    return isLetter || isDigit;
  }


  bool guessLetter(String raw) {
    if (finished) return false;
    final s = raw.trim().toLowerCase();
    if (s.isEmpty) return false;

    final letter = s[0];

    // Already guessed -> no penalty, no reward
    if (guessed.contains(letter)) return false;

    guessed.add(letter);

    if (!word.toLowerCase().contains(letter)) {
      wrong++;
      if (wrong >= maxWrong) {
        finished = true;
        won = false;
      }
      return false;
    }

    final allRevealed = word
        .toLowerCase()
        .split('')
        .every((ch) => ch == ' ' || !_isGuessableChar(ch) || guessed.contains(ch));

    if (allRevealed) {
      finished = true;
      won = true;
    }
    return true;
  }

  /// Optional feature: if the player types the whole word,
  /// we treat it as a final guess.
  bool guessWholeWord(String raw) {
    if (finished) return false;
    final guess = raw.trim().toLowerCase();
    if (guess.isEmpty) return false;
    final target = word.trim().toLowerCase();
    if (guess == target) {
      // reveal everything
      for (final ch in target.split('')) {
        if (ch == ' ') continue;
        if (!_isGuessableChar(ch)) continue;
        guessed.add(ch);
      }
      finished = true;
      won = true;
      return true;
    }
    // wrong full-word guess counts as one wrong
    wrong++;
    if (wrong >= maxWrong) {
      finished = true;
      won = false;
    }
    return false;
  }

  /// Reveal exactly one still-unknown letter (used by "See").
  /// Returns the revealed letter, or null if nothing is left.
  String? revealOneUnknown() {
    if (finished) return null;
    final lower = word.toLowerCase();
    final unknown = <String>[];
    for (final ch in lower.split('')) {
      if (ch == ' ') continue;
      if (!_isGuessableChar(ch)) continue;
      if (!guessed.contains(ch)) unknown.add(ch);
    }
    if (unknown.isEmpty) return null;

    final pick = unknown[Random().nextInt(unknown.length)];
    guessed.add(pick);

    final allRevealed = lower
        .split('')
        .every((ch) => ch == ' ' || !_isGuessableChar(ch) || guessed.contains(ch));
    if (allRevealed) {
      finished = true;
      won = true;
    }
    return pick;
  }

  String masked() {
    final lower = word.toLowerCase().split('');
    final original = word.split('');

    String maskChar(String ch) => useStars ? '*' : '_';

    final out = <String>[];
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      if (ch == ' ') {
        out.add(' ');
      } else if (!_isGuessableChar(ch)) {
        // Punctuation and symbols are shown as-is.
        out.add(original[i]);
      } else if (guessed.contains(ch)) {
        out.add(original[i]);
      } else {
        out.add(maskChar(ch));
      }
    }
    return out.join(' ');
  }
}

/// Ensures: 1 word = 1 round, each word appears once per cycle.
class WordCycle {
  WordCycle({required this.storage, required this.entries});

  final Storage storage;
  final List<WordEntry> entries;

  List<int> _order = [];
  int _index = 0;

  int get roundNumber => _index + 1;

  Future<void> load() async {
    final (order, index) = await storage.loadCycle();
    _order = order;
    _index = index;

    // validate / rebuild if needed
    if (_order.length != entries.length || _order.toSet().length != entries.length) {
      _rebuild();
    }
    if (_index < 0 || _index >= _order.length) {
      _index = 0;
    }
  }

  Future<void> persist() => storage.saveCycle(order: _order, index: _index);

  void _rebuild() {
    _order = List<int>.generate(entries.length, (i) => i);
    _order.shuffle(Random());
    _index = 0;
  }

  /// Returns the next entry; reshuffles when one full cycle is finished.
  Future<WordEntry> next() async {
    if (entries.isEmpty) {
      throw StateError('No words in wordbank');
    }
    if (_order.isEmpty || _order.length != entries.length) {
      _rebuild();
    }
    if (_index >= _order.length) {
      _rebuild();
    }
    final entry = entries[_order[_index]];
    _index++;
    await persist();
    return entry;
  }
}
