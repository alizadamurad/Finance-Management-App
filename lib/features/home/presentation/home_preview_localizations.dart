import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/home_preview_data.dart';

String savingsGoalLabel(AppLocalizations l10n, SavingsGoalKind kind) =>
    switch (kind) {
      SavingsGoalKind.car => l10n.homeGoalCar,
      SavingsGoalKind.phone => l10n.homeGoalPhone,
      SavingsGoalKind.land => l10n.homeGoalLand,
      SavingsGoalKind.homeDownPayment => l10n.homeGoalHomeDownPayment,
    };

String transactionTitleLabel(
  AppLocalizations l10n,
  TransactionPreviewTitle title,
) => switch (title) {
  TransactionPreviewTitle.kronotrop => 'Kronotrop',
  TransactionPreviewTitle.migrosJet => 'Migros Jet',
  TransactionPreviewTitle.dinner => l10n.homeTransactionDinner,
  TransactionPreviewTitle.istanbulkart => 'İstanbulkart',
};

String transactionCategoryLabel(
  AppLocalizations l10n,
  TransactionCategory category,
) => switch (category) {
  TransactionCategory.coffee => l10n.homeCategoryCoffee,
  TransactionCategory.market => l10n.homeCategoryMarket,
  TransactionCategory.dining => l10n.homeCategoryDining,
  TransactionCategory.transport => l10n.homeCategoryTransport,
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
