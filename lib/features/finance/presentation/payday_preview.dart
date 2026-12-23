import 'package:finmanage/features/finance/data/billing_calendar.dart';
import 'package:flutter/material.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';

import 'finance_components.dart';

class PaydayPreview extends StatelessWidget {
  const PaydayPreview({
    super.key,
    required this.day,
    this.first = false,
    this.nextDueOn,
    this.enabled = true,
  });
  final int day;
  final DateTime? nextDueOn;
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
          enabled
              ? shortDate(
                  context,
                  nextDueOn ?? nextPayday(billingDay(DateTime.now()), day),
                )
              : '',
          icon: Icons.calendar_today_outlined,
          color: context.finoColors.safe,
          subtitle: enabled ? l.payRepeat : null,
        ),
      ],
    );
  }
}
