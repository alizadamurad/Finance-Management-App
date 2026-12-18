# Finmanage · Android emulyator sınağı · 18 dekabr 2026

Pixel 4a, Android 16 (API 36), 1080 × 2340, sıxlıq 440 dpi. İlkin sistem şrift əmsalı 1,0. Cari `c2b41bf` versiyasının Flutter kodundan ayrıca `com.example.finmanage.qa` debug paketi yığıldı. Fiziki telefonda sınaq aparılmadı. Canlı Supabase hesabına yazılmadı.

**Emulyatordakı əsas paketin bərpası.** İlk inteqrasiya sınağının sonunda saat 15:06-da Flutter-in avtomatik təmizləməsi əsas `com.example.finmanage` paketini sildi. Ayrı QA paketinin `applicationId` dəyəri düzgün idi, amma `namespace` əsas tətbiqlə eyni qalmışdı. Flutter ilk APK mövcud olmayanda paket adını manifestdən və ya `namespace` dəyərindən təyin edir. Sonradan təmizləmədə bu ilkin identifikator işlədilir. Android jurnalı əsas paketin tam silindiyini təsdiqlədi.

Əsas tətbiq cari mənbədən standart Render ünvanı ilə yenidən yığıldı və quraşdırıldı. Onboarding ekranı açıldı. Əvvəlki sessiya bərpa olunmadı. Yalnız emulyatorda saxlanılan seçimlər və məlumatlar itmiş ola bilər. İstifadəçinin hesabına yenidən giriş edilmədi. Müvəqqəti QA paketinin `namespace` dəyəri düzəldildi. Gələcəkdə ayrıca AVD istifadə etmək, `namespace` ilə `applicationId` dəyərlərinin hər ikisini yoxlamaq və `flutter test --no-uninstall` işlətmək lazımdır. Sonda yalnız dəqiq müəyyən edilmiş QA paketi silinməlidir.

## Metod

- 42 inteqrasiya ssenarisi emulyatorda 3 dəqiqə 4 saniyəyə tamamlandı. Android-də tətbiqin ekranları, formaları, Flutter kontrollerləri və repozitoriyaları işlədildi. Bu mərhələdə yaddaş və HTTP cavabları test daxilində idarə olundu. Bəzi ssenarilərdə nəticələr jurnala yazılıb müqayisə olunur. Testin keçməsi müşahidə edilən hər davranışın düzgün olması demək deyil.
- Ayrı mərhələdə HTTP üzərindən layihənin Node.js giriş və maliyyə kodu, yeddi miqrasiya tətbiq edilmiş müvəqqəti PostgreSQL (PGlite) və Android yaddaşı istifadə edildi. Supabase Auth və PostgREST interfeysləri lokaldır. Həqiqi e-poçt və ya Google hesabı tələb olunmadı.
- [Əvvəlki hesabat](QA_HOST_2026-12-17.md) ilə eyni nömrələr saxlanılıb. Aşağıdakı idarə olunan şəbəkə testləri ehtimal olunan ardıcıllığı təkrarlayır. Canlı şəbəkədə başvermə tezliyi ölçülməyib.

## Emulyatorda təkrarlanan əsas problemlər

| Kod | Nəticə və təkrarlama |
| --- | --- |
| F15 · Yüksək | 100 ₼ balansla aşağı dartıb yenilə. Köhnə hesab cavabından sonra 15 ₼ xərc əlavə et. Yeni tarixçə yazma cavabından əvvəl gəlsin. Ekranda xərc 15 ₼, balans 100 ₼ qaldı. Növbəti yeniləmədə 85 ₼ oldu. 5 ₼ borc ödənişində də siyahıda bir əməliyyat göründü, borcun ödənmiş hissəsi 0 ₼, balans 100 ₼ qaldı. Yeniləmə onları 5 ₼ və 95 ₼ etdi. |
| F16 · Yüksək | Server 12,35 ₼ xərci yazıb 503 qaytaranda açıq formada təkrar cəhd bir qeyd saxladı. Formanı bağlayıb məlumatı yenidən daxil etdikdə iki qeyd yarandı. Ekran 87,65 ₼, sınaq serveri 75,30 ₼ göstərdi. Yeniləmədən sonra ekranda da 75,30 ₼ oldu. Normal şəraitdə beş sürətli toxunuş bir yazma yaratdı. |
| F17 · Yüksək | 17 dekabrdan qalmış sessiya vəziyyəti verildi, tətbiq Android-in Home düyməsi ilə arxa plana keçirilib 18 dekabrda geri açıldı. Tarix seçmədən 9 ₼ yazanda əməliyyat 17 dekabra düşdü. Bugünkü xərc əvvəl 9 ₼, yeniləmədən sonra 0 ₼ göründü. Sistemin saatı dəyişdirilmədi, real gecə yarısı gözlənilmədi. |
| F18 · Orta | `alpha` xərci olan hesabda `zzz` axtar, abunəliklərə keçib geri qayıt. Axtarış sahəsi boş görünür, uyğun nəticə tapılmır. Bir hərf yazıb siləndə siyahı qayıdır. |
| F20 · Orta | AZN-dən USD-yə və türk dilinə keçəndə profil maaşı **1.200 ₼**, yenilənmiş ana səhifə **$1.200** göstərdi. Balans 87,66 və gündəlik limit 50 say olaraq eyni qaldı. |

