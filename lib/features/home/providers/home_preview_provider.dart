import 'package:finmanage/features/finance/data/billing_calendar.dart';
import 'package:finmanage/core/network/api_client.dart';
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
  int _pendingWrites = 0;

  // Balance and history are separate reads. A refresh that overlaps a ledger
  // change can see only half of it, so keep the last consistent local state.
  Future<T> _writeLedger<T>(Future<T> Function() write) async {
    _pendingWrites++;
    _revision++;
    try {
      return await write();
    } finally {
      _pendingWrites--;
      _revision++;
    }
  }

  Future<void> refresh() =>
      _refresh ??= _reload().whenComplete(() => _refresh = null);

  // The server owns posting. A foreground client only refreshes when a known
  // due date has arrived, including a return from the background overnight.
  Future<void> refreshIfDue(DateTime now) async {
    if (_repository == null || !ref.mounted) return;
    final today = billingDay(now);
    bool due(DateTime? date) => date != null && !date.isAfter(today);
    final salary = ref.read(currentUserProvider).value?.salary;
    if (!due(salary?.nextDueOn) &&
        !ref
            .read(subscriptionProvider)
            .any((item) => item.active && due(item.nextDueOn))) {
      return;
    }
    try {
      await refresh();
    } catch (_) {
      // Parallel requests can also fail with ParallelWaitError.
      // Keep the last consistent snapshot. A subsequent resume or pull retries.
    }
  }

  Future<void> _reload() async {
    final repository = _repository;
    if (repository == null) return;
    final revision = _revision;
    final plans = ref.read(subscriptionProvider.notifier);
    final planRevision = plans.revision;
    final previous = ref.read(currentUserProvider).requireValue;
    final profile = ref.read(currentUserProvider.notifier);
    final currency = ref.read(finoCurrencyProvider);
    final (user, snapshot) = await (
      profile.fetchLatest(),
      repository.load(),
    ).wait;
    // A slow response must not roll back an edit made during the refresh.
    if (!ref.mounted ||
        _pendingWrites != 0 ||
        revision != _revision ||
        !identical(previous, ref.read(currentUserProvider).value) ||
        currency != ref.read(finoCurrencyProvider)) {
      return;
    }

    if (user.salary == null) {
      profile.applyLatest(user);
      return;
    }
    plans.applyRefresh(snapshot.subscriptions, planRevision);
    final fresh = snapshot.toHome(user);
    _revision++;
    _cursor = snapshot.history.cursor;
    state = fresh.copyWith(
      unreadNotificationCount: state.unreadNotificationCount,
      monthlySubscriptions: state.monthlySubscriptions,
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
      if (!ref.mounted || _pendingWrites != 0 || revision != _revision) return;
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
    final item = await _writeLedger(() => _repository!.adjust(id, targetMinor));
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

  void syncDay(DateTime now) {
    if (state.isDemo || DateUtils.isSameDay(state.referenceDate, now)) return;
    final day = state.copyWith(referenceDate: now);
    final month = day.transactions.where(day.inMonth).where((tx) => !tx.linked);
    double total(TransactionKind kind) => moneyValue(
      month
          .where((tx) => tx.kind == kind)
          .fold<double>(0, (sum, tx) => sum + tx.amount),
    );
    state = day.copyWith(
      todaySpent: day.spendingOn(now),
      monthlyExpenses: total(TransactionKind.expense),
      monthlyIncome: total(TransactionKind.income),
    );
  }

  void setUnreadNotificationCount(int count) {
    state = state.copyWith(unreadNotificationCount: count < 0 ? 0 : count);
  }

  Future<void> updateDailyLimit(double dailyLimit) async {
    final saved = _repository == null
        ? dailyLimit
        : await _repository.setDailyLimit((dailyLimit * 100).round());
    if (!ref.mounted) return;
    _revision++;
    state = state.copyWith(dailyLimit: saved);
  }

  Future<void> addSavingsGoal(SavingsGoalPreview goal) =>
      _saveGoal(goal, create: true);

  Future<void> updateSavingsGoal(SavingsGoalPreview goal) =>
      _saveGoal(goal, create: false);

  Future<void> _saveGoal(
    SavingsGoalPreview goal, {
    required bool create,
  }) async {
    final saved = _repository == null
        ? goal
        : await _repository.saveGoal(goal, create: create);
    if (!ref.mounted) return;
    _revision++;
    state = state.copyWith(
      savingsGoals: [
        if (create) saved,
        for (final g in state.savingsGoals)
          if (g.id != saved.id) g else if (!create) saved,
      ],
    );
  }

  Future<void> removeSavingsGoal(String id) async {
    if (_repository != null) await _repository.removeGoal(id);
    if (!ref.mounted) return;
    _revision++;
    state = state.copyWith(
      savingsGoals: state.savingsGoals.where((g) => g.id != id).toList(),
    );
  }

  Future<bool> moveSavings({
    required String id,
    required double amount,
    required String title,
    required bool withdraw,
    String? requestId,
  }) async {
    final goal = state.savingsGoals.where((g) => g.id == id).firstOrNull;
    if (goal == null ||
        !amount.isFinite ||
        amount <= 0 ||
        (withdraw
            ? amount > goal.saved
            : goal.completed || amount > state.monthlyBalance)) {
      return false;
    }
    final tx = _transfer(
      id,
      title,
      amount,
      TransactionCategory.savings,
      withdraw,
      state.referenceDate,
    );
    return _postTransfer(tx, requestId);
  }

  Future<bool> _postTransfer(TransactionPreview tx, String? requestId) async {
    final saved = _repository == null
        ? tx
        : await _writeLedger(
            () => _repository.create(requestId ?? const Uuid().v4(), tx),
          );
    if (!ref.mounted) return false;
    _replace(null, saved);
    return true;
  }

  Future<List<TransactionPreview>> transferHistory(
    String id,
    TransactionCategory category,
  ) async {
    if (_repository == null || !hasMore) {
      return state.transactions
          .where((t) => t.sourceId == id && t.category == category)
          .toList();
    }
    final result = <TransactionPreview>[];
    String? cursor;
    do {
      final page = await _repository.pageAfter(
        cursor,
        goalId: category == TransactionCategory.savings ? id : null,
        debtId: category == TransactionCategory.debt ? id : null,
      );
      result.addAll(page.items);
      cursor = page.cursor;
    } while (cursor != null && ref.mounted);
    return result;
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

  Future<void> saveDebt(Debt debt) async {
    if (debt.total <= 0 || debt.paid < 0 || debt.paid > debt.total) return;
    final create = !state.debts.any((d) => d.id == debt.id);
    final saved = _repository == null
        ? debt
        : await _repository.saveDebt(debt, create: create);
    if (!ref.mounted) return;
    _revision++;
    state = state.copyWith(
      debts: [saved, ...state.debts.where((d) => d.id != debt.id)],
    );
  }

  Future<void> removeDebt(String id) async {
    if (_repository != null) await _repository.removeDebt(id);
    if (!ref.mounted) return;
    _revision++;
    state = state.copyWith(
      debts: state.debts.where((d) => d.id != id).toList(),
    );
  }

  Future<bool> payDebt(
    String id,
    double amount,
    DateTime date, {
    String? requestId,
  }) async {
    final debt = state.debts.where((d) => d.id == id).firstOrNull;
    if (debt == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > debt.remaining ||
        DateUtils.dateOnly(date).isAfter(state.referenceDate)) {
      return false;
    }
    return _postTransfer(
      _transfer(
        id,
        debt.title,
        amount,
        TransactionCategory.debt,
        debt.receivable,
        date,
      ),
      requestId,
    );
  }

  Future<void> updateTransaction({
    required TransactionPreview original,
    required TransactionPreview updated,
  }) async {
    if (original.linked || updated.linked) return;
    final saved = _repository == null
        ? updated
        : await _writeLedger(() => _repository.update(updated));
    if (ref.mounted) _replace(original, saved);
  }

  Future<void> removeTransaction(TransactionPreview transaction) async {
    if (transaction.linked) return;
    if (_repository != null) {
      await _writeLedger(() => _repository.remove(transaction.id!));
    }
    if (ref.mounted) _replace(transaction, null);
  }

  Future<void> restoreTransaction(TransactionPreview transaction) async {
    if (transaction.linked) return;
    final saved = _repository == null
        ? transaction
        : await _writeLedger(() => _repository.restore(transaction.id!));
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
      // Existing pages are in server order. Only the changed row needs a position.
      var low = 0;
      var high = items.length;
      while (low < high) {
        final mid = (low + high) ~/ 2;
        if (_newestFirst(items[mid], next) < 0) {
          low = mid + 1;
        } else {
          high = mid;
        }
      }
      items.insert(low, next);
    }
    _revision++;
    final balance = state.accountBalance;
    double change(double Function(TransactionPreview) value) =>
        (next == null ? 0 : value(next)) -
        (removed == null ? 0 : value(removed));
    state = state.copyWith(
      transactions: items,
      savingsGoals: next?.category == TransactionCategory.savings
          ? [
              for (final g in state.savingsGoals)
                if (g.id == next!.sourceId)
                  g.copyWith(saved: moneyValue(g.saved - next.signedAmount))
                else
                  g,
            ]
          : null,
      debts: next?.category == TransactionCategory.debt
          ? [
              for (final d in state.debts)
                if (d.id == next!.sourceId) d.record(next.amount) else d,
            ]
          : null,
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
    // Persisted rows carry the full server timestamp, including seconds.
    if (a.id != null && b.id != null) {
      final occurred = b.date.compareTo(a.date);
      return occurred != 0 ? occurred : b.id!.compareTo(a.id!);
    }
    final day = DateUtils.dateOnly(b.date)
        .compareTo(DateUtils.dateOnly(a.date));
    if (day != 0) return day;
    return b.time.compareTo(a.time);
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
      id: _repository == null ? null : id ?? const Uuid().v4(),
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
    if (_repository == null) {
      _replace(null, transaction);
    } else {
      await _submitTransaction(transaction);
    }
  }

  // Retain the original id, time and payload across sheet dismissals. The
  // controller is scoped to this user's workspace, including on sign-out.
  TransactionPreview? _unconfirmed;
  TransactionPreview? get unconfirmed => _unconfirmed;
  void discardUnconfirmed() => _unconfirmed = null;

  Future<void> retryUnconfirmed() async {
    final pending = _unconfirmed;
    if (pending == null) return;
    if (state.transactions.any((item) => item.id == pending.id)) {
      _unconfirmed = null;
      return;
    }
    await _submitTransaction(pending);
  }

  Future<void> _submitTransaction(TransactionPreview transaction) async {
    try {
      final saved = await _writeLedger(
        () => _repository!.create(transaction.id!, transaction),
      );
      if (!ref.mounted) return;
      _unconfirmed = null;
      _replace(null, saved);
    } on Exception catch (error) {
      final status = error is AuthFailure ? error.statusCode : null;
      if (status == null || status >= 500 || status == 408) {
        _unconfirmed = transaction;
      }
      rethrow;
    }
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
