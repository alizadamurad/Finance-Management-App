import 'package:finmanage/core/formatting/money_value.dart';
import 'package:finmanage/features/debts/data/debt.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

@immutable
class HomePreviewData {
  HomePreviewData({
    required this.firstName,
    required this.referenceDate,
    required this.dailyLimit,
    required this.todaySpent,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.monthlySubscriptions,
    this.monthlySalary = 58000,
    this.salaryDay = 1,
    this.salaryAutoRepeat = true,
    this.dailyStreakBeforeToday = 6,
    this.bestDailyStreak = 12,
    this.isDemo = false,
    this.openingBalance = 0,
    this.accountBalance,
    this.catalog = TransactionCategory.values,
    List<Debt> debts = const [],
    required this.unreadNotificationCount,
    required List<SavingsGoalPreview> savingsGoals,
    required List<TransactionPreview> transactions,
  }) : debts = List.unmodifiable(debts),
       savingsGoals = List.unmodifiable(savingsGoals),
       transactions = List.unmodifiable(transactions);

  factory HomePreviewData.empty({
    required String firstName,
    double monthlySalary = 0,
    double openingBalance = 0,
    int salaryDay = 1,
    bool salaryAutoRepeat = true,
  }) => HomePreviewData(
    firstName: firstName,
    referenceDate: DateTime.now(),
    dailyLimit: 0,
    todaySpent: 0,
    monthlyIncome: 0,
    openingBalance: openingBalance,
    monthlyExpenses: 0,
    monthlySubscriptions: 0,
    monthlySalary: monthlySalary,
    salaryDay: salaryDay,
    salaryAutoRepeat: salaryAutoRepeat,
    dailyStreakBeforeToday: 0,
    bestDailyStreak: 0,

    unreadNotificationCount: 0,
    savingsGoals: const [],
    transactions: [
      if (openingBalance > 0)
        TransactionPreview(
          title: TransactionPreviewTitle.custom,
          category: TransactionCategory.opening,
          amount: openingBalance,
          kind: TransactionKind.income,
          date: DateTime.now(),
          time: '00:00',
        ),
    ],
  );

