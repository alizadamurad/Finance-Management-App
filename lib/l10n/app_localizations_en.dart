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
  String get notificationsMarkAllRead => 'Mark All as Read';

  @override
  String get notificationsTestTitle => 'Test Limit Alert';

  @override
  String get notificationsTestBody => 'Preview the push notification banner';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterLimit => 'Limit';

  @override
  String get notificationsFilterSubscription => 'Subscription';

  @override
  String get notificationsFilterApp => 'App';

  @override
  String get notificationsEmpty => 'No notifications in this category.';

  @override
  String get notificationsLimitTitle => 'Daily spending limit reached';

  @override
  String get notificationsLimitBody =>
      'Your spending has exceeded today\'s limit.';

  @override
  String get notificationsSubscriptionTitle => 'Subscription renewal coming up';

  @override
  String get notificationsSubscriptionBody =>
      'Review your upcoming recurring payment.';

  @override
  String get notificationsAppTitle => 'Welcome to Fino';

  @override
  String get notificationsAppBody => 'Your personal finance overview is ready.';

  @override
  String get notificationsJustNow => 'Now';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsReadAllToast => 'All notifications marked as read';

  @override
  String get homeDailyLimitTitle => 'Daily Spending Limit';

  @override
  String get homeLimitNotSet => 'No limit set';

  @override
  String get homeSafeZone => 'Safe Zone';

  @override
  String get homeNearLimit => 'Near Limit';

  @override
  String get homeLimitReached => 'Limit Reached';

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
  String homeDailyStreak(int count) {
    return '$count-day streak';
  }

  @override
  String get homeDailyStreakBroken => 'Streak reset';

  @override
  String get homeStreakContinues => '· Within limit today';

  @override
  String get homeStreakRestartTomorrow => '· Start again tomorrow';

  @override
  String get homeStatistics => 'Statistics';

  @override
  String get homeTodayShort => 'Today';

  @override
  String get weekdayMondayShort => 'Mon';

  @override
  String get weekdayTuesdayShort => 'Tue';

  @override
  String get weekdayWednesdayShort => 'Wed';

  @override
  String get weekdayThursdayShort => 'Thu';

  @override
  String get weekdayFridayShort => 'Fri';

  @override
  String get weekdaySaturdayShort => 'Sat';

  @override
  String get weekdaySundayShort => 'Sun';

  @override
  String get statsTitle => 'Statistics';

  @override
  String statsSubtitle(String month) {
    return '$month · Financial clarity and discipline';
  }

  @override
  String get statsOverviewTab => 'Overview';

  @override
  String get statsAiTab => 'AI Analysis';

  @override
  String get statsWrappedLabel => 'Monthly Wrapped is ready';

  @override
  String get statsWrappedHeadline =>
      '82/100 Financial Health Score — view your spending story';

  @override
  String get statsSafeToSpend => 'Safe-to-Spend';

  @override
  String get statsNetSafe => 'Safe to spend';

  @override
  String get statsBudgetExceeded => 'Over budget';

  @override
  String get statsPerDaySuffix => '/day';

  @override
  String get statsCashBurn => 'Spending pace';

  @override
  String statsControlledPace(int percent) {
    return 'Controlled · $percent% ahead';
  }

  @override
  String statsFastPace(int percent) {
    return 'Spending fast · $percent% ahead';
  }

  @override
  String statsCalendarElapsed(int percent) {
    return '$percent% of the month elapsed';
  }

  @override
  String statsBudgetUsed(int percent) {
    return '$percent% of budget spent';
  }

  @override
  String get statsCalculationBreakdown => 'Calculation breakdown';

  @override
  String get statsHide => 'Hide';

  @override
  String get statsViewDetails => 'See details';

  @override
  String get statsMonthlyIncome => 'Total monthly income';

  @override
  String get statsCurrentExpenses => 'Current expenses';

  @override
  String get statsPlannedSavings => 'Planned savings contributions';

  @override
  String get statsNetAvailable => 'Safe-to-Spend total';

  @override
  String statsDailyStreak(int count) {
    return '$count-day limit streak';
  }

  @override
  String get statsStreakBroken => 'Streak broken';

  @override
  String get statsZeroSpendDays =>
      'Includes days with no expenses. Up to 30 days of recorded history.';

  @override
  String statsBestStreak(int count) {
    return 'Best: $count days';
  }

  @override
  String get statsNoSpend => 'No spend';

  @override
  String get statsWithinLimit => 'Within limit';

  @override
  String get statsOverLimitShort => 'Over';

  @override
  String get statsWaiting => 'Pending';

  @override
  String statsStreakCompliance(int total, int days, String limit, int percent) {
    return 'At your current daily limit of $limit, $days of $total days were within budget ($percent%).';
  }

  @override
  String get statsSavingsBalance => 'Savings rate and spending balance';

  @override
  String get statsAllocationHint =>
      'How your income is split across fixed costs, spending, and savings.';

  @override
  String get statsAboveRule => 'Above 50/30/20 rule';

  @override
  String get statsBalanced => 'Balanced allocation';

  @override
  String get statsFixedLoad => 'Fixed';

  @override
  String get statsVariableExpenses => 'Variable';

  @override
  String get statsSavings => 'Savings';

  @override
  String get statsWeeklyPeak => 'Weekly spending rhythm';

  @override
  String get statsLimitLabel => 'Limit';

  @override
  String get statsPeak => 'Peak';

  @override
  String get statsDailySpendLabel => 'spent';

  @override
  String get statsCategoryChanges => 'Changes by category';

  @override
  String statsCompareMonths(String current, String previous) {
    return '$current / $previous · Tap for details';
  }

  @override
  String get statsFilterAll => 'All';

  @override
  String get statsFilterIncreasing => 'Increased';

  @override
  String get statsFilterDecreasing => 'Decreased';

  @override
  String get statsCategoryNew => 'New';

  @override
  String get statsCategoryEmpty => 'No results for this filter.';

  @override
  String statsCapLabel(String amount) {
    return 'Cap · $amount';
  }

  @override
  String get savingsTitle => 'Savings Accounts';

  @override
  String get savingsCreateGoal => 'New Goal';

  @override
  String get savingsTotalBalance => 'Total Savings Balance';

  @override
  String savingsActiveGoals(int count) {
    return '$count active goal accounts';
  }

  @override
  String savingsOverallTarget(String amount) {
    return 'Overall target: $amount';
  }

  @override
  String get savingsNoGoalsTitle => 'You don\'t have a savings goal yet';

  @override
  String get savingsNoGoalsBody =>
      'Create your first account for a car, a trip, a home or another goal.';

  @override
  String get savingsFirstGoal => 'Create your first goal';

  @override
  String get savingsEditTitle => 'Edit Goal';

  @override
  String get savingsNewTitle => 'New Savings Goal';

  @override
  String get savingsGoalName => 'Goal Name';

  @override
  String get savingsGoalNameHint => 'For example: Summer holiday';

  @override
  String savingsTargetAmount(String currency) {
    return 'Target amount ($currency)';
  }

  @override
  String get savingsStartingBalance => 'Starting balance';

  @override
  String get savingsCreateAccount => 'Create Savings Account';

  @override
  String get savingsUpdate => 'Update';

  @override
  String get savingsDeleteAccount => 'Delete Savings Account';

  @override
  String get savingsGoalCompleted => 'Goal completed!';

  @override
  String savingsRemaining(String amount, int months) {
    return 'Remaining: $amount · about $months months';
  }

  @override
  String get savingsAddBudget => 'Add funds';

  @override
  String get savingsDeleteTitle => 'Delete Savings Account';

  @override
  String savingsDeleteConfirm(String name, String amount) {
    return 'Are you sure you want to delete \"$name\" and its $amount balance?';
  }

  @override
  String get savingsCancel => 'Cancel';

  @override
  String get savingsDelete => 'Delete';

  @override
  String get savingsDeleted => 'Savings account deleted';

  @override
  String get savingsInvalidValues => 'Enter a name and a valid target amount.';

  @override
  String get savingsInvalidAmount => 'Enter an amount greater than zero.';

  @override
  String get savingsTransfer => 'Add to savings';

  @override
  String get savingsPresetHome => 'Home';

  @override
  String get savingsPresetTrip => 'Holiday';

  @override
  String get savingsPresetEmergency => 'Emergency';

  @override
  String savingsCreated(String name) {
    return '$name savings goal created';
  }

  @override
  String savingsUpdated(String name) {
    return '$name savings goal updated';
  }

  @override
  String savingsBudgetAdded(String name, String amount) {
    return '$amount added to $name';
  }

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
  String get profilePersonalize => 'Personalize your Finmanage experience';

  @override
  String get profileAppearance => 'Appearance & theme';

  @override
  String get profileLanguage => 'App language';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileRegionalPreferences => 'Language & Currency';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageTurkish => 'Türkçe';

  @override
  String get profilePreferencesSaved => 'Language and currency updated';

  @override
  String get profileCurrency => 'Currency';

  @override
  String get profileCurrencyTry => 'Turkish lira';

  @override
  String get profileCurrencyUsd => 'US dollar';

  @override
  String get profileCurrencyEur => 'Euro';

  @override
  String get profileCurrencyAzn => 'Azerbaijani manat';

  @override
  String get profileCurrencyRub => 'Russian ruble';

  @override
  String get profileAmountPreview => 'Amount preview';

  @override
  String get profileCurrencyConversionNote => 'Amounts aren’t converted.';

  @override
  String get profilePreferencesSave => 'Save preferences';

  @override
  String get themeEmerald => 'Calm Emerald';

  @override
  String get themeMidnight => 'Midnight Mode';

  @override
  String get themeWarm => 'Warm Minimalist';

  @override
  String get profileTitle => 'Profile & Settings';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileFree => 'Free';

  @override
  String get profilePremiumTitle => 'AI Forecasts & Unlimited AI Coach';

  @override
  String get profilePremiumSubtitle => 'Try 7 days free, cancel anytime.';

  @override
  String get profilePremiumAction => 'Explore';

  @override
  String get profileFinancial => 'Financial Settings';

  @override
  String get profileSalary => 'Salary & Regular Income';

  @override
  String get profileDailyLimit => 'Daily Spending Limit';

  @override
  String get profileSubscriptions => 'Manage Subscriptions';

  @override
  String get profileSavings => 'Savings Accounts';

  @override
  String get profileCoachTone => 'AI Coach Personality';

  @override
  String get profileToneSupportive => 'Supportive';

  @override
  String get profileToneAnalytical => 'Analytical';

  @override
  String get profileToneStrict => 'Strict Saver';

  @override
  String get profileNotificationsSecurity => 'Notifications & Security';

  @override
  String get profileLimitAlerts => 'Limit Alerts';

  @override
  String get profileLimitAlertsSubtitle =>
      'Notify me at 75% and 100% of my daily limit';

  @override
  String get profileSubscriptionReminders => 'Subscription Reminders';

  @override
  String get profileSubscriptionRemindersSubtitle =>
      'Remind me 2 days before renewal';

  @override
  String get profileWeeklyAi => 'Weekly AI Summary';

  @override
  String get profileWeeklyAiSubtitle => 'A short finance recap every Sunday';

  @override
  String get profileFaceId => 'Biometric lock';

  @override
  String get profileFaceIdSubtitle => 'Unavailable in this version';

  @override
  String get profileDataLegal => 'Data & Legal';

  @override
  String get profileExportData => 'Export Data';

  @override
  String get profileTerms => 'Terms of Use';

  @override
  String get profilePrivacy => 'Privacy Policy';

  @override
  String get profileKvkk => 'Personal Data Notice';

  @override
  String get profileHelp => 'Help & Support';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get profileFooter => 'Finmanage • Personal Finance Assistant';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileName => 'Full Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get entryWelcomeTitle => 'A clear plan';

  @override
  String get entryWelcomeAccent => 'for your money.';

  @override
  String get entryWelcomeIntro =>
      'Plan your budget, track debt and explore spending habits with AI.';

  @override
  String get entrySamplePreview => 'Sample preview';

  @override
  String get entryBudgetTitle => 'What can you spend today?';

  @override
  String get entryBudgetDetail =>
      'Log expenses and see what’s left in your daily limit right away.';

  @override
  String get entryBudgetRemaining => 'Left in today’s limit';

  @override
  String entryBudgetSpent(String amount) {
    return 'Spent: $amount';
  }

  @override
  String entryBudgetLimit(String amount) {
    return 'Limit: $amount';
  }

  @override
  String get entryBudgetToday => 'Today’s transaction';

  @override
  String get entrySavingsTitle => 'Make your next goal feel closer.';

  @override
  String get entrySavingsDetail =>
      'Set a target, record what you put aside, and see how much is left.';

  @override
  String get entrySavingsGoal => 'Savings goal';

  @override
  String get entrySavingsSaved => 'Saved so far';

  @override
  String entrySavingsTarget(String amount) {
    return 'Goal: $amount';
  }

  @override
  String entrySavingsLeft(String amount) {
    return 'To go: $amount';
  }

  @override
  String get entrySubsTitle => 'See the next payment coming.';

  @override
  String get entrySubsDetail =>
      'Keep subscription prices and renewal dates together.';

  @override
  String get entrySubsRenewals => 'Upcoming renewals';

  @override
  String get entrySubsNextPayment => 'Next payment';

  @override
  String get entrySubsTwoDays => 'In 2 days';

  @override
  String get entrySubsFourDays => 'In 4 days';

  @override
  String get entrySubsMonthly => 'Monthly renewal';

  @override
  String get entrySubsGym => 'Gym';

  @override
  String entryExampleProgress(String current, String total) {
    return 'Example $current of $total';
  }

  @override
  String get entryPause => 'Pause';

  @override
  String get entryResume => 'Resume';

  @override
  String get entryNext => 'Next';

  @override
  String get entryCreateFree => 'Create a free account';

  @override
  String get entryExploreWithoutAccount =>
      'Explore the demo without an account';

  @override
  String get entryHaveAccount => 'Already have an account?';

  @override
  String get entrySignIn => 'Sign in';

  @override
  String get entrySignUp => 'Create account';

  @override
  String get entrySignUpTitle => 'Create your account';

  @override
  String get entrySignInTitle => 'Welcome back';

  @override
  String get entrySignUpIntro =>
      'Set up your first budget and manage your money in one place.';

  @override
  String get entrySignInIntro =>
      'Pick up where you left off with your budget, goals, and subscriptions.';

  @override
  String get entryBenefitBudget => 'Budget tracking';

  @override
  String get entryBenefitSavings => 'Savings goals';

  @override
  String get entryBenefitSubscriptions => 'Subscriptions';

  @override
  String get entryNameHint => 'e.g. Deniz Yılmaz';

  @override
  String get entryEmailHint => 'you@example.com';

  @override
  String get entryPassword => 'Password';

  @override
  String get entryPasswordHint => 'Enter your password';

  @override
  String get entryPasswordShow => 'Show password';

  @override
  String get entryPasswordHide => 'Hide password';

  @override
  String get entryPasswordLength => 'Use at least 8 characters.';

  @override
  String get entryNameRequired => 'Enter your full name.';

  @override
  String get entryEmailInvalid => 'Enter a valid email address.';

  @override
  String get entryPasswordRequired => 'Enter your password.';

  @override
  String get entryForgotPassword => 'Forgot password';

  @override
  String get authResetTitle => 'Reset your password';

  @override
  String get authResetIntro => 'Enter the email address you use for Finmanage.';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authResetSent =>
      'If an account exists for this address, you’ll receive a reset link. Open it on this device.';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authConfirmPassword => 'Confirm new password';

  @override
  String get authPasswordsDoNotMatch => 'The passwords do not match.';

  @override
  String get authUpdatePassword => 'Save new password';

  @override
  String get authPasswordUpdated =>
      'Your password was updated. Sign in with your new password.';

  @override
  String get authSamePassword =>
      'Choose a password you haven’t just used for this account.';

  @override
  String get authLinkExpired =>
      'This link is invalid or has expired. Start again in Finmanage.';

  @override
  String get authGoogleUnavailable =>
      'Google sign-in is currently unavailable.';

  @override
  String get authVerifyEmail =>
      'Check your inbox and confirm your email address, then sign in here.';

  @override
  String get authInvalidCredentials => 'Check your email address and password.';

  @override
  String get authEmailNotConfirmed =>
      'Confirm your email address before signing in.';

  @override
  String get authWeakPassword =>
      'Use a stronger password with at least 8 characters and no more than 72 bytes.';

  @override
  String get authRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authEmailDeliveryUnavailable =>
      'We couldn’t send a confirmation email to this address.';

  @override
  String get authRequestRejected => 'Check your details and try again.';

  @override
  String get authUnavailable =>
      'Couldn’t reach the sign-in service. Try again in a moment.';

  @override
  String get authOperationFailed => 'Something went wrong. Please try again.';

  @override
  String get authRestoreFailed =>
      'Your saved session couldn’t be restored. You can sign in again.';

  @override
  String get authStorageUnavailable =>
      'Couldn’t access secure storage on this device. Restart the app and try again.';

  @override
  String get entryOr => 'or';

  @override
  String get entryGoogleSignIn => 'Sign in with Google';

  @override
  String get entryNewHere => 'New to Fino?';

  @override
  String get entryExploreDemo => 'Explore the demo';

  @override
  String get entryExploreDemoBody => 'Look around with a sample budget.';

  @override
  String get entryDemoMode => 'Demo mode';

  @override
  String get entryDemoData => 'Sample data';

  @override
  String get entryDemoExit => 'Exit demo';

  @override
  String get entryBudgetSetup => 'Budget setup';

  @override
  String get entrySalaryTitle => 'Set up your budget.';

  @override
  String get entrySalaryIntro =>
      'Enter your pay once. It will be added to your balance on the day you choose each month.';

  @override
  String get entrySalaryNet => 'Monthly take-home pay';

  @override
  String get entrySalaryHelp => 'You can pause automatic pay in Profile.';

  @override
  String get entrySalaryInvalid => 'Enter a valid amount greater than zero.';

  @override
  String get entrySalaryContinue => 'Save and continue';

  @override
  String get entryProfileRetry => 'Try again';

  @override
  String get profileNameHint => 'Enter your name';

  @override
  String get profileNameInvalid => 'Enter a name of up to 120 characters.';

  @override
  String get profileEmailHint => 'Enter your email';

  @override
  String get profileSave => 'Save Changes';

  @override
  String get profileEditSaved => 'Profile details updated';

  @override
  String profileActiveGoals(int count, String amount) {
    return '$count goals · $amount saved';
  }

  @override
  String profileSalaryValue(String amount, int day) {
    return '$amount · day $day of each month';
  }

  @override
  String profileSubscriptionValue(int count, String amount) {
    return '$count active · $amount/month';
  }

  @override
  String get quickAddExpense => 'Expense';

  @override
  String get quickAddIncome => 'Income';

  @override
  String get quickAddVoice => 'Voice';

  @override
  String get quickAddReceipt => 'Receipt';

  @override
  String get quickAddToday => 'Today';

  @override
  String get quickAddYesterday => 'Yesterday';

  @override
  String get quickAddTwoDaysAgo => '2 days ago';

  @override
  String get quickAddCalendar => 'Calendar';

  @override
  String get quickAddPastDateImpact =>
      'Past entry · It won\'t affect today\'s limit, only the monthly budget.';

  @override
  String quickAddRemainingAfter(String amount) {
    return 'Remaining limit after this entry: $amount';
  }

  @override
  String quickAddOverLimit(String amount) {
    return 'This entry will exceed your daily limit by $amount.';
  }

  @override
  String get quickAddNote => 'Quick note (optional)';

  @override
  String get quickAddSaveExpense => 'Save Expense';

  @override
  String get quickAddSaveIncome => 'Save Income';

  @override
  String get quickAddInvalidAmount => 'Enter an amount greater than zero.';

  @override
  String get quickAddExpenseSaved => 'Expense saved';

  @override
  String get quickAddIncomeSaved => 'Income saved';

  @override
  String get quickAddCategoryShopping => 'Shopping';

  @override
  String get quickAddCategoryBills => 'Bills';

  @override
  String get quickAddCategoryOther => 'Other';

  @override
  String get quickAddCategorySalary => 'Salary';

  @override
  String get quickAddCategorySavings => 'Savings';

  @override
  String get homeCategoryOther => 'Other';

  @override
  String homeTransactionIncome(String amount) {
    return '+$amount';
  }

  @override
  String get dailyLimitThresholdNotice =>
      'You\'ll get notified when spending reaches 75% and 100% of your limit.';

  @override
  String dailyLimitUpdated(String amount) {
    return 'Daily limit updated to $amount';
  }

  @override
  String get dailyLimitSave => 'Update Limit';

  @override
  String get salarySheetTitle => 'Salary & Regular Income';

  @override
  String get salaryAutoRepeat => 'Repeat automatically every month';

  @override
  String get salaryAutoRepeatSubtitle =>
      'Your income is added to your budget on payday.';

  @override
  String get salaryAmountLabel => 'Monthly salary';

  @override
  String get salaryDayLabel => 'Payday (1–31)';

  @override
  String get salarySavedToast => 'Regular income updated';

  @override
  String get salaryInvalidValues => 'Enter a valid salary and payday.';

  @override
  String get transactionNoteLabel => 'Transaction note';

  @override
  String get transactionNoteHint => 'Add a note...';

  @override
  String get transactionDateLabel => 'Date';

  @override
  String get transactionCategoryLabel => 'Category';

  @override
  String get transactionSaveChanges => 'Save Changes';

  @override
  String get transactionDelete => 'Delete Transaction';

  @override
  String get transactionEditSaved => 'Transaction updated';

  @override
  String get transactionDeletedToast => 'Transaction deleted';

  @override
  String get actionUndo => 'Undo';

  @override
  String get homeQuickAddTooltip => 'Add an expense';

  @override
  String get homePreviewOnlyMessage =>
      'This preview action will be connected in a later step.';

  @override
  String get transactionsExpenses => 'Expenses';

  @override
  String get transactionsSubscriptions => 'Subscriptions';

  @override
  String get transactionsAdd => 'Add';

  @override
  String get transactionsSearchHint =>
      'Search expenses, categories or notes...';

  @override
  String get transactionsFilterAll => 'All';

  @override
  String get transactionsNoResults => 'No matching transactions found.';

  @override
  String get transactionsMonthlyLoad => 'Monthly Recurring Subscription Load';

  @override
  String get transactionsYearlyTotal => 'Yearly total';

  @override
  String get transactionsPaused => 'paused';

  @override
  String get transactionsActive => 'Active';

  @override
  String get transactionsPerMonth => '/ month';

  @override
  String get subscriptionSheetAddTitle => 'Add New Subscription';

  @override
  String get subscriptionSheetName => 'Subscription Name';

  @override
  String get subscriptionSheetNameHint => 'e.g. YouTube Premium, Amazon Prime';

  @override
  String get subscriptionSheetAmount => 'Amount';

  @override
  String get subscriptionSheetRenewDay => 'Renewal Day';

  @override
  String get subscriptionRenewalDate => 'Renewal date';

  @override
  String get subscriptionConfirmDelete => 'Confirm deletion';

  @override
  String get subscriptionDeleteHint =>
      'Delete this subscription? Past payments will stay in your history.';

  @override
  String get subscriptionSheetCycle => 'Billing Period';

  @override
  String get subscriptionSheetCategory => 'Category';

  @override
  String get subscriptionSheetSave => 'Save Subscription';

  @override
  String get subscriptionSheetUpdate => 'Update';

  @override
  String get subscriptionSheetDelete => 'Delete Subscription';

  @override
  String get subscriptionSheetInvalidName => 'Enter a subscription name.';

  @override
  String get subscriptionSheetInvalidAmount =>
      'Enter a valid amount greater than zero.';

  @override
  String get subscriptionSheetInvalidRenewDay =>
      'Renewal day must be between 1 and 31.';

  @override
  String get subscriptionAddedToast => 'Subscription added';

  @override
  String get subscriptionUpdatedToast => 'Subscription updated';

  @override
  String get subscriptionDeletedToast => 'Subscription deleted';

  @override
  String get subscriptionCycleWeekly => 'Weekly';

  @override
  String get subscriptionCycleMonthly => 'Monthly';

  @override
  String get subscriptionCycleQuarterly => 'Quarterly';

  @override
  String get subscriptionCycleYearly => 'Yearly';

  @override
  String get subscriptionCategoryDigital => 'Digital';

  @override
  String get subscriptionCategoryAi => 'Cloud/AI';

  @override
  String get subscriptionCategorySport => 'Sports';

  @override
  String get subscriptionCategoryBill => 'Bill';

  @override
  String get subscriptionCategoryOther => 'Other';

  @override
  String get subscriptionCycleUnitWeekly => '/week';

  @override
  String get subscriptionCycleUnitMonthly => '/month';

  @override
  String get subscriptionCycleUnitQuarterly => '/3 mo';

  @override
  String get subscriptionCycleUnitYearly => '/year';

  @override
  String subscriptionRenewalDay(int day) {
    return 'Day $day of month';
  }

  @override
  String get transactionsEmpty => 'There are no transactions yet.';

  @override
  String get subscriptionsEmpty =>
      'You don\'t have any subscriptions yet. Add your first subscription.';

  @override
  String get homeNoSubscriptions => 'No subscriptions yet';

  @override
  String get homeNoActiveSubscriptions => 'No active subscriptions';

  @override
  String get statsPeriodCurrent => 'This month';

  @override
  String get statsPeriodHistory => 'History';

  @override
  String get statsHistoryTitle => 'Past reports';

  @override
  String get statsHistorySelect => 'Select a month to open its full report.';

  @override
  String get statsHistoryFreeRule =>
      'The previous month is free. Older reports are included with Premium.';

  @override
  String get statsHistoryAiRule =>
      'Past AI reports are available with Premium.';

  @override
  String get statsHistoryOpen => 'View report';

  @override
  String get statsHistoryLocked => 'Available with Premium';

  @override
  String get statsHistoryViewing => 'Viewing a past report';

  @override
  String get statsHistoryChange => 'Change month';

  @override
  String get statsHistoryNet => 'Net balance';

  @override
  String get statsHistoryWeekly => 'Weekly spending';

  @override
  String get statsHistorySample => 'Sample archive';

  @override
  String get statsPremiumBrand => 'Fino Premium';

  @override
  String get statsPremiumExplore => 'Explore Premium';

  @override
  String get statsPremiumTry => 'Try Premium mode in the demo';

  @override
  String get statsPremiumEnd => 'Return to free demo mode';

  @override
  String get statsPremiumDemo =>
      'Demo access for this session. No payment is taken.';

  @override
  String get statsPremiumAiBody =>
      'Open the full AI report with comparisons, subscription reviews, and suggestions based on spending records.';

  @override
  String get statsAiBrand => 'Fino AI Analysis';

  @override
  String get statsAiSample => 'Sample analysis';

  @override
  String get statsAiSamplePreview => 'Sample preview';

  @override
  String get statsAiPreviewTitle => 'Understand where your money goes.';

  @override
  String get statsAiPreviewBody =>
      'Understand your spending habits and see what you could try next.';

  @override
  String get statsAiSampleComparison => 'Sample comparison';

  @override
  String get statsAiPreviewGroceries => 'Groceries versus similar budgets';

  @override
  String get statsAiSampleGroup => 'Sample group average';

  @override
  String get statsAiSampleResult => 'Sample analysis result';

  @override
  String get statsAiPremiumLocked => 'AI Analysis is included with Premium';

  @override
  String get statsAiPremiumUnlock =>
      'Unlock comparisons and suggestions based on your spending.';

  @override
  String get statsAiSubscriptionPreview => 'Subscription insights';

  @override
  String get statsAiSubscriptionPreviewBody =>
      'Review subscriptions based on how often you use them.';

  @override
  String get statsAiHabitPreview => 'Spending habits';

  @override
  String get statsAiHabitPreviewBody =>
      'Spot recurring patterns that affect your budget.';

  @override
  String get statsAiHeroDining => 'Dining takes a bigger share of your budget.';

  @override
  String get statsAiHeroMarket =>
      'Groceries take a bigger share of your budget.';

  @override
  String get statsAiHeroGeneric => 'Make sense of what drives your budget.';

  @override
  String get statsAiHeroBody =>
      'Compare your spending share with an illustrative peer group and review subscriptions based on use.';

  @override
  String get statsAiCrossMarket => 'Sample cross-market comparison';

  @override
  String get statsAiCompareTitle => 'How do you compare with similar budgets?';

  @override
  String get statsAiDining => 'Dining out';

  @override
  String get statsAiIncomeShare => 'Share of your income';

  @override
  String get statsAiDemoAverage => 'Sample average';

  @override
  String get statsAiYourShare => 'Your share';

  @override
  String statsAiBand(String low, String high) {
    return 'Sample band $low–$high';
  }

  @override
  String get statsAiNoIncome =>
      'An income record is needed for this comparison.';

  @override
  String statsAiBenchmarkHigher(String points) {
    return 'Your share is $points percentage points above the sample average.';
  }

  @override
  String statsAiBenchmarkLower(String points) {
    return 'Your share is $points percentage points below the sample average.';
  }

  @override
  String get statsAiBenchmarkEqual => 'Your share matches the sample average.';

  @override
  String get statsAiAdviceTitle => 'Fino suggests';

  @override
  String get statsAiAdviceNoIncome =>
      'Once you add income, you can compare each category as a share of your budget.';

  @override
  String get statsAiAdviceMarket =>
      'Separate stock-up trips first. If one large basket drove the higher share, compare next month before changing your regular shop.';

  @override
  String get statsAiAdviceDining =>
      'Try swapping one of the more expensive restaurant visits for a meal at home. Set special occasions aside and compare the next matching period.';

  @override
  String get statsAiAdviceBelow =>
      'Check for missing entries, then judge the lower share against your own budget.';

  @override
  String get statsAiAdviceInBand =>
      'Your share is within the sample band. Compare similar purchases before changing a routine.';

  @override
  String get statsAiBenchmarkDetails => 'What is this comparison based on?';

  @override
  String statsAiBenchmarkMethod(String date) {
    return 'Category spending through $date is divided by monthly income. The comparison range and average are synthetic.';
  }

  @override
  String get statsAiSubscriptionLabel => 'Subscription review';

  @override
  String get statsAiSubscriptionTitle => 'Is it worth the renewal?';

  @override
  String get statsAiSubscriptionPick => 'Subscription to review';

  @override
  String statsAiSubscriptionUsage(String name) {
    return 'How often did you use $name during this report period?';
  }

  @override
  String get statsAiUsageUnknown => 'Not sure';

  @override
  String get statsAiUsageOften => 'Regularly';

  @override
  String get statsAiUsageNever => 'Never';

  @override
  String get statsAiSubscriptionNone =>
      'There are no active subscriptions to review.';

  @override
  String get statsAiSubscriptionInitial => 'Initial review';

  @override
  String get statsAiSubscriptionPlans => 'Compare plans';

  @override
  String get statsAiSubscriptionRenewal => 'Review before renewal';

  @override
  String statsAiSubscriptionShare(String share) {
    return 'This membership accounts for approximately $share of your active subscription costs. Pick how often you used it to get a more relevant suggestion.';
  }

  @override
  String get statsAiSubscriptionRegular =>
      'Compare your plan with a cheaper option that covers the features you use.';

  @override
  String statsAiSubscriptionUnused(String amount) {
    return 'Check renewal and cancellation terms. Keeping this membership for another year at the same rate would cost about $amount.';
  }

  @override
  String get statsAiHabitLabel => 'Habit signal';

  @override
  String get statsAiHabitTitle => 'Weekend spending concentration';

  @override
  String statsAiHabitSummary(String share, String days) {
    return 'Weekends account for $share of spending excluding bills, based on purchases across $days weekend days.';
  }

  @override
  String get statsAiHabitEvidence => 'See example transactions';

  @override
  String get statsAiHabitTry => 'One weekend experiment';

  @override
  String get statsAiHabitAction =>
      'Before next weekend, plan shopping and outings separately. Note whether your largest purchase was planned in advance.';

  @override
  String get statsAiContext => 'Spending context';

  @override
  String get statsAiLargeTitle => 'Did one purchase shape the month?';

  @override
  String statsAiLargeSummary(String title, String share) {
    return '$title represents $share of spending excluding bills.';
  }

  @override
  String get statsAiRecorded => 'Recorded expenses';

  @override
  String get statsAiWithoutPurchase => 'Without this purchase';

  @override
  String get statsAiNextReport => 'For your next report';

  @override
  String get statsAiLargeAdvice =>
      'If this was a one-off, add a note so you can account for it when comparing usual spending.';

  @override
  String get statsAiAsk => 'Ask Fino';

  @override
  String get statsAiAskTitle => 'Look a little closer';

  @override
  String get statsAiAskBody =>
      'Choose a question. The answer reflects the report and your subscription usage choice.';

  @override
  String get statsAiQuestionSmall => 'Are small purchases adding up?';

  @override
  String get statsAiQuestionRoutine => 'Should I budget for this next month?';

  @override
  String get statsAiQuestionPriority => 'What should I try first?';

  @override
  String statsAiAnswerSmall(String total, String count, String average) {
    return 'Coffee came to $total across $count purchases. If you replace one typical purchase, the $average average gives you a starting point.';
  }

  @override
  String get statsAiAnswerSmallMissing =>
      'There aren’t enough coffee records to identify a pattern. Log similar purchases under the same category.';

  @override
  String statsAiAnswerRoutine(String title, String amount) {
    return '$title alone accounts for $amount. Plan for it next month if it recurs. If it was a one-off, compare your usual spending excluding this purchase.';
  }

  @override
  String get statsAiAnswerRoutineMissing =>
      'No single purchase stands out. Separate recurring bills, then compare flexible spending across completed months.';

  @override
  String statsAiAnswerPriority(String name) {
    return 'Start by reviewing the renewal of $name. You indicated you haven’t used it during the report period.';
  }

  @override
  String get statsAiAnswerPriorityDefault =>
      'Pick one recurring expense and note how often you use it before the next renewal.';

  @override
  String get statsAiDataNote =>
      'Sample comparisons and suggestions based on the report’s records.';

  @override
  String get entryDebtTitle => 'How much is left to pay?';

  @override
  String get entryDebtDetail => 'Track your progress and see what’s due next.';

  @override
  String get entryStatsTitle => 'Which day cost you most?';

  @override
  String get entryStatsDetail =>
      'Find your weekly peak and compare categories month to month.';

  @override
  String get entryWeek => 'Weekly spending';

  @override
  String get entryAiTitle => 'See what drives your spending.';

  @override
  String get entryAiDetail =>
      'Compare similar budgets and explore small changes that add up.';

  @override
  String get entryAiSample => 'AI analysis · Premium';

  @override
  String get entryDining => 'Dining out';

  @override
  String get entryCompare => 'Similar budgets';

  @override
  String get entryDiningSample =>
      'Dining out takes 8% of your income. The sample group averages 5%.';

  @override
  String get entryMeal => 'Try one extra meal at home each week.';

  @override
  String get firstPay => 'First automatic payday';

  @override
  String get nextPay => 'Next payday';

  @override
  String get payDay => 'Payday';

  @override
  String payDayNumber(int day) {
    return 'Day $day';
  }

  @override
  String get payRepeat => 'Repeats monthly';

  @override
  String get payPaused => 'Automatic pay paused';

  @override
  String get openingAmount => 'Current balance';

  @override
  String get openingOptional => 'Optional';

  @override
  String get openingHint =>
      'Enter the money you have available today. It won’t count as income this month.';

  @override
  String get openingTitle => 'Opening balance';

  @override
  String get openingInvalid => 'Enter a valid balance.';

  @override
  String get financeCategoryFuel => 'Fuel';

  @override
  String get financeCategoryCar => 'Car';

  @override
  String get financeCategoryClothing => 'Clothing';

  @override
  String get financeCategoryTechnology => 'Tech';

  @override
  String get financeCategoryRent => 'Rent';

  @override
  String get financeCategoryPhoneInternet => 'Phone & internet';

  @override
  String get financeCategoryHealth => 'Health';

  @override
  String get financeCategoryEntertainment => 'Fun';

  @override
  String get financeCategorySports => 'Sports';

  @override
  String get financeCategoryGift => 'Gift';

  @override
  String get financeCategoryFamily => 'Family';

  @override
  String get financeCategorySubscription => 'Subscription';

  @override
  String get financeCategoryBonus => 'Bonus';

  @override
  String get financeCategoryFreelance => 'Freelance';

  @override
  String get financeCategoryBusiness => 'Business';

  @override
  String get financeCategoryInvestment => 'Investment';

  @override
  String get financeCategoryRental => 'Rental';

  @override
  String get financeCategoryIncomeGift => 'Gift received';

  @override
  String get financeCategoryIncomeOther => 'Other income';

  @override
  String get financeCategoryAdjustment => 'Balance adjustment';

  @override
  String get financeLoadFailed =>
      'Could not load account details. Please try again.';

  @override
  String get homeLoading => 'Loading your account';

  @override
  String get homeRefreshFailed =>
      'Couldn’t refresh. Your previous data is still shown.';

  @override
  String get quickAddUnconfirmed => 'Saving not confirmed';

  @override
  String get quickAddRetryHint =>
      'Try again to confirm this transaction without adding it twice. Check your history before starting a new one.';

  @override
  String get quickAddStartNew => 'Start a separate transaction';

  @override
  String get financeWriteFailed =>
      'Could not confirm the change. Check your connection and try again.';

  @override
  String get financeAdjust => 'Adjust balance';

  @override
  String get financeTarget => 'Actual balance';

  @override
  String get financeAdjustHint =>
      'Only the difference will be recorded. This won’t count as income or spending.';

  @override
  String get financeLoadMore => 'Load older transactions';

  @override
  String get financeSaved => 'Balance updated';

  @override
  String get financeAdjustSame => 'Enter a different balance.';

  @override
  String get financeAmount => 'Amount';

  @override
  String get balanceTitle => 'Balance';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get extraIncome => 'Extra income';

  @override
  String get incomeName => 'Income name';

  @override
  String get goalsActive => 'Active';

  @override
  String get goalsDone => 'Completed';

  @override
  String get goalDone => 'Completed';

  @override
  String get goalMark => 'Mark as completed';

  @override
  String get goalConfirm =>
      'Your goal will move to Completed. Savings and available balance will stay the same.';

  @override
  String get goalComplete => 'Complete goal';

  @override
  String get goalsDoneEmpty => 'No completed goals yet';

  @override
  String get goalStartingHint =>
      'Starting balance is money already saved. Your available balance stays the same.';

  @override
  String get goalHistory => 'History';

  @override
  String get goalWithdraw => 'Withdraw';

  @override
  String get goalAll => 'Withdraw all';

  @override
  String get goalAfter => 'New savings';

  @override
  String get goalMoveHint =>
      'Reduces your balance without using your daily limit.';

  @override
  String get goalOutHint =>
      'Goes back to your balance without counting as income.';

  @override
  String get goalError => 'Enter an amount within the available balance.';

  @override
  String get goalAdded => 'Added';

  @override
  String get goalTaken => 'Withdrawn';

  @override
  String get goalActivity => 'Savings activity';

  @override
  String get goalTotal => 'Total savings';

  @override
  String get goalLink => 'Goals';

  @override
  String get debtTitle => 'Debts';

  @override
  String get debtHeader => 'Debt & receivables';

  @override
  String get debtTab => 'I owe';

  @override
  String get creditTab => 'Owed to me';

  @override
  String get debtOutstanding => 'Outstanding debt';

  @override
  String get creditOutstanding => 'Still owed to you';

  @override
  String debtOpen(int count) {
    return '$count open records';
  }

  @override
  String get debtPaid => 'Paid';

  @override
  String get creditPaid => 'Received';

  @override
  String get debtTotal => 'Total';

  @override
  String get debtRepaid => 'Repaid';

  @override
  String get creditRepaid => 'Collected';

  @override
  String get debtNext => 'Next due';

  @override
  String get debtTrack => 'Track what you owe and are owed';

  @override
  String get debtLate => 'Past due';

  @override
  String get debtClosed => 'Settled';

  @override
  String get paidOffDebts => 'Paid-off debts';

  @override
  String get collectedReceivables => 'Fully collected receivables';

  @override
  String get debtOverdue => 'Overdue';

  @override
  String get debtRemaining => 'Remaining';

  @override
  String get debtProgress => 'Paid / Total';

  @override
  String get creditProgress => 'Received / Total';

  @override
  String get debtPay => 'Record payment';

  @override
  String get creditPay => 'Record collection';

  @override
  String get debtEmpty => 'No records yet';

  @override
  String get debtEmptyHint => 'Start by adding an amount and due date.';

  @override
  String get debtFirst => 'Add first record';

  @override
  String get debtEdit => 'Edit record';

  @override
  String get newCredit => 'New receivable';

  @override
  String get newDebt => 'New debt';

  @override
  String get debtName => 'Person or institution';

  @override
  String get debtNameHint => 'e.g. Student loan';

  @override
  String get debtAmount => 'Total amount';

  @override
  String get moneyAmount => 'Amount';

  @override
  String get debtReceived => 'Received';

  @override
  String get debtDue => 'Due date';

  @override
  String get debtHint =>
      'This record tracks an existing debt. Only new payments affect your balance.';

  @override
  String get debtSave => 'Save';

  @override
  String get debtRemove => 'Delete record';

  @override
  String get debtInvalid =>
      'Check the name, amounts and due date. Paid cannot exceed the total.';

  @override
  String get debtDelete => 'Delete this record?';

  @override
  String get debtKeep => 'Previous payments and balance will stay unchanged.';

  @override
  String get debtHistory => 'Payment history';

  @override
  String get debtBefore => 'Paid before tracking';

  @override
  String get debtNoPayment => 'No payments yet';

  @override
  String get debtAll => 'Full balance';

  @override
  String get creditHint => 'Collection increases your balance.';

  @override
  String get debtPayHint => 'Payment reduces your available balance.';

  @override
  String get debtPayInvalid => 'Check the date and remaining balance.';

  @override
  String debtNegative(String amount) {
    return 'Your balance will be $amount. Save again to confirm.';
  }

  @override
  String get statsCarry => 'Opening balance and carryover';

  @override
  String get statsPayments => 'Debt payments';

  @override
  String get statsCollected => 'Collections';

  @override
  String get statsIncomeMix => 'Income breakdown';

  @override
  String get statsOpeningHint =>
      'Opening balance is excluded from monthly income.';

  @override
  String get statsDeposits => 'Deposits this month';

  @override
  String get statsWithdrawals => 'Withdrawals this month';

  @override
  String get statsDebtShare => 'Repaid';

  @override
  String get statsDebtMonth => 'Paid this month';

  @override
  String get statsCreditMonth => 'Collected this month';

  @override
  String get statsIncomeDebt => 'Share of income spent on debt';

  @override
  String statsDays(int days) {
    return '$days days left';
  }

  @override
  String get statsOverspent =>
      'Spending exceeded income. Shares are based on total spending.';

  @override
  String get statsSampleTitle => 'Monthly Wrapped · Sample';

  @override
  String get statsSampleBody => 'Explore a sample spending story';
}
