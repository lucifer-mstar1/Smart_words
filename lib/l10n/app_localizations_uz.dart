// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Smart Words';

  @override
  String get chooseLanguage => 'Tilni tanlang';

  @override
  String get homeMotivation =>
      '**Kichik qadamlar** katta rejalardan kuchli. Tilni tanlang, o‘yin yarating va bugunoq birinchi **10 ball**ni yuting 😄';

  @override
  String get continueBtn => 'Davom etish';

  @override
  String get yourWords => 'So‘zlar ro‘yxati';

  @override
  String get addWordHint => 'So‘z kiriting (+ ni bosing)';

  @override
  String get addDefinitionHint => 'Ta’rif kiriting (3-75 ta so‘z)';

  @override
  String definitionRules(Object min, Object max) {
    return 'Ta’rif $min-$max ta so‘zdan iborat bo‘lsin.';
  }

  @override
  String invalidDefinition(Object min, Object max) {
    return 'Ta’rif $min-$max ta so‘zdan iborat bo‘lishi kerak.';
  }

  @override
  String get definition => 'Ta’rif';

  @override
  String get definitionMissing => '(Ta’rif yo‘q)';

  @override
  String get needDefinitions =>
      'Iltimos, barcha so‘zlar uchun ta’rif kiriting.';

  @override
  String get add => 'Qo‘shish';

  @override
  String get startGame => 'O‘yinni boshlash';

  @override
  String get enterLetter => 'Harf kiriting';

  @override
  String get check => 'Tekshirish';

  @override
  String get skip => 'O‘tkazib yuborish';

  @override
  String get see => 'Ko‘rsatish';

  @override
  String get trade => 'Almashish';

  @override
  String get walletTitle => 'Hamyon';

  @override
  String get scores => 'Ball';

  @override
  String get sees => 'Ko‘rsatishlar';

  @override
  String buySeeFor50(Object price) {
    return '$price ball evaziga 1 ta Ko‘rsatish';
  }

  @override
  String get notEnoughScore => 'Ball yetarli emas.';

  @override
  String get boughtOneSee => '1 ta Ko‘rsatish oldingiz!';

  @override
  String get noSeesLeft => 'Ko‘rsatish krediti qolmadi.';

  @override
  String get motivateTitle => 'Hey, taslim bo‘lmang';

  @override
  String get motivateBody =>
      'Xato qilish normal. Ballingizni 100 ga qaytardim. Chuqur nafas oling va yana urinib ko‘ring — siz uddalaysiz.';

  @override
  String get ok => 'OK';

  @override
  String get correct => 'To‘g‘ri!';

  @override
  String get wrong => 'Xato';

  @override
  String round(Object n) {
    return '$n-round';
  }

  @override
  String roundOf(Object current, Object total) {
    return 'Raund $current / $total';
  }

  @override
  String get xp => 'XP';

  @override
  String get streak => 'Seriya';

  @override
  String get hearts => 'Urinish';

  @override
  String get rank => 'Liga';

  @override
  String get youWin => 'Topdingiz!';

  @override
  String get youLose => 'Urinish tugadi!';

  @override
  String wordWas(Object w) {
    return 'So‘z: $w';
  }

  @override
  String get nextRound => 'Keyingi round';

  @override
  String get finish => 'Tugatish';

  @override
  String get playAgain => 'Qayta o‘ynash';

  @override
  String get needWords => 'Boshlash uchun kamida 1 ta so‘z qo‘shing.';

  @override
  String get yourGames => 'O‘yinlaringiz';

  @override
  String get addGame => 'O‘yin qo‘shish';

  @override
  String get addGameTitle => 'Yangi o\'yin qo\'shish';

  @override
  String get noGamesYet =>
      'Hozircha o‘yin yo‘q. Birinchi o‘yinni yaratish uchun \"O‘yin qo‘shish\"ni bosing.';

  @override
  String get gameNameHint => 'O‘yin nomi';

  @override
  String get untitledGame => 'Nomsiz o‘yin';

  @override
  String get newGame => 'Yangi o‘yin';

  @override
  String get editGame => 'O‘yinni tahrirlash';

  @override
  String get saveGame => 'O‘yinni saqlash';

  @override
  String get play => 'O‘ynash';

  @override
  String get playedOnce => '1 marta o‘ynaldi';

  @override
  String wordsCount(Object n) {
    return '$n ta so‘z';
  }

  @override
  String get changeLanguage => 'Tilni almashtirish';

  @override
  String get deleteGameTitle => 'O‘yinni o‘chirish?';

  @override
  String deleteGameBody(Object name) {
    return '\"$name\" o‘yini o‘chirilsinmi?';
  }

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get leave => 'Chiqish';

  @override
  String get leaveGameTitle => 'O\'yindan chiqish';

  @override
  String get leaveGameBody => 'O\'yindan chiqmoqchimisiz? Jarayon saqlanmaydi.';

  @override
  String get delete => 'O‘chirish';

  @override
  String get wordAlreadyExists => 'Bu so‘z allaqachon bor.';

  @override
  String wordTooLong(Object max) {
    return 'So‘z juda uzun (maks. $max ta belgi).';
  }

  @override
  String get practiceMode => 'Mashq rejimi';

  @override
  String get gameOverTitle => 'O‘yin tugadi';

  @override
  String get skippedAllSpeech =>
      'Bugun hammasini o‘tkazib yubordingiz — mayli. **Qayta boshlang**: 1 ta oson so‘zni tanlang, nafas oling, va uni toping. Ertaga sizniki.';

  @override
  String get perfectRunTitle => 'Zo‘r natija!';

  @override
  String get perfectRunSpeech =>
      '🔥 **Mukammal raund!** Skip yo‘q, hint yo‘q. Diqqatingiz o‘tkir, fikringiz sokin, yakun kuchli. Shu ritmda davom eting: yana bitta o‘yin, yana bitta g‘alaba, bugun yana qayta qiling, ertaga ham shunday bo‘ladi.';

  @override
  String get madeWithCredit => 'Yashnarbek G\'ofirjonov bilan yaratildi';
}
