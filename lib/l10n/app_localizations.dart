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

  /// No description provided for @homeRemainingBudget.
  ///
  /// In en, this message translates to:
  /// **'Remaining Budget'**
  String get homeRemainingBudget;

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
