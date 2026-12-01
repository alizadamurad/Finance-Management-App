import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static String format(
    num amount, {
    required Locale locale,
    required String symbol,
  }) {
    final formatter = NumberFormat.decimalPattern(locale.toString())
      ..minimumFractionDigits = amount % 1 == 0 ? 0 : 1
      ..maximumFractionDigits = 2;
    final number = formatter.format(amount);
    return symbol == r'$' ? '$symbol$number' : '$number $symbol';
  }

  static String formatPercent(num value, {required Locale locale}) {
    final number = NumberFormat.decimalPattern(locale.toString())
        .format(value.round());
    return locale.languageCode == 'tr' ? '%$number' : '$number%';
  }
}