## Digər müşahidələr

| Mövzu | Android nəticəsi |
| --- | --- |
| F01–F03 | 75 → 120 ₼ balans düzəlişi yeniləmədən sonra qaldı. 20,45 ₼ limit düzgün saxlandı. Keçən aya aid 20 ₼ ödəniş balansı azaltdı və bu ayın ödənişinə daxil olmadı. |
| F04 | 12,99 ₼ abunəlik adi yeniləmədən sonra qaldı. Tətbiqin vəziyyəti sıfırdan qurulanda 0 oldu. Abunəliklərin daimi saxlanması hələ yoxdur. |
| F05 | 100 ₼ balansda 150,23 ₼ yeni xərc ikinci təsdiqlə keçdi. 2,05 ₼ xərci 130 ₼-ə dəyişəndə ilk təsdiqlə balans −30 ₼ oldu. |
| F06–F08 | 10 ₼ limit və 10 ₼ xərc ana səhifədə aşım, statistikada uğurlu gün sayıldı. Ardıcıl 7 gündə 1 ₼ xərc və 10 ₼ limit üçün cari və ən yaxşı seriya 1 gün, 30 günlük göstərici 100% oldu. Limitin tətbiq olunmadığı günlər ayrıca seçilmir. |
| F09–F10 | Abunəlik olmadan yenilənmə bildirişi var. Oxunmamış sayğac bu hesabda əvvəldən 0 idi. Boş hesabın noyabr arxivində nümunə gəlir 62 000 ₼ və xərc 10 570 ₼ göründü. AI önizləməsi nümunə kimi göstərildi, AI arxivində üç ay kilidli idi. |
| F11–F12 | 32 səhifə keçidində ilk 4 sorğuya əlavə sorğu gəlmədi. 1 000 əməliyyatda axtarış və bağlantı bərpası işlədi. 25 paralel yeniləmə 23 sorğuda birləşdi. 1 000 qeyd üçün tarixçə 20 ardıcıl səhifə istədi. 50 və 200 qeyddə 1 və 4 səhifə alındı. |
| F14 | Eyni dəqiqədəki iki əməliyyatın sırası yeniləmədə dəyişdi. Fərqli UUID-lərin ilk rəqəmləri əvvəl 1, 5, sonra 5, 1 idi. |
| Qəpik və tarixçə | 100 dəfə 0,01 ₼ xərc, 0,01 ₼ yığım və 0,01 ₼ ödənişdən sonra 97 ₼ qaldı. Hər üçü ayrıca 1 ₼ idi. 58 köhnə borc ödənişi tam oxundu. |
| Forması yoxlanılan funksiyalar | Demo giriş və çıxış, etibarsız qeydiyyat və giriş, 3 tema, dil, profil adı, maaşın 31 və 32-ci günləri, Unicode mətn, xərc əlavə etmə, redaktə, silmə, geri qaytarma, gəlir, limit, balans, abunəlik əlavə etmə, dəyişmə və silmə, yığımın tamamlanması, tam çıxarış, borc ödənişi və alacağın tam yığılması. |

## Android, Node.js və lokal PostgreSQL ilə nəticələr

Android tətbiqi yerli API-yə qoşuldu. Qeydiyyat üçün sınaq Auth xidməti təsdiqlənmiş sessiya qaytardı. Maaş boş saxlanıldıqda növbəti mərhələyə keçmədi. Maaş 1 500,50 ₺, başlanğıc balans 250,75 ₺ və gündəlik limit 22,30 ₺ seçildi. Bu hesab TRY istifadə edir. İlk 42 ssenarinin əsas sınaq valyutası AZN idi.

| Əməliyyat | Balans, ₺ |
| --- | ---: |
| İlkin balans, maaş ayrıca əlavə olunmadı | 250,75 |
| 14,28 xərc | 236,47 |
| Xərci silmək | 250,75 |
| Eyni ID-ni bərpa etmək | 236,47 |
| 30,33 əlavə gəlir | 266,80 |
| 15,45 yığım hədəfi yaratmaq | 266,80 |
| Hədəfi tamamlamaq üçün 15,45 köçürmək | 251,35 |
| Yığımdan hamısını çıxarmaq | 266,80 |
| 18,76 borc yaratmaq və tam ödəmək | 248,04 |
| 18,76 alacaq yaratmaq və tam toplamaq | 266,80 |
| Mənfi balans düzəlişi | −2,05 |
| Müsbət düzəliş və sessiyanı bərpa etmək | 123,45 |

