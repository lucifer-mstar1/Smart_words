// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Smart Words';

  @override
  String get chooseLanguage => 'Выберите язык';

  @override
  String get homeMotivation =>
      '**Маленькие шаги** сильнее больших планов. Выберите язык, создайте игру и заработайте первые **10 очков** уже сегодня 😄';

  @override
  String get continueBtn => 'Продолжить';

  @override
  String get yourWords => 'Ваши слова';

  @override
  String get addWordHint => 'Добавьте слово (нажмите +)';

  @override
  String get addDefinitionHint => 'Добавьте определение (3-75 слов)';

  @override
  String definitionRules(Object min, Object max) {
    return 'Определение должно быть $min-$max слов.';
  }

  @override
  String invalidDefinition(Object min, Object max) {
    return 'Определение должно быть $min-$max слов.';
  }

  @override
  String get definition => 'Определение';

  @override
  String get definitionMissing => '(Нет определения)';

  @override
  String get needDefinitions =>
      'Пожалуйста, добавьте определения для всех слов.';

  @override
  String get add => 'Добавить';

  @override
  String get startGame => 'Начать игру';

  @override
  String get enterLetter => 'Введите букву';

  @override
  String get check => 'Проверить';

  @override
  String get skip => 'Пропустить';

  @override
  String get see => 'Показать';

  @override
  String get trade => 'Обмен';

  @override
  String get walletTitle => 'Кошелёк';

  @override
  String get scores => 'Очки';

  @override
  String get sees => 'Подсказки';

  @override
  String buySeeFor50(Object price) {
    return 'Обменять $price очков на 1 подсказку';
  }

  @override
  String get notEnoughScore => 'Не хватает очков.';

  @override
  String get boughtOneSee => 'Вы купили 1 подсказку!';

  @override
  String get noSeesLeft => 'Подсказок больше нет.';

  @override
  String get motivateTitle => 'Эй, не сдавайся';

  @override
  String get motivateBody =>
      'Ошибки — это нормально. Я сбросил ваш счёт до 100. Сделайте вдох и попробуйте снова — у вас получится.';

  @override
  String get ok => 'OK';

  @override
  String get correct => 'Верно!';

  @override
  String get wrong => 'Неверно';

  @override
  String round(Object n) {
    return 'Раунд $n';
  }

  @override
  String roundOf(Object current, Object total) {
    return 'Раунд $current из $total';
  }

  @override
  String get xp => 'XP';

  @override
  String get streak => 'Серия';

  @override
  String get hearts => 'Жизни';

  @override
  String get rank => 'Лига';

  @override
  String get youWin => 'Вы угадали!';

  @override
  String get youLose => 'Жизни закончились!';

  @override
  String wordWas(Object w) {
    return 'Слово: $w';
  }

  @override
  String get nextRound => 'Следующий раунд';

  @override
  String get finish => 'Завершить';

  @override
  String get playAgain => 'Сыграть снова';

  @override
  String get needWords => 'Добавьте хотя бы 1 слово.';

  @override
  String get yourGames => 'Ваши игры';

  @override
  String get addGame => 'Добавить игру';

  @override
  String get addGameTitle => 'Добавить игру';

  @override
  String get noGamesYet =>
      'Игр пока нет. Нажмите \"Добавить игру\", чтобы создать первую.';

  @override
  String get gameNameHint => 'Название игры';

  @override
  String get untitledGame => 'Без названия';

  @override
  String get newGame => 'Новая игра';

  @override
  String get editGame => 'Редактировать';

  @override
  String get saveGame => 'Сохранить игру';

  @override
  String get play => 'Играть';

  @override
  String get playedOnce => 'сыграно 1 раз';

  @override
  String wordsCount(Object n) {
    return 'Слов: $n';
  }

  @override
  String get changeLanguage => 'Сменить язык';

  @override
  String get deleteGameTitle => 'Удалить игру?';

  @override
  String deleteGameBody(Object name) {
    return 'Удалить \"$name\"? Это действие нельзя отменить.';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get leave => 'Выйти';

  @override
  String get leaveGameTitle => 'Выйти из игры?';

  @override
  String get leaveGameBody =>
      'Если выйдете сейчас, этот заход не отметится как сыгранный. Очки тоже не изменятся.';

  @override
  String get delete => 'Удалить';

  @override
  String get wordAlreadyExists => 'Это слово уже добавлено.';

  @override
  String wordTooLong(Object max) {
    return 'Слово слишком длинное (макс. $max символов).';
  }

  @override
  String get practiceMode => 'Режим практики (без очков)';

  @override
  String get gameOverTitle => 'Игра окончена';

  @override
  String get skippedAllSpeech =>
      'Сегодня вы всё пропустили — нормально. **Начните заново**: выберите 1 лёгкое слово, вдохните, и выиграйте его. Завтра будет лучше точно.';

  @override
  String get perfectRunTitle => 'Идеально!';

  @override
  String get perfectRunSpeech =>
      '🔥 **Идеальный заход!** Без пропусков, без подсказок. Фокус острый, мысли спокойные, финиш сильный. Держите ритм: ещё одна игра, ещё одна победа — повторите сегодня снова, и завтра тоже будет легче для вас.';

  @override
  String get madeWithCredit => 'Сделано вместе с Yashnarbek G\'ofirjonov';
}
