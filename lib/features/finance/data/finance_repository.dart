import 'package:finmanage/features/finance/data/billing_calendar.dart';
import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/features/savings/data/goal_icon.dart';
import 'package:finmanage/core/currency/fino_currency.dart';
import 'package:finmanage/core/network/api_client.dart';
import 'package:finmanage/core/currency/currency_provider.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/profile/data/current_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'finance_items.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(
    ref.watch(authRepositoryProvider).api,
    ref.watch(authSessionProvider.notifier),
  ),
);

typedef FinanceAccount = ({
  int balanceMinor,
  FinoCurrency currency,
  int dailyLimitMinor,
  List<SavingsGoalPreview> savingsGoals,
  List<Debt> debts,
  List<SubscriptionEntry> subscriptions,
});

final financeAccountProvider = FutureProvider.autoDispose
    .family<FinanceAccount, String>(
      (ref, userId) => ref.watch(financeRepositoryProvider).account(),
      retry: (_, _) => null,
    );

final financeSnapshotProvider = FutureProvider.autoDispose
    .family<FinanceSnapshot, String>((ref, userId) async {
      final account = ref.watch(financeAccountProvider(userId).future);
      final snapshot = await ref
          .watch(financeRepositoryProvider)
          .load(account: account);
      if (!ref.mounted ||
          ref.read(authSessionProvider).value?.account.id != userId) {
        throw const AuthFailure('session_expired');
      }
      await ref
          .read(finoCurrencyProvider.notifier)
          .setCurrency(snapshot.currency);
      return snapshot;
    }, retry: (_, _) => null);

typedef TransactionPage = ({List<TransactionPreview> items, String? cursor});

class FinanceSnapshot {
  const FinanceSnapshot(
    this.balanceMinor,
    this.currency,
    this.catalog,
    this.history, {
    this.dailyLimitMinor = 0,
    this.savingsGoals = const [],
    this.debts = const [],
    this.subscriptions = const [],
  });
  final int dailyLimitMinor;
  final List<SavingsGoalPreview> savingsGoals;
  final List<Debt> debts;
  final List<SubscriptionEntry> subscriptions;
  final int balanceMinor;
  final FinoCurrency currency;
  final List<TransactionCategory> catalog;
  final TransactionPage history;

  HomePreviewData toHome(CurrentUser user) {
    final salary = user.salary!;
    final home = HomePreviewData.empty(
      firstName: user.firstName,
      monthlySalary: salary.amount,
      salaryDay: salary.payday,
      salaryAutoRepeat: salary.repeatsMonthly,
      openingBalance:
          history.items
              .where((item) => item.category == TransactionCategory.opening)
              .firstOrNull
              ?.signedAmount ??
          0,
    );
    var expenses = 0, income = 0, today = 0;
    for (final item in history.items.where(home.inMonth)) {
      if (item.linked) continue;
      final minor = (item.amount * 100).round();
      if (item.isExpense) {
        expenses += minor;
        if (item.date.day == home.referenceDate.day) today += minor;
      } else {
        income += minor;
      }
    }
    return home.copyWith(
      accountBalance: balanceMinor / 100,
      dailyLimit: dailyLimitMinor / 100,
      savingsGoals: savingsGoals,
      debts: debts,
      catalog: catalog,
      transactions: history.items,
      monthlyExpenses: expenses / 100,
      monthlyIncome: income / 100,
      todaySpent: today / 100,
    );
  }
}

