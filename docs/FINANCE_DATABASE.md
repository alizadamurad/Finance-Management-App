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
| DELETE /api/v1/transactions/{id} | İşlemi geçmişten kaldırır ve bakiyeye etkisini geri alır. |
| POST /api/v1/transactions/{id}/restore | Boş JSON nesnesi `{}` ile aynı işlemi 7 gün içinde geri yükler. |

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

Düzeltmede sadece `target_balance_minor` ile hedef bakiyeyi gönder. Hesap satırı kilitlenir ve fark yazılır. Aynı bakiyeye düzeltme gönderme. Açılış ve düzeltme kayıtları değiştirilemez. Düzenlenen işlemlerde yalnızca fark bakiyeye yansır.

Geçmişte ve raporlarda `voided_at is null` filtresini uygula. Sayfalama için `(occurred_at, id)` ikilisini azalan sırada kullan. Bakiyeyi denetlemek için aktif işlemlerin `amount_minor` toplamını `accounts.balance_minor` ile karşılaştır. Açılış ve düzeltme satırlarını aylık gelir, gider ve günlük limit hesaplarına katma.

## Silme ve geri alma

Silme zamanını PostgreSQL belirler. Geri alma aynı satırda `voided_at` alanını temizler. İşlemin kimliği, tutarı, tarihi ve notu korunur. Silme veya geri alma sırasında diğer alanlar değiştirilemez. Kullanıcıya ait olmayan, süresi dolan veya zaten geri yüklenen işlemler için geri alma isteği 404 döner.

Supabase Cron görevi `finmanage-purge-voided-transactions` her gün 23.00 UTC'de (Bakü saatiyle 03.00) çalışır. Silinmesinin üzerinden en az 168 saat geçen satırları kalıcı olarak kaldırır. Bu adım bakiyeyi değiştirmez. Geçiş öncesi silinenlerin süresi ilk migrasyonla başlar.

### Sürüm geçişi

`transaction_restore_and_cleanup` migrasyonu geçiş boyunca `legacy_void` tetikleyicisiyle `is_void` ve `voided_at` alanlarını eşit tutar. Yeni API yalnızca `voided_at` kullanır. Eski mobil sürümler geri alırken yeni kayıt oluşturur. Yeni mobil sürüm için `/restore` desteği gerekir.

- API geri alınacaksa `/restore` desteğini koru. Önceki API silme ve listelemede geçici sütunu kullanabilir ancak geri alma yolunu tanımaz. Bu durumda yeni istemcide geri alma başarısız olur.
- Eski API'ye geri dönüş gerekmiyorsa ve mobil dağıtım doğrulandıysa `supabase/pending/retire_is_void.sql` taslağını incele. Otomatik migrasyonlara dahil değildir. Uygulamadan önce şema yedeğini ve geri dönüşü doğrula. Taslak, alanlar tutarsızsa durur.
- Sütun kaldırıldıktan sonra eski bir API'ye dönmeden önce geçici boolean alanını `voided_at is not null` değerinden yeniden oluştur. Eski indeks, sütun güncelleme izni ve `legacy_void` tetikleyicisini geri yükle. Kalıcı olarak temizlenmiş satırlar bu işlemle kurtarılamaz.

## Kategoriler

`categories` tablosunu `direction` ile filtreleyip `sort_order` ile sırala. 19 gider seçeneğine abonelik, 8 gelir seçeneğine maaş dahildir. İşlemde `(kind, category_code)` birlikte doğrulanır. Çeviriler Flutter ARB dosyalarında, ikonlar uygulamada tutulur. Kullanıcılar katalog üzerinde değişiklik yapamaz.

Birikim ve borç türleri şemada ayrılmıştır. İlgili hesaplarla ilişki kurulana kadar kullanıcılar bu türlerde kayıt açamaz. Otomatik maaş ve abonelik zamanlaması henüz kurulmadı.

## Test

Dağıtımdan sonra salt okunur `supabase/tests/verify_finance.sql` kontrolü 19 gider, 8 gelir kategorisi ve RLS etkin 4 tablo göstermelidir. Eksik kurulum, tutarsız bakiye ve açık tetikleyici sayıları 0, doğrudan bakiye yazma ve anonim okuma izinleri `false` olmalıdır.

Tüm migrasyonların uygulandığı geçici bir Supabase veritabanında `psql -v ON_ERROR_STOP=1 -f supabase/tests/finance.sql` çalıştır. Test iki geçici kullanıcıyla sahiplik, kayıt tekrarı, eksi bakiye, düzenleme, silme, geri alma, süre sonu, temizlik ve düzeltme kurallarını sınar. Sonunda işlemi geri alır.
