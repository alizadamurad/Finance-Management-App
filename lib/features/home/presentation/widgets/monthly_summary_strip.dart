import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/finance/presentation/sheets/balance_adjustment_sheet.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MonthlySummaryStrip extends StatelessWidget {
  const MonthlySummaryStrip({super.key, required this.data});

  final HomePreviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final canAdjust = data.accountBalance != null;

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: MonthlySummaryCard(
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
          flex: 5,
          child: MonthlySummaryCard(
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
          flex: canAdjust ? 6 : 5,
          child: MonthlySummaryCard(
            label: l10n.balanceTitle,
            onTap: canAdjust
                ? () => showBalanceAdjustment(context, currencySymbol)
                : null,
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

class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({
    super.key,
    required this.label,
    required String this.value,
    this.valueColor,
    this.onTap,
  }) : placeholder = null;

  const MonthlySummaryCard.loading({
    super.key,
    required this.label,
    required Widget this.placeholder,
  }) : value = null,
       valueColor = null,
       onTap = null;

  final String label;
  final String? value;
  final Widget? placeholder;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoColors;
    final l10n = AppLocalizations.of(context);
    // Keep all three cards aligned when a long amount scales down.
    final lineHeight = MediaQuery.textScalerOf(context).scale(14) + 6;
    Widget line(Widget child) => SizedBox(
      height: lineHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );

    final title = Text(
      label,
      maxLines: 1,
      style: context.finoText.labelSmall?.copyWith(
        color: colors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(title),
        const SizedBox(height: 2),
        if (placeholder case final bar?)
          SizedBox(
            height: lineHeight,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: bar,
            ),
          )
        else
          line(
            Text(
              value!,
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
    );
    const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 11);
    if (onTap == null) return HomeCard(padding: padding, child: content);

    return HomeCard(
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        label: l10n.financeAdjust,
        value: value,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding.copyWith(right: 6),
            child: Row(
              spacing: 4,
              children: [
                Expanded(child: content),
                Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
