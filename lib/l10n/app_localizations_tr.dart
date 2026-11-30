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
  String get profilePersonalize => 'Finmanage deneyimini kişiselleştir';

  @override
  String get profileAppearance => 'Görünüm ve tema';

  @override
  String get profileLanguage => 'Dil seçimi';

  @override
  String get profileCurrency => 'Para birimi';

  @override
  String get themeEmerald => 'Sakin Zümrüt';

  @override
  String get themeMidnight => 'Gece Modu';

  @override
  String get themeWarm => 'Sıcak Minimalist';

  @override
  String get profileTitle => 'Profil & Ayarlar';

  @override
  String get profileEdit => 'Düzenle';

  @override
  String get profileFree => 'Ücretsiz';

  @override
  String get profilePremiumTitle => 'AI Tahmin & Sınırsız AI Koç';

  @override
  String get profilePremiumSubtitle =>
      '7 gün ücretsiz dene, istediğin an iptal et.';

  @override
  String get profilePremiumAction => 'Keşfet';

  @override
  String get profileFinancial => 'Finansal Ayarlar';

  @override
  String get profileSalary => 'Maaş & Düzenli Gelirler';

  @override
  String get profileDailyLimit => 'Günlük Harcama Limiti';

  @override
  String get profileSubscriptions => 'Abonelik Yönetimi';

  @override
  String get profileSavings => 'Birikim Hesapları';

  @override
  String get profileCoachTone => 'AI Koç Kişiliği';

  @override
  String get profileToneSupportive => 'Destekleyici';

  @override
  String get profileToneAnalytical => 'Analitik';

  @override
  String get profileToneStrict => 'Sert Tasarrufçu';

  @override
  String get profileNotificationsSecurity => 'Bildirim & Güvenlik';

  @override
  String get profileLimitAlerts => 'Limit Uyarıları';

  @override
  String get profileLimitAlertsSubtitle =>
      'Günlük limitin %75 ve %100\'ünde bildir';

  @override
  String get profileSubscriptionReminders => 'Abonelik Hatırlatıcıları';

  @override
  String get profileSubscriptionRemindersSubtitle =>
      'Yenilemeden 2 gün önce haber ver';

  @override
  String get profileWeeklyAi => 'Haftalık AI Özeti';

  @override
  String get profileWeeklyAiSubtitle => 'Her Pazar akşamı kısa finans özeti';

  @override
  String get profileFaceId => 'Face ID Kilidi';

  @override
  String get profileFaceIdSubtitle =>
      'Uygulama açılışında biyometrik doğrulama';

  @override
  String get profileDataLegal => 'Veri & Yasal';

  @override
  String get profileExportData => 'Verileri Dışa Aktar';

  @override
  String get profileTerms => 'Kullanım Şartları';

  @override
  String get profilePrivacy => 'Gizlilik Politikası';

  @override
  String get profileKvkk => 'KVKK Aydınlatma Metni';

  @override
  String get profileHelp => 'Yardım & Destek';

  @override
  String get profileLogout => 'Hesaptan Çıkış Yap';

  @override
  String get profileFooter => 'Finmanage • Kişisel Finans Asistanı';

  @override
  String get profileEditTitle => 'Profili Düzenle';

  @override
  String get profileName => 'Ad Soyad';

  @override
  String get profileEmail => 'E-posta';

  @override
  String get profileNameHint => 'Adınızı girin';

  @override
  String get profileEmailHint => 'E-posta adresinizi girin';

  @override
  String get profileSave => 'Değişiklikleri Kaydet';

  @override
  String get profileEditSaved => 'Profil bilgileriniz güncellendi';

  @override
  String profileActiveGoals(int count, String amount) {
    return '$count hedef · $amount birikim';
  }

  @override
  String profileSalaryValue(String amount, int day) {
    return '$amount · her ayın $day. günü';
  }

  @override
  String profileSubscriptionValue(int count, String amount) {
    return '$count aktif · $amount/ay';
  }

  @override
  String get homeQuickAddTooltip => 'Hızlı Harcama Ekle';

  @override
  String get homePreviewOnlyMessage =>
      'Bu önizleme işlemi sonraki aşamada bağlanacak.';
}
