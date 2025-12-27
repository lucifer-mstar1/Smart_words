import 'package:flutter/foundation.dart';

import 'storage.dart';

class Wallet extends ChangeNotifier {
  Wallet({required this.storage});

  final Storage storage;

  int _score = 0;
  int _seeCredits = 3; // starting hints

  int get score => _score;
  int get seeCredits => _seeCredits;

  Future<void> load() async {
    final (score, sees) = await storage.loadWallet();
    _score = score;
    _seeCredits = sees;
    notifyListeners();
  }

  Future<void> _persist() => storage.saveWallet(score: _score, sees: _seeCredits);

  /// Returns true if a "motivation reset" happened.
  Future<bool> addScore(int delta) async {
    _score += delta;
    if (_score < -500) _score = -500;

    var reset = false;
    if (_score <= -500) {
      // psychological support: reset to 100
      _score = 100;
      reset = true;
    }

    await _persist();
    notifyListeners();
    return reset;
  }

  Future<bool> buySee({int price = 50}) async {
    if (_score < price) return false;
    _score -= price;
    _seeCredits += 1;
    await _persist();
    notifyListeners();
    return true;
  }

  Future<bool> consumeSee() async {
    if (_seeCredits <= 0) return false;
    _seeCredits -= 1;
    await _persist();
    notifyListeners();
    return true;
  }
}
