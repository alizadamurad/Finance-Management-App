import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static String format(
    num amount, {
    required Locale locale,
    required String symbol,
  }) {
    final number = NumberFormat.decimalPattern(locale.toString())
        .format(amount.round());
    return symbol == r'$' ? '$symbol$number' : '$number $symbol';
  }

  static String formatPercent(num value, {required Locale locale}) {
    final number = NumberFormat.decimalPattern(locale.toString())
        .format(value.round());
    return locale.languageCode == 'tr' ? '%$number' : '$number%';
  }
}
