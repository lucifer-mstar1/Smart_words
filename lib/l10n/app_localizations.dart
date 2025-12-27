import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Words'**
  String get appTitle;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @homeMotivation.
  ///
  /// In en, this message translates to:
  /// **'**Tiny steps** beat big plans. Pick a language, build a game, and win your first **10 score** today 😄'**
  String get homeMotivation;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @yourWords.
  ///
  /// In en, this message translates to:
  /// **'Your words'**
  String get yourWords;

  /// No description provided for @addWordHint.
  ///
  /// In en, this message translates to:
  /// **'Add a word (press +)'**
  String get addWordHint;

  /// No description provided for @addDefinitionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a definition (3-75 words)'**
  String get addDefinitionHint;

  /// No description provided for @definitionRules.
  ///
  /// In en, this message translates to:
  /// **'Definition must be {min}-{max} words.'**
  String definitionRules(Object min, Object max);

  /// No description provided for @invalidDefinition.
  ///
  /// In en, this message translates to:
  /// **'Definition must be {min}-{max} words.'**
  String invalidDefinition(Object min, Object max);

  /// No description provided for @definition.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get definition;

  /// No description provided for @definitionMissing.
  ///
  /// In en, this message translates to:
  /// **'(Definition missing)'**
  String get definitionMissing;

  /// No description provided for @needDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Please add definitions for all words.'**
  String get needDefinitions;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @enterLetter.
  ///
  /// In en, this message translates to:
  /// **'Enter a letter'**
  String get enterLetter;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @see.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get see;

  /// No description provided for @trade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get trade;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @scores.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get scores;

  /// No description provided for @sees.
  ///
  /// In en, this message translates to:
  /// **'Sees'**
  String get sees;

  /// No description provided for @buySeeFor50.
  ///
  /// In en, this message translates to:
  /// **'Trade {price} scores for 1 See'**
  String buySeeFor50(Object price);

  /// No description provided for @notEnoughScore.
  ///
  /// In en, this message translates to:
  /// **'Not enough scores.'**
  String get notEnoughScore;

  /// No description provided for @boughtOneSee.
  ///
  /// In en, this message translates to:
  /// **'You bought 1 See!'**
  String get boughtOneSee;

  /// No description provided for @noSeesLeft.
  ///
  /// In en, this message translates to:
  /// **'No See credits left.'**
  String get noSeesLeft;

  /// No description provided for @motivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey, don\'t give up'**
  String get motivateTitle;

  /// No description provided for @motivateBody.
  ///
  /// In en, this message translates to:
  /// **'Mistakes are normal. I reset your score to 100. Take a breath and try again — you can do it.'**
  String get motivateBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get wrong;

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String round(Object n);

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String roundOf(Object current, Object total);

  /// No description provided for @xp.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get xp;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @hearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get hearts;

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @youWin.
  ///
  /// In en, this message translates to:
  /// **'You solved it!'**
  String get youWin;

  /// No description provided for @youLose.
  ///
  /// In en, this message translates to:
  /// **'No hearts left!'**
  String get youLose;

  /// No description provided for @wordWas.
  ///
  /// In en, this message translates to:
  /// **'Word was: {w}'**
  String wordWas(Object w);

  /// No description provided for @nextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get nextRound;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @needWords.
  ///
  /// In en, this message translates to:
  /// **'Add at least 1 word to start.'**
  String get needWords;

  /// No description provided for @yourGames.
  ///
  /// In en, this message translates to:
  /// **'Your games'**
  String get yourGames;

  /// No description provided for @addGame.
  ///
  /// In en, this message translates to:
  /// **'Add game'**
  String get addGame;

  /// No description provided for @addGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new game'**
  String get addGameTitle;

  /// No description provided for @noGamesYet.
  ///
  /// In en, this message translates to:
  /// **'No games yet. Tap \"Add game\" to create your first one.'**
  String get noGamesYet;

  /// No description provided for @gameNameHint.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get gameNameHint;

  /// No description provided for @untitledGame.
  ///
  /// In en, this message translates to:
  /// **'Untitled game'**
  String get untitledGame;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @editGame.
  ///
  /// In en, this message translates to:
  /// **'Edit game'**
  String get editGame;

  /// No description provided for @saveGame.
  ///
  /// In en, this message translates to:
  /// **'Save game'**
  String get saveGame;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @playedOnce.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get playedOnce;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} words'**
  String wordsCount(Object n);

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @deleteGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this game?'**
  String get deleteGameTitle;

  /// No description provided for @deleteGameBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your list.'**
  String deleteGameBody(Object name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @leaveGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get leaveGameTitle;

  /// No description provided for @leaveGameBody.
  ///
  /// In en, this message translates to:
  /// **'If you leave now, this run won’t be saved as played. Your score won’t change either.'**
  String get leaveGameBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @wordAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This word already exists in the game.'**
  String get wordAlreadyExists;

  /// No description provided for @wordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Word is too long (max {max} characters).'**
  String wordTooLong(Object max);

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'Practice (no score)'**
  String get practiceMode;

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOverTitle;

  /// No description provided for @skippedAllSpeech.
  ///
  /// In en, this message translates to:
  /// **'You skipped everything today — that’s okay. **Restart small**: pick 1 easy word, breathe, and win it. Tomorrow is yours.'**
  String get skippedAllSpeech;

  /// No description provided for @perfectRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect run!'**
  String get perfectRunTitle;

  /// No description provided for @perfectRunSpeech.
  ///
  /// In en, this message translates to:
  /// **'🔥 **Perfect run!** No skips, no hints. Your focus was sharp, your mind was calm, and you finished strong. Keep this rhythm: one more game, one more victory, repeat today again.'**
  String get perfectRunSpeech;

  ///
  ///
  /// In en, this message translates to:
  /// **'Made with Yashnarbek G\'ofirjonov'**
  String get madeWithCredit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
