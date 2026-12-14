import 'package:flutter/material.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';

import 'finance_components.dart';

DateTime nextPayday(DateTime now, int day) {
  DateTime forMonth(int month) => DateTime(
    now.year,
    month,
    day.clamp(1, DateTime(now.year, month + 1, 0).day),
  );
  final current = forMonth(now.month);
  return current.isAfter(now) ? current : forMonth(now.month + 1);
}

class PaydayPreview extends StatelessWidget {
  const PaydayPreview({
    super.key,
    required this.day,
    this.first = false,
    this.enabled = true,
  });
  final int day;
  final bool first, enabled;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FinancePanel(
      inset: true,
      children: [
        FinanceRow(
          !enabled
              ? l.payPaused
              : first
              ? l.firstPay
              : l.nextPay,
          enabled ? shortDate(context, nextPayday(DateTime.now(), day)) : '',
          icon: Icons.calendar_today_outlined,
          color: context.finoColors.safe,
          subtitle: enabled ? l.payRepeat : null,
        ),
      ],
    );
  }
}
