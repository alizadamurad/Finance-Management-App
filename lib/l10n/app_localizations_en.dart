// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeDateToday => 'Today';

  @override
  String get homeDateYesterday => 'Yesterday';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homePro => 'PRO';

  @override
  String get homeAiCoach => 'AI Coach';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeDailyLimitTitle => 'Daily Spending Limit';

  @override
  String get homeLimitNotSet => 'No limit set';

  @override
  String get homeSafeZone => 'Safe Zone';

  @override
  String get homeNearLimit => 'Near Limit';

  @override
  String get homeOverLimit => 'Limit Exceeded';

  @override
  String get homeRemainingSafeAmount => 'Safe Amount Left Today';

  @override
  String get homeDailyLimitExceeded => 'Daily Limit Exceeded';

  @override
  String get homeAdjust => 'Adjust';

  @override
  String homeDailyLimitSummary(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String homeSpentWithoutLimit(String spent) {
    return '$spent spent';
  }

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpense => 'Expense';

  @override
  String get homeRemainingBudget => 'Remaining Budget';

  @override
  String get homeSavingsGoals => 'My Savings Goals';

  @override
  String homeGoalsTotal(String amount, int count) {
    return 'Total $amount • $count goals';
  }

  @override
  String get homeGoalCar => 'Car';

  @override
  String get homeGoalPhone => 'Mobile Phone';

  @override
  String get homeGoalLand => 'Land';

  @override
  String get homeGoalHomeDownPayment => 'Home Down Payment';

  @override
  String get homeNew => '+ New';

  @override
  String get homeSeeAll => 'See All';

  @override
  String homeTargetAmount(String amount) {
    return 'Target: $amount';
  }

  @override
  String homeSubscriptionsTitle(String amount) {
    return 'Subscriptions • $amount/month';
  }

  @override
  String homeSubscriptionUpcoming(String name, int days, String amount) {
    return '$name • $days days left ($amount)';
  }

  @override
  String get homeManage => 'Manage';

  @override
  String get homeRecentTransactions => 'Recent Transactions';

  @override
  String get homeSeeAllTransactions => 'See All';

  @override
  String get homeTransactionDinner => 'Dinner';

  @override
  String get homeCategoryCoffee => 'Coffee';

  @override
  String get homeCategoryMarket => 'Groceries';

  @override
  String get homeCategoryDining => 'Dining';

  @override
  String get homeCategoryTransport => 'Transport';

  @override
  String homeTransactionDetails(String category, String date, String time) {
    return '$category · $date, $time';
  }

  @override
  String homeTransactionExpense(String amount) {
    return '−$amount';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navStats => 'Statistics';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeQuickAddTooltip => 'Add an expense';

  @override
  String get homePreviewOnlyMessage =>
      'This preview action will be connected in a later step.';
}
