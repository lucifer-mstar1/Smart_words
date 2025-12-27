import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import 'word_entry.dart';
import 'game_model.dart';

class Storage {
  static const _kLang = 'lang';
  static const _kWordsLegacy = 'words';
  static const _kWordEntries = 'word_entries_v2';
  static const _kCycleOrder = 'cycle_order_v2';
  static const _kCycleIndex = 'cycle_index_v2';

  static const _kScore = 'score_v2';
  static const _kSees = 'sees_v2';

  // Games (per language)
  static const _kGamesPrefix = 'games_v1_';
  static const _kPlayedGames = 'played_games_v1';
  static const _kGameHistory = 'game_history_v1';

  // legacy:
  static const _kXp = 'xp';
  static const _kRank = 'rank';
  static const _kStreak = 'streak';

  Future<void> saveLang(String code) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kLang, code);
  }

  Future<String?> loadLang() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kLang);
  }

  Future<void> saveWordEntries(List<WordEntry> entries) async {
    final sp = await SharedPreferences.getInstance();
    final data = entries.map((e) => e.toJson()).toList();
    await sp.setString(_kWordEntries, jsonEncode(data));
  }

  Future<List<WordEntry>> loadWordEntries() async {
    final sp = await SharedPreferences.getInstance();

    final raw = sp.getString(_kWordEntries);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => WordEntry.fromJson(m.cast<String, Object?>()))
            .where((e) => e.word.isNotEmpty && e.definition.isNotEmpty)
            .toList();
      }
    }

    // MIGRATION: old string-only words -> provide placeholder definitions.
    final legacy = sp.getStringList(_kWordsLegacy) ?? [];
    return legacy
        .where((w) => w.trim().isNotEmpty)
        .map((w) => WordEntry(word: w.trim(), definition: ''))
        .toList();
  }

  Future<void> saveCycle({required List<int> order, required int index}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_kCycleOrder, order.map((e) => e.toString()).toList());
    await sp.setInt(_kCycleIndex, index);
  }

  Future<(List<int> order, int index)> loadCycle() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getStringList(_kCycleOrder) ?? [];
    final order = raw.map((s) => int.tryParse(s) ?? -1).where((x) => x >= 0).toList();
    final index = sp.getInt(_kCycleIndex) ?? 0;
    return (order, index);
  }

  Future<void> saveWallet({required int score, required int sees}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kScore, score);
    await sp.setInt(_kSees, sees);
  }

  Future<(int score, int sees)> loadWallet() async {
    final sp = await SharedPreferences.getInstance();
    final score = sp.getInt(_kScore);
    final sees = sp.getInt(_kSees);

    if (score != null && sees != null) {
      return (score, sees);
    }

    // migration from XP -> score (1 XP = 1 score, as a simple mapping)
    final xp = sp.getInt(_kXp) ?? 0;
    return (xp, 3);
  }

  Future<void> saveProgress({required int xp, required int streak, required String rank}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kXp, xp);
    await sp.setInt(_kStreak, streak);
    await sp.setString(_kRank, rank);
  }

  Future<(int xp, int streak, String rank)> loadProgress() async {
    final sp = await SharedPreferences.getInstance();
    return (
      sp.getInt(_kXp) ?? 0,
      sp.getInt(_kStreak) ?? 0,
      sp.getString(_kRank) ?? 'bronze'
    );
  }

  // -----------------------------
  // Games
  // -----------------------------

  String _gamesKey(String lang) => '$_kGamesPrefix$lang';

  Future<List<WordGameModel>> loadGames(String lang) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_gamesKey(lang));
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => WordGameModel.fromJson(m.cast<String, Object?>()))
        .toList();
  }

  Future<void> saveGames(String lang, List<WordGameModel> games) async {
    final sp = await SharedPreferences.getInstance();
    final data = games.map((g) => g.toJson()).toList();
    await sp.setString(_gamesKey(lang), jsonEncode(data));
  }

  Future<Set<String>> loadPlayedGameIds() async {
    final sp = await SharedPreferences.getInstance();
    return (sp.getStringList(_kPlayedGames) ?? []).toSet();
  }

  Future<void> savePlayedGameIds(Set<String> ids) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(_kPlayedGames, ids.toList());
  }

  Future<List<Map<String, Object?>>> loadGameHistory() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kGameHistory);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>().map((m) => m.cast<String, Object?>()).toList();
  }

  Future<void> appendGameHistory(Map<String, Object?> row) async {
    final sp = await SharedPreferences.getInstance();
    final current = await loadGameHistory();
    current.insert(0, row);
    // cap history size
    if (current.length > 200) current.removeRange(200, current.length);
    await sp.setString(_kGameHistory, jsonEncode(current));
  }
}
