import 'dart:convert';

import 'package:finmanage/core/currency/fino_currency.dart';
import 'package:finmanage/core/network/api_client.dart';
import 'package:finmanage/features/auth/providers/auth_session_provider.dart';
import 'package:finmanage/features/finance/data/finance_repository.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/profile/data/current_user.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _TestSession extends AuthSessionController {
  @override
  Future<T> withAccessToken<T>(Future<T> Function(String) operation) =>
      operation('test-session');
}

void main() {
  const user = CurrentUser(
    id: 'test',
    name: 'Ada',
    email: 'ada@example.com',
    salary: SalarySettings(amountMinor: 50000, currency: FinoCurrency.azn),
  );
  final now = DateTime.now();
  Map<String, Object?> row(
    String id,
    String kind,
    String? code,
    int amount, [
    DateTime? day,
  ]) => {
    'id': id,
    'kind': kind,
    'categoryCode': code,
    'amountMinor': amount,
    'occurredAt': (day ?? now).toUtc().toIso8601String(),
  };
  http.Response send(Object body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  FinanceRepository repository(MockClient client) {
    addTearDown(client.close);
    return FinanceRepository(
      ApiClient(client, Uri.https('example.test')),
      _TestSession(),
    );
  }

  test('saved limit, prior debt payments and goal transfers survive reload without a second debit', () async {
    final api = repository(
      MockClient((request) async {
        if (request.method == 'PATCH') {
          final body = jsonDecode(request.body);
          expect(body.keys, ['dailyLimitMinor']);
          if (body['dailyLimitMinor'] != 0) {
            return http.Response('{"error":"invalid_request"}', 400);
          }
          return send({'dailyLimitMinor': 0});
        }
        switch (request.url.path) {
          case '/api/v1/account':
            return send({
              'balanceMinor': 7500,
              'currencyCode': 'AZN',
              'dailyLimitMinor': 2045,
              'savingsGoals': [
                {
                  'id': 'g',
                  'iconKey': 'trip',
                  'title': 'Trip',
                  'savedMinor': 2000,
                  'targetMinor': 2000,
                  'completed': true,
                },
              ],
              'debts': [
                {
                  'id': 'd',
                  'title': 'Loan',
                  'totalMinor': 5000,
                  'paidMinor': 500,
                  'receivable': false,
                  'dueDate': '2027-06-14',
                },
              ],
            });
          case '/api/v1/categories':
            return send({'categories': []});
          case '/api/v1/transactions':
            if (request.method == 'POST') {
              final body = jsonDecode(request.body);
              expect(body['sourceId'], 'd');
              expect(body['kind'], 'debt');
              expect(body.containsKey('categoryCode'), isFalse);
              expect(body['amountMinor'], -2000);
              return send(body);
            }
            return send({
              'items': [
                {...row('transfer', 'savings', null, -2000), 'sourceId': 'g'},
                {...row('payment', 'debt', null, -500), 'sourceId': 'd'},
              ],
              'nextCursor': null,
            });
          default:
            fail('Unexpected request');
        }
      }),
    );
    final loaded = (await api.load()).toHome(user);
    expect(loaded.monthlyBalance, 75);
    expect(loaded.carryover, 100);
    expect(loaded.dailyLimit, 20.45);
    expect(loaded.savingsGoals.single.completed, isTrue);
    expect(loaded.debts.single.remaining, 45);
    expect(loaded.todaySpent, 0);
    final scope = ProviderContainer(
      overrides: [
        homePreviewProvider.overrideWith(
          () => HomePreviewController(loaded, api),
        ),
        subscriptionProvider.overrideWith(
          () => SubscriptionController(const []),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final controller = scope.read(homePreviewProvider.notifier);
    await expectLater(controller.updateDailyLimit(5), throwsException);
    expect(scope.read(homePreviewProvider).dailyLimit, 20.45);
    await controller.updateDailyLimit(0);
    expect(scope.read(homePreviewProvider).dailyLimit, 0);
    expect(
      await controller.payDebt('d', 20, DateTime(now.year, now.month, 0)),
      isTrue,
    );
    final after = scope.read(homePreviewProvider);
    expect(after.monthlyBalance, 55);
    expect(after.debts.single.remaining, 25);
    expect(after.repayments, 5);
    expect(after.todaySpent, 0);
  });

  test(
    'opening and corrections stay out of monthly flows and history is paged',
    () async {
      var pages = 0;
      final api = repository(
        MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer test-session');
          switch (request.url.path) {
            case '/api/v1/account':
              return send({'balanceMinor': 6875, 'currencyCode': 'AZN'});
            case '/api/v1/categories':
              return send({
                'categories': [
                  {'kind': 'expense', 'code': 'market'},
                  {'kind': 'income', 'code': 'gift'},
                  {'kind': 'expense', 'code': 'gift'},
                ],
              });
            case '/api/v1/transactions':
              pages++;
              if (pages == 1) {
                return send({
                  'items': [
                    row('e', 'expense', 'market', -125),
                    row('s', 'salary', 'salary', 1000),
                    row('g', 'income', 'gift', 500),
                    row('a', 'balance_adjustment', null, -500),
                    row(
                      'o',
                      'opening_balance',
                      null,
                      6000,
                      DateTime(now.year, now.month - 2, 1),
                    ),
                  ],
                  'nextCursor': 'older',
                });
              }
              expect(request.url.queryParameters['cursor'], 'older');
              return send({'items': [], 'nextCursor': null});
            default:
              fail('Unexpected call');
          }
        }),
      );
      final snapshot = await api.load();
      expect(pages, 1);
      final home = snapshot.toHome(user);
      expect(home.monthlyIncome, 15);
      expect(home.extraIncome, 5);
      expect(home.monthlyExpenses, 1.25);
      expect(home.todaySpent, 1.25);
      expect(home.monthlyBalance, 68.75);
      expect(home.catalog.toSet(), hasLength(3));
      expect((await api.pageAfter(snapshot.history.cursor)).cursor, isNull);
    },
  );

  test(
    'undo restores the same expense and totals only after success',
    () async {
      var reject = true;
      final expense = {
        ...row('original', 'expense', 'market', -125),
        'note': 'Ərzaq',
      };
      final api = repository(
        MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer test-session');
          switch (request.method) {
            case 'GET':
              return send({
                'items': [expense],
                'nextCursor': null,
              });
            case 'DELETE':
              expect(request.url.path, '/api/v1/transactions/original');
              return send(expense);
            case 'POST':
              expect(request.url.path, '/api/v1/transactions/original/restore');
              expect(jsonDecode(request.body), isEmpty);
              if (reject) {
                return http.Response('{"error":"finance_unavailable"}', 503);
              }
              return send(expense);
            default:
              fail('Unexpected request');
          }
        }),
      );
      final snapshot = FinanceSnapshot(875, FinoCurrency.azn, const [
        TransactionCategory.market,
      ], await api.pageAfter(null));
      final container = ProviderContainer(
        overrides: [
          subscriptionProvider.overrideWith(
            () => SubscriptionController(const []),
          ),
          homePreviewProvider.overrideWith(
            () => HomePreviewController(snapshot.toHome(user), api),
          ),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(homePreviewProvider.notifier);
      HomePreviewData home() => container.read(homePreviewProvider);
      final original = home().transactions.single;
      await controller.removeTransaction(original);
      expect(home().monthlyBalance, 10);
      expect(home().todaySpent, 0);
      await expectLater(
        controller.restoreTransaction(original),
        throwsA(isA<AuthFailure>()),
      );
      expect(home().transactions, isEmpty);
      expect(home().monthlyBalance, 10);
      reject = false;
      await controller.restoreTransaction(original);
      expect(home().transactions.single.id, original.id);
      expect(home().transactions.single.note, 'Ərzaq');
      expect(home().monthlyBalance, 8.75);
      expect(home().monthlyExpenses, 1.25);
      expect(home().todaySpent, 1.25);
    },
  );

  test('remote mutations use minor units, preserve Unicode, and failed writes leave state intact', () async {
    var reject = true;
    final api = repository(
      MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.url.path.endsWith('adjust')) {
          expect(body['targetBalanceMinor'], -250);
          return send(row('adjust', 'balance_adjustment', null, -375));
        }
        expect(body['id'], 'retry');
        expect(body['categoryCode'], 'bonus');
        expect(body['amountMinor'], 125);
        expect(body['title'], 'Əlavə gəlir');
        if (reject) {
          return http.Response('{"error":"finance_unavailable"}', 503);
        }
        return send({...body, 'occurredAt': now.toUtc().toIso8601String()});
      }),
    );
    final container = ProviderContainer(
      overrides: [
        subscriptionProvider.overrideWith(
          () => SubscriptionController(const []),
        ),
        homePreviewProvider.overrideWith(
          () => HomePreviewController(
            HomePreviewData.empty(firstName: 'Ada').copyWith(accountBalance: 0),
            api,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(homePreviewProvider.notifier);
    HomePreviewData home() => container.read(homePreviewProvider);
    Future<void> save() => controller.addTransaction(
      id: 'retry',
      amount: 1.25,
      kind: TransactionKind.income,
      category: TransactionCategory.bonus,
      date: now,
      time: '00:00',
      note: 'Əlavə gəlir',
    );
    await expectLater(save(), throwsA(isA<AuthFailure>()));
    expect(home().transactions, isEmpty);
    reject = false;
    await save();
    await save();
    expect(home().monthlyBalance, 1.25);
    expect(home().transactions.single.customTitle, 'Əlavə gəlir');
    await controller.adjustBalance('adjust', -250);
    expect(home().monthlyBalance, -2.5);
    expect(home().monthlyIncome, 1.25);
    expect(home().todaySpent, 0);
  });
}
