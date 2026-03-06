import 'package:calc_app/core/math_engine/math_engine.dart';
import 'package:intl/intl.dart';

class ValueUtils {
  static final NumberFormat _amountFormatter = NumberFormat.decimalPattern('ru')
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = 0;

  static double parseDouble(String value) {
    final normalized = value
        .replaceAll(RegExp(r'[\s\u00A0\u202F]'), '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(normalized) ?? 0;
  }

  static int parseInt(String value) {
    final normalized = value.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '').trim();
    return int.tryParse(normalized) ?? 0;
  }

  static String format(double value) {
    return MathEngine.formatDouble(value);
  }

  static String formatAmount(double value) {
    final formatted = _amountFormatter.format(value);
    return formatted.replaceAll(RegExp(r'[\u00A0\u202F]'), ' ');
  }

  static String formatInputAmount(double value) {
    return formatAmount(value);
  }

  static String formatRate(double value) {
    return MathEngine.formatDouble(value);
  }
}
