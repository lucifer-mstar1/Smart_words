import 'word_entry.dart';

class WordGameModel {
  WordGameModel({
    required this.id,
    required this.name,
    required this.lang,
    required this.entries,
    this.createdAtMs,
  });

  final String id;
  final String name;
  final String lang;
  final List<WordEntry> entries;
  final int? createdAtMs;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'lang': lang,
        'createdAtMs': createdAtMs ?? DateTime.now().millisecondsSinceEpoch,
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  static WordGameModel fromJson(Map<String, Object?> json) {
    final raw = json['entries'];
    final list = <WordEntry>[];
    if (raw is List) {
      for (final it in raw) {
        if (it is Map) {
          list.add(WordEntry.fromJson(it.cast<String, Object?>()));
        }
      }
    }
    return WordGameModel(
      id: (json['id'] as String?) ?? 'game_${DateTime.now().millisecondsSinceEpoch}',
      name: (json['name'] as String?) ?? 'My Game',
      lang: (json['lang'] as String?) ?? 'en',
      entries: list,
      createdAtMs: json['createdAtMs'] as int?,
    );
  }
}