- 47 ölçmədə hesab balansı ilə aktiv əməliyyatların cəmi arasında fərq tapılmadı. Son vəziyyət 9 aktiv qeyd, 0 ləğv edilmiş qeyd və 12 345 qəpik idi. Adi ardıcıl əməliyyatlarda ekrandakı balans hər yeniləmədən sonra eyni qaldı. F15 ayrıca, gecikmələri idarə edilən sınaqda təkrarlandı.
- Ana səhifə aylıq xərcdə 14,28 + 18,76 = 33,04 ₺, gündəlik xərcdə yalnız 14,28 ₺ göstərdi. Borc ödənişi aylıq xərcə daxil oldu. Alacağın geri alınması gəliri artırmadı. Məbləğləri şərh etmək üçün bu qaydanı məhsulda izah etmək faydalıdır. [Ana səhifə](qa/2026-12-18/home.png)
- Profil adı Əli QA olaraq dəyişdirildi. Yenidən açılışda salamlamada Əli, balansda 123,45 ₺, limitdə 22,30 ₺ göründü. Çıxış giriş səhifəsini açdı. Səhv şifrə 401 qaytardı və uyğun mesaj göründü. Şifrə bərpa sorğusunun qəbul mesajı göstərildi. Düzgün sınaq şifrəsi ilə giriş uğurlu oldu.
- İlk API sınağında test skripti gəlir formasında üçüncü mətn sahəsini axtardı. Həmin ekranda iki sahə var idi. Sınağın seçicisi düzəldildi və eyni bazadan davam edən sınaq gəlir, yığım, borc, balans və profil addımlarını keçdi. Bu indeks xətası test skriptinə aid idi.

## Yeni tapıntılar

### F21 · Yüksək · Biometrik kilid aktiv göstərilir, açılışda təsdiq yoxdur

Android profilində “Face ID Lock” başlanğıcdan aktiv görünür. Tətbiq açılarkən sistem biometrik təsdiq istəmədi və hesab açıldı. `profile_screen.dart` daxilində `_faceId` ilkin dəyəri true olan yerli seçimdir. Dəyişiklik yalnız `setState` çağırır. Hazırkı seçim kilid təmin etmir. Biometrik dəstək və aktivləşdirmə yoxlanana qədər aktiv kilid təəssüratı aradan qaldırılmalıdır. [Profil](qa/2026-12-18/profile.png)

### F22 · Orta · Bildiriş seçimləri saxlanmır

Limit xəbərdarlığı, abunəlik xatırlatması, həftəlik AI xülasəsi və biometrik kilid inteqrasiya sınağında söndürüldü. Tətbiqin kök hissəsi yenidən qurulanda dördü də aktiv oldu. Eyni sınaqda qaranlıq tema saxlandı. Android-də ayrıca üç bildiriş seçimi söndürülüb proses tam bağlandı. Təkrar açılışdan sonra hamısı aktiv idi. Bu sınaqda real push göndərişi aparılmadı.

### F23 · Buraxılışdan əvvəl · Profilin bəzi düymələri yalnız önizləmə açır

CSV, PDF, istifadə şərtləri, məxfilik, fərdi məlumat bildirişi və yardım bölmələrinə toxunuldu. Hazırda hamısında gələcəkdə qoşulacağı barədə eyni mətn göstərilir. Fayl və ya məzmun açılmır. Kodda bu düymələr `_showPreviewMessage` funksiyasına bağlıdır.

## Ekran və açılış

- **F13 təsdiqləndi.** Android-in sistem şrifti 200% olanda alt menyu 6 məntiqi piksel daşdı. Tarix və gündəlik limit mətnləri də kəsildi. [Ekran görüntüsü](qa/2026-12-18/font-200.png)
- **F19 açıq qalır.** Ekran 880 × 1562 fiziki pikselə gətirildi (təxminən 320 × 568 məntiqi piksel). Sistem klaviaturası üçün ayrılmış sahə 0 piksel oldu. Əvvəlki lokal testdəki 300 piksellik klaviatura şərti burada alınmadı. Real kiçik cihazda təkrar yoxlanmalıdır.
- **Qara ekran müşahidəsi.** QA və bərpa edilmiş əsas debug tətbiqi açılarkən emulyatorda bəzən yalnız naviqasiya xətti göründü. QA nüsxəsində ilk Flutter kadrının çəkildiyi jurnalda təsdiqləndi. Android pəncərəsi bir yoxlamada `HAS_DRAWN` və `shown=false` göstərdi. Emulyator ekranını söndürüb yandırmaqla görüntü qayıtdı. Səbəbin tətbiqə və ya emulyatora aid olduğu dəqiq təsdiqlənməyib. Fiziki cihazda debug və release açılışları müqayisə edilməlidir.
- Sistem parametrləri əvvəlki vəziyyətinə qaytarıldı (1080 × 2340, 440 dpi, şrift 1,0, aparat klaviaturası ilə ekran klaviaturası seçimi 0). Test API-si dayandırıldı, port yönləndirməsi və müvəqqəti QA paketi silindi.

## Yoxlanılmayan hissələr

Canlı Supabase Auth, Google hesab seçimi, real e-poçt və linklər, Render gecikməsi, Cron, push, həqiqi AI, satınalma, iOS, fiziki cihaz və release performansı bu nəticələrə daxil deyil. Müvəqqəti jurnallar `build/qa18/` içindədir. Flutter-in təmizləmə əmri həmin qovluğu silə bilər.
