# Finmanage · Android sınaq hesabatı

**16 dekabr 2026** · Android 16 emulyatoru · 1080 × 2340 px · 440 dpi · Flutter 3.47.8 · Debug

Ən vacib tapıntı balansın iki fərqli hesablanmasıdır. İstifadəçi ana səhifədə bir məbləğ görür, düzəliş pəncərəsi isə başqa məbləği əsas götürür. Gündəlik limitdə ondalıq ayırıcının itməsi və əvvəlki ayın borc ödənişinin balansa düşməməsi də rəqəmləri səhv göstərir.

## Sınağın sərhədləri

- **Canlı hesab.** Emulyatorda ana səhifəni yenilədim. Supabase jurnalında sorğuların vaxtına, yoluna və statusuna baxdım. Real maliyyə qeydləri yaratmadım, dəyişmədim və silmədim.
- **Android sınaq nüsxəsi.** Ayrı paketdə (`com.example.finmanage.qa`) tətbiqin eyni 89 Dart faylı işlədildi. Faylların məzmununu hash ilə tutuşdurdum. Hesab, sorğuların cavabları və saxlanma mühiti sınaq məlumatları ilə əvəz edildi. Düymələr, formalar, Riverpod və hesablamalar tətbiqin öz kodudur. Bəzi sınaqlarda ilkin məlumatı birbaşa tətbiqin kontrolleri ilə yaratdım.
- **Kompüterdə Flutter testləri.** Gecikən cavablar, tarix sərhədləri, səhifələmə, böyük siyahılar və müxtəlif ekran ölçüləri modelləşdirildi. Mətn sınaqlarında tətbiqin Plus Jakarta Sans şriftini yüklədim.
- **Yoxlanmayanlar.** iOS, fiziki telefon, release rejimində FPS, batareya və yaddaş sərfi, real Google hesab seçimi, yeni təsdiq və şifrə məktubları, canlı bazaya yazma və çoxistifadəçili server yükü. Nəticələr bu sahələr üçün zəmanət vermir.

## 1. Pul hesablamaları və məlumatın saxlanması

### F01 · Yüksək · Düzəlişdən sonra balans seçilən rəqəmə çatmır

**Android və Flutter testində təkrarlandı.** Balansı 100 ₼ olan hesabda yığıma 20 ₼ köçür və borca 5 ₼ ödə. Ana səhifə 75 ₼ göstərir. Balansı 120 ₼-yə düzəlt. Sınaq API-si 120 ₼ qəbul edir, ana səhifədə isə **95 ₼** qalır. Aşağı dartıb yeniləyəndə də 95 ₼ görünür.

İkinci sınaqda yalnız 20 ₼ yığıma köçürdüm. Ana səhifə 80 ₼, düzəliş pəncərəsi 100 ₼ göstərdi. 100 ₼ yazanda tətbiq məbləği dəyişməz hesab edib heç bir sorğu göndərmədi.

**Kodda müşahidə.** Düzəliş pəncərəsi `accountBalance` ilə müqayisə edir. Ana səhifədə `monthlyBalance` yerli köçürmələri də çıxır. Bu fərq istifadəçinin eyni məbləği təkrar düzəltməsinə səbəb ola bilər.

**İstinad** · `lib/features/finance/presentation/sheets/balance_adjustment_sheet.dart` 52, 73 · `lib/features/home/data/home_preview_data.dart` 380–419 · `lib/features/home/providers/home_preview_provider.dart` 99.

### F02 · Yüksək · 20,45 ₼ gündəlik limit 2 045 ₼ kimi saxlanır

**Android və Flutter testində təkrarlandı.** Ana səhifədə limit pəncərəsini aç, sahəyə bütöv şəkildə `20,45` daxil et və yadda saxla. Daxili dəyər **2045.0** olur. Sahə vergülü səssizcə silir. Rəqəm klaviaturasının vergül düyməsi olmasa belə, mətni yapışdıranda bu hal mümkündür. Tam ədəd tələb olunsa belə, istifadəçinin daxil etdiyi rəqəmi xəbərdarlıq olmadan 100 dəfə böyütmək düzgün deyil.

