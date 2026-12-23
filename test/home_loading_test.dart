import 'dart:async';
import 'dart:convert';

import 'package:finmanage/features/finance/data/billing_calendar.dart';
import 'package:finmanage/app/finmanage_app.dart';
import 'package:finmanage/app/finmanage_shell.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/screens/home_screen.dart';
import 'package:finmanage/features/home/presentation/widgets/home_bottom_navigation.dart';
import 'package:finmanage/features/home/presentation/widgets/home_skeleton.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/profile/presentation/profile_screen.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
import 'package:finmanage/features/statistics/data/statistics_preview_data.dart';
import 'package:finmanage/features/statistics/presentation/statistics_screen.dart';
import 'package:finmanage/features/transactions/data/subscription_entry.dart';
import 'package:finmanage/features/transactions/presentation/transactions_screen.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Api {
  static const profile = {
    'id': 'ada',
    'name': 'Ada',
    'email': 'ada@example.com',
  };
  final reads = <String, int>{};
  Completer<void>? profileGate;
  Completer<void>? accountGate;
  Completer<void>? historyGate;
  Completer<void>? writeGate;
  bool loseResponse = false;
  final writes = <String>[];
  bool failHistory = false;
  String? nextPay;
  final scheduled = <Map<String, dynamic>>[];
  int historyCount = 1;
  bool hasOlder = false;
  int? salary = 120000;
  int balance = 4250;
  int limit = 0;
  Map<String, dynamic>? goal;
  Map<String, dynamic>? transfer;
  String name = 'Ada';
  final plans = <String, Map<String, dynamic>>{};
  bool failPlan = false;
  bool losePlanReply = false;
  final planIds = <String>[];

  Future<http.Response> send(http.Request request) async {
    http.Response ok(Object? data) => http.Response.bytes(
      utf8.encode(jsonEncode(data)),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    if (request.url.pathSegments.contains('subscriptions')) {
      expectSync(request.headers['authorization'], 'Bearer access');
      final body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      final id = body['id'] as String? ?? request.url.pathSegments.last;
      planIds.add(id);
      if (failPlan) return http.Response('{}', 503);
      if (request.method == 'DELETE') {
        final removed = plans.remove(id);
        return losePlanReply ? http.Response('{}', 503) : ok(removed);
      }
      if (request.method == 'POST') {
        plans[id] = {...body, 'active': true};
      } else {
        expectSync(request.method, 'PATCH');
        plans[id]!.addAll(body);
      }
      return losePlanReply ? http.Response('{}', 503) : ok(plans[id]);
    }
    if (request.method == 'DELETE') {
      expectSync(request.url.path, '/api/v1/transactions/expense');
      return http.Response('{}', 200);
    }
    if (request.method == 'PATCH' || request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      switch (request.url.pathSegments.last) {
        case 'settings':
          limit = body['dailyLimitMinor'] as int;
          break;
        case 'savings-goals':
          goal = body..['completed'] = false;
          break;
        case 'transactions':
          writes.add(request.body);
          if (transfer?['id'] == body['id']) break;
          transfer = body;
          final value = body['amountMinor'] as int;
          balance += value;
          if (body['kind'] == 'savings') {
            goal!['savedMinor'] = (goal!['savedMinor'] as int) - value;
          }
          await writeGate?.future;
          if (loseResponse) return http.Response('{}', 503);
          break;
        default:
          fail('Unexpected write');
      }
      return http.Response(jsonEncode(body), 200);
    }
    expectSync(request.method, 'GET');
    expectSync(request.headers['authorization'], 'Bearer access');
    final path = request.url.pathSegments.last;
    reads[path] = (reads[path] ?? 0) + 1;
    switch (path) {
      case 'me':
        await profileGate?.future;
        return ok({
          ...profile,
          'name': name,
          'salary': salary == null
              ? null
              : {
                  'amountMinor': salary,
                  'currencyCode': 'AZN',
                  'payday': 5,
                  'repeatsMonthly': true,
                  'nextDueOn': nextPay,
                },
        });
      case 'account':
        await accountGate?.future;
        return ok({
          'balanceMinor': balance,
          'currencyCode': 'AZN',
          'dailyLimitMinor': limit,
          'savingsGoals': [?goal],
          'subscriptions': plans.values.toList(),
          'debts': [],
        });
      case 'categories':
        return ok({'categories': []});
      case 'transactions':
        await historyGate?.future;
        if (failHistory) return http.Response('{}', 400);
        final older = request.url.queryParameters['cursor'] == 'older';
        final date = hasOlder ? DateTime.utc(2020) : DateTime.now().toUtc();
        return ok({
          'items': [
            ?transfer,
            ...scheduled,
            for (var i = 0; i < (older ? 1 : historyCount); i++)
              {
                'id': older ? 'old' : (i == 0 ? 'expense' : 'expense$i'),
                'title': older ? 'Older item' : 'Item $i',
                'kind': 'expense',
                'categoryCode': 'market',
                'amountMinor': -125,
                'occurredAt': date
                    .subtract(Duration(seconds: i))
                    .toIso8601String(),
              },
          ],
          'nextCursor': hasOlder && !older ? 'older' : null,
        });
      default:
        fail('Unexpected request $path');
    }
  }
}

