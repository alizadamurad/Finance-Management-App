import 'package:finmanage/core/formatting/money_value.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';

class StatisticsPreviewData {
  StatisticsPreviewData(HomePreviewData home) {
    final date = home.referenceDate;
    final days = DateTime(date.year, date.month + 1, 0).day;
    remainingDays = days - date.day;
    calendarElapsedPercent = (date.day * 100 / days).round();
    plannedSavings = home.isDemo
        ? (12500 - home.deposited).clamp(0, 12500).toDouble()
        : 0;
    monthlyBudget = home.monthlyIncome + home.carryover;
    final current = <TransactionCategory, double>{};
    final previous = <TransactionCategory, double>{
      if (home.isDemo) ...{
        TransactionCategory.market: 6830,
        TransactionCategory.dining: 4045,
        TransactionCategory.shopping: 5165,
        TransactionCategory.bills: 4910,
        TransactionCategory.coffee: 2645,
        TransactionCategory.transport: 3560,
      },
    };
    final last = DateTime(date.year, date.month - 1);
    for (final t in home.transactions.where((t) => t.isExpense)) {
      if (home.inMonth(t)) {
        current[t.category] = (current[t.category] ?? 0) + t.amount;
      } else if (t.date.year == last.year && t.date.month == last.month) {
        previous[t.category] = (previous[t.category] ?? 0) + t.amount;
      }
    }
    // A live account includes posted subscriptions in monthlyExpenses.
    // The demo keeps subscription estimates separate from its sample expenses.
    subscriptionExpenses = home.isDemo
        ? home.monthlySubscriptions
        : moneyValue(current[TransactionCategory.subscription] ?? 0);
    otherExpenses = home.isDemo
        ? home.monthlyExpenses
        : moneyValue(home.monthlyExpenses - subscriptionExpenses);
    fixedBills = current[TransactionCategory.bills] ?? 0;
    const demoCaps = {
      TransactionCategory.market: 7500.0,
      TransactionCategory.shopping: 5000.0,
      TransactionCategory.bills: 5200.0,
      TransactionCategory.coffee: 3000.0,
    };
    categories = [
      for (final c in home.catalog.where((c) => c.expense))
        if ((current[c] ?? 0) > 0 || (previous[c] ?? 0) > 0)
          MonthlyCategoryPreview(
            c,
            moneyValue(current[c] ?? 0),
            moneyValue(previous[c] ?? 0),
            home.isDemo ? demoCaps[c] : null,
          ),
    ];
  }
  late final double subscriptionExpenses, otherExpenses;
  late final double fixedBills, plannedSavings, monthlyBudget;
  late final int calendarElapsedPercent, remainingDays;
  late final List<MonthlyCategoryPreview> categories;
}

class MonthlyCategoryPreview {
  const MonthlyCategoryPreview(
    this.category,
    this.currentAmount,
    this.previousAmount, [
    this.limit,
  ]);

  final TransactionCategory category;
  final double currentAmount;
  final double previousAmount;
  final double? limit;

  double get change => moneyValue(currentAmount - previousAmount);
  double get changePercent =>
      previousAmount == 0 ? 0 : change / previousAmount * 100;
}