**Düzəldildi və yenidən yoxlanıldı.** Sahə vergül və nöqtə ilə iki ondalıq rəqəmə qədər qəbul edir. Android emulyatorunda `20,45`, `20.45`, `10.50`, `1000` və `0` daxil edib yadda saxladım. Pəncərəni yenidən açıb dəyişiklik etmədən saxlayanda bütün məbləğlər eyni qaldı. İngilis və türk dillərində widget testləri də keçdi. Sınaq eyni sessiya daxilində aparıldı.

**İstinad** · `lib/features/finance/presentation/sheets/daily_limit_sheet.dart` və `test/finance_flow_test.dart`.

### F03 · Yüksək · Keçən aya aid borc ödənişi borcu azaldır, balansı dəyişmir

**Flutter kontroller sınağı.** 100 ₼ balans və 50 ₼ ödənilməmiş borc yarat. Əvvəlki ayın son gününə 20 ₼ ödəniş yaz. Əməliyyat qəbul edilir, ödənilən məbləğ 20 ₼ olur, balans **100 ₼** qalır. Hazırkı balansdan çıxılan ödəniş üçün gözlənilən məbləğ 80 ₼-dir. İlkin balansa artıq daxil edilmiş tarixi ödənişlərin qaydası ayrıca razılaşdırılmalıdır.

**Android-də də təkrarlandı.** Sınaq API-si ilə borc qalığı dərhal 50 ₼-dən 30 ₼-ə düşdü. Balans həm ödənişdən dərhal sonra, həm də aşağı dartıb yeniləyəndən sonra 100 ₼ qaldı. Serverə yazma sorğusu getmədi.

**Borc sistemi hazırlananda nəzərə alınmalıdır.** Hazırda ödəniş yalnız Flutter-da yaradılır. Server balansı olan hesabda əvvəlki ayların qalığı `accountBalance` əsasında hesablanır. Yerli ödənişlərdən isə `_flow` yalnız cari ayı nəzərə alır. Borc API-si qoşulanda ödənişin balansda bir dəfə, aylıq statistikada isə aid olduğu ayda görünməsi yoxlanmalıdır.

**İstinad** · `lib/features/home/providers/home_preview_provider.dart` 224–254 · `lib/features/home/data/home_preview_data.dart` 358–380, 411–419.

### F04 · Yüksək · Yeniləmə ilə yeni sessiyanın nəticələri fərqlənir

**Android-də eyni sınaq hesabı və eyni server balansı ilə yoxlandı.** 100 ₼ balans, 100 ₼ günlük limit, bir yığım, bir borc, 20 ₼ yığım köçürməsi və 5 ₼ borc ödənişi.

| Mərhələ | Görünən balans | Yığım sayı | Borc sayı | Günlük limit |
|---|---:|---:|---:|---:|
| Aşağı dartıb yenilədikdən sonra | 75 ₼ | 1 | 1 | 100 ₼ |
| Tətbiq ağacını yeni sessiya vəziyyəti ilə qurduqda | 100 ₼ | 0 | 0 | 0 ₼ |

Bu, hazırkı yerli saxlanma məhdudiyyətidir. Supabase-dəki xərcin silinməsinə dair sübut yoxdur. Eyni risk abunəliklərdə də koddan görünür. Abunəlik üçün yenidən başlatma ayrıca ölçülmədi.

**İstinad** · `lib/app/finmanage_entry_flow.dart` daxilində `_EntryWorkspace` · `lib/features/home/providers/home_preview_provider.dart` · `lib/features/transactions/providers/subscription_provider.dart`.

### F05 · Orta · Mənfi balans üçün təsdiq qaydası fərqlidir

Yeni xərc əlavə edərkən 100 ₼ balansdan 150,23 ₼ çıxmaq istəyəndə Android-də ilk toxunuş xəbərdarlıq göstərdi, ikinci toxunuşdan sonra balans −50,23 ₼ oldu. Ayrı Flutter testində 100 ₼ başlanğıc balansındakı 2,05 ₼ xərci 130 ₼-yə dəyişəndə ilk toxunuşdan sonra balans −30 ₼ oldu. Mənfi balansa icazə verilməsi nəzərdə tutulub. Fərq təsdiqin yalnız yeni xərc üçün istənməsidir.

