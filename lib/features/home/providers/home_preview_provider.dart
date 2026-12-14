import 'package:finmanage/core/formatting/money_value.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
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
  HomePreviewData build() {
    double monthlyCost() => moneyValue(
      ref
          .read(subscriptionProvider)
          .where((s) => s.active)
          .fold<double>(0, (sum, s) => sum + s.monthlyEquivalent),
    );
    ref.listen(
      subscriptionProvider,
      (_, _) => state = state.copyWith(monthlySubscriptions: monthlyCost()),
    );
    return (_initialData ?? HomePreviewData.prototype).copyWith(
      monthlySubscriptions: monthlyCost(),
    );
  }

  void setUnreadNotificationCount(int count) {
    state = state.copyWith(unreadNotificationCount: count < 0 ? 0 : count);
  }

  void updateDailyLimit(double dailyLimit) {
    state = state.copyWith(dailyLimit: dailyLimit);
  }

  void addSavingsGoal(SavingsGoalPreview goal) {
    final goals = [goal, ...state.savingsGoals];
    state = state.copyWith(savingsGoals: goals);
  }

  void updateSavingsGoal(SavingsGoalPreview updated) {
    final goals = [
      for (final goal in state.savingsGoals)
        if (goal.id == updated.id) updated else goal,
    ];
    state = state.copyWith(savingsGoals: goals);
  }

  void removeSavingsGoal(String id) {
    final goals = state.savingsGoals.where((goal) => goal.id != id).toList();
    state = state.copyWith(savingsGoals: goals);
  }

  bool moveSavings({
    required String id,
    required double amount,
    required String title,
    required bool withdraw,
  }) {
    final goal = state.savingsGoals.where((g) => g.id == id).firstOrNull;
    if (goal == null ||
        !amount.isFinite ||
        amount <= 0 ||
        (withdraw
            ? amount > goal.saved
            : goal.completed || amount > state.monthlyBalance)) {
      return false;
    }
    final updated = goal.copyWith(
      saved: moneyValue(goal.saved + (withdraw ? -amount : amount)),
    );
    state = state.copyWith(
      savingsGoals: [
        for (final g in state.savingsGoals)
          if (g.id == id) updated else g,
      ],
      transactions: [
        _transfer(
          id,
          title,
          amount,
          TransactionCategory.savings,
          withdraw,
          state.referenceDate,
        ),
        ...state.transactions,
      ],
    );
    return true;
  }

  TransactionPreview _transfer(
    String id,
    String title,
    double amount,
    TransactionCategory category,
    bool credit,
    DateTime date,
  ) {
    final now = TimeOfDay.now();
    return TransactionPreview(
      title: TransactionPreviewTitle.custom,
      customTitle: title,
      category: category,
      kind: credit ? TransactionKind.income : TransactionKind.expense,
      amount: amount,
      date: date,
      time:
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}",
      sourceId: id,
    );
  }

  void saveDebt(Debt debt) {
    if (debt.total <= 0 || debt.paid < 0 || debt.paid > debt.total) return;
    state = state.copyWith(
      debts: [debt, ...state.debts.where((d) => d.id != debt.id)],
    );
  }

  void removeDebt(String id) {
    state = state.copyWith(
      debts: state.debts.where((d) => d.id != id).toList(),
    );
  }

  bool payDebt(String id, double amount, DateTime date) {
    final debt = state.debts.where((d) => d.id == id).firstOrNull;
    if (debt == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > debt.remaining ||
        DateUtils.dateOnly(date).isAfter(state.referenceDate)) {
      return false;
    }
    state = state.copyWith(
      debts: [
        for (final d in state.debts)
          if (d.id == id) d.record(amount) else d,
      ],
      transactions: [
        _transfer(
          id,
          debt.title,
          amount,
          TransactionCategory.debt,
          debt.receivable,
          date,
        ),
        ...state.transactions,
      ],
    );
    return true;
  }

  void updateTransaction({
    required TransactionPreview original,
    required TransactionPreview updated,
  }) {
    final index = state.transactions.indexWhere(
      (transaction) => identical(transaction, original),
    );
    if (index == -1 || original.linked || updated.linked) return;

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
    if (index == -1 || transaction.linked) return null;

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
    // A schedule change must never adjust money already received.
    state = state.copyWith(
      monthlySalary: amount,
      salaryDay: salaryDay,
      salaryAutoRepeat: repeatsMonthly,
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
    if (amount <= 0 ||
        !amount.isFinite ||
        DateUtils.dateOnly(date).isAfter(state.referenceDate)) {
      return;
    }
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
    if (transaction.linked) return;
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