class FinanceRepository {
  FinanceRepository(this._api, this._session);
  final ApiClient _api;
  final AuthSessionController _session;

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) => _session.withAccessToken((token) async {
    final response = await _api.request(
      method,
      '/api/v1/$path',
      body: body,
      accessToken: token,
    );
    final json = _api.decode(response);
    if (json is Map<String, dynamic>) return json;
    throw const FormatException('Invalid finance response');
  });

  Future<SalarySettings> setup(
    String id,
    SalarySettings salary,
    int openingMinor,
  ) async {
    final result = await _send('POST', 'account/setup', {
      ...salary.toJson(),
      'id': id,
      'openingBalanceMinor': openingMinor,
    });
    // Setup echoes the input. The next /me refresh supplies the stored date.
    if (salary.repeatsMonthly) {
      result['nextDueOn'] ??= nextPayday(
        billingDay(DateTime.now()),
        salary.payday,
      ).toIso8601String();
    }
    return SalarySettings.fromJson(result);
  }

  Future<void> changeCurrency(FinoCurrency currency) async {
    await _send('PATCH', 'account/settings', {'currencyCode': currency.code});
  }

  Future<double> setDailyLimit(int minor) async {
    final result = await _send('PATCH', 'account/settings', {
      'dailyLimitMinor': minor,
    });
    return (result['dailyLimitMinor'] as int) / 100;
  }

  Future<FinanceAccount> account() async {
    final data = await _send('GET', 'account');
    return (
      balanceMinor: data['balanceMinor'] as int,
      dailyLimitMinor: data['dailyLimitMinor'] as int? ?? 0,
      savingsGoals: [
        for (final row in data['savingsGoals'] as List? ?? const []) _goal(row),
      ],
      subscriptions: [
        for (final row in data['subscriptions'] as List? ?? const [])
          _subscription(row),
      ],
      debts: [for (final row in data['debts'] as List? ?? const []) _debt(row)],
      currency: FinoCurrency.fromCode(data['currencyCode'] as String),
    );
  }

  Future<FinanceSnapshot> load({Future<FinanceAccount>? account}) async {
    final (balance, catalog, history) = await (
      account ?? this.account(),
      _categories(),
      _recentHistory(),
    ).wait;
    return FinanceSnapshot(
      balance.balanceMinor,
      balance.currency,
      catalog,
      history,
      dailyLimitMinor: balance.dailyLimitMinor,
      savingsGoals: balance.savingsGoals,
      debts: balance.debts,
      subscriptions: balance.subscriptions,
    );
  }

  Future<List<TransactionCategory>> _categories() async {
    final result = await _send('GET', 'categories');
    return [
      for (final row in result['categories'] as List)
        TransactionCategory.fromCode(
          row['kind'] as String,
          row['code'] as String,
        ),
    ];
  }

  // Load complete current/previous months for local comparisons. Older pages
  // are requested by the transaction list, never used to derive the balance.
  Future<TransactionPage> _recentHistory() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - 1);
    final items = <TransactionPreview>[];
    String? cursor;
    do {
      final page = await pageAfter(cursor);
      items.addAll(page.items);
      cursor = page.cursor;
    } while (cursor != null &&
        items.isNotEmpty &&
        !items.last.date.isBefore(start));
    return (items: items, cursor: cursor);
  }

  Future<TransactionPage> pageAfter(
    String? cursor, {
    String? goalId,
    String? debtId,
  }) async {
    final query = Uri(
      queryParameters: {
        'limit': '50',
        'cursor': ?cursor,
        'goalId': ?goalId,
        'debtId': ?debtId,
      },
    ).query;
    final result = await _send('GET', 'transactions?$query');
    return (
      items: [
        for (final row in result['items'] as List)
          _parse(row as Map<String, dynamic>),
      ],
      cursor: result['nextCursor'] as String?,
    );
  }

  Future<TransactionPreview> create(
    String id,
    TransactionPreview value,
  ) async => _parse(
    await _send('POST', 'transactions', {
      'id': id,
      'kind': value.category.type,
      ..._fields(value),
    }),
  );

  Future<TransactionPreview> update(TransactionPreview value) async =>
      _parse(await _send('PATCH', 'transactions/${value.id}', _fields(value)));

  Future<void> remove(String id) async {
    await _send('DELETE', 'transactions/$id');
  }

  Future<TransactionPreview> restore(String id) async =>
      _parse(await _send('POST', 'transactions/$id/restore', const {}));

  Future<TransactionPreview> adjust(String id, int target) async => _parse(
    await _send('POST', 'account/adjust', {
      'id': id,
      'targetBalanceMinor': target,
    }),
  );

  Map<String, Object?> _fields(TransactionPreview value) {
    final date = value.date;
    final time = value.time.split(':');
    final occurred = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(time[0]),
      int.parse(time[1]),
    );
    final now = DateTime.now();
    return {
      if (value.sourceId != null)
        'sourceId': value.sourceId
      else
        'categoryCode': value.category.code,
      'amountMinor': (value.signedAmount * 100).round(),
      'title': value.customTitle,
      'occurredAt': (occurred.isAfter(now) ? now : occurred)
          .toUtc()
          .toIso8601String(),
    };
  }

  TransactionPreview _parse(Map<String, dynamic> json) {
    final minor = json['amountMinor'] as int;
    final date = DateTime.parse(json['occurredAt'] as String).toLocal();
    return TransactionPreview(
      id: json['id'] as String,
      sourceId: json['sourceId'] as String?,
      category: TransactionCategory.fromCode(
        json['kind'] as String,
        json['categoryCode'] as String?,
      ),
      title: TransactionPreviewTitle.custom,
      customTitle: json['title'] as String?,
      note: json['note'] as String?,
      amount: minor.abs() / 100,
      kind: minor < 0 ? TransactionKind.expense : TransactionKind.income,
      date: date,
      time:
          "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}",
    );
  }
}
