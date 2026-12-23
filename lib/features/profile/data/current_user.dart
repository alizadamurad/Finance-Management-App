import 'package:finmanage/core/currency/fino_currency.dart';
import 'package:flutter/foundation.dart';

@immutable
class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.name,
    required this.email,
    required this.salary,
  });

  final String id;
  final String name;
  final String email;
  final SalarySettings? salary;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  factory CurrentUser.fromJson(Object? json) {
    if (json
        case {
          'id': final String id,
          'name': final String name,
          'email': final String email,
          'salary': final Object? salary,
        }
        when id.isNotEmpty && name.isNotEmpty && email.isNotEmpty) {
      return CurrentUser(
        id: id,
        name: name,
        email: email,
        salary: salary == null ? null : SalarySettings.fromJson(salary),
      );
    }
    throw const FormatException('Invalid current user response.');
  }

  CurrentUser copyWith({String? name, SalarySettings? salary}) => CurrentUser(
    id: id,
    name: name ?? this.name,
    email: email,
    salary: salary ?? this.salary,
  );
}

@immutable
class SalarySettings {
  const SalarySettings({
    required this.amountMinor,
    required this.currency,
    this.payday = 1,
    this.repeatsMonthly = true,
    this.nextDueOn,
  });

  static const maxAmountMinor = 99999999999;

  final int amountMinor;
  final FinoCurrency currency;
  final int payday;
  final bool repeatsMonthly;
  final DateTime? nextDueOn;

  double get amount => amountMinor / 100;

  factory SalarySettings.fromJson(Object? json) {
    if (json
        case {
          'amountMinor': final int amountMinor,
          'currencyCode': final String currencyCode,
          'payday': final int payday,
          'repeatsMonthly': final bool repeatsMonthly,
        }
        when amountMinor > 0 &&
            amountMinor <= maxAmountMinor &&
            payday >= 1 &&
            payday <= 31) {
      final currency = FinoCurrency.fromCode(currencyCode);
      if (currency.code == currencyCode) {
        return SalarySettings(
          amountMinor: amountMinor,
          currency: currency,
          payday: payday,
          repeatsMonthly: repeatsMonthly,
          nextDueOn: DateTime.tryParse(json['nextDueOn'] as String? ?? ''),
        );
      }
    }
    throw const FormatException('Invalid salary response.');
  }

  Map<String, Object> toJson() => {
    'amountMinor': amountMinor,
    'currencyCode': currency.code,
    'payday': payday,
    'repeatsMonthly': repeatsMonthly,
  };
}
