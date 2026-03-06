import 'package:calc_app/domain/calculators/unit_converter.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class UnitConverterViewModel extends ChangeNotifier {
  UnitCategory category = UnitCategory.length;
  late String fromUnit;
  late String toUnit;
  String value = '';
  String result = '0';

  UnitConverterViewModel() {
    final currentUnits = units;
    fromUnit = currentUnits.first;
    toUnit = currentUnits.length > 1 ? currentUnits[1] : currentUnits.first;
  }

  List<String> get units => UnitConverter.units(category);

  void changeCategory(UnitCategory value) {
    category = value;
    final currentUnits = units;
    fromUnit = currentUnits.first;
    toUnit = currentUnits.length > 1 ? currentUnits[1] : currentUnits.first;
    convert();
  }

  void setFromUnit(String value) {
    fromUnit = value;
    convert();
  }

  void setToUnit(String value) {
    toUnit = value;
    convert();
  }

  void convert() {
    final sourceValue = ValueUtils.parseDouble(value);
    final converted = UnitConverter.convert(
      category: category,
      value: sourceValue,
      from: fromUnit,
      to: toUnit,
    );
    result = ValueUtils.format(converted);
    notifyListeners();
  }
}
