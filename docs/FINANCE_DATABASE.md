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

İlk maaş kaydı aynı veritabanı işlemi içinde bir `accounts` ve bir `user_settings` satırı oluşturur. Mevcut maaşlar da aynı şekilde taşınır. Hesap kullanıcı başına tektir. Maaşı olmayan kullanıcı için mali kurulum bekler. İlk kurulumda yalnızca açılış bakiyesi kaydedilir. Otomatik maaş bir sonraki ödeme gününde başlar.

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

### Sürüm uyumluluğu

`retire_is_void` migrasyonu iki alanın tutarlı olduğunu doğrular, ardından eski sütunu ve geçici senkronizasyon tetikleyicisini kaldırır. Silinme durumu yalnızca `voided_at` alanında tutulur. API sürümü `voided_at` ve `/restore` desteğini içermelidir. Eski mobil sürümler geri alırken yeni kayıt oluşturur.

Eski sütunu kullanan bir API sürümüne dönmek gerekirse önce ayrı bir migrasyonla `is_void` değerlerini `voided_at is not null` ifadesinden yeniden oluştur. Eski indeks, sütun güncelleme izni ve `legacy_void` tetikleyicisini geri yükle. Kalıcı olarak temizlenmiş satırlar bu işlemle kurtarılamaz.

## Kategoriler

`categories` tablosunu `direction` ile filtreleyip `sort_order` ile sırala. 19 gider seçeneğine abonelik, 8 gelir seçeneğine maaş dahildir. İşlemde `(kind, category_code)` birlikte doğrulanır. Çeviriler Flutter ARB dosyalarında, ikonlar uygulamada tutulur. Kullanıcılar katalog üzerinde değişiklik yapamaz.

## Abonelik planları

`subscriptions` kayıtları hesap sahibine aittir. Plan eklenmesi, düzenlenmesi, duraklatılması ve silinmesi bakiyeyi veya gerçekleşmiş giderleri değiştirmez. Silme yalnızca planı kalıcı olarak kaldırır. Önceki sürümlerde bellekte tutulan planlar için sunucuda aktarılabilecek kayıt yoktur.

| İstek | Sonuç |
| --- | --- |
| `GET /api/v1/account` | Aktif ve duraklatılmış planlar `subscriptions` dizisinde gelir. |
| `POST /api/v1/subscriptions` | İstemci aynı gönderimi yeniden denerken aynı UUID'yi kullanır. Aynı kimlikle farklı veri 409 döndürür. |
| `PATCH /api/v1/subscriptions/{id}` | Plan alanlarının tümünü günceller. Duraklatma ve sürdürme için yalnızca `active` gönderilir. |
| `DELETE /api/v1/subscriptions/{id}` | Planı siler ve kaldırılan kaydı döndürür. |

Tutar `amountMinor` alanında kuruş cinsinden taşınır. Aylık planda `renewDay` 1–31 arasındadır ve `anchorDate` boştur. Diğer dönemlerde kullanıcı ilk yenileme tarihini seçer. Tarih takvim günü olarak saklanır ve `renewDay` bu tarihin gününe eşittir. Kısa aylarda ayın son günü kullanılır, sonraki aylarda özgün gün korunur. Haftalık tahmin yılda 52 ödemeye dayanır. Duraklatılmış planlar tahminlere katılmaz.

Geçici veritabanında `supabase/tests/subscriptions.sql` hesaplar arası erişimi, plan değişikliklerini ve bakiyenin sabit kaldığını denetler.

## Otomatik maaş ve abonelikler

Supabase Cron, `finmanage-post-due-entries` görevini beş dakikada bir çalıştırır. Takvim günü `Asia/Baku` saat diliminde başlar. Uygulama kapalıyken de maaş geliri ve abonelik gideri kayda geçer. Harici ödeme veya banka transferi yapılmaz.

- Kurulumda, otomasyonun etkinleştirildiği gün ve duraklatma sonrasında ilk kayıt ileri bir tarihe planlanır. Önceki dönemler açılış bakiyesine tekrar eklenmez. Etkin bir plan için hizmet kesintisinde kaçırılan dönemler her çalıştırmada birer dönem işlenir.
- Her çalıştırmada en fazla 500 maaş ve 500 abonelik seçilir. İşlem, bakiye ve yeni tarih birlikte kaydedilir. Maaş için hesap ve ay, abonelik için hesap, plan ve tarih benzersizdir. Aynı ay maaş günü değiştirilse de ikinci otomatik maaş yazılmaz.
- `GET /api/v1/me` ve `GET /api/v1/account` yanıtlarında etkin planların tarihi `nextDueOn` alanındadır. Tarihleri yalnızca sunucu yazar. İlk kurulum yanıtında tarih yoksa Flutter ilk yenilemeye kadar takvimden hesaplar.
- İptal edilen işlem kendiliğinden yeniden oluşmaz. Manuel kayıtlar bağımsızdır. Aynı ödemeyi elle girecek kullanıcı ilgili tekrarı kapatmalıdır. Gerçek hesaplarda gider istatistiklerine yalnızca kaydedilen abonelik giderleri girer.
- `supabase/tests/recurring.sql` yalnızca geçici test veritabanında çalıştırılır. Görev tüm hesapları taradığı için canlı verilerle çalıştırılmamalıdır.

## Test

Dağıtımdan sonra salt okunur `supabase/tests/verify_finance.sql` kontrolü 19 gider, 8 gelir kategorisi ve RLS etkin 4 tablo göstermelidir. Eksik kurulum, tutarsız bakiye ve açık tetikleyici sayıları 0, doğrudan bakiye yazma ve anonim okuma izinleri `false` olmalıdır.

Tüm migrasyonların uygulandığı geçici bir Supabase veritabanında `psql -v ON_ERROR_STOP=1 -f supabase/tests/finance.sql` çalıştır. Test iki geçici kullanıcıyla sahiplik, kayıt tekrarı, eksi bakiye, düzenleme, silme, geri alma, süre sonu, temizlik ve düzeltme kurallarını sınar. Sonunda işlemi geri alır.
