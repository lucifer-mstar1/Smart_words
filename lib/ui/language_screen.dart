import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../l10n/app_localizations.dart';
import 'games_screen.dart';
import 'widgets/rich_md_text.dart';
import 'widgets/wallet_bar.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  DateTime? _lastBack;

  Future<bool> _onBack() async {
    final now = DateTime.now();
    if (_lastBack == null || now.difference(_lastBack!) > const Duration(seconds: 2)) {
      _lastBack = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Press back again to exit 👋')),
      );
      return false;
    }
    SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    Widget langBtn(String label, String code) {
      return FilledButton.tonal(
        onPressed: () {
          SmartWordsApp.of(context).setLocale(Locale(code));
          // Keep this screen in the stack so Android back works naturally.
          Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesScreen()));
        },
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );
    }

    return WillPopScope(
      onWillPop: _onBack,
      child: Scaffold(
        appBar: AppBar(actions: const [WalletBar()]),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Text(t.chooseLanguage, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [BoxShadow(blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))],
                  ),
                  child: RichMdText(t.homeMotivation),
                ),
                const SizedBox(height: 18),
                langBtn("O‘zbek", "uz"),
                const SizedBox(height: 12),
                langBtn("Русский", "ru"),
                const SizedBox(height: 12),
                langBtn("English", "en"),
                const Spacer(),
                const Text(
                  "Smart Words",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
