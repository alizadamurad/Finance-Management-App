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
    required this.totalSavings,
    required this.unreadNotificationCount,
    required this.nextSubscription,
    required List<SavingsGoalPreview> savingsGoals,
    required List<TransactionPreview> transactions,
  }) : savingsGoals = List.unmodifiable(savingsGoals),
       transactions = List.unmodifiable(transactions);

  static final prototype = HomePreviewData(
    firstName: 'Mert',
    referenceDate: DateTime(2026, 11, 27),
    dailyLimit: 850,
    todaySpent: 530,
    monthlyIncome: 64500,
    monthlyExpenses: 12090,
    monthlySubscriptions: 3027,
    monthlySalary: 58000,
    salaryDay: 1,
    salaryAutoRepeat: true,
    totalSavings: 807500,
    unreadNotificationCount: 2,
    nextSubscription: const SubscriptionPreview(
      name: 'Spotify',
      daysUntilRenewal: 2,
      amount: 99,
    ),
    savingsGoals: [
      SavingsGoalPreview(
        kind: SavingsGoalKind.car,
        icon: LucideIcons.car,
        color: Color(0xFF2563EB),
        saved: 245000,
        target: 850000,
      ),
      SavingsGoalPreview(
        kind: SavingsGoalKind.phone,
        icon: LucideIcons.smartphone,
        color: Color(0xFF6366F1),
        saved: 62500,
        target: 95000,
      ),
      SavingsGoalPreview(
        kind: SavingsGoalKind.land,
        icon: LucideIcons.mapPin,
        color: Color(0xFFD97706),
        saved: 180000,
        target: 600000,
      ),
      SavingsGoalPreview(
        kind: SavingsGoalKind.homeDownPayment,
        icon: LucideIcons.house,
        color: Color(0xFF059669),
        saved: 320000,
        target: 1200000,
      ),
    ],
    transactions: [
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
    ],
  );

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
  final double totalSavings;
  final int unreadNotificationCount;
  final SubscriptionPreview nextSubscription;
  final List<SavingsGoalPreview> savingsGoals;
  final List<TransactionPreview> transactions;
  List<TransactionPreview> get recentTransactions =>
      transactions.take(4).toList(growable: false);

  double get monthlyExpenseTotal => monthlyExpenses + monthlySubscriptions;
  double get monthlyBalance => monthlyIncome - monthlyExpenseTotal;
  double get dailyLimitRatio => dailyLimit <= 0 ? 0 : todaySpent / dailyLimit;
  double get remainingDailyAmount => dailyLimit - todaySpent;

  HomePreviewData copyWith({
    double? dailyLimit,
    double? todaySpent,
    double? monthlyIncome,
    double? monthlyExpenses,
    double? monthlySalary,
    int? salaryDay,
    bool? salaryAutoRepeat,
    List<TransactionPreview>? transactions,
  }) => HomePreviewData(
    firstName: firstName,
    referenceDate: referenceDate,
    dailyLimit: dailyLimit ?? this.dailyLimit,
    todaySpent: todaySpent ?? this.todaySpent,
    monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
    monthlySubscriptions: monthlySubscriptions,
    monthlySalary: monthlySalary ?? this.monthlySalary,
    salaryDay: salaryDay ?? this.salaryDay,
    salaryAutoRepeat: salaryAutoRepeat ?? this.salaryAutoRepeat,
    totalSavings: totalSavings,
    unreadNotificationCount: unreadNotificationCount,
    nextSubscription: nextSubscription,
    savingsGoals: savingsGoals,
    transactions: transactions ?? this.transactions,
  );
}

enum SavingsGoalKind { car, phone, land, homeDownPayment }

@immutable
class SavingsGoalPreview {
  const SavingsGoalPreview({
    required this.kind,
    required this.icon,
    required this.color,
    required this.saved,
    required this.target,
  });

  final SavingsGoalKind kind;
  final IconData icon;
  final Color color;
  final int saved;
  final int target;

  int get progressPercent =>
      target <= 0 ? 0 : ((saved / target) * 100).round().clamp(0, 100).toInt();
  double get progress =>
      target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();
}

@immutable
class SubscriptionPreview {
  const SubscriptionPreview({
    required this.name,
    required this.daysUntilRenewal,
    required this.amount,
  });

  final String name;
  final int daysUntilRenewal;
  final double amount;
}

enum TransactionPreviewTitle {
  kronotrop,
  migrosJet,
  dinner,
  istanbulkart,
  custom,
}

enum TransactionCategory {
  coffee,
  market,
  dining,
  transport,
  shopping,
  bills,
  other,
  salary,
  savings,
}

enum TransactionKind { expense, income }

extension TransactionCategoryIcon on TransactionCategory {
  IconData get icon => switch (this) {
    TransactionCategory.coffee => LucideIcons.coffee,
    TransactionCategory.market => LucideIcons.shoppingCart,
    TransactionCategory.dining => LucideIcons.utensils,
    TransactionCategory.transport => LucideIcons.car,
    TransactionCategory.shopping => LucideIcons.shoppingBag,
    TransactionCategory.bills => LucideIcons.receipt,
    TransactionCategory.other => LucideIcons.ellipsis,
    TransactionCategory.salary => LucideIcons.wallet,
    TransactionCategory.savings => LucideIcons.piggyBank,
  };
}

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
  });

  final TransactionPreviewTitle title;
  final TransactionCategory category;
  final double amount;
  final DateTime date;
  final String time;
  final TransactionKind kind;
  final String? customTitle;
  final String? note;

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
  );
}
