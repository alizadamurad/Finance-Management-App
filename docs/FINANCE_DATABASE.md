# Finans veritabanı

Şema `supabase/migrations` altında. Mobil uygulama verileri Node.js API üzerinden alır. Finans istekleri kullanıcının Bearer erişim belirteciyle gider. Hesap ve kullanıcı kimliklerini istemci seçmez.

| API yolu | İşlev |
| --- | --- |
| POST /api/v1/account/setup | Maaş alanları, `id` ve `openingBalanceMinor` ile kurulumu tek işlemde kaydeder. Sonraki maaş değişiklikleri `PUT /api/v1/me/salary` üzerinden yapılır. |
| GET /api/v1/account | Hesap kimliği, `balanceMinor` ve `currencyCode` döner. |
| PATCH /api/v1/account/settings | Görüntü için `currencyCode` günceller. |
| POST /api/v1/account/adjust | `id` ve `targetBalanceMinor` alır. |
| GET /api/v1/categories | Yön ve sıraya göre gruplandırılmış sabit kategori kodlarını döner. |
| GET /api/v1/transactions | 1–100 arası `limit` ve isteğe bağlı `cursor` alır. Sonraki sayfaya `nextCursor` ile geçilir. |
| POST /api/v1/transactions | `id`, `kind`, `categoryCode`, işaretli `amountMinor` ve isteğe bağlı `title`, `note`, `occurredAt` alır. |
| PATCH /api/v1/transactions/{id} | Tutar, aynı tür içindeki kategori, başlık, not ve tarih değiştirilebilir. |
| DELETE /api/v1/transactions/{id} | İşlemi iptal eder. Uygulamada geri alma aynı içerikle yeni bir kayıt oluşturur. |

## Hesap kurulumu

İlk maaş kaydı aynı veritabanı işlemi içinde bir `accounts` ve bir `user_settings` satırı oluşturur. Mevcut maaşlar da aynı şekilde taşınır. Hesap kullanıcı başına tektir. Maaşı olmayan kullanıcı için mali kurulum bekler. Maaş tutarı bir tercihtir, kendiliğinden gelir kaydı oluşturmaz.

- Kullanıcının verdiği gerçek başlangıç tutarını ilk işlem olarak `opening_balance` ile kaydet. Sıfır ve negatif değerler geçerlidir. Sonraki düzeltmeler `balance_adjustment` ile yapılır.
- Para birimi ilk kez maaştan kopyalanır. Sonraki görüntü tercihi `user_settings.currency_code` alanında tutulur. Kur dönüşümü yapılmaz. Boş dil ve tema değerlerinde cihazın mevcut seçimi korunur.
- Kullanıcı silindiğinde hesap, ayarlar ve işlemler yabancı anahtarlar üzerinden silinir. Ortak kategori listesi kalır.

## İşlem yazma kuralları

Node.js, Supabase'e kullanıcının erişim belirteciyle bağlanır. Hesap kimliğini kullanıcının hesabından alır. Her yeni işlem için bir UUID üretip tekrar denemelerde aynı değeri `transactions.id` olarak kullanır. Aynı hesap ve kimlikle yinelenen kayıt `23505` döndürür. Başarı saymadan önce ilk kaydın içeriğini karşılaştır. Farklı istekleri aynı UUID ile gönderme.

| kind | amount_minor | category_code |
| --- | --- | --- |
| opening_balance | İlk bakiye | Boş |
| balance_adjustment | Veritabanı hesaplar | Boş |
| expense, subscription | Negatif | Aynı türdeki katalog kodu |
| income, salary | Pozitif | Aynı türdeki katalog kodu |

Tutarlar en küçük para biriminde işaretli tam sayıdır. Örneğin 12,50 ₼ harcama için `-1250` gönderilir. Tarih belirtilmezse veritabanı zamanı kullanılır. Gelecek tarih kabul edilmez.

Düzeltmede sadece `target_balance_minor` ile hedef bakiyeyi gönder. Hesap satırı kilitlenir ve fark yazılır. Aynı bakiyeye düzeltme gönderme. Açılış ve düzeltme kayıtları değiştirilemez. Düzenlenen işlemlerde yalnızca fark bakiyeye yansır. İptal için `is_void = true` yap. İptal geri alınamaz. İşlem kimliği tekrar kullanılamaz.

Geçmişte ve raporlarda `not is_void` filtresini uygula. Sayfalama için `(occurred_at, id)` ikilisini azalan sırada kullan. Bakiyeyi denetlemek için aktif işlemlerin `amount_minor` toplamını `accounts.balance_minor` ile karşılaştır. Açılış ve düzeltme satırlarını aylık gelir, gider ve günlük limit hesaplarına katma.

## Kategoriler

`categories` tablosunu `direction` ile filtreleyip `sort_order` ile sırala. 19 gider seçeneğine abonelik, 8 gelir seçeneğine maaş dahildir. İşlemde `(kind, category_code)` birlikte doğrulanır. Çeviriler Flutter ARB dosyalarında, ikonlar uygulamada tutulur. Kullanıcılar katalog üzerinde değişiklik yapamaz.

Birikim ve borç türleri şemada ayrılmıştır. İlgili hesaplarla ilişki kurulana kadar kullanıcılar bu türlerde kayıt açamaz. Otomatik maaş ve abonelik zamanlaması henüz kurulmadı.

## Test

Dağıtımdan sonra salt okunur `supabase/tests/verify_finance.sql` kontrolü 19 gider, 8 gelir kategorisi ve RLS etkin 4 tablo göstermelidir. Eksik kurulum, tutarsız bakiye ve açık tetikleyici sayıları 0, doğrudan bakiye yazma ve anonim okuma izinleri `false` olmalıdır.

Tüm migrasyonların uygulandığı geçici bir Supabase veritabanında `psql -v ON_ERROR_STOP=1 -f supabase/tests/finance.sql` çalıştır. Test iki geçici kullanıcıyla sahiplik, kayıt tekrarı, eksi bakiye, düzenleme, iptal ve düzeltme kurallarını sınar. Sonunda işlemi geri alır.