**İstinad** · `quick_add_sheet.dart` daxilində `_save` və `transaction_detail_sheet.dart` daxilində `_save`.

## 2. Statistika və istifadəçi etibarı

| ID | Səviyyə | Təkrarlama və nəticə |
|---|---|---|
| F06 | Orta | Gündəlik limit 10 ₼, bugünkü xərc 10 ₼. Flutter UI testində ana səhifə “Limit Exceeded”, statistika “1-day limit streak” göstərdi. Ana səhifə bərabərliyi aşım, statistika uğur sayır. |
| F07 | Orta | Yeddi ardıcıl günün hər birinə 1 ₼ xərc və 10 ₼ limit verildi. Statistika cari və ən yaxşı seriyanı 1 gün göstərdi. Hesabın əvvəlki günlər üzrə seriyası sıfırdan başlayır. |
| F08 | Orta | Yalnız 7 günlük əməliyyat olan nümunədə son 30 gün üçün 30/30 və 100% göstərildi. Qeyd olmayan günlər avtomatik uğur sayılır. Xərcləməsiz günün uğur sayılması dizayna uyğundur, amma hesabın və limitin başlanğıcından əvvəlki günlər də sayılır. |
| F09 | Orta | Android-də sıfır abunəlik olan hesabda bildirişlərdə “Subscription renewal coming up” göstərildi. Bildiriş hazırda sabit nümunədir. |
| F10 | Buraxılışdan əvvəl | Boş hesabda tarixçə üçün açılan bir hesabat var. Arxivdə üç nümunə ay mövcuddur. Ayrıca, real xərci olmayan modeldə AI hesabatının məlumat funksiyası 20 nümunə əməliyyat və 12 090 məbləği qaytardı. Bu, pulsuz ümumi baxışın real xərc kimi 12 090 göstərməsi demək deyil. AI və arxiv nümunə kimi işarələnib. |

**İstinadlar** · `daily_limit_card.dart` 30 · `statistics_overview_widgets.dart` 442–451, 490–491 · `home_preview_data.dart` 51 · `notifications_screen.dart` 42–68 · `statistics_report_data.dart` 101–164.

## 3. Performans və gecikmə

### F11 · Orta · 11-ci əməliyyatdan etibarən görünməyən yükləmə animasiyası aktivdir

Android sınağında ana səhifədən ayrılmadan eyni siyahını böyütdüm. Server sorğuları artıq tamamlanmışdı.

| Əməliyyat sayı | Arxa plandakı dairəvi yükləmə göstəricisi | Flutter növbəti kadrı planlayır |
|---:|---:|---|
| 10 | 0 | Xeyr |
| 11 | 1 | Bəli |
| 200 | 1 | Bəli |

Siyahı 11 və daha çox olanda ilk Android sınağında interfeysin sakitləşməsini gözləyən `pumpAndSettle` 10 saniyədə tamamlanmadı. Növbəti sınaqda 200 əməliyyat arasında axtarış işlədi. Nəticəni filtrləyib siyahını qısaldanda göstərici yox oldu. Bu, tətbiqin 10 saniyə donması demək deyil. Boşda əlavə iş görülür. Batareya sərfi ölçülməyib.

**Düzəldildi və Android-də yenidən yoxlanıldı.** Eyni emulyatorda sınaq API-si ilə həm əvvəlki, həm də yeni kodu işlətdim. Aşağıdakı nəticələrdə ekran boş dayanarkən Flutter-ın növbəti kadrı planlayıb-planlamadığını ölçdüm.

| Ssenari | Əvvəl | Sonra |
|---|---|---|
| Ana səhifə, 10 qeyd | Xeyr | Xeyr |
| Ana səhifə, 11 qeyd | Bəli | Xeyr |
| Ana səhifə, 200 qeyd | Bəli | Xeyr |
| Əməliyyatlar səhifəsi, 200 qeyd | Bəli | Xeyr |
| Əməliyyatlardan ana səhifəyə qayıdış | Bəli | Xeyr |

