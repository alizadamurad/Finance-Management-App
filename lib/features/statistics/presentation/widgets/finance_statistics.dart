import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/features/debts/presentation/debts_screen.dart';
import 'package:finmanage/features/savings/presentation/screens/savings_screen.dart';
import 'package:finmanage/l10n/app_localizations.dart';

class FinanceStatistics extends StatelessWidget {
  const FinanceStatistics({
    super.key,
    required this.home,
    required this.symbol,
  });
  final HomePreviewData home;
  final String symbol;
  @override
  Widget build(BuildContext context) {
    final c = context.finoColors;
    final l = AppLocalizations.of(context);
    String money(double n) => cashLabel(context, n, symbol);
    final debt = home.debtList();
    final credit = home.debtList(receivable: true);
    final income = home.monthlyIncome;
    final salary = income - home.extraIncome;
    Widget pair(
      String a,
      double first,
      String b,
      double second, {
      bool mix = false,
    }) => Row(
      spacing: 9,
      children: [
        for (final (i, pair) in [(a, first), (b, second)].indexed)
          Expanded(
            child: FinancePanel(
              inset: true,
              children: [
                Text(
                  pair.$1,
                  style: context.finoText.labelSmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    child: Text(
                      money(pair.$2),
                      style: context.finoText.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: mix ? (i == 0 ? c.safe : c.ai) : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return Column(
      spacing: 12,
      children: [
        FinancePanel(
          children: [
            FinanceRow(
              l.statsIncomeMix,
              money(income),
              icon: LucideIcons.banknote,
            ),
            LinearProgressIndicator(
              value: income > 0 ? (salary / income).clamp(0, 1) : 0,
              color: c.safe,
              backgroundColor: income > 0 ? c.ai : c.subtleBg,
              borderRadius: BorderRadius.circular(8),
              minHeight: 12,
            ),
            pair(
              l.quickAddCategorySalary,
              salary,
              l.extraIncome,
              home.extraIncome,
              mix: true,
            ),
            if (home.openingBalance > 0)
              Text(
                l.statsOpeningHint,
                style: context.finoText.labelSmall?.copyWith(
                  color: c.textSecondary,
                ),
              ),
          ],
        ),
        FinancePanel(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (ctx) => SavingsScreen(
                onBack: () => Navigator.pop(ctx),
                currencySymbol: symbol,
              ),
            ),
          ),
          children: [
            FinanceRow(
              l.goalActivity,
              l.goalLink,
              icon: LucideIcons.piggyBank,
              color: c.ai,
              action: true,
            ),
            FinanceRow(l.statsDeposits, money(home.deposited)),
            FinanceRow(l.statsWithdrawals, money(home.withdrawn)),
            FinancePanel(
              inset: true,
              children: [FinanceRow(l.goalTotal, money(home.totalSavings))],
            ),
          ],
        ),
        FinancePanel(
          onTap: () => openDebts(context),
          children: [
            FinanceRow(
              l.debtHeader,
              '',
              icon: LucideIcons.receipt,
              color: c.warn,
              action: true,
            ),
            pair(
              l.debtOutstanding,
              debt.outstanding,
              l.creditOutstanding,
              credit.outstanding,
            ),
            LinearProgressIndicator(
              value: debt.progress,
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              color: c.ai,
              backgroundColor: c.subtleBg,
            ),
            Text(
              '${l.statsDebtShare} · ${percentLabel(context, debt.progress)}',
              style: context.finoText.labelSmall?.copyWith(
                color: c.textSecondary,
              ),
            ),
            FinanceRow(l.statsDebtMonth, money(home.repayments)),
            FinanceRow(l.statsCreditMonth, money(home.collections)),
            if (income > 0)
              FinancePanel(
                inset: true,
                children: [
                  FinanceRow(
                    l.statsIncomeDebt,
                    percentLabel(context, home.repayments / income),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
