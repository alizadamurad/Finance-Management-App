import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/finance/presentation/payday_preview.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class NextSalaryCard extends StatelessWidget {
  const NextSalaryCard({
    super.key,
    required this.amount,
    required this.day,
    required this.date,
    required this.symbol,
    this.onTap,
  });

  final double amount;
  final int day;
  final DateTime date;
  final String symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FinancePanel(
    onTap: onTap,
    children: [
      FinanceRow(
        AppLocalizations.of(context).nextPay,
        cashLabel(context, amount, symbol),
        icon: Icons.calendar_today_outlined,
        subtitle: shortDate(context, nextPayday(date, day)),
        action: true,
      ),
    ],
  );
}
