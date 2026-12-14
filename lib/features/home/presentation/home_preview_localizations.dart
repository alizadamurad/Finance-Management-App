import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/home_preview_data.dart';

String savingsGoalLabel(AppLocalizations l10n, SavingsGoalPreview goal) =>
    goal.customName ??
    switch (goal.kind) {
      SavingsGoalKind.car => l10n.homeGoalCar,
      SavingsGoalKind.phone => l10n.homeGoalPhone,
      SavingsGoalKind.land => l10n.homeGoalLand,
      SavingsGoalKind.homeDownPayment => l10n.homeGoalHomeDownPayment,
    };

String transactionTitleLabel(
  AppLocalizations l10n,
  TransactionPreviewTitle title,
  TransactionCategory? category,
  String? customTitle,
) =>
    customTitle ??
    switch (title) {
      TransactionPreviewTitle.kronotrop => 'Kronotrop',
      TransactionPreviewTitle.migrosJet => 'Migros Jet',
      TransactionPreviewTitle.dinner => l10n.homeTransactionDinner,
      TransactionPreviewTitle.istanbulkart => 'İstanbulkart',
      TransactionPreviewTitle.custom =>
        category == null
            ? l10n.homeCategoryOther
            : transactionCategoryLabel(l10n, category),
    };

String transactionCategoryLabel(
  AppLocalizations l10n,
  TransactionCategory category,
) => switch (category) {
  TransactionCategory.coffee => l10n.homeCategoryCoffee,
  TransactionCategory.market => l10n.homeCategoryMarket,
  TransactionCategory.dining => l10n.homeCategoryDining,
  TransactionCategory.transport => l10n.homeCategoryTransport,
  TransactionCategory.shopping => l10n.quickAddCategoryShopping,
  TransactionCategory.bills => l10n.quickAddCategoryBills,
  TransactionCategory.other => l10n.homeCategoryOther,
  TransactionCategory.salary => l10n.quickAddCategorySalary,
  TransactionCategory.savings => l10n.quickAddCategorySavings,
  TransactionCategory.debt => l10n.debtTitle,
  TransactionCategory.opening => l10n.openingTitle,
};

String transactionDateLabel(
  AppLocalizations l10n, {
  required DateTime transactionDate,
  required DateTime referenceDate,
  required String localeName,
}) {
  if (DateUtils.isSameDay(transactionDate, referenceDate)) {
    return l10n.homeDateToday;
  }

  final yesterday = referenceDate.subtract(const Duration(days: 1));
  if (DateUtils.isSameDay(transactionDate, yesterday)) {
    return l10n.homeDateYesterday;
  }

  return DateFormat.MMMd(localeName).format(transactionDate);
}
