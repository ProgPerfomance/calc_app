import 'package:calc_app/data/repositories/currency_repository.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class CurrencyConverterViewModel extends ChangeNotifier {
  CurrencyConverterViewModel(this._repository);

  final CurrencyRepository _repository;

  static const List<String> currencies = <String>[
    'USD',
    'EUR',
    'RUB',
    'GBP',
    'CNY',
    'JPY',
    'KZT',
    'AED',
    'TRY',
    'UAH',
  ];

  String amount = '1';
  String from = 'USD';
  String to = 'RUB';
  String result = '0';

  bool isLoading = false;
  String? error;
  DateTime? updatedAt;

  void setAmount(String value) {
    amount = value;
  }

  void setFrom(String value) {
    from = value;
    notifyListeners();
  }

  void setTo(String value) {
    to = value;
    notifyListeners();
  }

  Future<void> initialize() async {
    await convert();
  }

  Future<void> convert() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final amountValue = ValueUtils.parseDouble(amount);
      final converted = await _repository.convert(
        amount: amountValue,
        from: from,
        to: to,
      );
      result = ValueUtils.format(converted);
      updatedAt = DateTime.now();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    notifyListeners();
  }

  void swap() {
    final currentFrom = from;
    from = to;
    to = currentFrom;
    notifyListeners();
  }
}
