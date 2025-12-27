import 'package:flutter/widgets.dart';

import 'core/wallet.dart';

class WalletScope extends InheritedNotifier<Wallet> {
  const WalletScope({
    super.key,
    required Wallet wallet,
    required Widget child,
  }) : super(notifier: wallet, child: child);

  static Wallet of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WalletScope>();
    assert(scope != null, 'WalletScope not found');
    if (scope == null || scope.notifier == null) {
      throw FlutterError('WalletScope not found in widget tree.');
    }
    return scope.notifier!;
  }
}