İlk açılışda Əməliyyatlar səhifəsi qurulmadı. 200 qeyddə axtarış işləyirdi. Aktiv mətn girişi boşdayanma ölçüsünə daxil deyil. Flutter testlərində 11-ci qeyd əlavə sorğusuz göründü. Köhnə qeydlərin sorğusunu gecikdirəndə göstərici göründü, başqa səhifəyə keçəndə animasiya dayandı. Səhifəyə qayıdanda nəticə əlavə sorğusuz göründü. İlkin tarixçə sorğuları ayrıca F12-də təsvir olunur.

**İstinad** · `lib/app/finmanage_shell.dart`, `lib/features/transactions/presentation/transactions_screen.dart` və `test/home_loading_test.dart`.

### F12 · Orta · Əməliyyat sayı artdıqca ilkin açılış uzanır

İdarə olunan Flutter sınağında bütün əməliyyatlar cari aya aid idi. Hər səhifəyə süni 100 ms gecikmə verdim. Yalnız əməliyyat tarixçəsinin sorğularını ölçdüm.

| Qeyd | Ardıcıl səhifə sorğusu | Modelləşdirilmiş gözləmə |
|---:|---:|---:|
| 50 | 1 | 100 ms |
| 200 | 4 | 400 ms |
| 1 000 | 20 | 2 000 ms |

Profil yoxlandıqdan sonra balans, kateqoriyalar və tarixçə paralel başlayır. Tarixçənin öz səhifələri ardıcıl gəlir. Cari və əvvəlki ay tamamlanana qədər alt menyu və əlavə etmə düyməsi bağlı qalır. Balansın erkən görünməsi istifadəçinin artıq xərc əlavə edə bilməsi demək deyil.

**İstinad** · `finance_repository.dart` 136–181 · `finmanage_shell.dart` 61–66.

### Digər ölçmələr

- Canlı hesabda 15:35:49, 15:35:55 və 15:36:02-də üç aşağı dartma jesti göndərildi. Supabase jurnalında iki tam sorğu qrupu göründü. Birinci qrupun qeydləri 15:35:51–58, ikincininki 15:36:04 aralığında idi. Hər iki qrupda profil, maaş, hesab, valyuta ayarları, kateqoriyalar və əməliyyatlar üçün 200 cavabı var. Birinci sorğu bitməmiş edilən ikinci jestin birləşdirilməsi ilə uyğun gəlir. Jurnal istifadəçinin tam gözləmə müddətini ölçmür.
- Android-də eyni vaxtda başladılan 25 yeniləmə cəmi 4 API sorğusu yaratdı. 5 ardıcıl yeniləmə 20 sorğu yaratdı. Simulyasiya edilmiş 503 zamanı əvvəlki balans qaldı. Xidmət bərpa edildikdə yeni balans göründü.
- 32 sürətli tab keçidi 4,824 saniyə çəkdi. İlkin 4 sorğudan əlavə sorğu yaranmadı. İlk Android sınaqlarında ana ekranın test sürücüsündə sabitləşməsi təxminən 3,59–3,96 saniyə, sonrakı təkrar qurulmalarda əsasən 0,55–0,95 saniyə çəkdi. Sınaq API-si, debug rejimi və avtomatlaşdırma daxil olduğu üçün bu rəqəmlər release açılış göstəriciləri deyil.
- Android-də 200 ardıcıl kontroller yazısı 347 ms çəkdi. Kompüterdə 1 000 yazı iki cəhddə 11,37 və 12,17 saniyə çəkdi. Bunlar lokal sınaq API-si ilə ayrı mühitlərdə ölçülüb. Hər yazıda siyahının surəti çıxarılır və yenidən sıralanır. Canlı serverə kütləvi yazı göndərilməyib.

## 4. Ekran və istifadə rahatlığı