  static final prototype = HomePreviewData(
    firstName: 'Mert',
    referenceDate: DateTime(2026, 11, 27),
    dailyLimit: 850,
    todaySpent: 530,
    monthlyIncome: 64500,
    monthlyExpenses: 27420,
    monthlySubscriptions: 3027,
    monthlySalary: 58000,
    salaryDay: 1,
    salaryAutoRepeat: true,
    isDemo: true,
    openingBalance: 2650,
    debts: [
      Debt(
        id: 'd1',
        title: 'Garanti BBVA',
        total: 24000,
        paid: 15000,
        due: DateTime(2026, 12, 2),
      ),
      Debt(
        id: 'd2',
        title: 'Deniz',
        total: 6000,
        paid: 3000,
        due: DateTime(2026, 12, 12),
      ),
      Debt(
        id: 'd3',
        title: 'Ece',
        total: 4500,
        paid: 1200,
        due: DateTime(2026, 12, 7),
        receivable: true,
      ),
    ],
    unreadNotificationCount: 1,
    savingsGoals: [
      SavingsGoalPreview(
        id: 'g1',
        kind: SavingsGoalKind.car,
        icon: LucideIcons.car,
        color: Color(0xFF2563EB),
        saved: 245000,
        target: 850000,
      ),
      SavingsGoalPreview(
        id: 'g2',
        kind: SavingsGoalKind.phone,
        icon: LucideIcons.smartphone,
        color: Color(0xFF6366F1),
        saved: 62500,
        target: 95000,
      ),
      SavingsGoalPreview(
        id: 'g3',
        kind: SavingsGoalKind.land,
        icon: LucideIcons.mapPin,
        color: Color(0xFFD97706),
        saved: 180000,
        target: 600000,
      ),
      SavingsGoalPreview(
        id: 'g4',
        kind: SavingsGoalKind.homeDownPayment,
        icon: LucideIcons.house,
        color: Color(0xFF059669),
        saved: 320000,
        target: 1200000,
      ),
    ],
    transactions: _sampleMonth([
      TransactionPreview(
        title: TransactionPreviewTitle.kronotrop,
        category: TransactionCategory.coffee,
        amount: 185,
        date: DateTime(2026, 11, 27),
        time: '09:15',
        note: 'Flat white + kruvasan',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.migrosJet,
        category: TransactionCategory.market,
        amount: 345,
        date: DateTime(2026, 11, 27),
        time: '12:40',
        note: 'Öğle atıştırmalık ve meyve',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.dinner,
        category: TransactionCategory.dining,
        amount: 590,
        date: DateTime(2026, 11, 26),
        time: '20:10',
        note: 'Arkadaşlarla buluşma',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.istanbulkart,
        category: TransactionCategory.transport,
        amount: 220,
        date: DateTime(2026, 11, 26),
        time: '08:30',
        note: 'Aylık ulaşım yüklemesi',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Filtre Kahve',
        category: TransactionCategory.coffee,
        amount: 135,
        date: DateTime(2026, 11, 25),
        time: '14:20',
        note: 'Öğle arası kahvesi',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Kitap & Kırtasiye',
        category: TransactionCategory.shopping,
        amount: 480,
        date: DateTime(2026, 11, 24),
        time: '17:45',
        note: '2 kitap ve ajanda',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Macrocenter',
        category: TransactionCategory.market,
        amount: 1840,
        date: DateTime(2026, 11, 22),
        time: '18:20',
        note: 'Haftalık ev mutfak alışverişi',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Cumartesi Brunch',
        category: TransactionCategory.dining,
        amount: 1150,
        date: DateTime(2026, 11, 21),
        time: '11:30',
        note: 'Hafta sonu kahvaltı',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Elektrik Faturası',
        category: TransactionCategory.bills,
        amount: 790,
        date: DateTime(2026, 11, 19),
        time: '10:00',
        note: 'Otomatik ödeme talimatı',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Espresso Lab',
        category: TransactionCategory.coffee,
        amount: 165,
        date: DateTime(2026, 11, 18),
        time: '15:10',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Zara',
        category: TransactionCategory.shopping,
        amount: 2650,
        date: DateTime(2026, 11, 15),
        time: '16:15',
        note: 'Kışlık kazak ve atkı',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Freelance Tasarım',
        category: TransactionCategory.salary,
        amount: 6500,
        date: DateTime(2026, 11, 12),
        time: '14:00',
        kind: TransactionKind.income,
        note: 'Mobil arayüz danışmanlığı',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Haftalık Pazar',
        category: TransactionCategory.market,
        amount: 1420,
        date: DateTime(2026, 11, 10),
        time: '11:40',
        note: 'Sebze, meyve ve peynir',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Cuma Akşamı',
        category: TransactionCategory.dining,
        amount: 940,
        date: DateTime(2026, 11, 7),
        time: '21:15',
        note: 'Ekip yemeği',
      ),
      TransactionPreview(
        title: TransactionPreviewTitle.custom,
        customTitle: 'Doğalgaz',
        category: TransactionCategory.bills,
        amount: 1180,
        date: DateTime(2026, 11, 4),
        time: '09:50',
        note: 'Kasım faturası',
      ),
    ]),
  );

