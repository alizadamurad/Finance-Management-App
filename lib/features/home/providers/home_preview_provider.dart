import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../data/home_preview_data.dart';

/// In-memory preview state. Supabase repositories will replace this after UI work.
final homePreviewProvider =
    NotifierProvider<HomePreviewController, HomePreviewData>(
      HomePreviewController.new,
    );

class HomePreviewController extends Notifier<HomePreviewData> {
  HomePreviewController([this._initialData]);

  final HomePreviewData? _initialData;

  @override
  HomePreviewData build() => _initialData ?? HomePreviewData.prototype;

  void setUnreadNotificationCount(int count) {
    state = state.copyWith(unreadNotificationCount: count < 0 ? 0 : count);
  }

  void updateDailyLimit(double dailyLimit) {
    state = state.copyWith(dailyLimit: dailyLimit);
  }

  void addSavingsGoal(SavingsGoalPreview goal) {
    final goals = [goal, ...state.savingsGoals];
    state = state.copyWith(
      savingsGoals: goals,
      totalSavings: goals.fold<double>(0, (total, item) => total + item.saved),
    );
  }

  void updateSavingsGoal(SavingsGoalPreview updated) {
    final goals = [
      for (final goal in state.savingsGoals)
        if (goal.id == updated.id) updated else goal,
    ];
    state = state.copyWith(
      savingsGoals: goals,
      totalSavings: goals.fold<double>(0, (total, item) => total + item.saved),
    );
  }

  void removeSavingsGoal(String id) {
    final goals = state.savingsGoals.where((goal) => goal.id != id).toList();
    state = state.copyWith(
      savingsGoals: goals,
      totalSavings: goals.fold<double>(0, (total, item) => total + item.saved),
    );
  }

  void addSavingsToGoal({
    required String id,
    required double amount,
    required String transactionTitle,
    required String note,
  }) {
    final goalIndex = state.savingsGoals.indexWhere((item) => item.id == id);
    if (goalIndex < 0) return;
    final goals = [
      for (final goal in state.savingsGoals)
        if (goal.id == id) goal.copyWith(saved: goal.saved + amount) else goal,
    ];
    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(state.referenceDate, now);
    final isCurrentMonth = _isCurrentMonth(state.referenceDate);
    final transaction = TransactionPreview(
      title: TransactionPreviewTitle.custom,
      customTitle: transactionTitle,
      category: TransactionCategory.savings,
      kind: TransactionKind.expense,
      amount: amount,
      date: state.referenceDate,
      time:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      note: note,
    );
    state = state.copyWith(
      savingsGoals: goals,
      totalSavings: goals.fold<double>(0, (total, item) => total + item.saved),
      monthlyExpenses: isCurrentMonth
          ? state.monthlyExpenses + amount
          : state.monthlyExpenses,
      todaySpent: isToday ? state.todaySpent + amount : state.todaySpent,
      transactions: [transaction, ...state.transactions],
    );
  }

  void updateTransaction({
    required TransactionPreview original,
    required TransactionPreview updated,
  }) {
    final index = state.transactions.indexWhere(
      (transaction) => identical(transaction, original),
    );
    if (index == -1) return;

    final transactions = [...state.transactions];
    transactions[index] = updated;
    state = state.copyWith(
      monthlyExpenses:
          state.monthlyExpenses -
          _monthlyExpense(original) +
          _monthlyExpense(updated),
      monthlyIncome:
          state.monthlyIncome -
          _monthlyIncome(original) +
          _monthlyIncome(updated),
      todaySpent:
          state.todaySpent - _todayExpense(original) + _todayExpense(updated),
      transactions: transactions,
    );
  }

  int? removeTransaction(TransactionPreview transaction) {
    final index = state.transactions.indexWhere(
      (candidate) => identical(candidate, transaction),
    );
    if (index == -1) return null;

    final transactions = [...state.transactions]..removeAt(index);
    state = state.copyWith(
      monthlyExpenses: state.monthlyExpenses - _monthlyExpense(transaction),
      monthlyIncome: state.monthlyIncome - _monthlyIncome(transaction),
      todaySpent: state.todaySpent - _todayExpense(transaction),
      transactions: transactions,
    );
    return index;
  }

  void restoreTransaction(TransactionPreview transaction, int index) {
    if (state.transactions.any((item) => identical(item, transaction))) {
      return;
    }
    final transactions = [...state.transactions];
    transactions.insert(index.clamp(0, transactions.length), transaction);
    state = state.copyWith(
      monthlyExpenses: state.monthlyExpenses + _monthlyExpense(transaction),
      monthlyIncome: state.monthlyIncome + _monthlyIncome(transaction),
      todaySpent: state.todaySpent + _todayExpense(transaction),
      transactions: transactions,
    );
  }

  void updateSalary({
    required double amount,
    required int salaryDay,
    required bool repeatsMonthly,
  }) {
    final previousMonthlySalary = state.salaryAutoRepeat
        ? state.monthlySalary
        : 0.0;
    final nextMonthlySalary = repeatsMonthly ? amount : 0.0;
    state = state.copyWith(
      monthlySalary: amount,
      salaryDay: salaryDay,
      salaryAutoRepeat: repeatsMonthly,
      monthlyIncome:
          (state.monthlyIncome - previousMonthlySalary + nextMonthlySalary)
              .clamp(0, double.infinity)
              .toDouble(),
    );
  }

  void addTransaction({
    required double amount,
    required TransactionCategory category,
    required TransactionKind kind,
    required DateTime date,
    required String time,
    String? note,
  }) {
    final customTitle = note?.trim();
    final transaction = TransactionPreview(
      title: TransactionPreviewTitle.custom,
      customTitle: customTitle == null || customTitle.isEmpty
          ? null
          : customTitle,
      category: category,
      kind: kind,
      amount: amount,
      date: date,
      time: time,
    );
    final isCurrentMonth =
        date.year == state.referenceDate.year &&
        date.month == state.referenceDate.month;
    final isToday = DateUtils.isSameDay(date, state.referenceDate);
    final isExpense = kind == TransactionKind.expense;

    state = state.copyWith(
      todaySpent: isExpense && isToday
          ? state.todaySpent + amount
          : state.todaySpent,
      monthlyExpenses: isExpense && isCurrentMonth
          ? state.monthlyExpenses + amount
          : state.monthlyExpenses,
      monthlyIncome: !isExpense && isCurrentMonth
          ? state.monthlyIncome + amount
          : state.monthlyIncome,
      transactions: [transaction, ...state.transactions],
    );
  }

  double _monthlyExpense(TransactionPreview transaction) =>
      transaction.kind == TransactionKind.expense &&
          _isCurrentMonth(transaction.date)
      ? transaction.amount
      : 0;

  double _monthlyIncome(TransactionPreview transaction) =>
      transaction.kind == TransactionKind.income &&
          _isCurrentMonth(transaction.date)
      ? transaction.amount
      : 0;

  double _todayExpense(TransactionPreview transaction) =>
      transaction.kind == TransactionKind.expense &&
          DateUtils.isSameDay(transaction.date, state.referenceDate)
      ? transaction.amount
      : 0;

  bool _isCurrentMonth(DateTime date) =>
      date.year == state.referenceDate.year &&
      date.month == state.referenceDate.month;
}
