# Finmanage · Android abunəlik sınağı · 23 dekabr 2026

Pixel 4a emulyatoru, Android 16, debug versiyası. Sınaq nüsxəsi `com.example.finmanage.subqa` kimi quraşdırıldı. Əsas paket `com.example.finmanage` olaraq qaldı. İstifadəçinin canlı hesabında əməliyyat aparılmadı.

Flutter tətbiqi Android-in öz yaddaşı ilə işlədi. HTTP sorğuları layihənin Node.js kodundan keçdi. Lokal PostgreSQL (PGlite) bazasında səkkiz miqrasiya tətbiq edildi. Auth və PostgREST üçün lokal sınaq interfeysləri istifadə olundu. Canlı Render və Supabase ilə tam giriş axını bu sınağa daxil deyil.

## F24 · Server abunəliyi saxlayandan sonra cavab itir

İlk sınaqda serverə 12,99 ₺ aylıq abunəlik göndərildi. Sınaq serveri bazaya yazdıqdan sonra qəsdən HTTP 503 qaytardı. Tətbiqdə qeyd sayı 0, bazada 1 idi. Həmin formanı bağlamadan təkrar cəhd etdikdə eyni identifikator göndərildi. PostgreSQL təkrar əlavəni 23505 kodu ilə dayandırdı. API mövcud qeydi qaytardı. Dublikat yaranmadı, amma istifadəçi özü təkrar cəhd etməli oldu.

Düzəlişdən sonra tətbiq qeyri-müəyyən cavab alanda hesabı yenidən oxuyur. Yalnız eyni identifikator və sorğuda göndərilən sahələr uyğun gələndə yazmanı təsdiqləyir. Silmə üçün siyahıda həmin qeyd olmamalıdır. Bağlantı yoxdursa və vəziyyət təsdiqlənə bilmirsə, əməliyyat uğurlu kimi göstərilmir.

## Ssenarilər

| Addım | Nəticə |
|---|---|
| Ayın 32-ci günü, sonra 31-ci günü | 32 qəbul edilmədi. 31 qəbul edildi. |
| Qiymət və vəziyyət | Serverin yazmadan qaytardığı 503 abunəliyi dayandırmadı. Sonrakı cəhd uğurlu oldu. Dayandırılmış plan 9,75 ₺-ə redaktə edildi. |
| Birinci yenidən açılış | Sessiya, qiymət və dayandırılmış vəziyyət saxlandı. Aktiv aylıq cəm 0 oldu. |
| Dörd ödəniş dövrü | Aylıq 9,75 ₺, həftəlik 12 ₺, rüblük 30 ₺ və illik 120 ₺ üçün aylıq təxmin 81,75 ₺ oldu. Həftəlik hesablamada ildə 52 ödəniş götürülür. |
| İkinci yenidən açılış | Dörd plan və cəm saxlandı. Silmədən imtina heç bir qeydi dəyişmədi. Təsdiqdən sonra qeydlər silindi. |
| Üçüncü yenidən açılış | Abunəlik siyahısı boş qaldı. |
| Balans | Bütün mərhələlərdə 250,75 ₺ və yalnız bir açılış əməliyyatı qaldı. Avtomatik ödəniş bu mərhələyə daxil deyil. |

## Təkrar sınaq və loqlar

Hər iki dövrədə dörd ayrı Android prosesi uğurla tamamlandı. İkinci dövrədə server bir yaratma, üç dəyişiklik və dörd silmə əməliyyatını icra etdikdən sonra qəsdən 503 qaytardı. Tətbiq hamısını əlavə yazma olmadan oxuyub yoxladı. Bazaya çatmamış rədd olunan dayandırma sorğusu xəta kimi göstərildi.

```text
14:28:32  SUBQA plans=0 monthly=0.0 balance=250.75
14:28:33  SUBQA lost-response retry single row
14:34:19  SUBQA lost-response auto verified single row
14:34:27  SUBQA pause+edit OK
14:34:48  SUBQA cold restart preserved paused state
14:35:06  SUBQA plans=4 monthly=81.75 balance=250.75
14:35:42  SUBQA delete canceled and confirmed OK
14:36:03  SUBQA empty survived restart
```

Android loqlarında tətbiqin çökməsi, Flutter istisnası və ya ekran daşması görülmədi. Açılış zamanı Choreographer 17 dəfə bir dəfəyə 31–164 kadrın buraxıldığını bildirdi. Ən böyük göstərici düzəlişdən sonrakı ilk prosesdə, abunəlik siyahısı açılmadan əvvəl qeydə alındı. Səbəb təcrid edilməyib. Real cihazda profile rejimində ayrıca ölçülməlidir.

Flutter testləri 73/73 keçdi. `dart analyze lib test` problem aşkar etmədi. Əlavə test həm serverdə saxlanıb cavabı itmiş əməliyyatı, həm də bazadakı qiymətin göndərilən qiymətlə uyğun gəlmədiyi halı yoxlayır.

Ətraflı lokal loqlar `build/subqa/` altında saxlanılıb. `phase1.log`–`phase4.log` və `server.log` ilk dövrəyə, `fixed1.log`–`fixed4.log` və `server2.log` ikinci dövrəyə aiddir. Bu fayllar Flutter layihəsi təmizlənəndə silinə bilər. Sınaq bitdikdə yalnız yeni paket silindi, port yönləndirmələri bağlandı və müvəqqəti serverlər dayandırıldı.
