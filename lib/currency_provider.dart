import 'package:flutter/material.dart';

class CurrencyProvider with ChangeNotifier {
  bool _isDollar = true;
  double _conversionRate = 3.8;

  bool get isDollar => _isDollar;
  double get conversionRate => _isDollar ? 1 : _conversionRate;
  String get currencySymbol => _isDollar ? '\$' : 'ر.س';

  void toggleCurrency() {
    _isDollar = !_isDollar;
    notifyListeners();
  }
}
