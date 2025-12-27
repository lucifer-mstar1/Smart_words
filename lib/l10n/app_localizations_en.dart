// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Words';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get homeMotivation =>
      '**Tiny steps** beat big plans. Pick a language, build a game, and win your first **10 score** today 😄';

  @override
  String get continueBtn => 'Continue';

  @override
  String get yourWords => 'Your words';

  @override
  String get addWordHint => 'Add a word (press +)';

  @override
  String get addDefinitionHint => 'Add a definition (3-75 words)';

  @override
  String definitionRules(Object min, Object max) {
    return 'Definition must be $min-$max words.';
  }

  @override
  String invalidDefinition(Object min, Object max) {
    return 'Definition must be $min-$max words.';
  }

  @override
  String get definition => 'Definition';

  @override
  String get definitionMissing => '(Definition missing)';

  @override
  String get needDefinitions => 'Please add definitions for all words.';

  @override
  String get add => 'Add';

  @override
  String get startGame => 'Start game';

  @override
  String get enterLetter => 'Enter a letter';

  @override
  String get check => 'Check';

  @override
  String get skip => 'Skip';

  @override
  String get see => 'See';

  @override
  String get trade => 'Trade';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get scores => 'Scores';

  @override
  String get sees => 'Sees';

  @override
  String buySeeFor50(Object price) {
    return 'Trade $price scores for 1 See';
  }

  @override
  String get notEnoughScore => 'Not enough scores.';

  @override
  String get boughtOneSee => 'You bought 1 See!';

  @override
  String get noSeesLeft => 'No See credits left.';

  @override
  String get motivateTitle => 'Hey, don\'t give up';

  @override
  String get motivateBody =>
      'Mistakes are normal. I reset your score to 100. Take a breath and try again — you can do it.';

  @override
  String get ok => 'OK';

  @override
  String get correct => 'Correct!';

  @override
  String get wrong => 'Wrong';

  @override
  String round(Object n) {
    return 'Round $n';
  }

  @override
  String roundOf(Object current, Object total) {
    return 'Round $current of $total';
  }

  @override
  String get xp => 'XP';

  @override
  String get streak => 'Streak';

  @override
  String get hearts => 'Hearts';

  @override
  String get rank => 'Rank';

  @override
  String get youWin => 'You solved it!';

  @override
  String get youLose => 'No hearts left!';

  @override
  String wordWas(Object w) {
    return 'Word was: $w';
  }

  @override
  String get nextRound => 'Next round';

  @override
  String get finish => 'Finish';

  @override
  String get playAgain => 'Play again';

  @override
  String get needWords => 'Add at least 1 word to start.';

  @override
  String get yourGames => 'Your games';

  @override
  String get addGame => 'Add game';

  @override
  String get addGameTitle => 'Create a new game';

  @override
  String get noGamesYet =>
      'No games yet. Tap \"Add game\" to create your first one.';

  @override
  String get gameNameHint => 'Game name';

  @override
  String get untitledGame => 'Untitled game';

  @override
  String get newGame => 'New game';

  @override
  String get editGame => 'Edit game';

  @override
  String get saveGame => 'Save game';

  @override
  String get play => 'Play';

  @override
  String get playedOnce => 'Played';

  @override
  String wordsCount(Object n) {
    return '$n words';
  }

  @override
  String get changeLanguage => 'Change language';

  @override
  String get deleteGameTitle => 'Delete this game?';

  @override
  String deleteGameBody(Object name) {
    return '\"$name\" will be removed from your list.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get leave => 'Leave';

  @override
  String get leaveGameTitle => 'Leave the game?';

  @override
  String get leaveGameBody =>
      'If you leave now, this run won’t be saved as played. Your score won’t change either.';

  @override
  String get delete => 'Delete';

  @override
  String get wordAlreadyExists => 'This word already exists in the game.';

  @override
  String wordTooLong(Object max) {
    return 'Word is too long (max $max characters).';
  }

  @override
  String get practiceMode => 'Practice (no score)';

  @override
  String get gameOverTitle => 'Game over';

  @override
  String get skippedAllSpeech =>
      'You skipped everything today — that’s okay. **Restart small**: pick 1 easy word, breathe, and win it. Tomorrow is yours.';

  @override
  String get perfectRunTitle => 'Perfect run!';

  @override
  String get perfectRunSpeech =>
      '🔥 **Perfect run!** No skips, no hints. Your focus was sharp, your mind was calm, and you finished strong. Keep this rhythm: one more game, one more victory, repeat today again.';

  @override
  String get madeWithCredit => 'Made with Yashnarbek G\'ofirjonov';
}