**F13 · Orta.** Plus Jakarta Sans ilə ingilis və türk dillərində 12 ekran və mətn ölçüsü kombinasiyası yoxlandı. 390 × 720 məntiqi piksel və 200% mətn ölçüsündə alt menyu hər iki dildə aşağıya 6 piksel daşdı. 320, 360, 390 enində adi ölçüdə və 320, 390 enində 135% ölçüdə baxılan ekranlarda daşma qeydə alınmadı. Bu yoxlama bütün daxili pəncərələri əhatə etmir. İstinad · `home_bottom_navigation.dart` 106.

**F14 · Yenidən yoxlanmalı.** Eyni dəqiqədə yaradılmış iki əməliyyatın göndərilən vaxtı eyni oldu. Saat və dəqiqə saxlanır. Backend eyni vaxtı olan sətirləri ID-yə görə sıralayır. Buna görə yeniləmədən sonra sıralamanın dəyişməsi mümkündür. Canlı hesabda yer dəyişmə müşahidə edilməyib. İstinad · `finance_repository.dart` 224–237 və `backend/src/finance.js` 79–81.

## 5. İşlədiyi təsdiqlənən ssenarilər

| Sahə | Nəticə |
|---|---|
| Baza testləri | 43 Flutter və 18 Node.js testi keçdi. `dart analyze` problem tapmadı. |
| İlk istifadə | Onboarding avtomatik dəyişdi. Demo açıldı və çıxış işlədi. Boş qeydiyyat və səhv e-poçt serverə sorğu göndərmədi. Şifrə bərpa forması açıldı. |
| Xərc və gəlir | Android-də 15,23 ₼ və “Ərzaq ı ç İ 🥑” qeydi saxlandı. Xərc 29,99 ₼-yə dəyişdirildi, silindi və geri alındı. 8,05 ₼ gəlirdən sonra balans 78,06 ₼ oldu və yeniləmədən sonra qorundu. |
| Maaş və profil | 32-ci gün rədd edildi. 31-ci gün və 1 234,56 ₼ saxlandı. “Əli Işık” adı, üç tema, türk dili və ABŞ dolları seçimi yoxlandı. Valyuta seçimi balansın rəqəmini dəyişmədi. |
| Yığım və borc | 25 ₼ ilə hədəf tamamlandı. Tam çıxarışdan sonra balans bərpa olundu. 30 ₼ borca 45 ₼ ödəniş rədd edildi. 12,34 ₼ qəbul olundu, balans 87,66 ₼ oldu və tarixçə açıldı. |
| Abunəlik | Yaratma, məbləği dəyişmə və silmə sınağı keçdi. |
| Siyahılar və statistika | 200 qeyddə axtarış, ümumi baxış, tarixçə, AI önizləməsi və bildiriş filtrləri açıldı. |
| Sessiya və API | Mövcud avtomatik testlərdə sessiyanın bərpası, token yeniləməsi, maaş tələbi, uğursuz sorğu, e-poçt keçidləri, əməliyyatın eyni ID ilə bərpası və səhifə imləci yoxlandı. |

İlk avtomatlaşdırma keçidində bəzi sınaqlar arxa plandakı axtarış sahəsini, eyni adlı başlığı və ya səhv düyməni seçdi. Sınaq seçiciləri dəqiqləşdirilib təkrar yoxlandı. Bunları tətbiq xətası kimi saymadım. Son iki Android qrupunda 8 və 5 ssenari tamamlandı. Bəzi ssenarilər uyğunsuzluğu ölçmək üçün yazılmışdı, buna görə sınağın tamamlanması müşahidə olunan davranışın düzgünlüyünü təsdiqləmir.

## Müzakirə sırası

1. F01–F04 üçün istifadəçinin gördüyü balansın tərifi, yerli əməliyyatların saxlanması və əvvəlki ayların ödəniş qaydası.
2. F05–F08 üçün mənfi balans, limitə bərabərlik və seriyanın hansı tarixdən hesablanması.
3. F11–F12 üçün görünməyən animasiya və böyük tarixçənin açılışa təsiri.
4. Nümunə məlumatların istifadəçi hesabından ayrılması, böyük şrift, eyni dəqiqədə sıralama və real cihazda release sınağı.

Bu mərhələdə tətbiqin iş məntiqinə, backendə və verilənlər bazasına düzəliş edilməyib.
