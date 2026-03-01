import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyProvider with ChangeNotifier {
  String _currentCurrency = 'NPR';
  
  final Map<String, double> _exchangeRates = {
    'NPR': 1.0,
    'USD': 0.0075,
    'INR': 0.625,
    'EUR': 0.0069,
  };

  final Map<String, String> _currencySymbols = {
    'NPR': 'Rs ',
    'USD': '\$',
    'INR': '₹',
    'EUR': '€',
  };

  CurrencyProvider() {
    _loadFromPrefs();
  }

  String get currentCurrency => _currentCurrency;
  
  String get currencySymbol => _currencySymbols[_currentCurrency] ?? 'Rs ';

  List<String> get availableCurrencies => _exchangeRates.keys.toList();

  double convert(double price) {
    return price * (_exchangeRates[_currentCurrency] ?? 1.0);
  }

  String formatPrice(double price) {
    double convertedPrice = convert(price);
    return '$currencySymbol${convertedPrice.toStringAsFixed(2)}';
  }

  void setCurrency(String currency) {
    if (_exchangeRates.containsKey(currency)) {
      _currentCurrency = currency;
      _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _currentCurrency = prefs.getString('selected_currency') ?? 'NPR';
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_currency', _currentCurrency);
  }
}