  static List<TransactionPreview> _sampleMonth(List<TransactionPreview> items) {
    void record(
      int day,
      TransactionCategory category,
      double amount, {
      String? id,
      String? title,
      bool credit = false,
    }) {
      items.add(
        TransactionPreview(
          title: TransactionPreviewTitle.custom,
          customTitle: title,
          category: category,
          amount: amount,
          date: DateTime(2026, 11, day),
          time: '12:00',
          sourceId: id,
          kind: credit ? TransactionKind.income : TransactionKind.expense,
        ),
      );
    }

    record(5, TransactionCategory.debt, 1500, id: 'd1', title: 'Garanti BBVA');
    record(
      8,
      TransactionCategory.debt,
      400,
      id: 'd3',
      title: 'Ece',
      credit: true,
    );
    record(9, TransactionCategory.savings, 4500, id: 'g1');
    record(12, TransactionCategory.savings, 1500, id: 'g2');
    const totals = {
      TransactionCategory.market: 6420,
      TransactionCategory.dining: 5180,
      TransactionCategory.shopping: 4390,
      TransactionCategory.bills: 4860,
      TransactionCategory.coffee: 3120,
      TransactionCategory.transport: 3450,
    };
    for (final entry in totals.entries) {
      final difference =
          entry.value -
          items
              .where((t) => t.category == entry.key)
              .fold<double>(0, (sum, t) => sum + t.amount);
      final count = entry.key == TransactionCategory.coffee ? 10 : 2;
      for (int i = 0; i < count; i++) {
        record(2 + 2 * i, entry.key, difference / count);
      }
    }
    return items..sort((a, b) => b.date.compareTo(a.date));
  }

  final String firstName;
  final DateTime referenceDate;
  final double dailyLimit;
  final double todaySpent;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double monthlySubscriptions;
  final double monthlySalary;
  final int salaryDay;
  final bool salaryAutoRepeat;
  final int dailyStreakBeforeToday;
  final int bestDailyStreak;
  final bool isDemo;
  final double openingBalance;
  final double? accountBalance;
  final List<TransactionCategory> catalog;
  final List<Debt> debts;
  List<Debt> debtList({bool receivable = false}) =>
      debts.where((d) => d.receivable == receivable).toList()
        ..sort((a, b) => a.due.compareTo(b.due));
  Iterable<SavingsGoalPreview> get activeGoals =>
      savingsGoals.where((g) => !g.completed);
  double get totalSavings =>
      moneyValue(savingsGoals.fold<double>(0, (sum, g) => sum + g.saved));
  bool inMonth(TransactionPreview tx) =>
      DateUtils.isSameMonth(tx.date, referenceDate);
  double _flow(TransactionCategory category, TransactionKind kind) =>
      moneyValue(
        transactions
            .where(
              (tx) => tx.category == category && tx.kind == kind && inMonth(tx),
            )
            .fold<double>(0, (sum, tx) => sum + tx.amount),
      );
  double get deposited =>
      _flow(TransactionCategory.savings, TransactionKind.expense);
  double get withdrawn =>
      _flow(TransactionCategory.savings, TransactionKind.income);
  double get repayments =>
      _flow(TransactionCategory.debt, TransactionKind.expense);
  double get collections =>
      _flow(TransactionCategory.debt, TransactionKind.income);
  double get extraIncome => accountBalance == null
      ? _flow(TransactionCategory.salary, TransactionKind.income)
      : moneyValue(
          monthlyIncome -
              _flow(TransactionCategory.salary, TransactionKind.income),
        );
  double get carryover => accountBalance != null
      ? moneyValue(
          accountBalance! -
              monthlyIncome +
              monthlyExpenseTotal -
              collections -
              withdrawn +
              deposited,
        )
      : moneyValue(
          openingBalance +
              transactions
                  .where(
                    (t) =>
                        !inMonth(t) &&
                        t.category != TransactionCategory.opening &&
                        t.date.isBefore(referenceDate),
                  )
                  .fold<double>(
                    0,
                    (sum, t) =>
                        sum +
                        (t.kind == TransactionKind.income
                            ? t.amount
                            : -t.amount),
                  ),
        );
  final int unreadNotificationCount;
  final List<SavingsGoalPreview> savingsGoals;
  final List<TransactionPreview> transactions;
  List<TransactionPreview> get recentTransactions =>
      transactions.take(4).toList(growable: false);

