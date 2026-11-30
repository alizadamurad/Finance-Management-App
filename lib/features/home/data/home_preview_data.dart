import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Prototype-only content. Replace with feature repositories after UI approval.
abstract final class HomePreviewData {
  static const userFirstName = 'Mert';
  static const referenceDate = '27 Kasım 2026';
  static const currencySymbol = '₺';
  static const dailyLimit = 850.0;
  static const monthlyIncome = 64500.0;
  static const monthlyExpenses = 12090.0;
  static const monthlySubscriptions = 3027.0;
  static const monthlyBalance =
      monthlyIncome - monthlyExpenses - monthlySubscriptions;
  static const totalSavings = 807500.0;
  static const activeSubscriptionCount = 6;
  static const nextSubscriptionName = 'Spotify';
  static const nextSubscriptionDays = 2;
  static const nextSubscriptionAmount = 99.0;
  static const unreadNotificationCount = 2;

  static const goals = <SavingsGoalPreview>[
    SavingsGoalPreview(
      title: 'Araba',
      icon: LucideIcons.car,
      iconColor: Color(0xFF2563EB),
      saved: 245000,
      target: 850000,
    ),
    SavingsGoalPreview(
      title: 'Cep Telefonu',
      icon: LucideIcons.smartphone,
      iconColor: Color(0xFF6366F1),
      saved: 62500,
      target: 95000,
    ),
    SavingsGoalPreview(
      title: 'Arsa',
      icon: LucideIcons.mapPin,
      iconColor: Color(0xFFD97706),
      saved: 180000,
      target: 600000,
    ),
    SavingsGoalPreview(
      title: 'Ev Peşinatı',
      icon: LucideIcons.house,
      iconColor: Color(0xFF059669),
      saved: 320000,
      target: 1200000,
    ),
  ];

  static const transactions = <TransactionPreview>[
    TransactionPreview(
      title: 'Kronotrop',
      categoryLabel: 'Kahve',
      categoryIcon: LucideIcons.coffee,
      categoryColor: Color(0xFF92400E),
      amount: 185,
      dateLabel: 'Bugün',
      timeLabel: '09:15',
    ),
    TransactionPreview(
      title: 'Migros Jet',
      categoryLabel: 'Market',
      categoryIcon: LucideIcons.shoppingCart,
      categoryColor: Color(0xFF059669),
      amount: 345,
      dateLabel: 'Bugün',
      timeLabel: '12:40',
    ),
    TransactionPreview(
      title: 'Akşam Yemeği',
      categoryLabel: 'Yeme-İçme',
      categoryIcon: LucideIcons.utensils,
      categoryColor: Color(0xFFD97706),
      amount: 590,
      dateLabel: 'Dün',
      timeLabel: '20:10',
    ),
    TransactionPreview(
      title: 'İstanbulkart',
      categoryLabel: 'Ulaşım',
      categoryIcon: LucideIcons.car,
      categoryColor: Color(0xFF2563EB),
      amount: 220,
      dateLabel: 'Dün',
      timeLabel: '08:30',
    ),
  ];
}

@immutable
class SavingsGoalPreview {
  const SavingsGoalPreview({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.saved,
    required this.target,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final int saved;
  final int target;

  int get progressPercent => ((saved / target) * 100).round();
  double get progress => (saved / target).clamp(0, 1).toDouble();
}

@immutable
class TransactionPreview {
  const TransactionPreview({
    required this.title,
    required this.categoryLabel,
    required this.categoryIcon,
    required this.categoryColor,
    required this.amount,
    required this.dateLabel,
    required this.timeLabel,
  });

  final String title;
  final String categoryLabel;
  final IconData categoryIcon;
  final Color categoryColor;
  final int amount;
  final String dateLabel;
  final String timeLabel;
}
