import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/storage.dart';
import 'core/wallet.dart';
import 'l10n/app_localizations.dart';
import 'ui/language_screen.dart';
import 'wallet_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartWordsApp());
}

class SmartWordsApp extends StatefulWidget {
  const SmartWordsApp({super.key});

  static _SmartWordsAppState of(BuildContext context) {
    final st = context.findAncestorStateOfType<_SmartWordsAppState>();
    if (st == null) {
      throw FlutterError('SmartWordsApp.of() called with a context that does not contain SmartWordsApp.');
    }
    return st;
  }

  @override
  State<SmartWordsApp> createState() => _SmartWordsAppState();
}

class _SmartWordsAppState extends State<SmartWordsApp> {
  Locale _locale = const Locale('en');
  final storage = Storage();
  late final Wallet wallet = Wallet(storage: storage);

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final saved = await storage.loadLang();
    if (saved != null) setState(() => _locale = Locale(saved));
    await wallet.load();
  }

  void setLocale(Locale loc) {
    setState(() => _locale = loc);
    storage.saveLang(loc.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF2ECC71),
      textTheme: GoogleFonts.nunitoTextTheme(),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
    );

    // IMPORTANT:
    // WalletScope must wrap the whole MaterialApp (Navigator), otherwise
    // pushed routes won't be able to find it and buttons like Skip/See fail
    // with "WalletScope not found in widget tree".
    return WalletScope(
      wallet: wallet,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        locale: _locale,
        supportedLocales: const [Locale('uz'), Locale('ru'), Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LanguageScreen(),
      ),
    );
  }
}
