import 'package:calc_app/domain/calculators/discount_calculator.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class DiscountCalculatorViewModel extends ChangeNotifier {
  String price = '';
  String discount = '';

  String finalPrice = '0';
  String saving = '0';

  void calculate() {
    final result = DiscountCalculator.calculate(
      price: ValueUtils.parseDouble(price),
      discountPercent: ValueUtils.parseDouble(discount),
    );

    finalPrice = ValueUtils.formatAmount(result.finalPrice);
    saving = ValueUtils.formatAmount(result.saving);
    notifyListeners();
  }
}
