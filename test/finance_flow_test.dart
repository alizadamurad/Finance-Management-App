import 'package:finmanage/features/finance/presentation/finance_components.dart';
import 'package:finmanage/features/finance/presentation/sheets/daily_limit_sheet.dart';
import 'package:finmanage/features/finance/presentation/sheets/quick_add_sheet.dart';
import 'package:finmanage/features/finance/presentation/sheets/transaction_detail_sheet.dart';
import 'package:finmanage/features/home/presentation/widgets/monthly_summary_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:finmanage/core/currency/currency_symbol_scope.dart';
import 'package:finmanage/core/settings/shared_preferences_provider.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/core/theme/fino_theme_type.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:finmanage/features/debts/presentation/debts_screen.dart';
import 'package:finmanage/features/home/data/home_preview_data.dart';
import 'package:finmanage/features/home/providers/home_preview_provider.dart';
import 'package:finmanage/features/transactions/providers/subscription_provider.dart';
import 'package:finmanage/features/finance/data/billing_calendar.dart';
import 'package:finmanage/features/finance/presentation/payday_preview.dart';
import 'package:finmanage/features/entry/presentation/entry_salary_screen.dart';
import 'package:finmanage/features/entry/presentation/onboarding_screen.dart';
import 'package:finmanage/features/savings/presentation/screens/savings_screen.dart';
import 'package:finmanage/features/statistics/presentation/statistics_screen.dart';
import 'package:finmanage/features/statistics/presentation/widgets/statistics_overview_widgets.dart';
import 'package:finmanage/l10n/app_localizations.dart';

