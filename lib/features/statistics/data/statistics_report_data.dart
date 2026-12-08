import 'dart:math' as math;

import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:flutter/material.dart';

class StatisticsReportData {
  StatisticsReportData({
    required this.asOf,
    required this.income,
    required List<TransactionPreview> expenses,
    required List<SubscriptionEntry> subscriptions,
  }) : expenses = List.unmodifiable(expenses),
       subscriptions = List.unmodifiable(
         subscriptions
             .where((entry) => entry.active && entry.monthlyEquivalent > 0)
             .toList()
           ..sort((a, b) => b.monthlyEquivalent.compareTo(a.monthlyEquivalent)),
       );

  final DateTime asOf;
  final double income;
  final List<TransactionPreview> expenses;
  final List<SubscriptionEntry> subscriptions;

  DateTime get month => DateTime(asOf.year, asOf.month);

  late final double spending = _sum(expenses);

  late final double subscriptionTotal = subscriptions.fold(
    0.0,
    (total, entry) => total + entry.monthlyEquivalent,
  );

  late final Map<TransactionCategory, double> categoryTotals = Map.unmodifiable(
    {
      for (final category in expenses.map((entry) => entry.category).toSet())
        category: _sum(expenses.where((entry) => entry.category == category)),
    },
  );

  double? incomeShare(TransactionCategory category) =>
      income > 0 ? (categoryTotals[category] ?? 0) / income : null;

  late final List<TransactionPreview> _flexible =
      expenses
          .where((entry) => entry.category != TransactionCategory.bills)
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

  late final double _flexibleTotal = _sum(_flexible);

  late final List<TransactionPreview> weekendExpenses = _flexible
      .where((entry) => entry.date.weekday >= DateTime.saturday)
      .toList();

  double get weekendShare =>
      _flexibleTotal > 0 ? _sum(weekendExpenses) / _flexibleTotal : 0;

  int get weekendDays => weekendExpenses
      .map((entry) => DateUtils.dateOnly(entry.date))
      .toSet()
      .length;

  bool get hasWeekendSignal => weekendDays >= 2 && weekendShare >= 0.5;

  TransactionPreview? get largestPurchase =>
      _flexible.length >= 4 && _flexible.first.amount / _flexibleTotal >= 0.15
      ? _flexible.first
      : null;

  double get largestPurchaseShare =>
      _flexibleTotal > 0 ? (largestPurchase?.amount ?? 0) / _flexibleTotal : 0;

  late final List<TransactionPreview> coffeeExpenses = _flexible
      .where((entry) => entry.category == TransactionCategory.coffee)
      .toList();

  bool get hasCoffeePattern =>
      coffeeExpenses
          .map((entry) => DateUtils.dateOnly(entry.date))
          .toSet()
          .length >=
      2;

  double get coffeeTotal => _sum(coffeeExpenses);

  List<StatisticsWeek> get weeks => [
    for (var start = 1; start <= asOf.day; start += 7)
      StatisticsWeek(
        start,
        math.min(start + 6, asOf.day),
        _sum(
          expenses.where(
            (entry) => entry.date.day >= start && entry.date.day <= start + 6,
          ),
        ),
      ),
  ];

  static StatisticsReportData current(
    HomePreviewData home,
    List<SubscriptionEntry> subscriptions,
  ) {
    final asOf = home.referenceDate;
    final expenses = home.transactions
        .where(
          (entry) =>
              entry.kind == TransactionKind.expense &&
              entry.category != TransactionCategory.savings &&
              entry.amount > 0 &&
              entry.date.year == asOf.year &&
              entry.date.month == asOf.month &&
              entry.date.day <= asOf.day,
        )
        .toList();
    return StatisticsReportData(
      asOf: asOf,
      income: home.monthlyIncome,
      expenses: expenses.isNotEmpty
          ? expenses
          : _exampleExpenses(asOf, const [3605, 2680, 3130, 1970, 485, 220, 0]),
      subscriptions: subscriptions,
    );
  }

  static List<StatisticsReportData> history(DateTime referenceDate) => [
    _archived(referenceDate, 1, 62000, const [
      3120,
      2020,
      2210,
      1800,
      490,
      320,
      610,
    ]),
    _archived(referenceDate, 2, 58000, const [
      3220,
      2494,
      1920,
      1720,
      370,
      340,
      480,
    ]),
    _archived(referenceDate, 3, 58000, const [
      2784,
      1710,
      986,
      1640,
      540,
      360,
      430,
    ]),
  ];

  static StatisticsReportData _archived(
    DateTime referenceDate,
    int monthsAgo,
    double income,
    List<int> totals,
  ) {
    final endOfMonth = DateTime(
      referenceDate.year,
      referenceDate.month - monthsAgo + 1,
      0,
    );
    return StatisticsReportData(
      asOf: endOfMonth,
      income: income,
      expenses: _exampleExpenses(endOfMonth, totals),
      subscriptions: prototypeSubscriptions,
    );
  }

  static List<TransactionPreview> _exampleExpenses(
    DateTime asOf,
    List<int> totals,
  ) {
    const patterns = <(TransactionCategory, List<int>, List<int>)>[
      (TransactionCategory.market, [4, 12, 19, 28], [18, 20, 41]),
      (TransactionCategory.dining, [3, 10, 18, 24], [29, 32, 17]),
      (TransactionCategory.shopping, [5, 16, 27], [17, 69]),
      (TransactionCategory.bills, [6, 21], [58]),
      (TransactionCategory.coffee, [2, 11, 17, 29], [20, 27, 31]),
      (TransactionCategory.transport, [3, 16, 26], [35, 28]),
      (TransactionCategory.other, [8, 23], [45]),
    ];

    return [
      for (var index = 0; index < patterns.length; index++)
        if (totals[index] > 0)
          ..._categoryExamples(asOf, totals[index], patterns[index]),
    ];
  }

  static Iterable<TransactionPreview> _categoryExamples(
    DateTime asOf,
    int total,
    (TransactionCategory, List<int>, List<int>) pattern,
  ) sync* {
    final (category, days, weights) = pattern;
    var remaining = total;
    for (var index = 0; index < days.length; index++) {
      final amount = index < weights.length
          ? total * weights[index] ~/ 100
          : remaining;
      remaining -= amount;
      if (amount <= 0) continue;
      final day = ((days[index] - 1) * asOf.day ~/ 30 + 1).clamp(1, asOf.day);
      yield TransactionPreview(
        title: TransactionPreviewTitle.custom,
        category: category,
        amount: amount.toDouble(),
        date: DateTime(asOf.year, asOf.month, day),
        time: '',
      );
    }
  }

  static double _sum(Iterable<TransactionPreview> entries) =>
      entries.fold(0.0, (total, entry) => total + entry.amount);
}

class StatisticsWeek {
  const StatisticsWeek(this.start, this.end, this.amount);

  final int start;
  final int end;
  final double amount;
}
