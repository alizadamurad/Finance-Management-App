import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../data/home_preview_data.dart';

/// In-memory preview state. Supabase repositories will replace this after UI work.
final homePreviewProvider =
    NotifierProvider<HomePreviewController, HomePreviewData>(
      HomePreviewController.new,
    );

class HomePreviewController extends Notifier<HomePreviewData> {
  @override
  HomePreviewData build() => HomePreviewData.prototype;

  void updateDailyLimit(double dailyLimit) {
    state = state.copyWith(dailyLimit: dailyLimit);
  }

  void updateTransaction({
    required TransactionPreview original,
    required TransactionPreview updated,
  }) {
    final index = state.recentTransactions.indexWhere(
      (transaction) => identical(transaction, original),
    );
    if (index == -1) return;

    final transactions = [...state.recentTransactions];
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
      recentTransactions: transactions,
    );
  }

  int? removeTransaction(TransactionPreview transaction) {
    final index = state.recentTransactions.indexWhere(
      (candidate) => identical(candidate, transaction),
    );
    if (index == -1) return null;

    final transactions = [...state.recentTransactions]..removeAt(index);
    state = state.copyWith(
      monthlyExpenses: state.monthlyExpenses - _monthlyExpense(transaction),
      monthlyIncome: state.monthlyIncome - _monthlyIncome(transaction),
      todaySpent: state.todaySpent - _todayExpense(transaction),
      recentTransactions: transactions,
    );
    return index;
  }

  void restoreTransaction(TransactionPreview transaction, int index) {
    if (state.recentTransactions.any((item) => identical(item, transaction))) {
      return;
    }
    final transactions = [...state.recentTransactions];
    transactions.insert(index.clamp(0, transactions.length), transaction);
    if (transactions.length > 4) transactions.removeLast();
    state = state.copyWith(
      monthlyExpenses: state.monthlyExpenses + _monthlyExpense(transaction),
      monthlyIncome: state.monthlyIncome + _monthlyIncome(transaction),
      todaySpent: state.todaySpent + _todayExpense(transaction),
      recentTransactions: transactions,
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
      recentTransactions: [
        transaction,
        ...state.recentTransactions,
      ].take(4).toList(growable: false),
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
