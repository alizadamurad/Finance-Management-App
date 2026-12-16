import 'dart:async';
import 'dart:convert';

import 'package:finmanage/app/finmanage_app.dart';
import 'package:finmanage/app/finmanage_shell.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/features/auth/data/auth_repository.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/presentation/screens/home_screen.dart';
import 'package:finmanage/features/home/presentation/widgets/home_skeleton.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/profile/providers/current_user_provider.dart';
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
  bool failHistory = false;
  int? salary = 120000;
  int balance = 4250;
  String name = 'Ada';

  Future<http.Response> send(http.Request request) async {
    if (request.method == 'DELETE') {
      expectSync(request.url.path, '/api/v1/transactions/expense');
      return http.Response('{}', 200);
    }
    expectSync(request.method, 'GET');
    expectSync(request.headers['authorization'], 'Bearer access');
    final path = request.url.pathSegments.last;
    reads[path] = (reads[path] ?? 0) + 1;
    http.Response ok(Object data) => http.Response(jsonEncode(data), 200);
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
                },
        });
      case 'account':
        await accountGate?.future;
        return ok({'balanceMinor': balance, 'currencyCode': 'AZN'});
      case 'categories':
        return ok({'categories': []});
      case 'transactions':
        await historyGate?.future;
        if (failHistory) return http.Response('{}', 400);
        return ok({
          'items': [
            {
              'id': 'expense',
              'kind': 'expense',
              'categoryCode': 'market',
              'amountMinor': -125,
              'occurredAt': DateTime.now().toUtc().toIso8601String(),
            },
          ],
          'nextCursor': null,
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
    tester.element(find.byType(HomeScreen)),
    listen: false,
  );

  Future<void> pull(WidgetTester tester) async {
    await tester.dragFrom(const Offset(180, 160), const Offset(0, 470));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
  }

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
    'pull to refresh keeps previous values and merges local transfers once',
    (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final controller = scope(tester).read(homePreviewProvider.notifier);
      controller.updateDailyLimit(18);
      final goal = HomePreviewData.prototype.savingsGoals.first;
      controller.addSavingsGoal(goal);
      expect(
        controller.moveSavings(
          id: goal.id,
          title: 'Test',
          amount: 2,
          withdraw: false,
        ),
        isTrue,
      );
      await tester.pump();
      api.historyGate = Completer();
      api.balance = 10250;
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
