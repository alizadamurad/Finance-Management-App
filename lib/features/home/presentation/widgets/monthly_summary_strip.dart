import 'package:finmanage/features/finance/presentation/sheets/balance_adjustment_sheet.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class MonthlySummaryStrip extends StatelessWidget {
  const MonthlySummaryStrip({super.key, required this.data});

  final HomePreviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: l10n.homeIncome,
            value: CurrencyFormatter.format(
              data.monthlyIncome,
              locale: locale,
              symbol: currencySymbol,
            ),
            valueColor: colors.safe,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: l10n.homeExpense,
            value: CurrencyFormatter.format(
              data.monthlyExpenseTotal,
              locale: locale,
              symbol: currencySymbol,
            ),
            valueColor: colors.danger,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: l10n.balanceTitle,
            onTap: data.accountBalance == null
                ? null
                : () => showBalanceAdjustment(context, currencySymbol),
            value: CurrencyFormatter.format(
              data.monthlyBalance,
              locale: locale,
              symbol: currencySymbol,
            ),
            valueColor: data.monthlyBalance < 0 ? colors.danger : null,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;

    final card = HomeCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.finoText.labelSmall?.copyWith(
                    fontSize: 12,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.edit_outlined,
                  size: 13,
                  color: colors.textSecondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: context.finoText.titleSmall?.copyWith(
                fontSize: 14,
                color: valueColor ?? colors.textPrimary,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).financeAdjust,
      child: GestureDetector(onTap: onTap, child: card),
    );
  }
}
