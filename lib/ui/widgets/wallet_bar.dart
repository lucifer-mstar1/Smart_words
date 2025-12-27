import 'package:flutter/material.dart';

import '../../core/wallet.dart';
import '../../wallet_scope.dart';
import '../../l10n/app_localizations.dart';

class WalletBar extends StatelessWidget {
  const WalletBar({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final wallet = WalletScope.of(context);

    return AnimatedBuilder(
      animation: wallet,
      builder: (context, _) {
        return Row(
          children: [
            _Chip(icon: Icons.savings_outlined, label: '${wallet.score}'),
            const SizedBox(width: 8),
            _Chip(icon: Icons.visibility_outlined, label: '${wallet.seeCredits}'),
            const SizedBox(width: 8),
            IconButton(
              tooltip: t.trade,
              onPressed: () => _openWallet(context, wallet, t),
              icon: const Icon(Icons.storefront_outlined),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openWallet(BuildContext context, Wallet wallet, AppLocalizations t) async {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.walletTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _WalletStat(label: t.scores, value: wallet.score.toString())),
                  const SizedBox(width: 10),
                  Expanded(child: _WalletStat(label: t.sees, value: wallet.seeCredits.toString())),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  final ok = await wallet.buySee(price: 50);
                  if (!context.mounted) return;
                  if (!ok) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notEnoughScore)));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.boughtOneSee)));
                  }
                },
                child: Text(t.buySeeFor50(50)),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _WalletStat extends StatelessWidget {
  const _WalletStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(blurRadius: 18, offset: Offset(0, 10), color: Color(0x14000000))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
