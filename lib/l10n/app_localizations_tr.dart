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
  String get homeLimitReached => 'Limite Ulaşıldı';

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
      'Harcamasız günler dahil, en fazla son 30 günlük kayıtlar değerlendirilir.';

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
  String statsStreakCompliance(int total, int days, String limit, int percent) {
    return 'Bugünkü $limit limitine göre $total günün $days gününde bütçeyi aşmadın (%$percent).';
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
    return '$current / $previous · Detay için dokun';
  }

  @override
  String get statsFilterAll => 'Tümü';

  @override
  String get statsFilterIncreasing => 'Artanlar';

  @override
  String get statsFilterDecreasing => 'Azalanlar';

  @override
  String get statsCategoryNew => 'Yeni';

  @override
  String get statsCategoryEmpty => 'Bu filtreye uygun işlem yok.';

  @override
  String statsCapLabel(String amount) {
    return 'Tavan · $amount';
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
  String get profileLanguage => 'Uygulama dili';

  @override
  String get profileSettings => 'Ayarlar';

  @override
  String get profileRegionalPreferences => 'Dil ve Para Birimi';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageTurkish => 'Türkçe';

  @override
  String get profilePreferencesSaved => 'Dil ve para birimi güncellendi';

  @override
  String get profileCurrency => 'Para birimi';

  @override
  String get profileCurrencyTry => 'Türk lirası';

  @override
  String get profileCurrencyUsd => 'ABD doları';

  @override
  String get profileCurrencyEur => 'Euro';

  @override
  String get profileCurrencyAzn => 'Azerbaycan manatı';

  @override
  String get profileCurrencyRub => 'Rus rublesi';

  @override
  String get profileAmountPreview => 'Tutar önizlemesi';

  @override
  String get profileCurrencyConversionNote =>
      'Tutarlar başka para birimine çevrilmez.';

  @override
  String get profilePreferencesSave => 'Ayarları kaydet';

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
  String get profileFaceId => 'Biyometrik kilit';

  @override
  String get profileFaceIdSubtitle => 'Bu sürümde kullanılamıyor';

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
  String get entryWelcomeTitle => 'Paran için';

  @override
  String get entryWelcomeAccent => 'net bir plan.';

  @override
  String get entryWelcomeIntro =>
      'Bütçeni planla, borçlarını takip et ve AI ile harcama alışkanlıklarını keşfet.';

  @override
  String get entrySamplePreview => 'Örnek görünüm';

  @override
  String get entryBudgetTitle => 'Bugün ne kadar harcayabilirsin?';

  @override
  String get entryBudgetDetail =>
      'Harcamalarını ekle. Günlük limitinden ne kadar kaldığını anında gör.';

  @override
  String get entryBudgetRemaining => 'Bugün limitten kalan';

  @override
  String entryBudgetSpent(String amount) {
    return 'Harcanan: $amount';
  }

  @override
  String entryBudgetLimit(String amount) {
    return 'Limit: $amount';
  }

  @override
  String get entryBudgetToday => 'Bugünkü işlem';

  @override
  String get entrySavingsTitle => 'Bir sonraki hedefin somutlaşsın.';

  @override
  String get entrySavingsDetail =>
      'Bir hedef belirle, kenara koyduklarını kaydet ve kalan tutarı takip et.';

  @override
  String get entrySavingsGoal => 'Birikim hedefi';

  @override
  String get entrySavingsSaved => 'Şimdiye kadar biriken';

  @override
  String entrySavingsTarget(String amount) {
    return 'Hedef: $amount';
  }

  @override
  String entrySavingsLeft(String amount) {
    return 'Kalan: $amount';
  }

  @override
  String get entrySubsTitle => 'Sıradaki ödemeyi önceden gör.';

  @override
  String get entrySubsDetail =>
      'Abonelik ücretlerini ve yenileme günlerini tek yerde takip et.';

  @override
  String get entrySubsRenewals => 'Yaklaşan yenilemeler';

  @override
  String get entrySubsNextPayment => 'Bir sonraki ödeme';

  @override
  String get entrySubsTwoDays => '2 gün sonra';

  @override
  String get entrySubsFourDays => '4 gün sonra';

  @override
  String get entrySubsMonthly => 'Aylık yenileme';

  @override
  String get entrySubsGym => 'Spor salonu';

  @override
  String entryExampleProgress(String current, String total) {
    return 'Örnek $current / $total';
  }

  @override
  String get entryPause => 'Duraklat';

  @override
  String get entryResume => 'Sürdür';

  @override
  String get entryNext => 'Sonraki';

  @override
  String get entryCreateFree => 'Ücretsiz hesap oluştur';

  @override
  String get entryExploreWithoutAccount => 'Hesap açmadan demoyu keşfet';

  @override
  String get entryHaveAccount => 'Zaten hesabın var mı?';

  @override
  String get entrySignIn => 'Giriş yap';

  @override
  String get entrySignUp => 'Hesap oluştur';

  @override
  String get entrySignUpTitle => 'Hesabını oluştur';

  @override
  String get entrySignInTitle => 'Tekrar hoş geldin';

  @override
  String get entrySignUpIntro => 'İlk bütçeni kur ve paranı tek yerden yönet.';

  @override
  String get entrySignInIntro =>
      'Bütçene, hedeflerine ve aboneliklerine kaldığın yerden dön.';

  @override
  String get entryBenefitBudget => 'Bütçe takibi';

  @override
  String get entryBenefitSavings => 'Birikim';

  @override
  String get entryBenefitSubscriptions => 'Abonelikler';

  @override
  String get entryNameHint => 'Örn. Deniz Yılmaz';

  @override
  String get entryEmailHint => 'ornek@eposta.com';

  @override
  String get entryPassword => 'Şifre';

  @override
  String get entryPasswordHint => 'Şifreni yaz';

  @override
  String get entryPasswordShow => 'Şifreyi göster';

  @override
  String get entryPasswordHide => 'Şifreyi gizle';

  @override
  String get entryPasswordLength => 'En az 8 karakter kullan.';

  @override
  String get entryNameRequired => 'Adını ve soyadını yaz.';

  @override
  String get entryEmailInvalid => 'Geçerli bir e-posta adresi gir.';

  @override
  String get entryPasswordRequired => 'Şifreni gir.';

  @override
  String get entryForgotPassword => 'Şifremi unuttum';

  @override
  String get authResetTitle => 'Şifreni yenile';

  @override
  String get authResetIntro => 'Finmanage’de kullandığın e-posta adresini gir.';

  @override
  String get authSendResetLink => 'Yenileme bağlantısı gönder';

  @override
  String get authResetSent =>
      'Bu adresle kayıtlı bir hesap varsa yenileme bağlantısı alacaksın. Bağlantıyı bu cihazda aç.';

  @override
  String get authNewPassword => 'Yeni şifre';

  @override
  String get authConfirmPassword => 'Yeni şifreyi doğrula';

  @override
  String get authPasswordsDoNotMatch => 'Şifreler eşleşmiyor.';

  @override
  String get authUpdatePassword => 'Yeni şifreyi kaydet';

  @override
  String get authPasswordUpdated =>
      'Şifren güncellendi. Yeni şifrenle giriş yap.';

  @override
  String get authSamePassword => 'Mevcut şifrenden farklı bir şifre seç.';

  @override
  String get authLinkExpired =>
      'Bu bağlantı geçersiz veya süresi dolmuş. Finmanage’den işlemi yeniden başlat.';

  @override
  String get authGoogleUnavailable =>
      'Google ile giriş şu anda kullanılamıyor.';

  @override
  String get authVerifyEmail =>
      'Gelen kutunu kontrol edip e-posta adresini doğrula. Ardından buradan giriş yap.';

  @override
  String get authInvalidCredentials =>
      'E-posta adresini ve şifreni kontrol et.';

  @override
  String get authEmailNotConfirmed =>
      'Giriş yapmadan önce e-posta adresini doğrula.';

  @override
  String get authWeakPassword =>
      'En az 8 karakter ve en fazla 72 bayt içeren daha güçlü bir şifre kullan.';

  @override
  String get authRateLimited =>
      'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.';

  @override
  String get authEmailDeliveryUnavailable =>
      'Bu adrese doğrulama e-postası gönderemedik.';

  @override
  String get authRequestRejected => 'Bilgilerini kontrol edip tekrar dene.';

  @override
  String get authUnavailable =>
      'Giriş hizmetine ulaşılamadı. Biraz sonra tekrar dene.';

  @override
  String get authOperationFailed => 'Bir sorun oluştu. Lütfen tekrar dene.';

  @override
  String get authRestoreFailed =>
      'Kayıtlı oturumun açılamadı. Tekrar giriş yapabilirsin.';

  @override
  String get authStorageUnavailable =>
      'Cihazın güvenli deposuna erişilemedi. Uygulamayı kapatıp yeniden aç ve tekrar dene.';

  @override
  String get entryOr => 'veya';

  @override
  String get entryGoogleSignIn => 'Google ile giriş';

  @override
  String get entryNewHere => 'İlk kez mi geliyorsun?';

  @override
  String get entryExploreDemo => 'Demoyu keşfet';

  @override
  String get entryExploreDemoBody => 'Örnek bütçeyle uygulamayı dolaş.';

  @override
  String get entryDemoMode => 'Demo modu';

  @override
  String get entryDemoData => 'Örnek veriler';

  @override
  String get entryDemoExit => 'Demodan çık';

  @override
  String get entryBudgetSetup => 'Bütçe kurulumu';

  @override
  String get entrySalaryTitle => 'Bütçeni oluşturalım.';

  @override
  String get entrySalaryIntro =>
      'Maaşını bir kez gir. Her ay seçtiğin gün mevcut bakiyene eklensin.';

  @override
  String get entrySalaryNet => 'Net aylık maaş';

  @override
  String get entrySalaryHelp => 'Maaş tekrarını Profil’den kapatabilirsin.';

  @override
  String get entrySalaryInvalid => 'Sıfırdan büyük, geçerli bir tutar gir.';

  @override
  String get entrySalaryContinue => 'Kaydet ve devam et';

  @override
  String get entryProfileRetry => 'Tekrar dene';

  @override
  String get profileNameHint => 'Adınızı girin';

  @override
  String get profileNameInvalid => 'En fazla 120 karakterlik bir ad girin.';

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
  String get subscriptionRenewalDate => 'Yenileme tarihi';

  @override
  String get subscriptionConfirmDelete => 'Silmeyi onayla';

  @override
  String get subscriptionDeleteHint =>
      'Bu abonelik silinsin mi? Geçmiş ödemeler işlem geçmişinde kalacak.';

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

  @override
  String get statsPeriodCurrent => 'Bu ay';

  @override
  String get statsPeriodHistory => 'Geçmiş';

  @override
  String get statsHistoryTitle => 'Geçmiş raporlar';

  @override
  String get statsHistorySelect => 'Tam raporu açmak için bir ay seç.';

  @override
  String get statsHistoryFreeRule =>
      'Önceki ay ücretsiz. Daha eski aylar Premium’a dahil.';

  @override
  String get statsHistoryAiRule => 'Geçmiş AI raporları Premium ile açılır.';

  @override
  String get statsHistoryOpen => 'Raporu görüntüle';

  @override
  String get statsHistoryLocked => 'Premium ile açılır';

  @override
  String get statsHistoryViewing => 'Geçmiş raporu görüntülüyorsun';

  @override
  String get statsHistoryChange => 'Ay değiştir';

  @override
  String get statsHistoryNet => 'Net bakiye';

  @override
  String get statsHistoryWeekly => 'Haftalık harcama';

  @override
  String get statsHistorySample => 'Örnek arşiv';

  @override
  String get statsPremiumBrand => 'Fino Premium';

  @override
  String get statsPremiumExplore => 'Premium’u incele';

  @override
  String get statsPremiumTry => 'Demoda Premium modu dene';

  @override
  String get statsPremiumEnd => 'Ücretsiz demo moduna dön';

  @override
  String get statsPremiumDemo => 'Bu oturum için demo erişimi. Ödeme alınmaz.';

  @override
  String get statsPremiumAiBody =>
      'Harcama kayıtlarına dayanan karşılaştırmaları, abonelik yorumlarını ve önerileri içeren AI raporunu aç.';

  @override
  String get statsAiBrand => 'Fino AI Analiz';

  @override
  String get statsAiSample => 'Örnek analiz';

  @override
  String get statsAiSamplePreview => 'Örnek önizleme';

  @override
  String get statsAiPreviewTitle => 'Paranın nereye gittiğini anlamlandır.';

  @override
  String get statsAiPreviewBody =>
      'Harcama alışkanlıklarını yorumlayan ve nereden başlayabileceğini gösteren analizler.';

  @override
  String get statsAiSampleComparison => 'Örnek karşılaştırma';

  @override
  String get statsAiPreviewGroceries => 'Benzer bütçelere göre market';

  @override
  String get statsAiSampleGroup => 'Örnek grup ortalaması';

  @override
  String get statsAiSampleResult => 'Örnek analiz sonucu';

  @override
  String get statsAiPremiumLocked => 'AI Analiz Premium’a dahil';

  @override
  String get statsAiPremiumUnlock =>
      'Kendi harcamalarına ait karşılaştırma ve önerileri aç.';

  @override
  String get statsAiSubscriptionPreview => 'Abonelik yorumları';

  @override
  String get statsAiSubscriptionPreviewBody =>
      'Üyeliklerini kullanımına göre değerlendir.';

  @override
  String get statsAiHabitPreview => 'Harcama alışkanlıkları';

  @override
  String get statsAiHabitPreviewBody => 'Bütçeni etkileyen tekrarları fark et.';

  @override
  String get statsAiHeroDining => 'Restoran payın örnek grubun üstünde.';

  @override
  String get statsAiHeroMarket => 'Market payın örnek grubun üstünde.';

  @override
  String get statsAiHeroGeneric => 'Bütçendeki farkları anlamlandır.';

  @override
  String get statsAiHeroBody =>
      'Harcama payını benzer bir örnek grupla kıyasla ve aboneliklerini kullanımına göre değerlendir.';

  @override
  String get statsAiCrossMarket => 'Çok ülkeli örnek kıyas';

  @override
  String get statsAiCompareTitle => 'Benzer bütçelere göre neredesin?';

  @override
  String get statsAiDining => 'Restoran';

  @override
  String get statsAiIncomeShare => 'Gelirindeki pay';

  @override
  String get statsAiDemoAverage => 'Demo ortalaması';

  @override
  String get statsAiYourShare => 'Senin payın';

  @override
  String statsAiBand(String low, String high) {
    return 'Örnek bandı $low–$high';
  }

  @override
  String get statsAiNoIncome => 'Kıyaslama için gelir kaydı gerekir.';

  @override
  String statsAiBenchmarkHigher(String points) {
    return 'Payın demo ortalamasından $points yüzde puan yüksek.';
  }

  @override
  String statsAiBenchmarkLower(String points) {
    return 'Payın demo ortalamasından $points yüzde puan düşük.';
  }

  @override
  String get statsAiBenchmarkEqual => 'Payın demo ortalamasıyla aynı.';

  @override
  String get statsAiAdviceTitle => 'Fino’nun önerisi';

  @override
  String get statsAiAdviceNoIncome =>
      'Gelirini eklediğinde kategori harcamalarını bütçendeki payıyla kıyaslayabilirsin.';

  @override
  String get statsAiAdviceMarket =>
      'Önce stok alışverişlerini ayır. Yüksek pay tek bir büyük sepetten geliyorsa rutin sepetini değiştirmeden önce gelecek ayı da karşılaştır.';

  @override
  String get statsAiAdviceDining =>
      'En pahalı restoran ziyaretlerinden birini evde bir öğünle değiştirmeyi dene. Özel gün harcamalarını ayırıp bir sonraki benzer dönemde farkı karşılaştır.';

  @override
  String get statsAiAdviceBelow =>
      'Eksik kayıt olup olmadığını kontrol edip düşük payı kendi bütçene göre değerlendir.';

  @override
  String get statsAiAdviceInBand =>
      'Bu kategori örnek bandında. Bir alışkanlığını değiştirmeden önce benzer alışverişlerin fiyatına bak.';

  @override
  String get statsAiBenchmarkDetails => 'Bu kıyas neye dayanıyor?';

  @override
  String statsAiBenchmarkMethod(String date) {
    return '$date tarihine kadar kayıtlı kategori gideri aylık gelire oranlandı. Karşılaştırma bandı ve ortalama örnek değerlerdir.';
  }

  @override
  String get statsAiSubscriptionLabel => 'Abonelik analizi';

  @override
  String get statsAiSubscriptionTitle => 'Ödediğine değiyor mu?';

  @override
  String get statsAiSubscriptionPick => 'İncelenecek abonelik';

  @override
  String statsAiSubscriptionUsage(String name) {
    return '$name için rapor dönemindeki kullanımın nasıldı?';
  }

  @override
  String get statsAiUsageUnknown => 'Emin değilim';

  @override
  String get statsAiUsageOften => 'Düzenli';

  @override
  String get statsAiUsageNever => 'Hiç';

  @override
  String get statsAiSubscriptionNone =>
      'İncelenecek aktif abonelik bulunmuyor.';

  @override
  String get statsAiSubscriptionInitial => 'İlk inceleme';

  @override
  String get statsAiSubscriptionPlans => 'Planı karşılaştır';

  @override
  String get statsAiSubscriptionRenewal => 'Yenilemeden önce kontrol et';

  @override
  String statsAiSubscriptionShare(String share) {
    return 'Aktif abonelik giderlerinin yaklaşık $share kadarı bu üyelikten geliyor. Kullanım sıklığını seçersen öneri buna göre değişir.';
  }

  @override
  String get statsAiSubscriptionRegular =>
      'Kullandığın özellikleri kapsayan daha uygun bir plan olup olmadığını karşılaştır.';

  @override
  String statsAiSubscriptionUnused(String amount) {
    return 'Yenileme tarihini ve iptal şartlarını kontrol et. Aynı ücretle bir yıl devam etmenin tahmini maliyeti $amount.';
  }

  @override
  String get statsAiHabitLabel => 'Alışkanlık sinyali';

  @override
  String get statsAiHabitTitle => 'Hafta sonu harcama yoğunluğu';

  @override
  String statsAiHabitSummary(String share, String days) {
    return 'Faturalar hariç harcamalarının $share kadarı hafta sonunda. Bu pay $days ayrı hafta sonu günündeki kayıtlara dayanıyor.';
  }

  @override
  String get statsAiHabitEvidence => 'Örnek işlemleri gör';

  @override
  String get statsAiHabitTry => 'Bir hafta sonu deneyi';

  @override
  String get statsAiHabitAction =>
      'Bir sonraki hafta sonundan önce alışveriş ve dışarı çıkma masraflarını ayrı planla. En büyük işlemin önceden planlanıp planlanmadığını not et.';

  @override
  String get statsAiContext => 'Harcamanın bağlamı';

  @override
  String get statsAiLargeTitle => 'Ayı tek bir işlem mi etkiledi?';

  @override
  String statsAiLargeSummary(String title, String share) {
    return '$title, faturalar hariç giderlerinin $share kadarını oluşturuyor.';
  }

  @override
  String get statsAiRecorded => 'Kayıtlı gider';

  @override
  String get statsAiWithoutPurchase => 'Bu işlem hariç';

  @override
  String get statsAiNextReport => 'Bir sonraki rapor için';

  @override
  String get statsAiLargeAdvice =>
      'İşlem tek seferlikse harcamana bir not ekle. Sonraki aylarda olağan giderlerini kıyaslarken bu farkı hatırlarsın.';

  @override
  String get statsAiAsk => 'Fino’ya sor';

  @override
  String get statsAiAskTitle => 'Biraz daha ayrıntıya in';

  @override
  String get statsAiAskBody =>
      'Bir soru seç. Yanıt rapor verilerine ve abonelik kullanım seçimine göre değişir.';

  @override
  String get statsAiQuestionSmall => 'Küçük harcamalarım birikiyor mu?';

  @override
  String get statsAiQuestionRoutine =>
      'Bu gideri gelecek aya da yazmalı mıyım?';

  @override
  String get statsAiQuestionPriority => 'İlk hangi adımı deneyeyim?';

  @override
  String statsAiAnswerSmall(String total, String count, String average) {
    return '$count kahve işleminde toplam $total harcadın. Bir kahve alışverişini azaltmayı denersen $average ortalamayı başlangıç ölçüsü olarak kullanabilirsin.';
  }

  @override
  String get statsAiAnswerSmallMissing =>
      'Bir örüntü çıkarmak için yeterli kahve kaydı yok. Benzer alışverişleri aynı kategoriye kaydet.';

  @override
  String statsAiAnswerRoutine(String title, String amount) {
    return '$title tek başına $amount. Düzenli bir ödemeyse gelecek ayın planında yer aç. Tek seferlikse olağan giderlerini bu işlem hariç karşılaştır.';
  }

  @override
  String get statsAiAnswerRoutineMissing =>
      'Tek başına öne çıkan bir işlem yok. Düzenli ödemeleri ayırıp esnek harcamaları tamamlanmış aylara göre karşılaştır.';

  @override
  String statsAiAnswerPriority(String name) {
    return 'İlk olarak $name yenilemesini kontrol et. Rapor döneminde kullanmadığını belirttin.';
  }

  @override
  String get statsAiAnswerPriorityDefault =>
      'Bir düzenli gider seçip sonraki yenilemeden önce ne sıklıkla kullandığını not et.';

  @override
  String get statsAiDataNote =>
      'Karşılaştırma değerleri örnektir. Öneriler rapordaki kayıtlara göre değişir.';

  @override
  String get entryDebtTitle => 'Borcunun ne kadarı kaldı?';

  @override
  String get entryDebtDetail =>
      'Her ödemeyle kalan tutarı ve sıradaki vadeyi gör.';

  @override
  String get entryStatsTitle => 'En çok hangi gün harcadın?';

  @override
  String get entryStatsDetail =>
      'Haftalık zirveni bul, kategorileri geçen ayla karşılaştır.';

  @override
  String get entryWeek => 'Haftalık harcama';

  @override
  String get entryAiTitle => 'Harcamalarının ardını gör.';

  @override
  String get entryAiDetail =>
      'Benzer bütçelerle kıyasla ve küçük değişikliklerin etkisini keşfet.';

  @override
  String get entryAiSample => 'AI Analiz · Premium';

  @override
  String get entryDining => 'Restoran harcamaları';

  @override
  String get entryCompare => 'Benzer bütçelerle kıyaslama';

  @override
  String get entryDiningSample =>
      'Gelirinin %8’i restoranlara gidiyor. Örnek grupta bu oran %5.';

  @override
  String get entryMeal => 'Haftada bir öğünü evde dene.';

  @override
  String get firstPay => 'İlk otomatik maaş';

  @override
  String get nextPay => 'Sıradaki maaş';

  @override
  String get payDay => 'Maaş günü';

  @override
  String payDayNumber(int day) {
    return 'Ayın $day. günü';
  }

  @override
  String get payRepeat => 'Her ay tekrarlanır';

  @override
  String get payPaused => 'Otomatik maaş kapalı';

  @override
  String get openingAmount => 'Mevcut bakiyen';

  @override
  String get openingOptional => 'İsteğe bağlı';

  @override
  String get openingHint =>
      'Bugün kullanabildiğin tutarı yaz. Bu bakiye aylık gelirine dahil edilmez.';

  @override
  String get openingTitle => 'Başlangıç bakiyesi';

  @override
  String get openingInvalid => 'Geçerli bir bakiye gir.';

  @override
  String get financeCategoryFuel => 'Yakıt';

  @override
  String get financeCategoryCar => 'Otomobil';

  @override
  String get financeCategoryClothing => 'Giyim';

  @override
  String get financeCategoryTechnology => 'Teknoloji';

  @override
  String get financeCategoryRent => 'Kira';

  @override
  String get financeCategoryPhoneInternet => 'Telefon ve internet';

  @override
  String get financeCategoryHealth => 'Sağlık';

  @override
  String get financeCategoryEntertainment => 'Eğlence';

  @override
  String get financeCategorySports => 'Spor';

  @override
  String get financeCategoryGift => 'Hediye';

  @override
  String get financeCategoryFamily => 'Aile';

  @override
  String get financeCategorySubscription => 'Abonelik';

  @override
  String get financeCategoryBonus => 'Prim';

  @override
  String get financeCategoryFreelance => 'Serbest iş';

  @override
  String get financeCategoryBusiness => 'İş geliri';

  @override
  String get financeCategoryInvestment => 'Yatırım';

  @override
  String get financeCategoryRental => 'Kira geliri';

  @override
  String get financeCategoryIncomeGift => 'Alınan hediye';

  @override
  String get financeCategoryIncomeOther => 'Diğer gelir';

  @override
  String get financeCategoryAdjustment => 'Bakiye düzeltmesi';

  @override
  String get financeLoadFailed =>
      'Hesap bilgileri yüklenemedi. Lütfen tekrar dene.';

  @override
  String get homeLoading => 'Hesap bilgilerin yükleniyor';

  @override
  String get homeRefreshFailed =>
      'Bilgiler yenilenemedi. Önceki verilerin gösteriliyor.';

  @override
  String get quickAddUnconfirmed => 'Kayıt doğrulanamadı';

  @override
  String get quickAddRetryHint =>
      'Aynı işlemi iki kez eklemeden doğrulamak için tekrar dene. Yeni bir işlem başlatmadan önce geçmişini kontrol et.';

  @override
  String get quickAddStartNew => 'Ayrı bir işlem başlat';

  @override
  String get financeWriteFailed =>
      'Değişiklik doğrulanamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get financeAdjust => 'Bakiyeyi düzelt';

  @override
  String get financeTarget => 'Güncel bakiye';

  @override
  String get financeAdjustHint =>
      'Yalnızca fark kaydedilir. Gelir ve gider hesaplarına dahil edilmez.';

  @override
  String get financeLoadMore => 'Önceki işlemleri yükle';

  @override
  String get financeSaved => 'Bakiye güncellendi';

  @override
  String get financeAdjustSame => 'Farklı bir bakiye gir.';

  @override
  String get financeAmount => 'Tutar';

  @override
  String get balanceTitle => 'Bakiye';

  @override
  String get availableBalance => 'Kullanılabilir bakiye';

  @override
  String get extraIncome => 'Ek gelir';

  @override
  String get incomeName => 'Gelir adı';

  @override
  String get goalsActive => 'Aktif';

  @override
  String get goalsDone => 'Tamamlananlar';

  @override
  String get goalDone => 'Tamamlandı';

  @override
  String get goalMark => 'Tamamlandı olarak işaretle';

  @override
  String get goalConfirm =>
      'Hedefin tamamlananlara taşınacak. Birikimin ve bakiyen değişmeyecek.';

  @override
  String get goalComplete => 'Hedefi tamamla';

  @override
  String get goalsDoneEmpty => 'Henüz tamamlanan hedef yok';

  @override
  String get goalStartingHint =>
      'Başlangıç bakiyesi daha önce biriktirdiğin paradır. Ana bakiyenden düşülmez.';

  @override
  String get goalHistory => 'Hareketler';

  @override
  String get goalWithdraw => 'Para çek';

  @override
  String get goalAll => 'Tamamını çek';

  @override
  String get goalAfter => 'Yeni birikim';

  @override
  String get goalMoveHint => 'Bakiyenden düşer. Günlük limitini etkilemez.';

  @override
  String get goalOutHint => 'Ana bakiyene döner. Gelir sayılmaz.';

  @override
  String get goalError => 'Kullanılabilir tutar içinde bir miktar gir.';

  @override
  String get goalAdded => 'Eklendi';

  @override
  String get goalTaken => 'Çekildi';

  @override
  String get goalActivity => 'Birikim hareketleri';

  @override
  String get goalTotal => 'Toplam birikim';

  @override
  String get goalLink => 'Hedefler';

  @override
  String get debtTitle => 'Borçlar';

  @override
  String get debtHeader => 'Borç ve alacaklar';

  @override
  String get debtTab => 'Borçlarım';

  @override
  String get creditTab => 'Alacaklarım';

  @override
  String get debtOutstanding => 'Kalan borç';

  @override
  String get creditOutstanding => 'Kalan alacak';

  @override
  String debtOpen(int count) {
    return '$count açık kayıt';
  }

  @override
  String get debtPaid => 'Ödendi';

  @override
  String get creditPaid => 'Alındı';

  @override
  String get debtTotal => 'Toplam';

  @override
  String get debtRepaid => 'Ödenen';

  @override
  String get creditRepaid => 'Tahsil edilen';

  @override
  String get debtNext => 'Sıradaki vade';

  @override
  String get debtTrack => 'Borç ve alacaklarını takip et';

  @override
  String get debtLate => 'Geciken ödeme';

  @override
  String get debtClosed => 'Kapandı';

  @override
  String get paidOffDebts => 'Ödenmiş borçlar';

  @override
  String get collectedReceivables => 'Tahsil edilmiş alacaklar';

  @override
  String get debtOverdue => 'Gecikti';

  @override
  String get debtRemaining => 'Kalan';

  @override
  String get debtProgress => 'Ödenen / Toplam';

  @override
  String get creditProgress => 'Alınan / Toplam';

  @override
  String get debtPay => 'Ödeme ekle';

  @override
  String get creditPay => 'Tahsilat ekle';

  @override
  String get debtEmpty => 'Henüz kayıt yok';

  @override
  String get debtEmptyHint => 'Tutarı ve vade tarihini ekleyerek başla.';

  @override
  String get debtFirst => 'İlk kaydı oluştur';

  @override
  String get debtEdit => 'Kaydı düzenle';

  @override
  String get newCredit => 'Yeni alacak';

  @override
  String get newDebt => 'Yeni borç';

  @override
  String get debtName => 'Kişi veya kurum';

  @override
  String get debtNameHint => 'Örn. Eğitim kredisi';

  @override
  String get debtAmount => 'Toplam tutar';

  @override
  String get moneyAmount => 'Tutar';

  @override
  String get debtReceived => 'Alınan';

  @override
  String get debtDue => 'Vade tarihi';

  @override
  String get debtHint =>
      'Bu kayıt bakiyeni değiştirmez. Sadece eklediğin yeni ödemeler bakiyeye yansır.';

  @override
  String get debtSave => 'Kaydet';

  @override
  String get debtRemove => 'Kaydı sil';

  @override
  String get debtInvalid =>
      'Adı, tutarları ve vadeyi kontrol et. Ödenen tutar toplamı aşamaz.';

  @override
  String get debtDelete => 'Bu kaydı silmek istiyor musun?';

  @override
  String get debtKeep => 'Önceki ödemeler ve bakiye korunur.';

  @override
  String get debtHistory => 'Ödeme geçmişi';

  @override
  String get debtBefore => 'Başlangıçta ödenen';

  @override
  String get debtNoPayment => 'Henüz ödeme yok';

  @override
  String get debtAll => 'Kalanın tamamı';

  @override
  String get creditHint => 'Tahsilat bakiyene eklenir.';

  @override
  String get debtPayHint => 'Ödeme bakiyenden düşer.';

  @override
  String get debtPayInvalid => 'Tarihi ve kalan tutarı kontrol et.';

  @override
  String debtNegative(String amount) {
    return 'Bakiyen $amount olacak. Onaylamak için tekrar kaydet.';
  }

  @override
  String get statsCarry => 'Başlangıç ve devreden bakiye';

  @override
  String get statsPayments => 'Borç ödemeleri';

  @override
  String get statsCollected => 'Tahsilatlar';

  @override
  String get statsIncomeMix => 'Gelir dağılımı';

  @override
  String get statsOpeningHint => 'Başlangıç bakiyen aylık gelire dahil değil.';

  @override
  String get statsDeposits => 'Bu ay eklenen';

  @override
  String get statsWithdrawals => 'Bu ay çekilen';

  @override
  String get statsDebtShare => 'Ödenen pay';

  @override
  String get statsDebtMonth => 'Bu ay ödenen';

  @override
  String get statsCreditMonth => 'Bu ay tahsil edilen';

  @override
  String get statsIncomeDebt => 'Borç ödemelerinin aylık gelirindeki payı';

  @override
  String statsDays(int days) {
    return 'Kalan $days gün';
  }

  @override
  String get statsOverspent =>
      'Giderler geliri aştı. Paylar toplam gider üzerinden hesaplandı.';

  @override
  String get statsSampleTitle => 'Aylık Wrapped · Örnek';

  @override
  String get statsSampleBody => 'Örnek harcama hikayesini keşfet';
}
