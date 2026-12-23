# Avtomatik maaş və abunəlik sınaqları

23 dekabr 2026. Saatlar Bakı vaxtı ilə göstərilib.

## Canlı mühit

- Supabase-də `20261223114138_recurring_ledger_entries.sql` tətbiq edildi. Hər iki aktiv maaşın növbəti tarixi gələcəkdədir. İlk maaş 25 dekabra düşür. Yoxlama vaxtı aktiv abunəlik sayı sıfır idi.
- `finmanage-post-due-entries` 15:45 və 15:50-də uğurla işlədi. Ödəniş günü çatmış plan olmadığı üçün sıfır əməliyyat yazıldı. Balansla ləğv edilməmiş əməliyyatların cəmi bütün hesablarda uyğun gəldi.
- Render `finmanage-api` üçün `fc2b8b0` versiyasının yayımını 15:49-da uğurla tamamladı. Sağlamlıq sorğusu 200, sessiyasız abunəlik yaratma və dəyişmə sorğuları 401 qaytardı.
- Canlı hesabların ödəniş tarixləri sınaq üçün dəyişdirilmədi. Bu mərhələdə real cihazda yeni versiya ilə giriş və canlı hesabda faktiki avtomatik ödəniş yoxlanmayıb.

## Yerli sınaqlar

| Yoxlama | Nəticə |
| --- | --- |
| Flutter və Dart | 75 test keçdi. `dart analyze lib test` problem tapmadı. |
| Node.js | 25 test keçdi. |
| Müvəqqəti PostgreSQL (PGlite) | Bütün miqrasiyalardan sonra `finance`, `limits_and_transfers`, `subscriptions` və `recurring` SQL sınaqları keçdi. Cron əvəzinə funksiyalar birbaşa çağırıldı. |
| Abunəliklərin idarəsi | Həftəlik, aylıq, rüblük və illik planların yaradılması, eyni sorğunun təkrarı, dəyişdirilməsi, dayandırılması, bərpası və silinməsi zamanı başlanğıc balans dəyişmədi. |
| Yerli HTTP və PostgreSQL | 100,00 + 1 000,00 − 12,99 = 1 087,01. İkinci çağırışda yeni əməliyyat yaranmadı. Xərci siləndə 1 100,00, eyni qeydi bərpa edəndə 1 087,01 alındı. |
| Yük sınağı | 502 hesabda 501 maaş və 502 abunəlik üçün ardıcıl çağırışlar 1 000, 3 və 0 qeyd yaratdı. Mənfi balans və bir hesabda söndürülmüş maaş yoxlanıldı. |
| Təqvim | Ayın 31-i, fevralın 29-u, il keçidi, Bakı vaxtı ilə gecə yarısı, eyni ayda maaş gününün dəyişməsi və fasilədən sonra buraxılmış həftələr yoxlanıldı. |
| Flutter ekranları | Tətbiqə qayıdış, ilk yeniləmənin uğursuz olub növbəti cəhddə bərpası, ilk tarix seçimi və abunəliyin xərclərdə bir dəfə hesablanması yoxlanıldı. |

HTTP və yük sınaqları yerli müvəqqəti mühitdə aparılıb. Flutter və SQL sınaqları layihədə saxlanılır. Əməliyyat tarixçəsi cihazın saat qurşağını istifadə edir. Bakıdan fərqli saat qurşağında ay keçidini real cihazda ayrıca yoxlamaq lazımdır.

## Avtomatik təmizləmə

`finmanage-purge-voided-transactions` 23 dekabr saat 03:00-da uğurla işlədi. Həmin anda 168 saatı tamamlamış və bazada qalmış əməliyyat sayı sıfırdır. Cədvəlin ümumi silinmə sayğacı 48 göstərir. Son icrada neçə sətrin silindiyi ayrıca qeydə alınmayıb.

| Ləğv vaxtı | 168 saatın tamamlanması | Bərpa edilməsə gözlənilən təmizləmə |
| --- | --- | --- |
| 16 dekabr 11:24 | 23 dekabr 11:24 | 24 dekabr 03:00 |
| 17 dekabr 14:51 | 24 dekabr 14:51 | 25 dekabr 03:00 |

Bir arxivlənmiş borc və bir yığım hədəfi qalır. Bu tapşırıq yalnız `transactions.voided_at` sahəsinə baxır. Əl ilə təmizləmə aparılmadı.
