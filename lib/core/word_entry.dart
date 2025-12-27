class WordEntry {
  const WordEntry({required this.word, required this.definition});

  final String word;
  final String definition;
  
  Map<String, Object?> toJson() => {
        'word': word,
        'definition': definition,
      };

  static WordEntry fromJson(Map<String, Object?> json) {
    return WordEntry(
      word: (json['word'] as String? ?? '').trim(),
      definition: (json['definition'] as String? ?? '').trim(),
    );
  }
}
