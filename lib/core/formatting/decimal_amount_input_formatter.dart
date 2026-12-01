import 'package:flutter/services.dart';

/// Allows whole amounts and up to two decimal places using either separator.
class DecimalAmountInputFormatter extends TextInputFormatter {
  DecimalAmountInputFormatter()
    : _validAmount = RegExp(r'^\d*(?:[.,]\d{0,2})?$');

  final RegExp _validAmount;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_validAmount.hasMatch(newValue.text)) return newValue;
    return oldValue;
  }
}