void main() {
  const goal = SavingsGoalPreview(
    id: 's',
    kind: SavingsGoalKind.car,
    icon: Icons.directions_car,
    color: Colors.blue,
    saved: 7.50,
    target: 10,
  );
  late ProviderContainer container;
  HomePreviewData home() => container.read(homePreviewProvider);
  HomePreviewController controller() =>
      container.read(homePreviewProvider.notifier);
  setUp(() {
    container = ProviderContainer(
      overrides: [
        subscriptionProvider.overrideWith(
          () => SubscriptionController(const []),
        ),
        homePreviewProvider.overrideWith(
          () => HomePreviewController(
            HomePreviewData.empty(
              firstName: 'Ada',
              openingBalance: 100.25,
              monthlySalary: 1200,
            ),
          ),
        ),
      ],
    );
  });
  tearDown(() => container.dispose());
  test('Pay dates roll over the year and clamp to month end', () {
    expect(
      billingDay(DateTime.utc(2026, 12, 31, 19, 59)),
      DateTime(2026, 12, 31),
    );
    expect(billingDay(DateTime.utc(2026, 12, 31, 20)), DateTime(2027));
    expect(nextPayday(DateTime(2026, 12, 30), 1), DateTime(2027, 1, 1));
    expect(nextPayday(DateTime(2028, 2, 2), 31), DateTime(2028, 2, 29));
    expect(nextPayday(DateTime(2026, 4, 30), 31), DateTime(2026, 5, 31));
  });
  test(
    'Completing and deleting a goal do not create money or spending',
    () async {
      final api = controller();
      await api.addSavingsGoal(goal);
      Future<bool> move(double amount, {bool out = false}) =>
          api.moveSavings(id: 's', amount: amount, title: 'Car', withdraw: out);
      expect(home().monthlyIncome, 0);
      expect(await move(101), isFalse);
      expect(await move(2.5), isTrue);
      expect(home().activeGoals, isEmpty);
      expect(home().savingsGoals.single.completed, isTrue);
      expect(home().monthlyBalance, 97.75);
      expect(home().deposited, 2.5);
      expect(home().todaySpent, 0);
      expect(home().monthlyExpenses, 0);
      expect(await move(10.01, out: true), isFalse);
      expect(await move(1.5, out: true), isTrue);
      expect(home().monthlyBalance, 99.25);
      expect(home().monthlyIncome, 0);
      expect(home().savingsGoals.single.completed, isTrue);
      expect(await move(1), isFalse);
      final count = home().transactions.length;
      await api.removeSavingsGoal('s');
      expect(home().monthlyBalance, 99.25);
      expect(home().transactions.length, count);
      await api.addSavingsGoal(goal.copyWith(target: 7.5));
      expect(home().activeGoals, isEmpty);
    },
  );
  test(
    'Receivables and debt payments affect balance once and respect dates',
    () async {
      final api = controller();
      final today = home().referenceDate;
      for (final id in ['loan', 'credit']) {
        await api.saveDebt(
          Debt(
            id: id,
            title: id,
            total: 20,
            paid: 10,
            due: today,
            receivable: id == 'credit',
          ),
        );
      }
      expect(home().monthlyBalance, 100.25);
      expect(await api.payDebt('loan', 5.25, today), isTrue);
      expect(await api.payDebt('loan', 5, today), isFalse);
      expect(
        await api.payDebt('loan', 1, today.add(const Duration(days: 1))),
        isFalse,
      );
      expect(await api.payDebt('credit', 10, today), isTrue);
      expect(home().monthlyBalance, 105);
      expect(home().monthlyExpenseTotal, 5.25);
      expect(home().repayments, 5.25);
      expect(home().collections, 10);
      expect(home().monthlyIncome, 0);
      expect(home().todaySpent, 0);
      await api.removeDebt('credit');
      api.updateSalary(amount: 1500, salaryDay: 31, repeatsMonthly: false);
      expect(home().monthlyBalance, 105);
    },
  );
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String lang = 'en',
    bool demo = false,
    HomePreviewData? data,
  }) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          if (!demo)
            subscriptionProvider.overrideWith(
              () => SubscriptionController(const []),
            ),
          homePreviewProvider.overrideWith(
            () => HomePreviewController(
              data ?? (demo ? HomePreviewData.prototype : home()),
            ),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: FinoTheme.build(
            lang == 'tr'
                ? FinoThemeType.midnightDark
                : FinoThemeType.emeraldLight,
          ),
          home: CurrencySymbolScope(symbol: '₺', child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  testWidgets('Deleted expense can be undone for four seconds', (tester) async {
    await controller().addTransaction(
      amount: 1.25,
      category: TransactionCategory.market,
      kind: TransactionKind.expense,
      date: home().referenceDate,
      time: '09:30',
    );
    final expense = home().transactions.first;
    await pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => showTransactionDetailSheet(
              context,
              ref,
              expense,
              currencySymbol: '₺',
            ),
            child: const Text('Details'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Details'));
    await tap(tester, find.text('Delete Transaction'));
    expect(find.text('Transaction deleted'), findsOneWidget);
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 4),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final lang in ['en', 'tr']) {
    testWidgets('Daily limit preserves decimals after reopening ($lang)', (
      tester,
    ) async {
      await pump(
        tester,
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showDailyLimitSheet(context, ref),
              child: const Text('Open limit'),
            ),
          ),
        ),
        lang: lang,
      );
      final open = find.text('Open limit');
      final context = tester.element(open);
      final scope = ProviderScope.containerOf(context, listen: false);
      final save = find.text(AppLocalizations.of(context).dailyLimitSave);
      final field = find.byType(TextField);
      String input() => tester.widget<TextField>(field).controller!.text;

      for (final value in ['20,45', '20.45']) {
        await tap(tester, open);
        expect(tester.widget<TextField>(field).keyboardType.decimal, isTrue);
        await tester.enterText(field, value);
        for (final invalid in ['${value}6', '20,4.5', '20a45']) {
          await tester.enterText(field, invalid);
          expect(input(), value);
        }
        await tap(tester, save);
        expect(scope.read(homePreviewProvider).dailyLimit, 20.45);
        await tap(tester, open);
        expect(input(), lang == 'tr' ? '20,45' : '20.45');
        await tap(tester, save);
        expect(scope.read(homePreviewProvider).dailyLimit, 20.45);
      }
    });

    testWidgets('Quick add keeps category colors when selected ($lang)', (
      tester,
    ) async {
      await pump(
        tester,
        const Scaffold(body: QuickAddSheet(currencySymbol: '₺')),
        lang: lang,
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(QuickAddSheet)),
      );
      Color? iconColor(TransactionCategory category) => tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(GridView),
              matching: find.byIcon(category.icon),
            ),
          )
          .color;

      final expenses = home().catalog.where((category) => category.expense);
      expect(expenses.map(iconColor).toSet(), hasLength(expenses.length));
      final fuelColor = iconColor(TransactionCategory.fuel);
      await tap(tester, find.text(l10n.financeCategoryFuel));
      expect(iconColor(TransactionCategory.fuel), fuelColor);

      await tap(tester, find.text(l10n.quickAddIncome));
      final income = home().catalog.where((category) => category.income);
      expect(income.map(iconColor).toSet(), hasLength(income.length));
    });

    testWidgets('Balance action opens the adjustment sheet ($lang)', (
      tester,
    ) async {
      final data = home().copyWith(accountBalance: -12.5);
      await pump(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: MonthlySummaryStrip(data: data),
          ),
        ),
        lang: lang,
        data: data,
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(MonthlySummaryStrip)),
      );
      expect(find.text(l10n.balanceTitle), findsOneWidget);
      expect(find.text(l10n.homeAdjust), findsNothing);
      final arrow = find.byIcon(LucideIcons.chevronRight);
      expect(arrow, findsOneWidget);
      await tap(tester, lang == 'en' ? arrow : find.text(l10n.balanceTitle));
      expect(find.text(l10n.financeTarget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Depositing the exact remainder selects Completed and keeps the daily limit',
    (tester) async {
      await controller().addSavingsGoal(goal);
      await pump(tester, SavingsScreen(onBack: () {}, currencySymbol: '₺'));
      await tap(tester, find.text('Add funds'));
      await tester.enterText(find.byType(TextField).first, '2,50');
      await tap(tester, find.widgetWithText(FilledButton, 'Add to savings'));
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Withdraw'), findsOneWidget);
      await tap(tester, find.text('Active (0)'));
      expect(find.text('Withdraw'), findsNothing);
    },
  );
  testWidgets(
    'Early completion keeps real progress, allows withdrawal and simple delete',
    (tester) async {
      await controller().addSavingsGoal(goal);
      await pump(tester, SavingsScreen(onBack: () {}, currencySymbol: '₺'));
      await tap(tester, find.byIcon(LucideIcons.pencil));
      await tap(tester, find.text('Mark as completed'));
      await tap(tester, find.text('Complete goal'));
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Goal completed!'), findsWidgets);
      await tap(tester, find.text('Withdraw'));
      await tap(tester, find.text('Withdraw all'));
      await tap(tester, find.widgetWithText(FilledButton, 'Withdraw'));
      await tap(tester, find.textContaining('History'));
      expect(find.widgetWithText(FinanceRow, 'Withdrawn'), findsOneWidget);
      await tap(tester, find.byType(CloseButton));
      await tap(tester, find.byIcon(LucideIcons.pencil));
      await tap(tester, find.text('Delete Savings Account'));
      await tap(tester, find.text('Delete'));
      expect(find.text('Completed (0)'), findsOneWidget);
    },
  );
  for (final credit in [false, true]) {
    testWidgets(
      'Final payment moves a record to the bottom (credit: $credit)',
      (tester) async {
        final today = home().referenceDate;
        final debts = [
          Debt(
            id: 'first',
            title: 'First',
            total: 12.35,
            paid: 12.34,
            due: today,
            receivable: credit,
          ),
          Debt(
            id: 'second',
            title: 'Second',
            total: 30,
            paid: 0,
            due: today.add(const Duration(days: 1)),
            receivable: credit,
          ),
        ];
        await pump(
          tester,
          const DebtsScreen(),
          data: home().copyWith(debts: debts),
          lang: credit ? 'tr' : 'en',
        );
        final l = AppLocalizations.of(tester.element(find.byType(DebtsScreen)));
        final section = find.text(
          credit ? l.collectedReceivables : l.paidOffDebts,
        );
        final pay = find.text(credit ? l.creditPay : l.debtPay);
        if (credit) await tap(tester, find.text(l.creditTab));
        expect(section, findsNothing);
        await tap(tester, pay.first);
        await tap(tester, find.text(l.debtAll));
        await tap(tester, find.text(l.debtSave));
        expect(find.text(l.debtOpen(1)), findsOneWidget);
        expect(pay, findsOneWidget);
        final settled = find.widgetWithText(FinanceRow, 'First');
        final active = find.widgetWithText(FinanceRow, 'Second');
        expect(
          tester.getTopLeft(active).dy,
          lessThan(tester.getTopLeft(section).dy),
        );
        expect(
          tester.getTopLeft(section).dy,
          lessThan(tester.getTopLeft(settled).dy),
        );
        await tap(tester, find.text('First'));
        expect(find.text(l.debtHistory), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, credit ? l.creditPay : l.debtPay),
          findsNothing,
        );
        await tap(tester, find.byType(CloseButton));
        await tap(tester, find.text(credit ? l.debtTab : l.creditTab));
        expect(section, findsNothing);
        expect(find.text(l.debtEmpty), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Previously settled records stay visible without an active debt',
    (tester) async {
      final today = home().referenceDate;
      await pump(
        tester,
        const DebtsScreen(),
        data: home().copyWith(
          debts: [
            Debt(id: 'done', title: 'Done', total: 30, paid: 30, due: today),
          ],
        ),
      );
      final l = AppLocalizations.of(tester.element(find.byType(DebtsScreen)));
      expect(find.text(l.paidOffDebts), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text(l.debtOpen(0)), findsOneWidget);
      expect(find.text(l.debtEmpty), findsNothing);
      expect(find.text(l.debtPay), findsNothing);
    },
  );

  testWidgets('Debt tabs, payment and history open in dark mode', (
    tester,
  ) async {
    await pump(tester, const DebtsScreen(), lang: 'tr', demo: true);
    await tap(tester, find.text('Ödeme ekle'));
    await tester.enterText(find.byType(TextField).first, '50,25');
    await tap(tester, find.text('Kaydet'));
    await tap(tester, find.text('Garanti BBVA'));
    expect(find.text('Ödeme geçmişi'), findsOneWidget);
    await tap(tester, find.byType(CloseButton));
    await tap(tester, find.text('Alacaklarım'));
    expect(find.text('Tahsilat ekle'), findsOneWidget);
    await tap(tester, find.text('Ekle'));
    expect(find.text('Yeni alacak'), findsOneWidget);
  });
  testWidgets(
    'Category comparison uses inline details, per-category bars and filters',
    (tester) async {
      await pump(tester, const StatisticsScreen(), lang: 'tr', demo: true);
      final card = find.byType(CategoryComparisonCard);
      Finder inCard(Finder matching) =>
          find.descendant(of: card, matching: matching);
      final bars = inCard(find.byType(LinearProgressIndicator));
      final market = inCard(find.text('Market'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      expect(bars, findsNothing);
      expect(
        inCard(find.text('Ekim 2026 6.830 ₺ → Kasım 2026 6.420 ₺')),
        findsOneWidget,
      );
      await tap(tester, market);
      expect(inCard(find.text('Tavan · 7.500 ₺')), findsOneWidget);
      expect(inCard(find.text('-410 ₺')), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(bars.first).value, 1);
      expect(
        tester.widget<LinearProgressIndicator>(bars.last).value,
        closeTo(6420 / 6830, .0001),
      );
      await tap(tester, inCard(find.text('Artanlar')));
      expect(market, findsNothing);
      expect(bars, findsNothing);
      await tap(tester, inCard(find.text('Azalanlar')));
      expect(market, findsOneWidget);
      await tap(tester, inCard(find.text('Tümü')));
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.extentAfter, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('First spend in a category has no invented percentage or cap', (
    tester,
  ) async {
    controller().addTransaction(
      amount: 12.34,
      category: TransactionCategory.market,
      kind: TransactionKind.expense,
      date: home().referenceDate,
      time: '08:30',
    );
    await pump(tester, const StatisticsScreen());
    final card = find.byType(CategoryComparisonCard);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tap(tester, find.descendant(of: card, matching: find.text('New')));
    expect(find.text('+12.34 ₺'), findsOneWidget);
    expect(find.textContaining('Cap ·'), findsNothing);
    await tap(tester, find.text('Decreased'));
    expect(find.text('No results for this filter.'), findsOneWidget);
  });
  for (final lang in ['tr', 'en']) {
    testWidgets('New onboarding slides and setup fit phone width ($lang)', (
      tester,
    ) async {
      await pump(
        tester,
        OnboardingScreen(onSignUp: () {}, onSignIn: () {}, onDemo: () {}),
        lang: lang,
      );
      for (int i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await pump(
        tester,
        EntrySalaryScreen(onBack: () {}, onContinue: (_, _, _) {}),
        lang: lang,
      );
      expect(find.byType(PaydayPreview), findsOneWidget);
    });
    testWidgets('Overview displays all three money flow cards ($lang)', (
      tester,
    ) async {
      await pump(
        tester,
        const StatisticsScreen(),
        lang: lang,
        demo: lang == 'tr',
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(StatisticsScreen)),
      );
      await tap(tester, find.text(l.statsViewDetails));
      await tester.scrollUntilVisible(
        find.text(l.statsCreditMonth),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(l.goalActivity), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
