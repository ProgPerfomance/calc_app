import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class AmountInputFormatter extends TextInputFormatter {
  AmountInputFormatter({this.allowDecimal = false});

  final bool allowDecimal;

  final NumberFormat _groupFormatter = NumberFormat.decimalPattern('ru');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final compact = newValue.text.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '');

    var integerPart = compact;
    var fractionPart = '';
    var separator = '';

    if (allowDecimal) {
      final commaIndex = compact.indexOf(',');
      final dotIndex = compact.indexOf('.');
      var separatorIndex = -1;

      if (commaIndex != -1 && dotIndex != -1) {
        separatorIndex = commaIndex < dotIndex ? commaIndex : dotIndex;
      } else if (commaIndex != -1) {
        separatorIndex = commaIndex;
      } else if (dotIndex != -1) {
        separatorIndex = dotIndex;
      }

      if (separatorIndex != -1) {
        separator = compact[separatorIndex];
        integerPart = compact.substring(0, separatorIndex);
        fractionPart = compact
            .substring(separatorIndex + 1)
            .replaceAll(RegExp(r'[^0-9]'), '');
      }
    }

    integerPart = integerPart.replaceAll(RegExp(r'[^0-9]'), '');

    if (integerPart.isEmpty) {
      if (separator.isNotEmpty) {
        final text = '0$separator$fractionPart';
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
      return const TextEditingValue();
    }

    final grouped = _groupFormatter
        .format(int.parse(integerPart))
        .replaceAll(RegExp(r'[\u00A0\u202F]'), ' ');

    String output;
    if (allowDecimal && separator.isNotEmpty) {
      final endedWithSeparator =
          newValue.text.endsWith(',') || newValue.text.endsWith('.');
      output = endedWithSeparator && fractionPart.isEmpty
          ? '$grouped$separator'
          : '$grouped$separator$fractionPart';
    } else {
      output = grouped;
    }

    return TextEditingValue(
      text: output,
      selection: TextSelection.collapsed(offset: output.length),
    );
  }
}