  double get monthlyExpenseTotal => moneyValue(
    monthlyExpenses +
        (accountBalance == null ? monthlySubscriptions : 0) +
        repayments,
  );
  // Persisted accounts already include every transfer, regardless of its month.
  double get monthlyBalance =>
      accountBalance ??
      moneyValue(
        carryover +
            monthlyIncome -
            monthlyExpenseTotal +
            collections +
            withdrawn -
            deposited,
      );
  double get dailyLimitRatio => dailyLimit <= 0 ? 0 : todaySpent / dailyLimit;
  double get remainingDailyAmount => dailyLimit - todaySpent;

  DateTime get weekStartDate {
    final today = DateUtils.dateOnly(referenceDate);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  List<double?> get weeklySpending => List.generate(7, (index) {
    final date = weekStartDate.add(Duration(days: index));
    final today = DateUtils.dateOnly(referenceDate);
    if (DateUtils.isSameDay(date, today)) return todaySpent;
    if (date.isAfter(today)) return null;
    return spendingOn(date);
  });

  double spendingOn(DateTime date) => moneyValue(
    transactions
        .where((t) => t.isExpense && DateUtils.isSameDay(date, t.date))
        .fold<double>(0, (sum, t) => sum + t.amount),
  );

  HomePreviewData copyWith({
    DateTime? referenceDate,
    String? firstName,
    double? dailyLimit,
    double? todaySpent,
    double? accountBalance,
    List<TransactionCategory>? catalog,
    double? monthlyIncome,
    double? monthlyExpenses,
    double? monthlySubscriptions,
    double? monthlySalary,
    int? salaryDay,
    bool? salaryAutoRepeat,
    int? dailyStreakBeforeToday,
    int? bestDailyStreak,
    List<Debt>? debts,
    int? unreadNotificationCount,
    List<SavingsGoalPreview>? savingsGoals,
    List<TransactionPreview>? transactions,
  }) => HomePreviewData(
    firstName: firstName ?? this.firstName,
    referenceDate: referenceDate ?? this.referenceDate,
    dailyLimit: dailyLimit ?? this.dailyLimit,
    todaySpent: todaySpent ?? this.todaySpent,
    monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
    monthlySubscriptions: monthlySubscriptions ?? this.monthlySubscriptions,
    monthlySalary: monthlySalary ?? this.monthlySalary,
    salaryDay: salaryDay ?? this.salaryDay,
    salaryAutoRepeat: salaryAutoRepeat ?? this.salaryAutoRepeat,
    dailyStreakBeforeToday:
        dailyStreakBeforeToday ?? this.dailyStreakBeforeToday,
    bestDailyStreak: bestDailyStreak ?? this.bestDailyStreak,
    debts: debts ?? this.debts,
    isDemo: isDemo,
    openingBalance: openingBalance,
    accountBalance: accountBalance ?? this.accountBalance,
    catalog: catalog ?? this.catalog,
    unreadNotificationCount:
        unreadNotificationCount ?? this.unreadNotificationCount,
    savingsGoals: savingsGoals ?? this.savingsGoals,
    transactions: transactions ?? this.transactions,
  );
}

enum SavingsGoalKind { car, phone, land, homeDownPayment }

@immutable
class SavingsGoalPreview {
  const SavingsGoalPreview({
    required this.id,
    required this.kind,
    required this.icon,
    required this.color,
    required this.saved,
    required this.target,
    this.customName,
    this.monthlyPace = 5000,
    bool completed = false,
  }) : completed = completed || saved >= target;
  final bool completed;

  final String id;
  final SavingsGoalKind kind;
  final IconData icon;
  final Color color;
  final double saved;
  final double target;
  final String? customName;
  final double monthlyPace;

  SavingsGoalPreview copyWith({
    double? saved,
    bool? completed,
    double? target,
    String? customName,
  }) => SavingsGoalPreview(
    id: id,
    kind: kind,
    icon: icon,
    color: color,
    saved: saved ?? this.saved,
    completed: completed ?? this.completed,
    target: target ?? this.target,
    customName: customName ?? this.customName,
    monthlyPace: monthlyPace,
  );

