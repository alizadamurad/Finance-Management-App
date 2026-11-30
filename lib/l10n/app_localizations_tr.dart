// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get homeDateToday => 'Bugün';

  @override
  String get homeDateYesterday => 'Dün';

  @override
  String homeGreeting(String name) {
    return 'Merhaba, $name';
  }

  @override
  String get homePro => 'PRO';

  @override
  String get homeAiCoach => 'AI Koç';

  @override
  String get homeNotifications => 'Bildirimler';

  @override
  String get homeDailyLimitTitle => 'Günlük Harcama Limiti';

  @override
  String get homeLimitNotSet => 'Limit ayarlanmamış';

  @override
  String get homeSafeZone => 'Güvenli Bölge';

  @override
  String get homeNearLimit => 'Limite Yaklaştın';

  @override
  String get homeOverLimit => 'Limit Aşıldı';

  @override
  String get homeRemainingSafeAmount => 'Bugün Kalan Güvenli Tutar';

  @override
  String get homeDailyLimitExceeded => 'Günlük Limit Aşımı';

  @override
  String get homeAdjust => 'Ayarla';

  @override
  String homeDailyLimitSummary(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String homeSpentWithoutLimit(String spent) {
    return '$spent harcandı';
  }

  @override
  String get homeIncome => 'Gelir';

  @override
  String get homeExpense => 'Gider';

  @override
  String get homeRemainingBudget => 'Kalan Bütçe';

  @override
  String get homeSavingsGoals => 'Birikim Hedeflerim';

  @override
  String homeGoalsTotal(String amount, int count) {
    return 'Toplam $amount • $count hedef';
  }

  @override
  String get homeGoalCar => 'Araba';

  @override
  String get homeGoalPhone => 'Cep Telefonu';

  @override
  String get homeGoalLand => 'Arsa';

  @override
  String get homeGoalHomeDownPayment => 'Ev Peşinatı';

  @override
  String get homeNew => '+ Yeni';

  @override
  String get homeSeeAll => 'Tümü';

  @override
  String homeTargetAmount(String amount) {
    return 'Hedef: $amount';
  }

  @override
  String homeSubscriptionsTitle(String amount) {
    return 'Abonelikler • $amount/ay';
  }

  @override
  String homeSubscriptionUpcoming(String name, int days, String amount) {
    return '$name • $days gün kaldı ($amount)';
  }

  @override
  String get homeManage => 'Yönet';

  @override
  String get homeRecentTransactions => 'Son İşlemler';

  @override
  String get homeSeeAllTransactions => 'Tümünü Gör';

  @override
  String get homeTransactionDinner => 'Akşam Yemeği';

  @override
  String get homeCategoryCoffee => 'Kahve';

  @override
  String get homeCategoryMarket => 'Market';

  @override
  String get homeCategoryDining => 'Yeme-İçme';

  @override
  String get homeCategoryTransport => 'Ulaşım';

  @override
  String homeTransactionDetails(String category, String date, String time) {
    return '$category · $date, $time';
  }

  @override
  String homeTransactionExpense(String amount) {
    return '−$amount';
  }

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navTransactions => 'İşlemler';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeQuickAddTooltip => 'Hızlı Harcama Ekle';

  @override
  String get homePreviewOnlyMessage =>
      'Bu önizleme işlemi sonraki aşamada bağlanacak.';
}