void main() {
  final l = AppLocalizationsEn();
  late _Api api;
  setUp(() => api = _Api());

  Future<void> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = MockClient(api.send);
    addTearDown(client.close);
    final repo = AuthRepository(client, Uri.https('example.test'));
    FlutterSecureStorage.setMockInitialValues({
      repo.storageKey!: jsonEncode({
        'user': _Api.profile,
        'accessToken': 'access',
        'refreshToken': 'refresh',
      }),
    });
    SharedPreferences.setMockInitialValues({'finmanage_locale': 'en'});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authRepositoryProvider.overrideWithValue(repo),
        ],
        child: const FinmanageApp(),
      ),
    );
    await tester.pump();
  }

  ProviderContainer scope(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(HomeScreen, skipOffstage: false)),
    listen: false,
  );

  Future<void> pull(WidgetTester tester) async {
    await tester.dragFrom(const Offset(180, 160), const Offset(0, 470));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
  }

  Future<void> selectTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(HomeBottomNavigation),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'failed scheduled refresh preserves the last balance and retries',
    (tester) async {
      api.nextPay = '2025-01-01';
      await open(tester);
      await tester.pumpAndSettle();
      final container = scope(tester);
      final controller = container.read(homePreviewProvider.notifier);
      api.failHistory = true;
      api.balance += 120000;
      api.nextPay = '2099-01-05';
      await controller.refreshIfDue(DateTime.utc(2025));
      expect(container.read(homePreviewProvider).monthlyBalance, 42.50);
      api.failHistory = false;
      await controller.refreshIfDue(DateTime.utc(2025));
      expect(container.read(homePreviewProvider).monthlyBalance, 1242.50);
    },
  );

  testWidgets(
    'scheduled entries refresh on resume without double-counting subscriptions',
    (tester) async {
      api.nextPay = '2025-01-01';
      api.plans['plan'] = {
        'id': 'plan',
        'name': 'Music',
        'category': 'digital',
        'cycle': 'monthly',
        'amountMinor': 1299,
        'renewDay': 31,
        'active': true,
        'nextDueOn': '2025-01-01',
      };
      await open(tester);
      await tester.pumpAndSettle();
      final container = scope(tester);
      expect(
        container.read(currentUserProvider).requireValue.salary!.nextDueOn,
        DateTime(2025),
      );
      expect(
        container.read(subscriptionProvider).single.nextDueOn,
        DateTime(2025),
      );
      expect(
        StatisticsPreviewData(container.read(homePreviewProvider))
            .subscriptionExpenses,
        0,
      );
      api.nextPay = '2099-01-05';
      api.plans['plan']!['nextDueOn'] = '2099-01-31';
      api.balance += 120000 - 1299;
      for (final kind in ['subscription', 'salary']) {
        api.scheduled.add({
          'id': kind,
          'categoryCode': kind,
          'kind': kind,
          'amountMinor': kind == 'salary' ? 120000 : -1299,
          'title': kind == 'salary' ? null : 'Music',
          'occurredAt': DateTime.now().toUtc().toIso8601String(),
        });
      }
      for (final event in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(event);
      }
      await tester.pumpAndSettle();
      final home = container.read(homePreviewProvider);
      expect(home.monthlyBalance, 1229.51);
      expect(home.monthlyIncome, 1200);
      expect(home.extraIncome, 0);
      expect(home.monthlyExpenseTotal, 14.24);
      final preview = StatisticsPreviewData(home);
      expect(preview.subscriptionExpenses, 12.99);
      expect(preview.otherExpenses, 1.25);
      expect(
        container.read(subscriptionProvider).single.nextRenewal(DateTime.now()),
        DateTime(2099, 1, 31),
      );
      await container
          .read(homePreviewProvider.notifier)
          .refreshIfDue(DateTime.now());
      expect(api.reads['account'], 2);
    },
  );

  testWidgets(
    'subscription save, retry, pause, restart, edit, resume and delete',
    (tester) async {
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> start() async {
        await tester.pumpWidget(const SizedBox());
        await open(tester);
        await tester.pumpAndSettle();
        await selectTab(tester, l.navTransactions);
        await tap(find.text(l.transactionsSubscriptions));
      }

      await start();
      await tap(find.text(l.transactionsAdd));
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Musiqi');
      await tester.enterText(fields.at(1), '12,99');
      await tester.enterText(fields.at(2), '32');
      await tap(find.text(l.subscriptionSheetSave));
      expect(find.text(l.subscriptionSheetInvalidRenewDay), findsOneWidget);
      expect(api.planIds, isEmpty);
      await tester.enterText(fields.at(2), '31');
      api.failPlan = true;
      await tap(find.text(l.subscriptionSheetSave));
      expect(find.text(l.financeWriteFailed), findsOneWidget);
      expect(api.plans, isEmpty);
      api.failPlan = false;
      await tap(find.text(l.subscriptionSheetSave));
      final id = api.plans.keys.single;
      expect(api.planIds, [id, id]);
      expect(api.plans[id]!['amountMinor'], 1299);
      final container = scope(tester);
      expect(container.read(homePreviewProvider).monthlySubscriptions, 12.99);
      expect(container.read(homePreviewProvider).monthlyBalance, 42.5);
      final toggle = find.byKey(ValueKey('subscription-toggle-$id'));
      await tap(toggle);
      expect(api.plans[id]!['active'], false);
      expect(container.read(homePreviewProvider).monthlySubscriptions, 0);
      await start();
      final current = scope(tester);
      expect(current.read(subscriptionProvider).single.active, isFalse);
      await tap(find.text('Musiqi'));
      await tester.enterText(fields.at(1), '9.75');
      await tap(find.text(l.subscriptionSheetUpdate));
      expect(api.plans[id]!['amountMinor'], 975);
      expect(api.plans[id]!['active'], false);
      await tap(toggle);
      expect(current.read(homePreviewProvider).monthlySubscriptions, 9.75);
      await tap(find.text('Musiqi'));
      await tap(find.text(l.subscriptionSheetDelete));
      await tap(find.text(l.subscriptionConfirmDelete));
      expect(api.plans, isEmpty);
      await start();
      expect(scope(tester).read(subscriptionProvider), isEmpty);
      expect(find.text(l.subscriptionsEmpty), findsOneWidget);
      expect(scope(tester).read(homePreviewProvider).monthlyBalance, 42.5);
    },
  );

  testWidgets('lost subscription replies reconcile only confirmed writes', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    final container = scope(tester);
    final plans = container.read(subscriptionProvider.notifier);
    final original = prototypeSubscriptions.first;
    api.losePlanReply = true;
    await plans.save(original, create: true);
    expect(container.read(subscriptionProvider).single.name, original.name);
    expect(api.planIds, [original.id]);
    await plans.toggle(original);
    expect(container.read(subscriptionProvider).single.active, isFalse);
    final updated = original.copyWith(amount: 8.55);
    await plans.save(updated, create: false);
    expect(container.read(subscriptionProvider).single.amount, 8.55);
    expect(container.read(subscriptionProvider).single.active, isFalse);
    api.failPlan = true;
    await expectLater(
      plans.save(updated.copyWith(amount: 9.99), create: false),
      throwsA(isA<AuthFailure>()),
    );
    await expectLater(plans.remove(original.id), throwsA(isA<AuthFailure>()));
    expect(container.read(subscriptionProvider).single.amount, 8.55);
    api.failPlan = false;
    await plans.remove(original.id);
    expect(container.read(subscriptionProvider), isEmpty);
    expect(api.planIds, hasLength(6));
    expect(container.read(homePreviewProvider).monthlyBalance, 42.50);
  });

  testWidgets(
    'subscription refresh respects pending edits and applies remote changes',
    (tester) async {
      api.plans['a'] = {
        'id': 'a',
        'name': 'Music',
        'amountMinor': 1200,
        'cycle': 'yearly',
        'category': 'digital',
        'renewDay': 29,
        'anchorDate': '2028-02-29',
        'active': true,
      };
      await open(tester);
      await tester.pumpAndSettle();
      final container = scope(tester);
      final home = container.read(homePreviewProvider.notifier);
      final plans = container.read(subscriptionProvider.notifier);
      expect(container.read(homePreviewProvider).monthlySubscriptions, 1);
      api.historyGate = Completer();
      final refresh = home.refresh();
      await tester.pump();
      await plans.toggle(container.read(subscriptionProvider).single);
      api.historyGate!.complete();
      await refresh;
      expect(container.read(subscriptionProvider).single.active, isFalse);
      expect(container.read(homePreviewProvider).monthlySubscriptions, 0);
      api.plans['a']!.addAll({'active': true, 'amountMinor': 2400});
      await home.refresh();
      expect(container.read(homePreviewProvider).monthlySubscriptions, 2);
      expect(
        container.read(subscriptionProvider).single.anchorDate,
        DateTime(2028, 2, 29),
      );
      api.plans.clear();
      await home.refresh();
      expect(container.read(subscriptionProvider), isEmpty);
      expect(container.read(homePreviewProvider).monthlySubscriptions, 0);
    },
  );

  testWidgets('subscription date selection and narrow screen', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await selectTab(tester, l.navTransactions);
    await tester.tap(find.text(l.transactionsSubscriptions));
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.transactionsAdd));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'Həftəlik');
    await tester.enterText(fields.at(1), '12.00');
    await tester.tap(find.text(l.subscriptionCycleMonthly).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.subscriptionCycleWeekly).last);
    await tester.pumpAndSettle();
    expect(find.text(l.subscriptionRenewalDate), findsOneWidget);
    final tomorrow = billingDay(DateTime.now(), daysAhead: 1);
    final label = MaterialLocalizations.of(tester.element(fields.first))
        .formatCompactDate(tomorrow);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l.subscriptionSheetSave));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.subscriptionSheetSave));
    await tester.pumpAndSettle();
    expect(api.plans.values.single['cycle'], 'weekly');
    expect(
      api.plans.values.single['anchorDate'],
      tomorrow.toIso8601String().split('T').first,
    );
    expect(scope(tester).read(homePreviewProvider).monthlySubscriptions, 52);
    expect(find.text('Həftəlik'), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'tabs mount on demand and local rows need no spinner or API call',
    (tester) async {
      api.historyCount = 11;
      await open(tester);
      await tester.pumpAndSettle();
      final transactions = find.byType(TransactionsScreen, skipOffstage: false);
      final spinner = find.byType(
        CircularProgressIndicator,
        skipOffstage: false,
      );
      expect(transactions, findsNothing);
      expect(find.byType(StatisticsScreen, skipOffstage: false), findsNothing);
      expect(find.byType(ProfileScreen, skipOffstage: false), findsNothing);
      expect(spinner, findsNothing);

      await selectTab(tester, l.navTransactions);
      expect(spinner, findsNothing);
      expect(find.text('Item 10'), findsNothing);
      final list = tester
          .widget<CustomScrollView>(
            find
                .descendant(
                  of: transactions,
                  matching: find.byType(CustomScrollView),
                )
                .first,
          )
          .controller!;
      list.jumpTo(list.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Item 10'), findsOneWidget);
      final offset = list.offset;
      expect(offset, greaterThan(0));
      await selectTab(tester, l.navHome);
      final mode = TickerMode.getValuesNotifier(tester.element(transactions));
      expect(mode.value.enabled, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await selectTab(tester, l.navTransactions);
      expect(mode.value.enabled, isTrue);
      expect(list.offset, offset);
      expect(api.reads['transactions'], 1);
    },
  );

  testWidgets(
    'hidden transactions defer updates and keep search and category selection',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final container = scope(tester);
      await selectTab(tester, l.navTransactions);
      await tester.enterText(find.byType(TextField), 'Item');
      await tester.tap(find.text(l.homeCategoryDining));
      await tester.pumpAndSettle();
      expect(find.text(l.transactionsNoResults), findsOneWidget);
      await selectTab(tester, l.navProfile);
      await selectTab(tester, l.navTransactions);
      expect(find.text('Item'), findsOneWidget);
      expect(find.text(l.transactionsNoResults), findsOneWidget);
      await tester.tap(find.text(l.homeCategoryMarket));
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
      await selectTab(tester, l.navHome);
      await container
          .read(homePreviewProvider.notifier)
          .removeTransaction(
            container.read(homePreviewProvider).transactions.single,
          );
      await tester.pumpAndSettle();
      expect(find.text('Item 0', skipOffstage: false), findsOneWidget);
      await selectTab(tester, l.navTransactions);
      expect(find.text('Item 0'), findsNothing);
      expect(find.text(l.transactionsEmpty), findsOneWidget);
    },
  );

  testWidgets(
    'first shortcut opens subscriptions and a pending page pauses offstage',
    (tester) async {
      api.hasOlder = true;
      await open(tester);
      await tester.pumpAndSettle();
      tester
          .widget<HomeScreen>(find.byType(HomeScreen))
          .onManageSubscriptionsTap();
      await tester.pumpAndSettle();
      expect(find.text(l.transactionsAdd), findsOneWidget);
      expect(api.reads['transactions'], 1);
      await tester.tap(find.text(l.transactionsExpenses));
      await tester.pumpAndSettle();
      api.historyGate = Completer();
      await tester.tap(find.text(l.financeLoadMore));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(api.reads['transactions'], 2);
      await selectTab(tester, l.navHome);
      expect(tester.binding.hasScheduledFrame, isFalse);
      api.historyGate!.complete();
      await tester.pumpAndSettle();
      await selectTab(tester, l.navTransactions);
      expect(find.text('Older item'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(api.reads['transactions'], 2);
    },
  );

  testWidgets('shows staged content without exposing an unverified profile', (
    tester,
  ) async {
    api.profileGate = Completer();
    api.accountGate = Completer();
    api.historyGate = Completer();
    await open(tester);
    expect(find.byType(FinmanageShell), findsOneWidget);
    expect(find.byType(HomeSkeleton), findsOneWidget);
    expect(find.textContaining('Ada'), findsNothing);
    expect(api.reads, {'me': 1});
    api.profileGate!.complete();
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Ada'), findsOneWidget);
    expect(find.text('1,200 ₼'), findsOneWidget);
    expect(find.text('0 ₼'), findsNothing);
    expect(api.reads, {
      'me': 1,
      'account': 1,
      'categories': 1,
      'transactions': 1,
    });
    api.accountGate!.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('42.5 ₼'), findsOneWidget);
    expect(find.byType(HomeSkeleton), findsOneWidget);
    api.historyGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HomeSkeleton), findsNothing);
    expect(scope(tester).read(homePreviewProvider).monthlyExpenses, 1.25);
  });

  testWidgets('missing salary cannot start finance requests', (tester) async {
    api.salary = null;
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.byType(EntrySalaryScreen), findsOneWidget);
    expect(find.byType(FinmanageShell), findsNothing);
    expect(api.reads, {'me': 1});
  });

  testWidgets('failed initial history can be retried from the home skeleton', (
    tester,
  ) async {
    api.failHistory = true;
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text(l.financeLoadFailed), findsOneWidget);
    api.failHistory = false;
    await tester.tap(find.text(l.entryProfileRetry));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(api.reads, {
      'me': 1,
      'account': 2,
      'categories': 2,
      'transactions': 2,
    });
  });

  testWidgets(
    'pull to refresh keeps previous values and reflects the server balance once',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final controller = scope(tester).read(homePreviewProvider.notifier);
      await controller.updateDailyLimit(18);
      final goal = HomePreviewData.prototype.savingsGoals.first.copyWith(
        customName: 'Test',
      );
      await controller.addSavingsGoal(goal);
      expect(
        await controller.moveSavings(
          id: goal.id,
          title: 'Test',
          amount: 2,
          withdraw: false,
        ),
        isTrue,
      );
      await tester.pump();
      api.historyGate = Completer();
      api.balance = 10050;
      api.salary = 240000;
      api.name = 'Anne';
      await pull(tester);
      expect(api.reads['transactions'], 2);
      expect(find.byType(HomeSkeleton), findsNothing);
      expect(scope(tester).read(homePreviewProvider).monthlyBalance, 40.5);
      expect(scope(tester).read(currentUserProvider).value?.name, 'Ada');
      api.historyGate!.complete();
      await tester.pumpAndSettle();
      final home = scope(tester).read(homePreviewProvider);
      expect(home.monthlyBalance, 100.5);
      expect(home.dailyLimit, 18);
      expect(home.monthlySalary, 2400);
      expect(home.transactions, hasLength(2));
      expect(home.savingsGoals.single.saved, goal.saved + 2);
      expect(scope(tester).read(currentUserProvider).value?.name, 'Anne');
      expect(api.reads.values, everyElement(2));
    },
  );

  testWidgets('transactions at the same instant follow descending server ids', (
    tester,
  ) async {
    api.historyCount = 0;
    await open(tester);
    await tester.pumpAndSettle();
    final container = scope(tester);
    final controller = container.read(homePreviewProvider.notifier);
    for (final id in ['b', 'a', 'c']) {
      await controller.addTransaction(
        id: id,
        amount: 1,
        category: TransactionCategory.market,
        kind: TransactionKind.expense,
        date: DateTime.now(),
        time: '00:00',
      );
    }
    final home = container.read(homePreviewProvider);
    expect(home.transactions.map((tx) => tx.id), ['c', 'b', 'a']);
    expect(home.monthlyBalance, 39.5);
  });

  for (final writeFirst in [false, true]) {
    testWidgets(
      'refresh cannot mix a stale balance with new history, write first: $writeFirst',
      (tester) async {
        await open(tester);
        await tester.pumpAndSettle();
        final container = scope(tester);
        final controller = container.read(homePreviewProvider.notifier);
        api.historyGate = Completer();
        api.writeGate = Completer();
        final refresh = controller.refresh();
        await tester.pump();
        final write = controller.addTransaction(
          amount: 15,
          category: TransactionCategory.market,
          kind: TransactionKind.expense,
          date: DateTime.now(),
          time: '00:00',
        );
        await tester.pump();
        expect(api.balance, 2750);
        if (writeFirst) {
          api.writeGate!.complete();
          await write;
        }
        api.historyGate!.complete();
        await refresh;
        if (!writeFirst) {
          api.writeGate!.complete();
          await write;
        }
        final home = container.read(homePreviewProvider);
        expect(home.monthlyBalance, 27.50);
        expect(home.todaySpent, 16.25);
        expect(home.transactions, hasLength(2));
        await controller.refresh();
        expect(container.read(homePreviewProvider).monthlyBalance, 27.50);
      },
    );
  }

  testWidgets(
    'reopening quick add after a lost response sends the exact same request',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      api.loseResponse = true;
      final plus = find.byTooltip(l.homeQuickAddTooltip);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '12,35');
      final save = find.text(l.quickAddSaveExpense);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text(l.quickAddUnconfirmed), findsOneWidget);
      await tester.tapAt(const Offset(10, 60));
      await tester.pumpAndSettle();
      expect(find.text(l.quickAddUnconfirmed), findsNothing);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(find.text(l.quickAddUnconfirmed), findsOneWidget);
      api.loseResponse = false;
      await tester.tap(find.text(l.entryProfileRetry));
      await tester.pumpAndSettle();
      expect(api.writes, hasLength(2));
      expect(api.writes.first, api.writes.last);
      expect(api.balance, 3015);
      final home = scope(tester).read(homePreviewProvider);
      expect(home.monthlyBalance, 30.15);
      expect(home.transactions, hasLength(2));
    },
  );

  testWidgets(
    'new month retains balance and starts new daily and monthly totals',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final container = scope(tester);
      final controller = container.read(homePreviewProvider.notifier);
      final today = container.read(homePreviewProvider).referenceDate;
      final next = DateTime(today.year, today.month + 1);
      controller.syncDay(next);
      final home = container.read(homePreviewProvider);
      expect(home.referenceDate, next);
      expect(home.monthlyBalance, 42.50);
      expect(home.todaySpent, 0);
      expect(home.monthlyExpenses, 0);
      expect(home.transactions, hasLength(1));
    },
  );

  testWidgets(
    'search text stays visible after switching to subscriptions and back',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await selectTab(tester, l.navTransactions);
      await tester.enterText(find.byType(TextField), 'missing');
      await tester.tap(find.text(l.transactionsSubscriptions));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.transactionsExpenses));
      await tester.pumpAndSettle();
      expect(find.text('missing'), findsOneWidget);
      expect(find.text(l.transactionsNoResults), findsOneWidget);
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
    },
  );

  testWidgets('savings transfer and refresh apply one consistent payment', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    final container = scope(tester);
    final controller = container.read(homePreviewProvider.notifier);
    final goal = HomePreviewData.prototype.savingsGoals.first.copyWith(
      customName: 'Trip',
    );
    await controller.addSavingsGoal(goal);
    api.historyGate = Completer();
    api.writeGate = Completer();
    final refresh = controller.refresh();
    await tester.pump();
    final write = controller.moveSavings(
      id: goal.id,
      title: 'Trip',
      amount: 2,
      withdraw: false,
    );
    await tester.pump();
    api.historyGate!.complete();
    await refresh;
    api.writeGate!.complete();
    expect(await write, isTrue);
    final home = container.read(homePreviewProvider);
    expect(home.savingsGoals.single.saved, goal.saved + 2);
    expect(home.transactions, hasLength(2));
    expect(home.monthlyBalance, 40.50);
    expect(home.todaySpent, 1.25);
  });

  testWidgets('resuming a stale workspace dates new expenses today', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    final container = scope(tester);
    container
        .read(homePreviewProvider.notifier)
        .syncDay(DateTime.now().subtract(const Duration(days: 1)));
    for (final event in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(event);
    }
    await tester.pumpAndSettle();
    expect(
      DateUtils.isSameDay(
        container.read(homePreviewProvider).referenceDate,
        DateTime.now(),
      ),
      isTrue,
    );
    expect(container.read(homePreviewProvider).todaySpent, 1.25);
  });

  testWidgets('exact budget and large text keep navigation within bounds', (
    tester,
  ) async {
    api.limit = 125;
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text(l.homeOverLimit), findsNothing);
    expect(find.text(l.homeLimitReached), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.binding.setSurfaceSize(const Size(390, 720));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(l.navTransactions), findsOneWidget);
  });

  testWidgets('daily limit form scrolls above a tall keyboard', (tester) async {
    await open(tester);
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.homeAdjust));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.enterText(find.byType(TextField), '20,45');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l.dailyLimitSave));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.dailyLimitSave));
    await tester.pumpAndSettle();
    expect(api.limit, 2045);
  });

  testWidgets(
    'notification preferences persist per account and biometrics stays unavailable',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final prefs = scope(tester).read(sharedPreferencesProvider);
      await selectTab(tester, l.navProfile);
      final list = find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(ListView),
      );
      await tester.drag(list.first, const Offset(0, -620));
      await tester.pumpAndSettle();
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(4));
      expect(tester.widget<Switch>(switches.last).onChanged, isNull);
      expect(tester.widget<Switch>(switches.last).value, isFalse);
      await tester.ensureVisible(switches.first);
      await tester.pumpAndSettle();
      await tester.tap(switches.first);
      await tester.pumpAndSettle();
      expect(prefs.getBool('notifications.ada.limitAlerts'), isFalse);
      expect(prefs.getBool('notifications.other.limitAlerts'), isNull);
    },
  );

  testWidgets('two refreshes share a request and a later edit wins', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    final controller = scope(tester).read(homePreviewProvider.notifier);
    api.historyGate = Completer();
    final pending = controller.refresh();
    expect(identical(pending, controller.refresh()), isTrue);
    await tester.pump();
    expect(api.reads.values, everyElement(2));
    await controller.removeTransaction(
      scope(tester).read(homePreviewProvider).transactions.single,
    );
    api.historyGate!.complete();
    await pending;
    await tester.pumpAndSettle();
    expect(scope(tester).read(homePreviewProvider).transactions, isEmpty);
    expect(scope(tester).read(homePreviewProvider).accountBalance, 43.75);
  });

  testWidgets(
    'refresh failure leaves the same data visible and a later pull recovers',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      api.failHistory = true;
      api.balance = 5100;
      api.name = 'Anne';
      await pull(tester);
      await tester.pumpAndSettle();
      expect(find.text(l.homeRefreshFailed), findsOneWidget);
      expect(scope(tester).read(homePreviewProvider).monthlyBalance, 42.5);
      expect(scope(tester).read(currentUserProvider).value?.name, 'Ada');
      api.failHistory = false;
      await pull(tester);
      await tester.pumpAndSettle();
      expect(scope(tester).read(homePreviewProvider).monthlyBalance, 51);
    },
  );
}
