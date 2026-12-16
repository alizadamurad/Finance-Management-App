import 'package:finmanage/core/theme/fino_colors.dart';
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
  TransactionCategory.market => l10n.homeCategoryMarket,
  TransactionCategory.dining => l10n.homeCategoryDining,
  TransactionCategory.coffee => l10n.homeCategoryCoffee,
  TransactionCategory.transport => l10n.homeCategoryTransport,
  TransactionCategory.fuel => l10n.financeCategoryFuel,
  TransactionCategory.car => l10n.financeCategoryCar,
  TransactionCategory.clothing => l10n.financeCategoryClothing,
  TransactionCategory.shopping => l10n.quickAddCategoryShopping,
  TransactionCategory.technology => l10n.financeCategoryTechnology,
  TransactionCategory.rent => l10n.financeCategoryRent,
  TransactionCategory.bills => l10n.quickAddCategoryBills,
  TransactionCategory.phoneInternet => l10n.financeCategoryPhoneInternet,
  TransactionCategory.health => l10n.financeCategoryHealth,
  TransactionCategory.entertainment => l10n.financeCategoryEntertainment,
  TransactionCategory.sports => l10n.financeCategorySports,
  TransactionCategory.gift => l10n.financeCategoryGift,
  TransactionCategory.family => l10n.financeCategoryFamily,
  TransactionCategory.subscription => l10n.financeCategorySubscription,
  TransactionCategory.other => l10n.homeCategoryOther,
  TransactionCategory.salary => l10n.quickAddCategorySalary,
  TransactionCategory.bonus => l10n.financeCategoryBonus,
  TransactionCategory.freelance => l10n.financeCategoryFreelance,
  TransactionCategory.business => l10n.financeCategoryBusiness,
  TransactionCategory.investment => l10n.financeCategoryInvestment,
  TransactionCategory.rental => l10n.financeCategoryRental,
  TransactionCategory.incomeGift => l10n.financeCategoryIncomeGift,
  TransactionCategory.incomeOther => l10n.financeCategoryIncomeOther,
  TransactionCategory.savings => l10n.quickAddCategorySavings,
  TransactionCategory.debt => l10n.debtTitle,
  TransactionCategory.opening => l10n.openingTitle,
  TransactionCategory.adjustment => l10n.financeCategoryAdjustment,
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

Color transactionCategoryColor(
  BuildContext context,
  TransactionCategory category,
) {
  final (light, dark) = switch (category) {
    TransactionCategory.market => FinoCategoryColors.emerald,
    TransactionCategory.dining => FinoCategoryColors.amber,
    TransactionCategory.coffee => FinoCategoryColors.brown,
    TransactionCategory.transport => FinoCategoryColors.blue,
    TransactionCategory.fuel => FinoCategoryColors.orange,
    TransactionCategory.car => FinoCategoryColors.cyan,
    TransactionCategory.clothing => FinoCategoryColors.fuchsia,
    TransactionCategory.shopping => FinoCategoryColors.rose,
    TransactionCategory.technology => FinoCategoryColors.indigo,
    TransactionCategory.rent => FinoCategoryColors.teal,
    TransactionCategory.bills => FinoCategoryColors.violet,
    TransactionCategory.phoneInternet => FinoCategoryColors.sky,
    TransactionCategory.health => FinoCategoryColors.red,
    TransactionCategory.entertainment => FinoCategoryColors.purple,
    TransactionCategory.sports => FinoCategoryColors.lime,
    TransactionCategory.gift => FinoCategoryColors.pink,
    TransactionCategory.family => FinoCategoryColors.ochre,
    TransactionCategory.subscription => FinoCategoryColors.deepViolet,
    TransactionCategory.other => FinoCategoryColors.slate,
    TransactionCategory.salary => FinoCategoryColors.emerald,
    TransactionCategory.bonus => FinoCategoryColors.gold,
    TransactionCategory.freelance => FinoCategoryColors.indigo,
    TransactionCategory.business => FinoCategoryColors.sky,
    TransactionCategory.investment => FinoCategoryColors.teal,
    TransactionCategory.rental => FinoCategoryColors.ochre,
    TransactionCategory.incomeGift => FinoCategoryColors.pink,
    TransactionCategory.incomeOther => FinoCategoryColors.steelBlue,
    TransactionCategory.savings => FinoCategoryColors.periwinkle,
    TransactionCategory.debt => FinoCategoryColors.violet,
    TransactionCategory.opening => FinoCategoryColors.emerald,
    TransactionCategory.adjustment => FinoCategoryColors.graphite,
  };
  return Theme.of(context).brightness == Brightness.dark ? dark : light;
}
