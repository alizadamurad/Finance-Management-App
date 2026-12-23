import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @homeDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeDateToday;

  /// No description provided for @homeDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get homeDateYesterday;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homePro.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get homePro;

  /// No description provided for @homeAiCoach.
  ///
  /// In en, this message translates to:
  /// **'AI Coach'**
  String get homeAiCoach;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Limit Alert'**
  String get notificationsTestTitle;

  /// No description provided for @notificationsTestBody.
  ///
  /// In en, this message translates to:
  /// **'Preview the push notification banner'**
  String get notificationsTestBody;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get notificationsFilterLimit;

  /// No description provided for @notificationsFilterSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get notificationsFilterSubscription;

  /// No description provided for @notificationsFilterApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get notificationsFilterApp;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications in this category.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily spending limit reached'**
  String get notificationsLimitTitle;

  /// No description provided for @notificationsLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Your spending has exceeded today\'s limit.'**
  String get notificationsLimitBody;

  /// No description provided for @notificationsSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription renewal coming up'**
  String get notificationsSubscriptionTitle;

  /// No description provided for @notificationsSubscriptionBody.
  ///
  /// In en, this message translates to:
  /// **'Review your upcoming recurring payment.'**
  String get notificationsSubscriptionBody;

  /// No description provided for @notificationsAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Fino'**
  String get notificationsAppTitle;

  /// No description provided for @notificationsAppBody.
  ///
  /// In en, this message translates to:
  /// **'Your personal finance overview is ready.'**
  String get notificationsAppBody;

  /// No description provided for @notificationsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get notificationsJustNow;

  /// No description provided for @notificationsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsYesterday;

  /// No description provided for @notificationsReadAllToast.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get notificationsReadAllToast;

  /// No description provided for @homeDailyLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Spending Limit'**
  String get homeDailyLimitTitle;

  /// No description provided for @homeLimitNotSet.
  ///
  /// In en, this message translates to:
  /// **'No limit set'**
  String get homeLimitNotSet;

  /// No description provided for @homeSafeZone.
  ///
  /// In en, this message translates to:
  /// **'Safe Zone'**
  String get homeSafeZone;

  /// No description provided for @homeNearLimit.
  ///
  /// In en, this message translates to:
  /// **'Near Limit'**
  String get homeNearLimit;

  /// No description provided for @homeLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit Reached'**
  String get homeLimitReached;

  /// No description provided for @homeOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit Exceeded'**
  String get homeOverLimit;

  /// No description provided for @homeRemainingSafeAmount.
  ///
  /// In en, this message translates to:
  /// **'Safe Amount Left Today'**
  String get homeRemainingSafeAmount;

  /// No description provided for @homeDailyLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Daily Limit Exceeded'**
  String get homeDailyLimitExceeded;

  /// No description provided for @homeAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get homeAdjust;

  /// No description provided for @homeDailyLimitSummary.
  ///
  /// In en, this message translates to:
  /// **'{spent} / {limit}'**
  String homeDailyLimitSummary(String spent, String limit);

  /// No description provided for @homeSpentWithoutLimit.
  ///
  /// In en, this message translates to:
  /// **'{spent} spent'**
  String homeSpentWithoutLimit(String spent);

  /// No description provided for @homeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeIncome;

  /// No description provided for @homeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeExpense;

  /// No description provided for @homeSavingsGoals.
  ///
  /// In en, this message translates to:
  /// **'My Savings Goals'**
  String get homeSavingsGoals;

  /// No description provided for @homeGoalsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {amount} • {count} goals'**
  String homeGoalsTotal(String amount, int count);

  /// No description provided for @homeGoalCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get homeGoalCar;

  /// No description provided for @homeGoalPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone'**
  String get homeGoalPhone;

  /// No description provided for @homeGoalLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get homeGoalLand;

  /// No description provided for @homeGoalHomeDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Home Down Payment'**
  String get homeGoalHomeDownPayment;

  /// No description provided for @homeDailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String homeDailyStreak(int count);

  /// No description provided for @homeDailyStreakBroken.
  ///
  /// In en, this message translates to:
  /// **'Streak reset'**
  String get homeDailyStreakBroken;

  /// No description provided for @homeStreakContinues.
  ///
  /// In en, this message translates to:
  /// **'· Within limit today'**
  String get homeStreakContinues;

  /// No description provided for @homeStreakRestartTomorrow.
  ///
  /// In en, this message translates to:
  /// **'· Start again tomorrow'**
  String get homeStreakRestartTomorrow;

  /// No description provided for @homeStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get homeStatistics;

  /// No description provided for @homeTodayShort.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTodayShort;

  /// No description provided for @weekdayMondayShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMondayShort;

  /// No description provided for @weekdayTuesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTuesdayShort;

  /// No description provided for @weekdayWednesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWednesdayShort;

  /// No description provided for @weekdayThursdayShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThursdayShort;

  /// No description provided for @weekdayFridayShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFridayShort;

  /// No description provided for @weekdaySaturdayShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySaturdayShort;

  /// No description provided for @weekdaySundayShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySundayShort;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @statsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{month} · Financial clarity and discipline'**
  String statsSubtitle(String month);

  /// No description provided for @statsOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get statsOverviewTab;

  /// No description provided for @statsAiTab.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis'**
  String get statsAiTab;

  /// No description provided for @statsWrappedLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Wrapped is ready'**
  String get statsWrappedLabel;

  /// No description provided for @statsWrappedHeadline.
  ///
  /// In en, this message translates to:
  /// **'82/100 Financial Health Score — view your spending story'**
  String get statsWrappedHeadline;

  /// No description provided for @statsSafeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe-to-Spend'**
  String get statsSafeToSpend;

  /// No description provided for @statsNetSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get statsNetSafe;

  /// No description provided for @statsBudgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get statsBudgetExceeded;

  /// No description provided for @statsPerDaySuffix.
  ///
  /// In en, this message translates to:
  /// **'/day'**
  String get statsPerDaySuffix;

  /// No description provided for @statsCashBurn.
  ///
  /// In en, this message translates to:
  /// **'Spending pace'**
  String get statsCashBurn;

  /// No description provided for @statsControlledPace.
  ///
  /// In en, this message translates to:
  /// **'Controlled · {percent}% ahead'**
  String statsControlledPace(int percent);

  /// No description provided for @statsFastPace.
  ///
  /// In en, this message translates to:
  /// **'Spending fast · {percent}% ahead'**
  String statsFastPace(int percent);

  /// No description provided for @statsCalendarElapsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the month elapsed'**
  String statsCalendarElapsed(int percent);

  /// No description provided for @statsBudgetUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of budget spent'**
  String statsBudgetUsed(int percent);

  /// No description provided for @statsCalculationBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Calculation breakdown'**
  String get statsCalculationBreakdown;

  /// No description provided for @statsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get statsHide;

  /// No description provided for @statsViewDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get statsViewDetails;

  /// No description provided for @statsMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Total monthly income'**
  String get statsMonthlyIncome;

  /// No description provided for @statsCurrentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Current expenses'**
  String get statsCurrentExpenses;

  /// No description provided for @statsPlannedSavings.
  ///
  /// In en, this message translates to:
  /// **'Planned savings contributions'**
  String get statsPlannedSavings;

  /// No description provided for @statsNetAvailable.
  ///
  /// In en, this message translates to:
  /// **'Safe-to-Spend total'**
  String get statsNetAvailable;

  /// No description provided for @statsDailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day limit streak'**
  String statsDailyStreak(int count);

  /// No description provided for @statsStreakBroken.
  ///
  /// In en, this message translates to:
  /// **'Streak broken'**
  String get statsStreakBroken;

  /// No description provided for @statsZeroSpendDays.
  ///
  /// In en, this message translates to:
  /// **'Includes days with no expenses. Up to 30 days of recorded history.'**
  String get statsZeroSpendDays;

  /// No description provided for @statsBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best: {count} days'**
  String statsBestStreak(int count);

  /// No description provided for @statsNoSpend.
  ///
  /// In en, this message translates to:
  /// **'No spend'**
  String get statsNoSpend;

  /// No description provided for @statsWithinLimit.
  ///
  /// In en, this message translates to:
  /// **'Within limit'**
  String get statsWithinLimit;

  /// No description provided for @statsOverLimitShort.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get statsOverLimitShort;

  /// No description provided for @statsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statsWaiting;

  /// No description provided for @statsStreakCompliance.
  ///
  /// In en, this message translates to:
  /// **'At your current daily limit of {limit}, {days} of {total} days were within budget ({percent}%).'**
  String statsStreakCompliance(int total, int days, String limit, int percent);

  /// No description provided for @statsSavingsBalance.
  ///
  /// In en, this message translates to:
  /// **'Savings rate and spending balance'**
  String get statsSavingsBalance;

  /// No description provided for @statsAllocationHint.
  ///
  /// In en, this message translates to:
  /// **'How your income is split across fixed costs, spending, and savings.'**
  String get statsAllocationHint;

  /// No description provided for @statsAboveRule.
  ///
  /// In en, this message translates to:
  /// **'Above 50/30/20 rule'**
  String get statsAboveRule;

  /// No description provided for @statsBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced allocation'**
  String get statsBalanced;

  /// No description provided for @statsFixedLoad.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get statsFixedLoad;

  /// No description provided for @statsVariableExpenses.
  ///
  /// In en, this message translates to:
  /// **'Variable'**
  String get statsVariableExpenses;

  /// No description provided for @statsSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get statsSavings;

  /// No description provided for @statsWeeklyPeak.
  ///
  /// In en, this message translates to:
  /// **'Weekly spending rhythm'**
  String get statsWeeklyPeak;

  /// No description provided for @statsLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get statsLimitLabel;

  /// No description provided for @statsPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get statsPeak;

  /// No description provided for @statsDailySpendLabel.
  ///
  /// In en, this message translates to:
  /// **'spent'**
  String get statsDailySpendLabel;

  /// No description provided for @statsCategoryChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes by category'**
  String get statsCategoryChanges;

  /// No description provided for @statsCompareMonths.
  ///
  /// In en, this message translates to:
  /// **'{current} / {previous} · Tap for details'**
  String statsCompareMonths(String current, String previous);

  /// No description provided for @statsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statsFilterAll;

  /// No description provided for @statsFilterIncreasing.
  ///
  /// In en, this message translates to:
  /// **'Increased'**
  String get statsFilterIncreasing;

  /// No description provided for @statsFilterDecreasing.
  ///
  /// In en, this message translates to:
  /// **'Decreased'**
  String get statsFilterDecreasing;

  /// No description provided for @statsCategoryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statsCategoryNew;

  /// No description provided for @statsCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results for this filter.'**
  String get statsCategoryEmpty;

  /// No description provided for @statsCapLabel.
  ///
  /// In en, this message translates to:
  /// **'Cap · {amount}'**
  String statsCapLabel(String amount);

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings Accounts'**
  String get savingsTitle;

  /// No description provided for @savingsCreateGoal.
  ///
  /// In en, this message translates to:
  /// **'New Goal'**
  String get savingsCreateGoal;

  /// No description provided for @savingsTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Savings Balance'**
  String get savingsTotalBalance;

  /// No description provided for @savingsActiveGoals.
  ///
  /// In en, this message translates to:
  /// **'{count} active goal accounts'**
  String savingsActiveGoals(int count);

  /// No description provided for @savingsOverallTarget.
  ///
  /// In en, this message translates to:
  /// **'Overall target: {amount}'**
  String savingsOverallTarget(String amount);

  /// No description provided for @savingsNoGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a savings goal yet'**
  String get savingsNoGoalsTitle;

  /// No description provided for @savingsNoGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first account for a car, a trip, a home or another goal.'**
  String get savingsNoGoalsBody;

  /// No description provided for @savingsFirstGoal.
  ///
  /// In en, this message translates to:
  /// **'Create your first goal'**
  String get savingsFirstGoal;

  /// No description provided for @savingsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Goal'**
  String get savingsEditTitle;

  /// No description provided for @savingsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Savings Goal'**
  String get savingsNewTitle;

  /// No description provided for @savingsGoalName.
  ///
  /// In en, this message translates to:
  /// **'Goal Name'**
  String get savingsGoalName;

  /// No description provided for @savingsGoalNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Summer holiday'**
  String get savingsGoalNameHint;

  /// No description provided for @savingsTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount ({currency})'**
  String savingsTargetAmount(String currency);

  /// No description provided for @savingsStartingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting balance'**
  String get savingsStartingBalance;

  /// No description provided for @savingsCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Savings Account'**
  String get savingsCreateAccount;

  /// No description provided for @savingsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get savingsUpdate;

  /// No description provided for @savingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Savings Account'**
  String get savingsDeleteAccount;

  /// No description provided for @savingsGoalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Goal completed!'**
  String get savingsGoalCompleted;

  /// No description provided for @savingsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount} · about {months} months'**
  String savingsRemaining(String amount, int months);

  /// No description provided for @savingsAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Add funds'**
  String get savingsAddBudget;

  /// No description provided for @savingsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Savings Account'**
  String get savingsDeleteTitle;

  /// No description provided for @savingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\" and its {amount} balance?'**
  String savingsDeleteConfirm(String name, String amount);

  /// No description provided for @savingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get savingsCancel;

  /// No description provided for @savingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get savingsDelete;

  /// No description provided for @savingsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Savings account deleted'**
  String get savingsDeleted;

  /// No description provided for @savingsInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a valid target amount.'**
  String get savingsInvalidValues;

  /// No description provided for @savingsInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get savingsInvalidAmount;

  /// No description provided for @savingsTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add to savings'**
  String get savingsTransfer;

  /// No description provided for @savingsPresetHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get savingsPresetHome;

  /// No description provided for @savingsPresetTrip.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get savingsPresetTrip;

  /// No description provided for @savingsPresetEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get savingsPresetEmergency;

  /// No description provided for @savingsCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} savings goal created'**
  String savingsCreated(String name);

  /// No description provided for @savingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} savings goal updated'**
  String savingsUpdated(String name);

  /// No description provided for @savingsBudgetAdded.
  ///
  /// In en, this message translates to:
  /// **'{amount} added to {name}'**
  String savingsBudgetAdded(String name, String amount);

  /// No description provided for @homeNew.
  ///
  /// In en, this message translates to:
  /// **'+ New'**
  String get homeNew;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get homeSeeAll;

  /// No description provided for @homeTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target: {amount}'**
  String homeTargetAmount(String amount);

  /// No description provided for @homeSubscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions • {amount}/month'**
  String homeSubscriptionsTitle(String amount);

  /// No description provided for @homeSubscriptionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{name} • {days} days left ({amount})'**
  String homeSubscriptionUpcoming(String name, int days, String amount);

  /// No description provided for @homeManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get homeManage;

  /// No description provided for @homeRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get homeRecentTransactions;

  /// No description provided for @homeSeeAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get homeSeeAllTransactions;

  /// No description provided for @homeTransactionDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get homeTransactionDinner;

  /// No description provided for @homeCategoryCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get homeCategoryCoffee;

  /// No description provided for @homeCategoryMarket.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get homeCategoryMarket;

  /// No description provided for @homeCategoryDining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get homeCategoryDining;

  /// No description provided for @homeCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get homeCategoryTransport;

  /// No description provided for @homeTransactionDetails.
  ///
  /// In en, this message translates to:
  /// **'{category} · {date}, {time}'**
  String homeTransactionDetails(String category, String date, String time);

  /// No description provided for @homeTransactionExpense.
  ///
  /// In en, this message translates to:
  /// **'−{amount}'**
  String homeTransactionExpense(String amount);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStats;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @profilePersonalize.
  ///
  /// In en, this message translates to:
  /// **'Personalize your Finmanage experience'**
  String get profilePersonalize;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & theme'**
  String get profileAppearance;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get profileLanguage;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileRegionalPreferences.
  ///
  /// In en, this message translates to:
  /// **'Language & Currency'**
  String get profileRegionalPreferences;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get profileLanguageTurkish;

  /// No description provided for @profilePreferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Language and currency updated'**
  String get profilePreferencesSaved;

  /// No description provided for @profileCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get profileCurrency;

  /// No description provided for @profileCurrencyTry.
  ///
  /// In en, this message translates to:
  /// **'Turkish lira'**
  String get profileCurrencyTry;

  /// No description provided for @profileCurrencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get profileCurrencyUsd;

  /// No description provided for @profileCurrencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get profileCurrencyEur;

  /// No description provided for @profileCurrencyAzn.
  ///
  /// In en, this message translates to:
  /// **'Azerbaijani manat'**
  String get profileCurrencyAzn;

  /// No description provided for @profileCurrencyRub.
  ///
  /// In en, this message translates to:
  /// **'Russian ruble'**
  String get profileCurrencyRub;

  /// No description provided for @profileAmountPreview.
  ///
  /// In en, this message translates to:
  /// **'Amount preview'**
  String get profileAmountPreview;

  /// No description provided for @profileCurrencyConversionNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts aren’t converted.'**
  String get profileCurrencyConversionNote;

  /// No description provided for @profilePreferencesSave.
  ///
  /// In en, this message translates to:
  /// **'Save preferences'**
  String get profilePreferencesSave;

  /// No description provided for @themeEmerald.
  ///
  /// In en, this message translates to:
  /// **'Calm Emerald'**
  String get themeEmerald;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight Mode'**
  String get themeMidnight;

  /// No description provided for @themeWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm Minimalist'**
  String get themeWarm;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// No description provided for @profileFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get profileFree;

  /// No description provided for @profilePremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Forecasts & Unlimited AI Coach'**
  String get profilePremiumTitle;

  /// No description provided for @profilePremiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try 7 days free, cancel anytime.'**
  String get profilePremiumSubtitle;

  /// No description provided for @profilePremiumAction.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get profilePremiumAction;

  /// No description provided for @profileFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial Settings'**
  String get profileFinancial;

  /// No description provided for @profileSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary & Regular Income'**
  String get profileSalary;

  /// No description provided for @profileDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily Spending Limit'**
  String get profileDailyLimit;

  /// No description provided for @profileSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscriptions'**
  String get profileSubscriptions;

  /// No description provided for @profileSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings Accounts'**
  String get profileSavings;

  /// No description provided for @profileCoachTone.
  ///
  /// In en, this message translates to:
  /// **'AI Coach Personality'**
  String get profileCoachTone;

  /// No description provided for @profileToneSupportive.
  ///
  /// In en, this message translates to:
  /// **'Supportive'**
  String get profileToneSupportive;

  /// No description provided for @profileToneAnalytical.
  ///
  /// In en, this message translates to:
  /// **'Analytical'**
  String get profileToneAnalytical;

  /// No description provided for @profileToneStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict Saver'**
  String get profileToneStrict;

  /// No description provided for @profileNotificationsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Security'**
  String get profileNotificationsSecurity;

  /// No description provided for @profileLimitAlerts.
  ///
  /// In en, this message translates to:
  /// **'Limit Alerts'**
  String get profileLimitAlerts;

  /// No description provided for @profileLimitAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me at 75% and 100% of my daily limit'**
  String get profileLimitAlertsSubtitle;

  /// No description provided for @profileSubscriptionReminders.
  ///
  /// In en, this message translates to:
  /// **'Subscription Reminders'**
  String get profileSubscriptionReminders;

  /// No description provided for @profileSubscriptionRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me 2 days before renewal'**
  String get profileSubscriptionRemindersSubtitle;

  /// No description provided for @profileWeeklyAi.
  ///
  /// In en, this message translates to:
  /// **'Weekly AI Summary'**
  String get profileWeeklyAi;

  /// No description provided for @profileWeeklyAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A short finance recap every Sunday'**
  String get profileWeeklyAiSubtitle;

  /// No description provided for @profileFaceId.
  ///
  /// In en, this message translates to:
  /// **'Biometric lock'**
  String get profileFaceId;

  /// No description provided for @profileFaceIdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in this version'**
  String get profileFaceIdSubtitle;

  /// No description provided for @profileDataLegal.
  ///
  /// In en, this message translates to:
  /// **'Data & Legal'**
  String get profileDataLegal;

  /// No description provided for @profileExportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get profileExportData;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get profileTerms;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profilePrivacy;

  /// No description provided for @profileKvkk.
  ///
  /// In en, this message translates to:
  /// **'Personal Data Notice'**
  String get profileKvkk;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profileHelp;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @profileFooter.
  ///
  /// In en, this message translates to:
  /// **'Finmanage • Personal Finance Assistant'**
  String get profileFooter;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @entryWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A clear plan'**
  String get entryWelcomeTitle;

  /// No description provided for @entryWelcomeAccent.
  ///
  /// In en, this message translates to:
  /// **'for your money.'**
  String get entryWelcomeAccent;

  /// No description provided for @entryWelcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Plan your budget, track debt and explore spending habits with AI.'**
  String get entryWelcomeIntro;

  /// No description provided for @entrySamplePreview.
  ///
  /// In en, this message translates to:
  /// **'Sample preview'**
  String get entrySamplePreview;

  /// No description provided for @entryBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'What can you spend today?'**
  String get entryBudgetTitle;

  /// No description provided for @entryBudgetDetail.
  ///
  /// In en, this message translates to:
  /// **'Log expenses and see what’s left in your daily limit right away.'**
  String get entryBudgetDetail;

  /// No description provided for @entryBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left in today’s limit'**
  String get entryBudgetRemaining;

  /// No description provided for @entryBudgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent: {amount}'**
  String entryBudgetSpent(String amount);

  /// No description provided for @entryBudgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit: {amount}'**
  String entryBudgetLimit(String amount);

  /// No description provided for @entryBudgetToday.
  ///
  /// In en, this message translates to:
  /// **'Today’s transaction'**
  String get entryBudgetToday;

  /// No description provided for @entrySavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your next goal feel closer.'**
  String get entrySavingsTitle;

  /// No description provided for @entrySavingsDetail.
  ///
  /// In en, this message translates to:
  /// **'Set a target, record what you put aside, and see how much is left.'**
  String get entrySavingsDetail;

  /// No description provided for @entrySavingsGoal.
  ///
  /// In en, this message translates to:
  /// **'Savings goal'**
  String get entrySavingsGoal;

  /// No description provided for @entrySavingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get entrySavingsSaved;

  /// No description provided for @entrySavingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal: {amount}'**
  String entrySavingsTarget(String amount);

  /// No description provided for @entrySavingsLeft.
  ///
  /// In en, this message translates to:
  /// **'To go: {amount}'**
  String entrySavingsLeft(String amount);

  /// No description provided for @entrySubsTitle.
  ///
  /// In en, this message translates to:
  /// **'See the next payment coming.'**
  String get entrySubsTitle;

  /// No description provided for @entrySubsDetail.
  ///
  /// In en, this message translates to:
  /// **'Keep subscription prices and renewal dates together.'**
  String get entrySubsDetail;

  /// No description provided for @entrySubsRenewals.
  ///
  /// In en, this message translates to:
  /// **'Upcoming renewals'**
  String get entrySubsRenewals;

  /// No description provided for @entrySubsNextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get entrySubsNextPayment;

  /// No description provided for @entrySubsTwoDays.
  ///
  /// In en, this message translates to:
  /// **'In 2 days'**
  String get entrySubsTwoDays;

  /// No description provided for @entrySubsFourDays.
  ///
  /// In en, this message translates to:
  /// **'In 4 days'**
  String get entrySubsFourDays;

  /// No description provided for @entrySubsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly renewal'**
  String get entrySubsMonthly;

  /// No description provided for @entrySubsGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get entrySubsGym;

  /// No description provided for @entryExampleProgress.
  ///
  /// In en, this message translates to:
  /// **'Example {current} of {total}'**
  String entryExampleProgress(String current, String total);

  /// No description provided for @entryPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get entryPause;

  /// No description provided for @entryResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get entryResume;

  /// No description provided for @entryNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get entryNext;

  /// No description provided for @entryCreateFree.
  ///
  /// In en, this message translates to:
  /// **'Create a free account'**
  String get entryCreateFree;

  /// No description provided for @entryExploreWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Explore the demo without an account'**
  String get entryExploreWithoutAccount;

  /// No description provided for @entryHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get entryHaveAccount;

  /// No description provided for @entrySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get entrySignIn;

  /// No description provided for @entrySignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get entrySignUp;

  /// No description provided for @entrySignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get entrySignUpTitle;

  /// No description provided for @entrySignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get entrySignInTitle;

  /// No description provided for @entrySignUpIntro.
  ///
  /// In en, this message translates to:
  /// **'Set up your first budget and manage your money in one place.'**
  String get entrySignUpIntro;

  /// No description provided for @entrySignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off with your budget, goals, and subscriptions.'**
  String get entrySignInIntro;

  /// No description provided for @entryBenefitBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget tracking'**
  String get entryBenefitBudget;

  /// No description provided for @entryBenefitSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get entryBenefitSavings;

  /// No description provided for @entryBenefitSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get entryBenefitSubscriptions;

  /// No description provided for @entryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Deniz Yılmaz'**
  String get entryNameHint;

  /// No description provided for @entryEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get entryEmailHint;

  /// No description provided for @entryPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get entryPassword;

  /// No description provided for @entryPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get entryPasswordHint;

  /// No description provided for @entryPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get entryPasswordShow;

  /// No description provided for @entryPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get entryPasswordHide;

  /// No description provided for @entryPasswordLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get entryPasswordLength;

  /// No description provided for @entryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get entryNameRequired;

  /// No description provided for @entryEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get entryEmailInvalid;

  /// No description provided for @entryPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get entryPasswordRequired;

  /// No description provided for @entryForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get entryForgotPassword;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authResetTitle;

  /// No description provided for @authResetIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address you use for Finmanage.'**
  String get authResetIntro;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this address, you’ll receive a reset link. Open it on this device.'**
  String get authResetSent;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get authUpdatePassword;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your password was updated. Sign in with your new password.'**
  String get authPasswordUpdated;

  /// No description provided for @authSamePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you haven’t just used for this account.'**
  String get authSamePassword;

  /// No description provided for @authLinkExpired.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or has expired. Start again in Finmanage.'**
  String get authLinkExpired;

  /// No description provided for @authGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is currently unavailable.'**
  String get authGoogleUnavailable;

  /// No description provided for @authVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox and confirm your email address, then sign in here.'**
  String get authVerifyEmail;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Check your email address and password.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address before signing in.'**
  String get authEmailNotConfirmed;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a stronger password with at least 8 characters and no more than 72 bytes.'**
  String get authWeakPassword;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get authRateLimited;

  /// No description provided for @authEmailDeliveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t send a confirmation email to this address.'**
  String get authEmailDeliveryUnavailable;

  /// No description provided for @authRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Check your details and try again.'**
  String get authRequestRejected;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the sign-in service. Try again in a moment.'**
  String get authUnavailable;

  /// No description provided for @authOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authOperationFailed;

  /// No description provided for @authRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved session couldn’t be restored. You can sign in again.'**
  String get authRestoreFailed;

  /// No description provided for @authStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t access secure storage on this device. Restart the app and try again.'**
  String get authStorageUnavailable;

  /// No description provided for @entryOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get entryOr;

  /// No description provided for @entryGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get entryGoogleSignIn;

  /// No description provided for @entryNewHere.
  ///
  /// In en, this message translates to:
  /// **'New to Fino?'**
  String get entryNewHere;

  /// No description provided for @entryExploreDemo.
  ///
  /// In en, this message translates to:
  /// **'Explore the demo'**
  String get entryExploreDemo;

  /// No description provided for @entryExploreDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Look around with a sample budget.'**
  String get entryExploreDemoBody;

  /// No description provided for @entryDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get entryDemoMode;

  /// No description provided for @entryDemoData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get entryDemoData;

  /// No description provided for @entryDemoExit.
  ///
  /// In en, this message translates to:
  /// **'Exit demo'**
  String get entryDemoExit;

  /// No description provided for @entryBudgetSetup.
  ///
  /// In en, this message translates to:
  /// **'Budget setup'**
  String get entryBudgetSetup;

  /// No description provided for @entrySalaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your budget.'**
  String get entrySalaryTitle;

  /// No description provided for @entrySalaryIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your pay once. It will be added to your balance on the day you choose each month.'**
  String get entrySalaryIntro;

  /// No description provided for @entrySalaryNet.
  ///
  /// In en, this message translates to:
  /// **'Monthly take-home pay'**
  String get entrySalaryNet;

  /// No description provided for @entrySalaryHelp.
  ///
  /// In en, this message translates to:
  /// **'You can pause automatic pay in Profile.'**
  String get entrySalaryHelp;

  /// No description provided for @entrySalaryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount greater than zero.'**
  String get entrySalaryInvalid;

  /// No description provided for @entrySalaryContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get entrySalaryContinue;

  /// No description provided for @entryProfileRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get entryProfileRetry;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get profileNameHint;

  /// No description provided for @profileNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to 120 characters.'**
  String get profileNameInvalid;

  /// No description provided for @profileEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get profileEmailHint;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSave;

  /// No description provided for @profileEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile details updated'**
  String get profileEditSaved;

  /// No description provided for @profileActiveGoals.
  ///
  /// In en, this message translates to:
  /// **'{count} goals · {amount} saved'**
  String profileActiveGoals(int count, String amount);

  /// No description provided for @profileSalaryValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} · day {day} of each month'**
  String profileSalaryValue(String amount, int day);

  /// No description provided for @profileSubscriptionValue.
  ///
  /// In en, this message translates to:
  /// **'{count} active · {amount}/month'**
  String profileSubscriptionValue(int count, String amount);

  /// No description provided for @quickAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickAddExpense;

  /// No description provided for @quickAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get quickAddIncome;

  /// No description provided for @quickAddVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get quickAddVoice;

  /// No description provided for @quickAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get quickAddReceipt;

  /// No description provided for @quickAddToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get quickAddToday;

  /// No description provided for @quickAddYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get quickAddYesterday;

  /// No description provided for @quickAddTwoDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'2 days ago'**
  String get quickAddTwoDaysAgo;

  /// No description provided for @quickAddCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get quickAddCalendar;

  /// No description provided for @quickAddPastDateImpact.
  ///
  /// In en, this message translates to:
  /// **'Past entry · It won\'t affect today\'s limit, only the monthly budget.'**
  String get quickAddPastDateImpact;

  /// No description provided for @quickAddRemainingAfter.
  ///
  /// In en, this message translates to:
  /// **'Remaining limit after this entry: {amount}'**
  String quickAddRemainingAfter(String amount);

  /// No description provided for @quickAddOverLimit.
  ///
  /// In en, this message translates to:
  /// **'This entry will exceed your daily limit by {amount}.'**
  String quickAddOverLimit(String amount);

  /// No description provided for @quickAddNote.
  ///
  /// In en, this message translates to:
  /// **'Quick note (optional)'**
  String get quickAddNote;

  /// No description provided for @quickAddSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get quickAddSaveExpense;

  /// No description provided for @quickAddSaveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save Income'**
  String get quickAddSaveIncome;

  /// No description provided for @quickAddInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get quickAddInvalidAmount;

  /// No description provided for @quickAddExpenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get quickAddExpenseSaved;

  /// No description provided for @quickAddIncomeSaved.
  ///
  /// In en, this message translates to:
  /// **'Income saved'**
  String get quickAddIncomeSaved;

  /// No description provided for @quickAddCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get quickAddCategoryShopping;

  /// No description provided for @quickAddCategoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get quickAddCategoryBills;

  /// No description provided for @quickAddCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get quickAddCategoryOther;

  /// No description provided for @quickAddCategorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get quickAddCategorySalary;

  /// No description provided for @quickAddCategorySavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get quickAddCategorySavings;

  /// No description provided for @homeCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get homeCategoryOther;

  /// No description provided for @homeTransactionIncome.
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String homeTransactionIncome(String amount);

  /// No description provided for @dailyLimitThresholdNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get notified when spending reaches 75% and 100% of your limit.'**
  String get dailyLimitThresholdNotice;

  /// No description provided for @dailyLimitUpdated.
  ///
  /// In en, this message translates to:
  /// **'Daily limit updated to {amount}'**
  String dailyLimitUpdated(String amount);

  /// No description provided for @dailyLimitSave.
  ///
  /// In en, this message translates to:
  /// **'Update Limit'**
  String get dailyLimitSave;

  /// No description provided for @salarySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Salary & Regular Income'**
  String get salarySheetTitle;

  /// No description provided for @salaryAutoRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat automatically every month'**
  String get salaryAutoRepeat;

  /// No description provided for @salaryAutoRepeatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your income is added to your budget on payday.'**
  String get salaryAutoRepeatSubtitle;

  /// No description provided for @salaryAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get salaryAmountLabel;

  /// No description provided for @salaryDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Payday (1–31)'**
  String get salaryDayLabel;

  /// No description provided for @salarySavedToast.
  ///
  /// In en, this message translates to:
  /// **'Regular income updated'**
  String get salarySavedToast;

  /// No description provided for @salaryInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid salary and payday.'**
  String get salaryInvalidValues;

  /// No description provided for @transactionNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction note'**
  String get transactionNoteLabel;

  /// No description provided for @transactionNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note...'**
  String get transactionNoteHint;

  /// No description provided for @transactionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDateLabel;

  /// No description provided for @transactionCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionCategoryLabel;

  /// No description provided for @transactionSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get transactionSaveChanges;

  /// No description provided for @transactionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get transactionDelete;

  /// No description provided for @transactionEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get transactionEditSaved;

  /// No description provided for @transactionDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeletedToast;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @homeQuickAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add an expense'**
  String get homeQuickAddTooltip;

  /// No description provided for @homePreviewOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'This preview action will be connected in a later step.'**
  String get homePreviewOnlyMessage;

  /// No description provided for @transactionsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get transactionsExpenses;

  /// No description provided for @transactionsSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get transactionsSubscriptions;

  /// No description provided for @transactionsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get transactionsAdd;

  /// No description provided for @transactionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search expenses, categories or notes...'**
  String get transactionsSearchHint;

  /// No description provided for @transactionsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transactionsFilterAll;

  /// No description provided for @transactionsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions found.'**
  String get transactionsNoResults;

  /// No description provided for @transactionsMonthlyLoad.
  ///
  /// In en, this message translates to:
  /// **'Monthly Recurring Subscription Load'**
  String get transactionsMonthlyLoad;

  /// No description provided for @transactionsYearlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Yearly total'**
  String get transactionsYearlyTotal;

  /// No description provided for @transactionsPaused.
  ///
  /// In en, this message translates to:
  /// **'paused'**
  String get transactionsPaused;

  /// No description provided for @transactionsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get transactionsActive;

  /// No description provided for @transactionsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get transactionsPerMonth;

  /// No description provided for @subscriptionSheetAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Subscription'**
  String get subscriptionSheetAddTitle;

  /// No description provided for @subscriptionSheetName.
  ///
  /// In en, this message translates to:
  /// **'Subscription Name'**
  String get subscriptionSheetName;

  /// No description provided for @subscriptionSheetNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. YouTube Premium, Amazon Prime'**
  String get subscriptionSheetNameHint;

  /// No description provided for @subscriptionSheetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get subscriptionSheetAmount;

  /// No description provided for @subscriptionSheetRenewDay.
  ///
  /// In en, this message translates to:
  /// **'Renewal Day'**
  String get subscriptionSheetRenewDay;

  /// No description provided for @subscriptionRenewalDate.
  ///
  /// In en, this message translates to:
  /// **'Renewal date'**
  String get subscriptionRenewalDate;

  /// No description provided for @subscriptionConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get subscriptionConfirmDelete;

  /// No description provided for @subscriptionDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Delete this subscription? Past payments will stay in your history.'**
  String get subscriptionDeleteHint;

  /// No description provided for @subscriptionSheetCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing Period'**
  String get subscriptionSheetCycle;

  /// No description provided for @subscriptionSheetCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get subscriptionSheetCategory;

  /// No description provided for @subscriptionSheetSave.
  ///
  /// In en, this message translates to:
  /// **'Save Subscription'**
  String get subscriptionSheetSave;

  /// No description provided for @subscriptionSheetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get subscriptionSheetUpdate;

  /// No description provided for @subscriptionSheetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Subscription'**
  String get subscriptionSheetDelete;

  /// No description provided for @subscriptionSheetInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Enter a subscription name.'**
  String get subscriptionSheetInvalidName;

  /// No description provided for @subscriptionSheetInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount greater than zero.'**
  String get subscriptionSheetInvalidAmount;

  /// No description provided for @subscriptionSheetInvalidRenewDay.
  ///
  /// In en, this message translates to:
  /// **'Renewal day must be between 1 and 31.'**
  String get subscriptionSheetInvalidRenewDay;

  /// No description provided for @subscriptionAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Subscription added'**
  String get subscriptionAddedToast;

  /// No description provided for @subscriptionUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Subscription updated'**
  String get subscriptionUpdatedToast;

  /// No description provided for @subscriptionDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Subscription deleted'**
  String get subscriptionDeletedToast;

  /// No description provided for @subscriptionCycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get subscriptionCycleWeekly;

  /// No description provided for @subscriptionCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get subscriptionCycleMonthly;

  /// No description provided for @subscriptionCycleQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get subscriptionCycleQuarterly;

  /// No description provided for @subscriptionCycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get subscriptionCycleYearly;

  /// No description provided for @subscriptionCategoryDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital'**
  String get subscriptionCategoryDigital;

  /// No description provided for @subscriptionCategoryAi.
  ///
  /// In en, this message translates to:
  /// **'Cloud/AI'**
  String get subscriptionCategoryAi;

  /// No description provided for @subscriptionCategorySport.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get subscriptionCategorySport;

  /// No description provided for @subscriptionCategoryBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get subscriptionCategoryBill;

  /// No description provided for @subscriptionCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get subscriptionCategoryOther;

  /// No description provided for @subscriptionCycleUnitWeekly.
  ///
  /// In en, this message translates to:
  /// **'/week'**
  String get subscriptionCycleUnitWeekly;

  /// No description provided for @subscriptionCycleUnitMonthly.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get subscriptionCycleUnitMonthly;

  /// No description provided for @subscriptionCycleUnitQuarterly.
  ///
  /// In en, this message translates to:
  /// **'/3 mo'**
  String get subscriptionCycleUnitQuarterly;

  /// No description provided for @subscriptionCycleUnitYearly.
  ///
  /// In en, this message translates to:
  /// **'/year'**
  String get subscriptionCycleUnitYearly;

  /// No description provided for @subscriptionRenewalDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of month'**
  String subscriptionRenewalDay(int day);

  /// No description provided for @transactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions yet.'**
  String get transactionsEmpty;

  /// No description provided for @subscriptionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any subscriptions yet. Add your first subscription.'**
  String get subscriptionsEmpty;

  /// No description provided for @homeNoSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet'**
  String get homeNoSubscriptions;

  /// No description provided for @homeNoActiveSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No active subscriptions'**
  String get homeNoActiveSubscriptions;

  /// No description provided for @statsPeriodCurrent.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get statsPeriodCurrent;

  /// No description provided for @statsPeriodHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get statsPeriodHistory;

  /// No description provided for @statsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Past reports'**
  String get statsHistoryTitle;

  /// No description provided for @statsHistorySelect.
  ///
  /// In en, this message translates to:
  /// **'Select a month to open its full report.'**
  String get statsHistorySelect;

  /// No description provided for @statsHistoryFreeRule.
  ///
  /// In en, this message translates to:
  /// **'The previous month is free. Older reports are included with Premium.'**
  String get statsHistoryFreeRule;

  /// No description provided for @statsHistoryAiRule.
  ///
  /// In en, this message translates to:
  /// **'Past AI reports are available with Premium.'**
  String get statsHistoryAiRule;

  /// No description provided for @statsHistoryOpen.
  ///
  /// In en, this message translates to:
  /// **'View report'**
  String get statsHistoryOpen;

  /// No description provided for @statsHistoryLocked.
  ///
  /// In en, this message translates to:
  /// **'Available with Premium'**
  String get statsHistoryLocked;

  /// No description provided for @statsHistoryViewing.
  ///
  /// In en, this message translates to:
  /// **'Viewing a past report'**
  String get statsHistoryViewing;

  /// No description provided for @statsHistoryChange.
  ///
  /// In en, this message translates to:
  /// **'Change month'**
  String get statsHistoryChange;

  /// No description provided for @statsHistoryNet.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get statsHistoryNet;

  /// No description provided for @statsHistoryWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly spending'**
  String get statsHistoryWeekly;

  /// No description provided for @statsHistorySample.
  ///
  /// In en, this message translates to:
  /// **'Sample archive'**
  String get statsHistorySample;

  /// No description provided for @statsPremiumBrand.
  ///
  /// In en, this message translates to:
  /// **'Fino Premium'**
  String get statsPremiumBrand;

  /// No description provided for @statsPremiumExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore Premium'**
  String get statsPremiumExplore;

  /// No description provided for @statsPremiumTry.
  ///
  /// In en, this message translates to:
  /// **'Try Premium mode in the demo'**
  String get statsPremiumTry;

  /// No description provided for @statsPremiumEnd.
  ///
  /// In en, this message translates to:
  /// **'Return to free demo mode'**
  String get statsPremiumEnd;

  /// No description provided for @statsPremiumDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo access for this session. No payment is taken.'**
  String get statsPremiumDemo;

  /// No description provided for @statsPremiumAiBody.
  ///
  /// In en, this message translates to:
  /// **'Open the full AI report with comparisons, subscription reviews, and suggestions based on spending records.'**
  String get statsPremiumAiBody;

  /// No description provided for @statsAiBrand.
  ///
  /// In en, this message translates to:
  /// **'Fino AI Analysis'**
  String get statsAiBrand;

  /// No description provided for @statsAiSample.
  ///
  /// In en, this message translates to:
  /// **'Sample analysis'**
  String get statsAiSample;

  /// No description provided for @statsAiSamplePreview.
  ///
  /// In en, this message translates to:
  /// **'Sample preview'**
  String get statsAiSamplePreview;

  /// No description provided for @statsAiPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Understand where your money goes.'**
  String get statsAiPreviewTitle;

  /// No description provided for @statsAiPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Understand your spending habits and see what you could try next.'**
  String get statsAiPreviewBody;

  /// No description provided for @statsAiSampleComparison.
  ///
  /// In en, this message translates to:
  /// **'Sample comparison'**
  String get statsAiSampleComparison;

  /// No description provided for @statsAiPreviewGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries versus similar budgets'**
  String get statsAiPreviewGroceries;

  /// No description provided for @statsAiSampleGroup.
  ///
  /// In en, this message translates to:
  /// **'Sample group average'**
  String get statsAiSampleGroup;

  /// No description provided for @statsAiSampleResult.
  ///
  /// In en, this message translates to:
  /// **'Sample analysis result'**
  String get statsAiSampleResult;

  /// No description provided for @statsAiPremiumLocked.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis is included with Premium'**
  String get statsAiPremiumLocked;

  /// No description provided for @statsAiPremiumUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock comparisons and suggestions based on your spending.'**
  String get statsAiPremiumUnlock;

  /// No description provided for @statsAiSubscriptionPreview.
  ///
  /// In en, this message translates to:
  /// **'Subscription insights'**
  String get statsAiSubscriptionPreview;

  /// No description provided for @statsAiSubscriptionPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Review subscriptions based on how often you use them.'**
  String get statsAiSubscriptionPreviewBody;

  /// No description provided for @statsAiHabitPreview.
  ///
  /// In en, this message translates to:
  /// **'Spending habits'**
  String get statsAiHabitPreview;

  /// No description provided for @statsAiHabitPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Spot recurring patterns that affect your budget.'**
  String get statsAiHabitPreviewBody;

  /// No description provided for @statsAiHeroDining.
  ///
  /// In en, this message translates to:
  /// **'Dining takes a bigger share of your budget.'**
  String get statsAiHeroDining;

  /// No description provided for @statsAiHeroMarket.
  ///
  /// In en, this message translates to:
  /// **'Groceries take a bigger share of your budget.'**
  String get statsAiHeroMarket;

  /// No description provided for @statsAiHeroGeneric.
  ///
  /// In en, this message translates to:
  /// **'Make sense of what drives your budget.'**
  String get statsAiHeroGeneric;

  /// No description provided for @statsAiHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Compare your spending share with an illustrative peer group and review subscriptions based on use.'**
  String get statsAiHeroBody;

  /// No description provided for @statsAiCrossMarket.
  ///
  /// In en, this message translates to:
  /// **'Sample cross-market comparison'**
  String get statsAiCrossMarket;

  /// No description provided for @statsAiCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you compare with similar budgets?'**
  String get statsAiCompareTitle;

  /// No description provided for @statsAiDining.
  ///
  /// In en, this message translates to:
  /// **'Dining out'**
  String get statsAiDining;

  /// No description provided for @statsAiIncomeShare.
  ///
  /// In en, this message translates to:
  /// **'Share of your income'**
  String get statsAiIncomeShare;

  /// No description provided for @statsAiDemoAverage.
  ///
  /// In en, this message translates to:
  /// **'Sample average'**
  String get statsAiDemoAverage;

  /// No description provided for @statsAiYourShare.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get statsAiYourShare;

  /// No description provided for @statsAiBand.
  ///
  /// In en, this message translates to:
  /// **'Sample band {low}–{high}'**
  String statsAiBand(String low, String high);

  /// No description provided for @statsAiNoIncome.
  ///
  /// In en, this message translates to:
  /// **'An income record is needed for this comparison.'**
  String get statsAiNoIncome;

  /// No description provided for @statsAiBenchmarkHigher.
  ///
  /// In en, this message translates to:
  /// **'Your share is {points} percentage points above the sample average.'**
  String statsAiBenchmarkHigher(String points);

  /// No description provided for @statsAiBenchmarkLower.
  ///
  /// In en, this message translates to:
  /// **'Your share is {points} percentage points below the sample average.'**
  String statsAiBenchmarkLower(String points);

  /// No description provided for @statsAiBenchmarkEqual.
  ///
  /// In en, this message translates to:
  /// **'Your share matches the sample average.'**
  String get statsAiBenchmarkEqual;

  /// No description provided for @statsAiAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Fino suggests'**
  String get statsAiAdviceTitle;

  /// No description provided for @statsAiAdviceNoIncome.
  ///
  /// In en, this message translates to:
  /// **'Once you add income, you can compare each category as a share of your budget.'**
  String get statsAiAdviceNoIncome;

  /// No description provided for @statsAiAdviceMarket.
  ///
  /// In en, this message translates to:
  /// **'Separate stock-up trips first. If one large basket drove the higher share, compare next month before changing your regular shop.'**
  String get statsAiAdviceMarket;

  /// No description provided for @statsAiAdviceDining.
  ///
  /// In en, this message translates to:
  /// **'Try swapping one of the more expensive restaurant visits for a meal at home. Set special occasions aside and compare the next matching period.'**
  String get statsAiAdviceDining;

  /// No description provided for @statsAiAdviceBelow.
  ///
  /// In en, this message translates to:
  /// **'Check for missing entries, then judge the lower share against your own budget.'**
  String get statsAiAdviceBelow;

  /// No description provided for @statsAiAdviceInBand.
  ///
  /// In en, this message translates to:
  /// **'Your share is within the sample band. Compare similar purchases before changing a routine.'**
  String get statsAiAdviceInBand;

  /// No description provided for @statsAiBenchmarkDetails.
  ///
  /// In en, this message translates to:
  /// **'What is this comparison based on?'**
  String get statsAiBenchmarkDetails;

  /// No description provided for @statsAiBenchmarkMethod.
  ///
  /// In en, this message translates to:
  /// **'Category spending through {date} is divided by monthly income. The comparison range and average are synthetic.'**
  String statsAiBenchmarkMethod(String date);

  /// No description provided for @statsAiSubscriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Subscription review'**
  String get statsAiSubscriptionLabel;

  /// No description provided for @statsAiSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it worth the renewal?'**
  String get statsAiSubscriptionTitle;

  /// No description provided for @statsAiSubscriptionPick.
  ///
  /// In en, this message translates to:
  /// **'Subscription to review'**
  String get statsAiSubscriptionPick;

  /// No description provided for @statsAiSubscriptionUsage.
  ///
  /// In en, this message translates to:
  /// **'How often did you use {name} during this report period?'**
  String statsAiSubscriptionUsage(String name);

  /// No description provided for @statsAiUsageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get statsAiUsageUnknown;

  /// No description provided for @statsAiUsageOften.
  ///
  /// In en, this message translates to:
  /// **'Regularly'**
  String get statsAiUsageOften;

  /// No description provided for @statsAiUsageNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get statsAiUsageNever;

  /// No description provided for @statsAiSubscriptionNone.
  ///
  /// In en, this message translates to:
  /// **'There are no active subscriptions to review.'**
  String get statsAiSubscriptionNone;

  /// No description provided for @statsAiSubscriptionInitial.
  ///
  /// In en, this message translates to:
  /// **'Initial review'**
  String get statsAiSubscriptionInitial;

  /// No description provided for @statsAiSubscriptionPlans.
  ///
  /// In en, this message translates to:
  /// **'Compare plans'**
  String get statsAiSubscriptionPlans;

  /// No description provided for @statsAiSubscriptionRenewal.
  ///
  /// In en, this message translates to:
  /// **'Review before renewal'**
  String get statsAiSubscriptionRenewal;

  /// No description provided for @statsAiSubscriptionShare.
  ///
  /// In en, this message translates to:
  /// **'This membership accounts for approximately {share} of your active subscription costs. Pick how often you used it to get a more relevant suggestion.'**
  String statsAiSubscriptionShare(String share);

  /// No description provided for @statsAiSubscriptionRegular.
  ///
  /// In en, this message translates to:
  /// **'Compare your plan with a cheaper option that covers the features you use.'**
  String get statsAiSubscriptionRegular;

  /// No description provided for @statsAiSubscriptionUnused.
  ///
  /// In en, this message translates to:
  /// **'Check renewal and cancellation terms. Keeping this membership for another year at the same rate would cost about {amount}.'**
  String statsAiSubscriptionUnused(String amount);

  /// No description provided for @statsAiHabitLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit signal'**
  String get statsAiHabitLabel;

  /// No description provided for @statsAiHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekend spending concentration'**
  String get statsAiHabitTitle;

  /// No description provided for @statsAiHabitSummary.
  ///
  /// In en, this message translates to:
  /// **'Weekends account for {share} of spending excluding bills, based on purchases across {days} weekend days.'**
  String statsAiHabitSummary(String share, String days);

  /// No description provided for @statsAiHabitEvidence.
  ///
  /// In en, this message translates to:
  /// **'See example transactions'**
  String get statsAiHabitEvidence;

  /// No description provided for @statsAiHabitTry.
  ///
  /// In en, this message translates to:
  /// **'One weekend experiment'**
  String get statsAiHabitTry;

  /// No description provided for @statsAiHabitAction.
  ///
  /// In en, this message translates to:
  /// **'Before next weekend, plan shopping and outings separately. Note whether your largest purchase was planned in advance.'**
  String get statsAiHabitAction;

  /// No description provided for @statsAiContext.
  ///
  /// In en, this message translates to:
  /// **'Spending context'**
  String get statsAiContext;

  /// No description provided for @statsAiLargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Did one purchase shape the month?'**
  String get statsAiLargeTitle;

  /// No description provided for @statsAiLargeSummary.
  ///
  /// In en, this message translates to:
  /// **'{title} represents {share} of spending excluding bills.'**
  String statsAiLargeSummary(String title, String share);

  /// No description provided for @statsAiRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded expenses'**
  String get statsAiRecorded;

  /// No description provided for @statsAiWithoutPurchase.
  ///
  /// In en, this message translates to:
  /// **'Without this purchase'**
  String get statsAiWithoutPurchase;

  /// No description provided for @statsAiNextReport.
  ///
  /// In en, this message translates to:
  /// **'For your next report'**
  String get statsAiNextReport;

  /// No description provided for @statsAiLargeAdvice.
  ///
  /// In en, this message translates to:
  /// **'If this was a one-off, add a note so you can account for it when comparing usual spending.'**
  String get statsAiLargeAdvice;

  /// No description provided for @statsAiAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask Fino'**
  String get statsAiAsk;

  /// No description provided for @statsAiAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Look a little closer'**
  String get statsAiAskTitle;

  /// No description provided for @statsAiAskBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a question. The answer reflects the report and your subscription usage choice.'**
  String get statsAiAskBody;

  /// No description provided for @statsAiQuestionSmall.
  ///
  /// In en, this message translates to:
  /// **'Are small purchases adding up?'**
  String get statsAiQuestionSmall;

  /// No description provided for @statsAiQuestionRoutine.
  ///
  /// In en, this message translates to:
  /// **'Should I budget for this next month?'**
  String get statsAiQuestionRoutine;

  /// No description provided for @statsAiQuestionPriority.
  ///
  /// In en, this message translates to:
  /// **'What should I try first?'**
  String get statsAiQuestionPriority;

  /// No description provided for @statsAiAnswerSmall.
  ///
  /// In en, this message translates to:
  /// **'Coffee came to {total} across {count} purchases. If you replace one typical purchase, the {average} average gives you a starting point.'**
  String statsAiAnswerSmall(String total, String count, String average);

  /// No description provided for @statsAiAnswerSmallMissing.
  ///
  /// In en, this message translates to:
  /// **'There aren’t enough coffee records to identify a pattern. Log similar purchases under the same category.'**
  String get statsAiAnswerSmallMissing;

  /// No description provided for @statsAiAnswerRoutine.
  ///
  /// In en, this message translates to:
  /// **'{title} alone accounts for {amount}. Plan for it next month if it recurs. If it was a one-off, compare your usual spending excluding this purchase.'**
  String statsAiAnswerRoutine(String title, String amount);

  /// No description provided for @statsAiAnswerRoutineMissing.
  ///
  /// In en, this message translates to:
  /// **'No single purchase stands out. Separate recurring bills, then compare flexible spending across completed months.'**
  String get statsAiAnswerRoutineMissing;

  /// No description provided for @statsAiAnswerPriority.
  ///
  /// In en, this message translates to:
  /// **'Start by reviewing the renewal of {name}. You indicated you haven’t used it during the report period.'**
  String statsAiAnswerPriority(String name);

  /// No description provided for @statsAiAnswerPriorityDefault.
  ///
  /// In en, this message translates to:
  /// **'Pick one recurring expense and note how often you use it before the next renewal.'**
  String get statsAiAnswerPriorityDefault;

  /// No description provided for @statsAiDataNote.
  ///
  /// In en, this message translates to:
  /// **'Sample comparisons and suggestions based on the report’s records.'**
  String get statsAiDataNote;

  /// No description provided for @entryDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'How much is left to pay?'**
  String get entryDebtTitle;

  /// No description provided for @entryDebtDetail.
  ///
  /// In en, this message translates to:
  /// **'Track your progress and see what’s due next.'**
  String get entryDebtDetail;

  /// No description provided for @entryStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Which day cost you most?'**
  String get entryStatsTitle;

  /// No description provided for @entryStatsDetail.
  ///
  /// In en, this message translates to:
  /// **'Find your weekly peak and compare categories month to month.'**
  String get entryStatsDetail;

  /// No description provided for @entryWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly spending'**
  String get entryWeek;

  /// No description provided for @entryAiTitle.
  ///
  /// In en, this message translates to:
  /// **'See what drives your spending.'**
  String get entryAiTitle;

  /// No description provided for @entryAiDetail.
  ///
  /// In en, this message translates to:
  /// **'Compare similar budgets and explore small changes that add up.'**
  String get entryAiDetail;

  /// No description provided for @entryAiSample.
  ///
  /// In en, this message translates to:
  /// **'AI analysis · Premium'**
  String get entryAiSample;

  /// No description provided for @entryDining.
  ///
  /// In en, this message translates to:
  /// **'Dining out'**
  String get entryDining;

  /// No description provided for @entryCompare.
  ///
  /// In en, this message translates to:
  /// **'Similar budgets'**
  String get entryCompare;

  /// No description provided for @entryDiningSample.
  ///
  /// In en, this message translates to:
  /// **'Dining out takes 8% of your income. The sample group averages 5%.'**
  String get entryDiningSample;

  /// No description provided for @entryMeal.
  ///
  /// In en, this message translates to:
  /// **'Try one extra meal at home each week.'**
  String get entryMeal;

  /// No description provided for @firstPay.
  ///
  /// In en, this message translates to:
  /// **'First automatic payday'**
  String get firstPay;

  /// No description provided for @nextPay.
  ///
  /// In en, this message translates to:
  /// **'Next payday'**
  String get nextPay;

  /// No description provided for @payDay.
  ///
  /// In en, this message translates to:
  /// **'Payday'**
  String get payDay;

  /// No description provided for @payDayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String payDayNumber(int day);

  /// No description provided for @payRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeats monthly'**
  String get payRepeat;

  /// No description provided for @payPaused.
  ///
  /// In en, this message translates to:
  /// **'Automatic pay paused'**
  String get payPaused;

  /// No description provided for @openingAmount.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get openingAmount;

  /// No description provided for @openingOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get openingOptional;

  /// No description provided for @openingHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the money you have available today. It won’t count as income this month.'**
  String get openingHint;

  /// No description provided for @openingTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingTitle;

  /// No description provided for @openingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid balance.'**
  String get openingInvalid;

  /// No description provided for @financeCategoryFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get financeCategoryFuel;

  /// No description provided for @financeCategoryCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get financeCategoryCar;

  /// No description provided for @financeCategoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get financeCategoryClothing;

  /// No description provided for @financeCategoryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get financeCategoryTechnology;

  /// No description provided for @financeCategoryRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get financeCategoryRent;

  /// No description provided for @financeCategoryPhoneInternet.
  ///
  /// In en, this message translates to:
  /// **'Phone & internet'**
  String get financeCategoryPhoneInternet;

  /// No description provided for @financeCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get financeCategoryHealth;

  /// No description provided for @financeCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get financeCategoryEntertainment;

  /// No description provided for @financeCategorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get financeCategorySports;

  /// No description provided for @financeCategoryGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get financeCategoryGift;

  /// No description provided for @financeCategoryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get financeCategoryFamily;

  /// No description provided for @financeCategorySubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get financeCategorySubscription;

  /// No description provided for @financeCategoryBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get financeCategoryBonus;

  /// No description provided for @financeCategoryFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get financeCategoryFreelance;

  /// No description provided for @financeCategoryBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get financeCategoryBusiness;

  /// No description provided for @financeCategoryInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get financeCategoryInvestment;

  /// No description provided for @financeCategoryRental.
  ///
  /// In en, this message translates to:
  /// **'Rental'**
  String get financeCategoryRental;

  /// No description provided for @financeCategoryIncomeGift.
  ///
  /// In en, this message translates to:
  /// **'Gift received'**
  String get financeCategoryIncomeGift;

  /// No description provided for @financeCategoryIncomeOther.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get financeCategoryIncomeOther;

  /// No description provided for @financeCategoryAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get financeCategoryAdjustment;

  /// No description provided for @financeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load account details. Please try again.'**
  String get financeLoadFailed;

  /// No description provided for @homeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your account'**
  String get homeLoading;

  /// No description provided for @homeRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t refresh. Your previous data is still shown.'**
  String get homeRefreshFailed;

  /// No description provided for @quickAddUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Saving not confirmed'**
  String get quickAddUnconfirmed;

  /// No description provided for @quickAddRetryHint.
  ///
  /// In en, this message translates to:
  /// **'Try again to confirm this transaction without adding it twice. Check your history before starting a new one.'**
  String get quickAddRetryHint;

  /// No description provided for @quickAddStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start a separate transaction'**
  String get quickAddStartNew;

  /// No description provided for @financeWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the change. Check your connection and try again.'**
  String get financeWriteFailed;

  /// No description provided for @financeAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get financeAdjust;

  /// No description provided for @financeTarget.
  ///
  /// In en, this message translates to:
  /// **'Actual balance'**
  String get financeTarget;

  /// No description provided for @financeAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Only the difference will be recorded. This won’t count as income or spending.'**
  String get financeAdjustHint;

  /// No description provided for @financeLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load older transactions'**
  String get financeLoadMore;

  /// No description provided for @financeSaved.
  ///
  /// In en, this message translates to:
  /// **'Balance updated'**
  String get financeSaved;

  /// No description provided for @financeAdjustSame.
  ///
  /// In en, this message translates to:
  /// **'Enter a different balance.'**
  String get financeAdjustSame;

  /// No description provided for @financeAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get financeAmount;

  /// No description provided for @balanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceTitle;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get availableBalance;

  /// No description provided for @extraIncome.
  ///
  /// In en, this message translates to:
  /// **'Extra income'**
  String get extraIncome;

  /// No description provided for @incomeName.
  ///
  /// In en, this message translates to:
  /// **'Income name'**
  String get incomeName;

  /// No description provided for @goalsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get goalsActive;

  /// No description provided for @goalsDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get goalsDone;

  /// No description provided for @goalDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get goalDone;

  /// No description provided for @goalMark.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get goalMark;

  /// No description provided for @goalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your goal will move to Completed. Savings and available balance will stay the same.'**
  String get goalConfirm;

  /// No description provided for @goalComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete goal'**
  String get goalComplete;

  /// No description provided for @goalsDoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed goals yet'**
  String get goalsDoneEmpty;

  /// No description provided for @goalStartingHint.
  ///
  /// In en, this message translates to:
  /// **'Starting balance is money already saved. Your available balance stays the same.'**
  String get goalStartingHint;

  /// No description provided for @goalHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get goalHistory;

  /// No description provided for @goalWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get goalWithdraw;

  /// No description provided for @goalAll.
  ///
  /// In en, this message translates to:
  /// **'Withdraw all'**
  String get goalAll;

  /// No description provided for @goalAfter.
  ///
  /// In en, this message translates to:
  /// **'New savings'**
  String get goalAfter;

  /// No description provided for @goalMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Reduces your balance without using your daily limit.'**
  String get goalMoveHint;

  /// No description provided for @goalOutHint.
  ///
  /// In en, this message translates to:
  /// **'Goes back to your balance without counting as income.'**
  String get goalOutHint;

  /// No description provided for @goalError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount within the available balance.'**
  String get goalError;

  /// No description provided for @goalAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get goalAdded;

  /// No description provided for @goalTaken.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get goalTaken;

  /// No description provided for @goalActivity.
  ///
  /// In en, this message translates to:
  /// **'Savings activity'**
  String get goalActivity;

  /// No description provided for @goalTotal.
  ///
  /// In en, this message translates to:
  /// **'Total savings'**
  String get goalTotal;

  /// No description provided for @goalLink.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalLink;

  /// No description provided for @debtTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debtTitle;

  /// No description provided for @debtHeader.
  ///
  /// In en, this message translates to:
  /// **'Debt & receivables'**
  String get debtHeader;

  /// No description provided for @debtTab.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtTab;

  /// No description provided for @creditTab.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get creditTab;

  /// No description provided for @debtOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding debt'**
  String get debtOutstanding;

  /// No description provided for @creditOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still owed to you'**
  String get creditOutstanding;

  /// No description provided for @debtOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open records'**
  String debtOpen(int count);

  /// No description provided for @debtPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get debtPaid;

  /// No description provided for @creditPaid.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get creditPaid;

  /// No description provided for @debtTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get debtTotal;

  /// No description provided for @debtRepaid.
  ///
  /// In en, this message translates to:
  /// **'Repaid'**
  String get debtRepaid;

  /// No description provided for @creditRepaid.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get creditRepaid;

  /// No description provided for @debtNext.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get debtNext;

  /// No description provided for @debtTrack.
  ///
  /// In en, this message translates to:
  /// **'Track what you owe and are owed'**
  String get debtTrack;

  /// No description provided for @debtLate.
  ///
  /// In en, this message translates to:
  /// **'Past due'**
  String get debtLate;

  /// No description provided for @debtClosed.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get debtClosed;

  /// No description provided for @paidOffDebts.
  ///
  /// In en, this message translates to:
  /// **'Paid-off debts'**
  String get paidOffDebts;

  /// No description provided for @collectedReceivables.
  ///
  /// In en, this message translates to:
  /// **'Fully collected receivables'**
  String get collectedReceivables;

  /// No description provided for @debtOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get debtOverdue;

  /// No description provided for @debtRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get debtRemaining;

  /// No description provided for @debtProgress.
  ///
  /// In en, this message translates to:
  /// **'Paid / Total'**
  String get debtProgress;

  /// No description provided for @creditProgress.
  ///
  /// In en, this message translates to:
  /// **'Received / Total'**
  String get creditProgress;

  /// No description provided for @debtPay.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get debtPay;

  /// No description provided for @creditPay.
  ///
  /// In en, this message translates to:
  /// **'Record collection'**
  String get creditPay;

  /// No description provided for @debtEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get debtEmpty;

  /// No description provided for @debtEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Start by adding an amount and due date.'**
  String get debtEmptyHint;

  /// No description provided for @debtFirst.
  ///
  /// In en, this message translates to:
  /// **'Add first record'**
  String get debtFirst;

  /// No description provided for @debtEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit record'**
  String get debtEdit;

  /// No description provided for @newCredit.
  ///
  /// In en, this message translates to:
  /// **'New receivable'**
  String get newCredit;

  /// No description provided for @newDebt.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get newDebt;

  /// No description provided for @debtName.
  ///
  /// In en, this message translates to:
  /// **'Person or institution'**
  String get debtName;

  /// No description provided for @debtNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Student loan'**
  String get debtNameHint;

  /// No description provided for @debtAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get debtAmount;

  /// No description provided for @moneyAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get moneyAmount;

  /// No description provided for @debtReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get debtReceived;

  /// No description provided for @debtDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get debtDue;

  /// No description provided for @debtHint.
  ///
  /// In en, this message translates to:
  /// **'This record tracks an existing debt. Only new payments affect your balance.'**
  String get debtHint;

  /// No description provided for @debtSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get debtSave;

  /// No description provided for @debtRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get debtRemove;

  /// No description provided for @debtInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the name, amounts and due date. Paid cannot exceed the total.'**
  String get debtInvalid;

  /// No description provided for @debtDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get debtDelete;

  /// No description provided for @debtKeep.
  ///
  /// In en, this message translates to:
  /// **'Previous payments and balance will stay unchanged.'**
  String get debtKeep;

  /// No description provided for @debtHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get debtHistory;

  /// No description provided for @debtBefore.
  ///
  /// In en, this message translates to:
  /// **'Paid before tracking'**
  String get debtBefore;

  /// No description provided for @debtNoPayment.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get debtNoPayment;

  /// No description provided for @debtAll.
  ///
  /// In en, this message translates to:
  /// **'Full balance'**
  String get debtAll;

  /// No description provided for @creditHint.
  ///
  /// In en, this message translates to:
  /// **'Collection increases your balance.'**
  String get creditHint;

  /// No description provided for @debtPayHint.
  ///
  /// In en, this message translates to:
  /// **'Payment reduces your available balance.'**
  String get debtPayHint;

  /// No description provided for @debtPayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the date and remaining balance.'**
  String get debtPayInvalid;

  /// No description provided for @debtNegative.
  ///
  /// In en, this message translates to:
  /// **'Your balance will be {amount}. Save again to confirm.'**
  String debtNegative(String amount);

  /// No description provided for @statsCarry.
  ///
  /// In en, this message translates to:
  /// **'Opening balance and carryover'**
  String get statsCarry;

  /// No description provided for @statsPayments.
  ///
  /// In en, this message translates to:
  /// **'Debt payments'**
  String get statsPayments;

  /// No description provided for @statsCollected.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get statsCollected;

  /// No description provided for @statsIncomeMix.
  ///
  /// In en, this message translates to:
  /// **'Income breakdown'**
  String get statsIncomeMix;

  /// No description provided for @statsOpeningHint.
  ///
  /// In en, this message translates to:
  /// **'Opening balance is excluded from monthly income.'**
  String get statsOpeningHint;

  /// No description provided for @statsDeposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits this month'**
  String get statsDeposits;

  /// No description provided for @statsWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals this month'**
  String get statsWithdrawals;

  /// No description provided for @statsDebtShare.
  ///
  /// In en, this message translates to:
  /// **'Repaid'**
  String get statsDebtShare;

  /// No description provided for @statsDebtMonth.
  ///
  /// In en, this message translates to:
  /// **'Paid this month'**
  String get statsDebtMonth;

  /// No description provided for @statsCreditMonth.
  ///
  /// In en, this message translates to:
  /// **'Collected this month'**
  String get statsCreditMonth;

  /// No description provided for @statsIncomeDebt.
  ///
  /// In en, this message translates to:
  /// **'Share of income spent on debt'**
  String get statsIncomeDebt;

  /// No description provided for @statsDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String statsDays(int days);

  /// No description provided for @statsOverspent.
  ///
  /// In en, this message translates to:
  /// **'Spending exceeded income. Shares are based on total spending.'**
  String get statsOverspent;

  /// No description provided for @statsSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Wrapped · Sample'**
  String get statsSampleTitle;

  /// No description provided for @statsSampleBody.
  ///
  /// In en, this message translates to:
  /// **'Explore a sample spending story'**
  String get statsSampleBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
