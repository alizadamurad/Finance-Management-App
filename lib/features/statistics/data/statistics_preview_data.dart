import 'package:finmanage/features/home/data/home_preview_data.dart';

class StatisticsPreviewData {
  const StatisticsPreviewData({
    this.fixedBills = 4850,
    this.plannedSavings = 12500,
    this.monthlyBudget = 42800,
    this.calendarElapsedPercent = 87,
    this.passedDaysUnderLimit = 24,
    this.totalDays = 30,
  });

  final double fixedBills;
  final double plannedSavings;
  final double monthlyBudget;
  final int calendarElapsedPercent;
  final int passedDaysUnderLimit;
  final int totalDays;

  static const prototype = StatisticsPreviewData();

  List<MonthlyCategoryPreview> get categories => const [
    MonthlyCategoryPreview(TransactionCategory.market, 6420, 6830, 7500),
    MonthlyCategoryPreview(TransactionCategory.dining, 5180, 4045),
    MonthlyCategoryPreview(TransactionCategory.shopping, 4390, 5165, 5000),
    MonthlyCategoryPreview(TransactionCategory.bills, 4860, 4910, 5200),
    MonthlyCategoryPreview(TransactionCategory.coffee, 3120, 2645, 3000),
    MonthlyCategoryPreview(TransactionCategory.transport, 3450, 3560),
  ];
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

  double get change => currentAmount - previousAmount;
  double get changePercent =>
      previousAmount == 0 ? 0 : change / previousAmount * 100;
}
