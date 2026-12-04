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
  String get notificationsMarkAllRead => 'Tümünü Oku';

  @override
  String get notificationsTestTitle => 'Limit Uyarısı Test Et';

  @override
  String get notificationsTestBody => 'Anlık bildirim banner\'ını önizle';

  @override
  String get notificationsFilterAll => 'Tümü';

  @override
  String get notificationsFilterLimit => 'Limit';

  @override
  String get notificationsFilterSubscription => 'Abonelik';

  @override
  String get notificationsFilterApp => 'Uygulama';

  @override
  String get notificationsEmpty => 'Bu kategoride bildirim bulunmuyor.';

  @override
  String get notificationsLimitTitle => 'Günlük harcama limitine ulaşıldı';

  @override
  String get notificationsLimitBody => 'Harcaman günlük limitini aştı.';

  @override
  String get notificationsSubscriptionTitle => 'Abonelik yenilemesi yaklaşıyor';

  @override
  String get notificationsSubscriptionBody =>
      'Yaklaşan düzenli ödemenizi kontrol edin.';

  @override
  String get notificationsAppTitle => 'Fino\'ya hoş geldin';

  @override
  String get notificationsAppBody => 'Kişisel finans özetin hazır.';

  @override
  String get notificationsJustNow => 'Şimdi';

  @override
  String get notificationsYesterday => 'Dün';

  @override
  String get notificationsReadAllToast => 'Tüm bildirimler okundu işaretlendi';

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
  String homeDailyStreak(int count) {
    return '$count Günlük Seri';
  }

  @override
  String get homeDailyStreakBroken => 'Seri Sıfırlandı';

  @override
  String get homeStreakContinues => '· Bugün limit içindesin';

  @override
  String get homeStreakRestartTomorrow => '· Yarın yeniden başla';

  @override
  String get homeStatistics => 'İstatistik';

  @override
  String get homeTodayShort => 'Bugün';

  @override
  String get weekdayMondayShort => 'Pzt';

  @override
  String get weekdayTuesdayShort => 'Sal';

  @override
  String get weekdayWednesdayShort => 'Çar';

  @override
  String get weekdayThursdayShort => 'Per';

  @override
  String get weekdayFridayShort => 'Cum';

  @override
  String get weekdaySaturdayShort => 'Cmt';

  @override
  String get weekdaySundayShort => 'Paz';

  @override
  String get statsTitle => 'İstatistikler';

  @override
  String statsSubtitle(String month) {
    return '$month · Finansal netlik ve disiplin';
  }

  @override
  String get statsOverviewTab => 'Genel Bakış';

  @override
  String get statsAiTab => 'AI Analiz';

  @override
  String get statsWrappedLabel => 'Aylık Wrapped hazır';

  @override
  String get statsWrappedHeadline =>
      '82/100 Finansal Sağlık Skoru — harcama hikayeni gör';

  @override
  String get statsSafeToSpend => 'Gerçek Harcanabilir Alan';

  @override
  String get statsNetSafe => 'Net Güvenli Alan';

  @override
  String get statsBudgetExceeded => 'Bütçe Aşımı';

  @override
  String get statsRemainingThreeDays => 'Kalan 3 günlük';

  @override
  String get statsPerDaySuffix => '/gün';

  @override
  String get statsCashBurn => 'Nakit Yakım Hızı';

  @override
  String statsControlledPace(int percent) {
    return 'Kontrollü Hız · %$percent avantaj';
  }

  @override
  String statsFastPace(int percent) {
    return 'Hızlı Tüketim · %$percent önde';
  }

  @override
  String statsCalendarElapsed(int percent) {
    return 'Ayın %$percent\'si geçti';
  }

  @override
  String statsBudgetUsed(int percent) {
    return 'Bütçenin %$percent\'ü harcandı';
  }

  @override
  String get statsCalculationBreakdown => 'Hesaplama Dökümü';

  @override
  String get statsHide => 'Gizle';

  @override
  String get statsViewDetails => 'Detayı Gör';

  @override
  String get statsMonthlyIncome => 'Toplam Aylık Gelir';

  @override
  String get statsCurrentExpenses => 'Mevcut Harcamalar';

  @override
  String get statsUpcomingFixedBills =>
      'Yaklaşan abonelikler ve sabit faturalar';

  @override
  String get statsPlannedSavings => 'Planlı birikim hedef payı';

  @override
  String get statsNetAvailable => 'Gerçek Harcanabilir Alan';

  @override
  String statsDailyStreak(int count) {
    return '$count Günlük Limit Serisi';
  }

  @override
  String get statsStreakBroken => 'Limit Serisi Kesildi';

  @override
  String get statsZeroSpendDays =>
      '0 ₺ harcanan günler otomatik Harcamasız sayılır';

  @override
  String statsBestStreak(int count) {
    return 'En İyi: $count Gün';
  }

  @override
  String get statsNoSpend => 'Harcamasız';

  @override
  String get statsWithinLimit => 'Limit İçi';

  @override
  String get statsOverLimitShort => 'Aşım';

  @override
  String get statsWaiting => 'Bekliyor';

  @override
  String statsStreakCompliance(int days, String limit, int percent) {
    return 'Son 30 günün $days gününde günlük $limit limitinin altında kaldın (%$percent uyum).';
  }

  @override
  String get statsSavingsBalance => 'Tasarruf Oranı ve Gider Dengesi';

  @override
  String get statsAllocationHint =>
      'Gelirinin sabit gider, değişken harcama ve tasarruf dağılımı.';

  @override
  String get statsAboveRule => '50/30/20 kuralı üstünde';

  @override
  String get statsBalanced => 'Dengeli Dağılım';

  @override
  String get statsFixedLoad => 'Sabit Yük';

  @override
  String get statsVariableExpenses => 'Değişken';

  @override
  String get statsSavings => 'Tasarruf';

  @override
  String get statsWeeklyPeak => 'Haftalık Zirve Harcama Ritmi';

  @override
  String get statsLimitLabel => 'Limit';

  @override
  String get statsPeak => 'Zirve';

  @override
  String get statsDailySpendLabel => 'harcandı';

  @override
  String get statsCategoryChanges => 'Önceki Aya Göre Kategori Farkları';

  @override
  String statsCompareMonths(String current, String previous) {
    return '$current vs $previous · Tavan için satıra dokun';
  }

  @override
  String get statsFilterAll => 'Tümü';

  @override
  String get statsFilterIncreasing => 'Artanlar';

  @override
  String get statsFilterDecreasing => 'Azalanlar';

  @override
  String statsCapLabel(String amount) {
    return 'Tavan: $amount';
  }

  @override
  String get savingsTitle => 'Birikim Hesapları';

  @override
  String get savingsCreateGoal => 'Yeni Hedef';

  @override
  String get savingsTotalBalance => 'Toplam Birikim Bakiyesi';

  @override
  String savingsActiveGoals(int count) {
    return '$count aktif hedef hesabı';
  }

  @override
  String savingsOverallTarget(String amount) {
    return 'Genel Hedef: $amount';
  }

  @override
  String get savingsNoGoalsTitle => 'Henüz birikim hedefin yok';

  @override
  String get savingsNoGoalsBody =>
      'Araba, tatil, ev veya başka bir hedef için ilk birikim hesabını oluştur.';

  @override
  String get savingsFirstGoal => 'İlk Hedefi Oluştur';

  @override
  String get savingsEditTitle => 'Hedefi Düzenle';

  @override
  String get savingsNewTitle => 'Yeni Birikim Hedefi';

  @override
  String get savingsGoalName => 'Hedef Adı';

  @override
  String get savingsGoalNameHint => 'Örn: Yaz Tatili';

  @override
  String savingsTargetAmount(String currency) {
    return 'Hedef Tutar ($currency)';
  }

  @override
  String get savingsStartingBalance => 'Başlangıç Bakiyesi';

  @override
  String get savingsCreateAccount => 'Birikim Hesabı Oluştur';

  @override
  String get savingsUpdate => 'Güncelle';

  @override
  String get savingsDeleteAccount => 'Birikim Hesabını Sil';

  @override
  String get savingsGoalCompleted => 'Hedef tamamlandı!';

  @override
  String savingsRemaining(String amount, int months) {
    return 'Kalan: $amount · ~$months ay';
  }

  @override
  String get savingsAddBudget => 'Bütçe Ekle';

  @override
  String get savingsDeleteTitle => 'Birikim Hesabını Sil';

  @override
  String savingsDeleteConfirm(String name, String amount) {
    return '\"$name\" hesabını ($amount) silmek istediğine emin misin?';
  }

  @override
  String get savingsCancel => 'Vazgeç';

  @override
  String get savingsDelete => 'Sil';

  @override
  String get savingsDeleted => 'Birikim hesabı silindi';

  @override
  String get savingsInvalidValues =>
      'Hedef adı ve geçerli bir hedef tutar girin.';

  @override
  String get savingsInvalidAmount => 'Sıfırdan büyük bir tutar girin.';

  @override
  String get savingsTransfer => 'Birikime Aktar';

  @override
  String savingsCurrentBalance(String current, String target) {
    return 'Mevcut: $current / $target';
  }

  @override
  String get savingsPresetHome => 'Ev';

  @override
  String get savingsPresetTrip => 'Tatil';

  @override
  String get savingsPresetEmergency => 'Acil Durum';

  @override
  String savingsCreated(String name) {
    return '$name birikim hedefi oluşturuldu';
  }

  @override
  String savingsUpdated(String name) {
    return '$name birikim hedefi güncellendi';
  }

  @override
  String savingsBudgetAdded(String name, String amount) {
    return '$amount, $name hedefine eklendi';
  }

  @override
  String get savingsTransferNote => 'Birikim hesabına aktarım';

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
  String get quickAddExpense => 'Harcama';

  @override
  String get quickAddIncome => 'Gelir';

  @override
  String get quickAddVoice => 'Ses';

  @override
  String get quickAddReceipt => 'Fiş';

  @override
  String get quickAddToday => 'Bugün';

  @override
  String get quickAddYesterday => 'Dün';

  @override
  String get quickAddTwoDaysAgo => '2 gün önce';

  @override
  String get quickAddCalendar => 'Takvim';

  @override
  String get quickAddPastDateImpact =>
      'Geçmiş tarihli kayıt · Bugünkü limiti etkilemez, aylık bütçeye eklenir.';

  @override
  String quickAddRemainingAfter(String amount) {
    return 'İşlem sonrası kalan limit: $amount';
  }

  @override
  String quickAddOverLimit(String amount) {
    return 'Bu işlem günlük limiti $amount aşacak.';
  }

  @override
  String get quickAddNote => 'Kısa not (opsiyonel)';

  @override
  String get quickAddSaveExpense => 'Harcamayı Kaydet';

  @override
  String get quickAddSaveIncome => 'Geliri Kaydet';

  @override
  String get quickAddInvalidAmount => 'Lütfen sıfırdan büyük bir tutar girin.';

  @override
  String get quickAddExpenseSaved => 'Harcama kaydedildi';

  @override
  String get quickAddIncomeSaved => 'Gelir kaydedildi';

  @override
  String get quickAddCategoryShopping => 'Alışveriş';

  @override
  String get quickAddCategoryBills => 'Fatura';

  @override
  String get quickAddCategoryOther => 'Diğer';

  @override
  String get quickAddCategorySalary => 'Maaş';

  @override
  String get quickAddCategorySavings => 'Birikim';

  @override
  String get homeCategoryOther => 'Diğer';

  @override
  String homeTransactionIncome(String amount) {
    return '+$amount';
  }

  @override
  String get dailyLimitThresholdNotice =>
      'Harcaman limitinin %75\'ine ve %100\'üne ulaştığında bildirim alırsın.';

  @override
  String dailyLimitUpdated(String amount) {
    return 'Günlük limit $amount olarak güncellendi';
  }

  @override
  String get dailyLimitSave => 'Limiti Güncelle';

  @override
  String get salarySheetTitle => 'Maaş & Düzenli Gelir';

  @override
  String get salaryAutoRepeat => 'Her ay otomatik tekrarla';

  @override
  String get salaryAutoRepeatSubtitle =>
      'Gelirin maaş gününde bütçene eklenir.';

  @override
  String get salaryAmountLabel => 'Aylık maaş';

  @override
  String get salaryDayLabel => 'Maaş günü (1–31)';

  @override
  String get salarySavedToast => 'Düzenli gelir güncellendi';

  @override
  String get salaryInvalidValues => 'Geçerli bir maaş tutarı ve günü girin.';

  @override
  String get transactionNoteLabel => 'İşlem notu';

  @override
  String get transactionNoteHint => 'Not ekle...';

  @override
  String get transactionDateLabel => 'Tarih';

  @override
  String get transactionCategoryLabel => 'Kategori';

  @override
  String get transactionSaveChanges => 'Değişiklikleri Kaydet';

  @override
  String get transactionDelete => 'İşlemi Sil';

  @override
  String get transactionEditSaved => 'İşlem güncellendi';

  @override
  String get transactionDeletedToast => 'İşlem silindi';

  @override
  String get actionUndo => 'Geri Al';

  @override
  String get homeQuickAddTooltip => 'Hızlı Harcama Ekle';

  @override
  String get homePreviewOnlyMessage =>
      'Bu önizleme işlemi sonraki aşamada bağlanacak.';

  @override
  String get transactionsExpenses => 'Harcamalar';

  @override
  String get transactionsSubscriptions => 'Abonelikler';

  @override
  String get transactionsAdd => 'Ekle';

  @override
  String get transactionsSearchHint => 'Harcama, kategori veya not ara...';

  @override
  String get transactionsFilterAll => 'Tümü';

  @override
  String get transactionsNoResults => 'Eşleşen işlem bulunamadı.';

  @override
  String get transactionsMonthlyLoad => 'Aylık Sabit Abonelik Yükü';

  @override
  String get transactionsYearlyTotal => 'Yıllık toplam';

  @override
  String get transactionsPaused => 'duraklatıldı';

  @override
  String get transactionsActive => 'Aktif';

  @override
  String get transactionsPerMonth => '/ ay';

  @override
  String get subscriptionSheetAddTitle => 'Yeni Abonelik Ekle';

  @override
  String get subscriptionSheetName => 'Abonelik Adı';

  @override
  String get subscriptionSheetNameHint => 'Örn: YouTube Premium, Amazon Prime';

  @override
  String get subscriptionSheetAmount => 'Tutar';

  @override
  String get subscriptionSheetRenewDay => 'Yenileme Günü';

  @override
  String get subscriptionSheetCycle => 'Dönem';

  @override
  String get subscriptionSheetCategory => 'Kategori';

  @override
  String get subscriptionSheetSave => 'Aboneliği Kaydet';

  @override
  String get subscriptionSheetUpdate => 'Güncelle';

  @override
  String get subscriptionSheetDelete => 'Aboneliği Sil';

  @override
  String get subscriptionSheetInvalidName => 'Abonelik adı girin.';

  @override
  String get subscriptionSheetInvalidAmount =>
      'Sıfırdan büyük geçerli bir tutar girin.';

  @override
  String get subscriptionSheetInvalidRenewDay =>
      'Yenileme günü 1 ile 31 arasında olmalı.';

  @override
  String get subscriptionAddedToast => 'Abonelik eklendi';

  @override
  String get subscriptionUpdatedToast => 'Abonelik güncellendi';

  @override
  String get subscriptionDeletedToast => 'Abonelik silindi';

  @override
  String get subscriptionCycleWeekly => 'Haftalık';

  @override
  String get subscriptionCycleMonthly => 'Aylık';

  @override
  String get subscriptionCycleQuarterly => '3 Aylık';

  @override
  String get subscriptionCycleYearly => 'Yıllık';

  @override
  String get subscriptionCategoryDigital => 'Dijital';

  @override
  String get subscriptionCategoryAi => 'Bulut/AI';

  @override
  String get subscriptionCategorySport => 'Spor';

  @override
  String get subscriptionCategoryBill => 'Fatura';

  @override
  String get subscriptionCategoryOther => 'Diğer';

  @override
  String get subscriptionCycleUnitWeekly => '/hafta';

  @override
  String get subscriptionCycleUnitMonthly => '/ay';

  @override
  String get subscriptionCycleUnitQuarterly => '/3 ay';

  @override
  String get subscriptionCycleUnitYearly => '/yıl';

  @override
  String subscriptionRenewalDay(int day) {
    return 'Ayın $day’i';
  }

  @override
  String get transactionsEmpty => 'Henüz işlem kaydı bulunmuyor.';

  @override
  String get subscriptionsEmpty =>
      'Henüz aboneliğiniz yok. İlk aboneliğinizi ekleyebilirsiniz.';

  @override
  String get homeNoSubscriptions => 'Henüz aboneliğiniz yok';

  @override
  String get homeNoActiveSubscriptions => 'Aktif abonelik yok';
}
