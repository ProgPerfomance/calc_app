import 'package:calc_app/domain/calculators/date_calculator.dart';
import 'package:flutter/material.dart';

class DateCalculatorViewModel extends ChangeNotifier {
  DateTime fromDate = DateTime.now();
  DateTime toDate = DateTime.now();
  DateTime baseDate = DateTime.now();

  String addDays = '0';
  String addMonths = '0';
  String addYears = '0';

  DateDifferenceResult? differenceResult;
  DateTime? addedDate;

  void setFromDate(DateTime value) {
    fromDate = value;
    notifyListeners();
  }

  void setToDate(DateTime value) {
    toDate = value;
    notifyListeners();
  }

  void setBaseDate(DateTime value) {
    baseDate = value;
    notifyListeners();
  }

  void calculateDifference() {
    differenceResult = DateCalculator.difference(fromDate, toDate);
    notifyListeners();
  }

  void calculateAddedDate() {
    final days = int.tryParse(addDays) ?? 0;
    final months = int.tryParse(addMonths) ?? 0;
    final years = int.tryParse(addYears) ?? 0;

    addedDate = DateCalculator.add(
      date: baseDate,
      years: years,
      months: months,
      days: days,
    );

    notifyListeners();
  }
}
