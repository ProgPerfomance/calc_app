import 'package:calc_app/domain/calculators/percent_calculator.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class PercentViewModel extends ChangeNotifier {
  String number = '';
  String percent = '';
  String secondNumber = '';

  String percentOfResult = '0';
  String addResult = '0';
  String subtractResult = '0';
  String whatPercentResult = '0';
  String changeResult = '0';

  void calculate() {
    final base = ValueUtils.parseDouble(number);
    final p = ValueUtils.parseDouble(percent);
    final second = ValueUtils.parseDouble(secondNumber);

    percentOfResult = ValueUtils.format(
      PercentCalculator.percentOf(base: base, percent: p),
    );
    addResult = ValueUtils.format(
      PercentCalculator.addPercent(base: base, percent: p),
    );
    subtractResult = ValueUtils.format(
      PercentCalculator.subtractPercent(base: base, percent: p),
    );
    whatPercentResult = ValueUtils.format(
      PercentCalculator.whatPercent(part: base, whole: second),
    );
    changeResult = ValueUtils.format(
      PercentCalculator.percentChange(from: base, to: second),
    );

    notifyListeners();
  }
}
