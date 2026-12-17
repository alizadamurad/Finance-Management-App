# Finmanage · 17 dekabr 2026 · Android və maliyyə məlumatları

## Canlı hesabda yoxlanılanlar

Android emulyatorunda əsas tətbiqin debug versiyası, Render API-si və Supabase istifadə edildi. Fiziki telefonda dəyişiklik edilmədi. Şəxsi hesabın məbləğləri və identifikatorları bu hesabatda saxlanılmır.

| Ssenari | Nəticə |
|---|---|
| F02 və F04 · Gündəlik limit | İlkin dəyər 0 idi. 20,45 ₼ yazıldıqda Supabase-də 2045 saxlandı. Tətbiq tam bağlanıb yenidən açıldıqda məbləğ eyni idi. Əvvəlki 0 dəyəri bərpa edildi və bazada yoxlandı. |
| Sessiya və yeniləmə | Mövcud hesab yenidən açıldı. Aşağı dartıb yeniləyəndə balans dəyişmədi. |
| F11 · Əməliyyatlar | 12 aktiv qeydlə kateqoriya filtri, filtrin sıfırlanması və ilk on qeyddən sonrakı sətirlərə keçid işlədi. Bu yoxlamada kadr sayı ölçülmədi. |
| AI | Cari ayda kilidli nümunə önizləməsi, arxivdə kilidli aylar göründü. Satınalma aparılmadı. |

## Açıq problemlər

- **F09 · Orta.** Abunəlik sayı 0 ikən bildirişlərdə “Subscription renewal coming up” görünür. Real yenilənmə hadisəsi olmadan nümunə bildirişi göstərilir.
- **F10 · Orta.** Noyabr üçün bazada aktiv əməliyyat sayı 0 olduğu halda ümumi baxış arxivində gəlir, xərc, balans və abunəlik rəqəmləri görünür. “Sample archive” qeydi səhifənin sonundadır. İstifadəçi ilk ekranı öz hesabatı kimi başa düşə bilər. Real hesabda yalnız mövcud ayları göstərmək və ya boş vəziyyət açmaq məqsədəuyğundur.

## Ayrı test mühiti

- **F01, F03, F04.** Flutter testlərində server balansı, köçürmədən sonra yeniləmə, keçən aya aid borc ödənişi və uğursuz limit sorğusu yoxlanıldı. Yerli PostgreSQL sınağında hesabların ayrılığı, ilkin məbləğlər, avtomatik və əl ilə tamamlama, çıxarış, ödəniş, təhsilat, təkrar sorğu, arxivləmə və balans düzəlişi yoxlanıldı. Şəxsi hesabın tarixçəsinə yığım və borc köçürmələri yazılmadı.
- Miqrasiyadan əvvəl və sonra hesab və əməliyyat sayı eyni qaldı. Serverdə balansla əməliyyat cəmi fərqlənən hesab tapılmadı. Yeni cədvəllərdə RLS aktivdir. İstifadəçi birbaşa yığılmış və ödənilmiş məbləğ sütunlarını dəyişə bilmir.
- 49 Flutter və 21 Node.js testi keçdi. Dart analizi təmizdir. Yerli PostgreSQL sınağı PGlite ilə, pg_cron planlaşdırması olmadan aparıldı. Canlı bazada mövcud təmizləmə işinin aktiv olduğu yoxlanıldı.

## Əhatə olunmayanlar

F05–F08, F12–F14 ssenariləri tam həcmdə real hesabda təkrarlanmadı. Real hesabda kütləvi əməliyyat, mənfi balansa keçid, maaş və profil dəyişikliyi, çıxış, şifrə sıfırlama və ya iOS sınağı aparılmadı. Bu nəticələr 16 dekabr hesabatını tamamlayır.