  int get progressPercent => target <= 0
      ? 0
      : ((saved / target) * 100).round().clamp(0, saved < target ? 99 : 100);
  double get progress =>
      target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();
}

enum TransactionPreviewTitle {
  kronotrop,
  migrosJet,
  dinner,
  istanbulkart,
  custom,
}

enum TransactionCategory {
  market('expense', 'market', LucideIcons.shoppingCart),
  dining('expense', 'dining', LucideIcons.utensils),
  coffee('expense', 'coffee', LucideIcons.coffee),
  transport('expense', 'transport', LucideIcons.bus),
  fuel('expense', 'fuel', LucideIcons.fuel),
  car('expense', 'car', LucideIcons.car),
  clothing('expense', 'clothing', LucideIcons.shirt),
  shopping('expense', 'shopping', LucideIcons.shoppingBag),
  technology('expense', 'technology', LucideIcons.laptop),
  rent('expense', 'rent', LucideIcons.house),
  bills('expense', 'bills', LucideIcons.receipt),
  phoneInternet('expense', 'phone_internet', LucideIcons.wifi),
  health('expense', 'health', LucideIcons.heartPulse),
  entertainment('expense', 'entertainment', LucideIcons.popcorn),
  sports('expense', 'sports', LucideIcons.dumbbell),
  gift('expense', 'gift', LucideIcons.gift),
  family('expense', 'family', LucideIcons.users),
  subscription('subscription', 'subscription', LucideIcons.repeat),
  other('expense', 'other', LucideIcons.ellipsis),
  salary('salary', 'salary', LucideIcons.wallet),
  bonus('income', 'bonus', LucideIcons.badgePlus),
  freelance('income', 'freelance', LucideIcons.briefcase),
  business('income', 'business', LucideIcons.store),
  investment('income', 'investment', LucideIcons.chartNoAxesCombined),
  rental('income', 'rental', LucideIcons.keyRound),
  incomeGift('income', 'gift', LucideIcons.gift),
  incomeOther('income', 'other', LucideIcons.circlePlus),
  savings('savings', 'savings', LucideIcons.piggyBank),
  debt('debt', 'debt', LucideIcons.receipt),
  opening('opening_balance', 'opening_balance', LucideIcons.wallet),
  adjustment(
    'balance_adjustment',
    'balance_adjustment',
    LucideIcons.slidersHorizontal,
  );

  const TransactionCategory(this.type, this.code, this.icon);
  final String type;
  final String code;
  final IconData icon;

  bool get income => type == 'salary' || type == 'income';
  bool get expense => type == 'expense' || type == 'subscription';

  static TransactionCategory fromCode(String type, String? code) =>
      values.firstWhere(
        (c) => c.type == type && c.code == (code ?? type),
        orElse: () => throw const FormatException('Unknown category'),
      );
}

enum TransactionKind { expense, income }

@immutable
class TransactionPreview {
  const TransactionPreview({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.time,
    this.kind = TransactionKind.expense,
    this.customTitle,
    this.note,
    this.sourceId,
    this.id,
  });

  final TransactionPreviewTitle title;
  final TransactionCategory category;
  final double amount;
  final DateTime date;
  final String time;
  final TransactionKind kind;
  final String? customTitle;
  final String? note;
  final String? sourceId;
  final String? id;
  double get signedAmount => kind == TransactionKind.expense ? -amount : amount;
  bool get linked =>
      category == TransactionCategory.savings ||
      category == TransactionCategory.debt ||
      category == TransactionCategory.opening ||
      category == TransactionCategory.adjustment;
  bool get isExpense => !linked && kind == TransactionKind.expense;

  TransactionPreview copyWith({
    double? amount,
    TransactionCategory? category,
    DateTime? date,
    String? time,
    TransactionKind? kind,
    String? customTitle,
    String? note,
    bool clearCustomTitle = false,
  }) => TransactionPreview(
    title: title,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    time: time ?? this.time,
    kind: kind ?? this.kind,
    customTitle: clearCustomTitle ? null : customTitle ?? this.customTitle,
    note: note ?? this.note,
    sourceId: sourceId,
    id: id,
  );
}
