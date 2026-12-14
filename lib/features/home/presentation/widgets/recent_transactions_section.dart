import 'package:finmanage/core/formatting/currency_formatter.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/theme/fino_colors.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/home_preview_localizations.dart';
import 'package:finmanage/features/home/presentation/widgets/home_card.dart';
import 'package:finmanage/features/home/presentation/widgets/home_text_action.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.data,
    required this.onSeeAllTap,
    required this.onTransactionTap,
  });

  final HomePreviewData data;
  final VoidCallback onSeeAllTap;
  final ValueChanged<TransactionPreview> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final transactions = data.recentTransactions;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeRecentTransactions,
                  style: context.finoText.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              HomeTextAction(
                label: l10n.homeSeeAllTransactions,
                color: colors.safe,
                onTap: onSeeAllTap,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        HomeCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < transactions.length; index++) ...[
                _TransactionRow(
                  transaction: transactions[index],
                  referenceDate: data.referenceDate,
                  onTap: () => onTransactionTap(transactions[index]),
                ),
                if (index < transactions.length - 1)
                  Divider(height: 1, thickness: 1, color: colors.cardBorder),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.referenceDate,
    required this.onTap,
  });

  final TransactionPreview transaction;
  final DateTime referenceDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final locale = Localizations.localeOf(context);
    final currencySymbol = CurrencySymbolScope.of(context);
    final localeName = locale.toString();
    final categoryColor = _categoryColor(transaction.category);
    final dateLabel = transactionDateLabel(
      l10n,
      transactionDate: transaction.date,
      referenceDate: referenceDate,
      localeName: localeName,
    );
    final details = l10n.homeTransactionDetails(
      transactionCategoryLabel(l10n, transaction.category),
      dateLabel,
      transaction.time,
    );
    final amount = CurrencyFormatter.format(
      transaction.amount,
      locale: locale,
      symbol: currencySymbol,
    );
    final title = transactionTitleLabel(
      l10n,
      transaction.title,
      transaction.category,
      transaction.customTitle,
    );
    final isIncome = transaction.kind == TransactionKind.income;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                transaction.category.icon,
                size: 18,
                color: categoryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.finoText.labelSmall?.copyWith(
                      fontSize: 12,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isIncome
                  ? l10n.homeTransactionIncome(amount)
                  : l10n.homeTransactionExpense(amount),
              style: context.finoText.titleSmall?.copyWith(
                fontSize: 14,
                color: isIncome ? colors.safe : null,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _categoryColor(TransactionCategory category) => switch (category) {
  TransactionCategory.coffee => FinoCategoryColors.kahve,
  TransactionCategory.market => FinoCategoryColors.market,
  TransactionCategory.dining => FinoCategoryColors.yemeIcme,
  TransactionCategory.transport => FinoCategoryColors.ulasim,
  TransactionCategory.shopping => FinoCategoryColors.alisveris,
  TransactionCategory.bills => FinoCategoryColors.fatura,
  TransactionCategory.other => FinoCategoryColors.diger,
  TransactionCategory.salary => FinoCategoryColors.income,
  TransactionCategory.savings => FinoCategoryColors.savings,
  TransactionCategory.debt => FinoCategoryColors.fatura,
  TransactionCategory.opening => FinoCategoryColors.income,
};
