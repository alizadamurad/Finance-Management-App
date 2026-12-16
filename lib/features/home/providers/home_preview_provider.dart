import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:finmanage/core/formatting/money_value.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../data/home_preview_data.dart';

/// A workspace owns its transaction list. Demo sessions never receive a repository.
final homePreviewProvider =
    NotifierProvider<HomePreviewController, HomePreviewData>(
      HomePreviewController.new,
    );

class HomePreviewController extends Notifier<HomePreviewData> {
  HomePreviewController([this._initialData, this._repository, this._cursor]);

  final FinanceRepository? _repository;
  String? _cursor;
  bool get hasMore => _cursor != null;
  bool _loadingMore = false;
  int _revision = 0;
  Future<void>? _refresh;

  Future<void> refresh() =>
      _refresh ??= _reload().whenComplete(() => _refresh = null);

  Future<void> _reload() async {
    final repository = _repository;
    if (repository == null) return;
    final revision = _revision;
    final previous = ref.read(currentUserProvider).requireValue;
    final profile = ref.read(currentUserProvider.notifier);
    final currency = ref.read(finoCurrencyProvider);
    final (user, snapshot) = await (
      profile.fetchLatest(),
      repository.load(),
    ).wait;
    // A slow response must not roll back an edit made during the refresh.
    if (!ref.mounted ||
        revision != _revision ||
        !identical(previous, ref.read(currentUserProvider).value) ||
        currency != ref.read(finoCurrencyProvider)) {
      return;
    }

    if (user.salary == null) {
      profile.applyLatest(user);
      return;
    }
    final fresh = snapshot.toHome(user);
    // Debt and savings transfers are local until their APIs are available.
    final local = state.transactions.where(
      (item) => item.id == null && item.sourceId != null,
    );
    final items = local.isEmpty
        ? fresh.transactions
        : ([...fresh.transactions, ...local]..sort(_newestFirst));
    _revision++;
    _cursor = snapshot.history.cursor;
    state = fresh.copyWith(
      dailyLimit: state.dailyLimit,
      unreadNotificationCount: state.unreadNotificationCount,
      monthlySubscriptions: state.monthlySubscriptions,
      savingsGoals: state.savingsGoals,
      debts: state.debts,
      transactions: items,
    );
    profile.applyLatest(user);
    await ref
        .read(finoCurrencyProvider.notifier)
        .setCurrency(snapshot.currency);
  }

  Future<void> loadMore() async {
    if (!hasMore || _loadingMore) return;
    final revision = _revision;
    _loadingMore = true;
    try {
      final page = await _repository!.pageAfter(_cursor);
      if (!ref.mounted || revision != _revision) return;
      _cursor = page.cursor;
      final ids = state.transactions.map((tx) => tx.id).toSet();
      state = state.copyWith(
        transactions: [
          ...state.transactions,
          ...page.items.where((tx) => ids.add(tx.id)),
        ],
      );
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> adjustBalance(String id, int targetMinor) async {
    final item = await _repository!.adjust(id, targetMinor);
    if (ref.mounted) {
      _replace(null, item, targetBalance: targetMinor / 100);
    }
  }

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

  Future<void> updateTransaction({
    required TransactionPreview original,
    required TransactionPreview updated,
  }) async {
    if (original.linked || updated.linked) return;
    final saved = _repository == null
        ? updated
        : await _repository.update(updated);
    if (ref.mounted) _replace(original, saved);
  }

  Future<void> removeTransaction(TransactionPreview transaction) async {
    if (transaction.linked) return;
    if (_repository != null) await _repository.remove(transaction.id!);
    if (ref.mounted) _replace(transaction, null);
  }

  Future<void> restoreTransaction(TransactionPreview transaction) async {
    if (transaction.linked) return;
    final saved = _repository == null
        ? transaction
        : await _repository.restore(transaction.id!);
    if (ref.mounted) _replace(null, saved);
  }

  void _replace(
    TransactionPreview? old,
    TransactionPreview? next, {
    double? targetBalance,
  }) {
    final items = [...state.transactions];
    final TransactionPreview? removed;
    if (old != null) {
      final index = items.indexWhere(
        (item) => old.id == null ? identical(item, old) : item.id == old.id,
      );
      if (index < 0) return;
      removed = items.removeAt(index);
    } else {
      removed = null;
    }
    if (next != null) {
      if (next.id != null && items.any((t) => t.id == next.id)) return;
      items.insert(0, next);
    }
    _revision++;
    items.sort(_newestFirst);
    final balance = state.accountBalance;
    double change(double Function(TransactionPreview) value) =>
        (next == null ? 0 : value(next)) -
        (removed == null ? 0 : value(removed));
    state = state.copyWith(
      transactions: items,
      accountBalance:
          targetBalance ??
          (balance == null
              ? null
              : moneyValue(balance + change((t) => t.signedAmount))),
      monthlyExpenses: moneyValue(
        state.monthlyExpenses + change(_monthlyExpense),
      ),
      monthlyIncome: moneyValue(state.monthlyIncome + change(_monthlyIncome)),
      todaySpent: moneyValue(state.todaySpent + change(_todayExpense)),
    );
  }

  static int _newestFirst(TransactionPreview a, TransactionPreview b) {
    final day = DateUtils.dateOnly(b.date)
        .compareTo(DateUtils.dateOnly(a.date));
    return day != 0 ? day : b.time.compareTo(a.time);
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

  Future<void> addTransaction({
    String? id,
    required double amount,
    required TransactionCategory category,
    required TransactionKind kind,
    required DateTime date,
    required String time,
    String? note,
  }) async {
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
    final saved = _repository == null
        ? transaction
        : await _repository.create(id ?? const Uuid().v4(), transaction);
    if (ref.mounted) _replace(null, saved);
  }

  double _monthlyExpense(TransactionPreview transaction) =>
      transaction.isExpense && _isCurrentMonth(transaction.date)
      ? transaction.amount
      : 0;

  double _monthlyIncome(TransactionPreview transaction) =>
      !transaction.linked &&
          transaction.kind == TransactionKind.income &&
          _isCurrentMonth(transaction.date)
      ? transaction.amount
      : 0;

  double _todayExpense(TransactionPreview transaction) =>
      transaction.isExpense &&
          DateUtils.isSameDay(transaction.date, state.referenceDate)
      ? transaction.amount
      : 0;

  bool _isCurrentMonth(DateTime date) =>
      date.year == state.referenceDate.year &&
      date.month == state.referenceDate.month;
}
