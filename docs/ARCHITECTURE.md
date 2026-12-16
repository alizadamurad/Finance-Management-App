# Mimari ve Klasör Yapısı

## Yaklaşım

Özellik bazlı modüler yapı kullanılacaktır. UI, iş kuralları ve veri erişimi ayrılır; küçük özellikler için gereksiz soyutlama katmanları yaratılmaz. Finansal hesaplamalar widget build metotlarında yapılmamalıdır. Repository arayüzleri gerçek veri kaynağı veya bağımlılık ayrımı gerektiğinde eklenir.

## Hedef yapı

```text
lib/
  main.dart
  app/
    finmanage_app.dart
    routing/
  core/
    config/ errors/ formatting/ logging/ storage/ theme/ widgets/
  features/
    bootstrap/presentation/
    onboarding/{data,domain,presentation}/
    auth/{data,domain,presentation}/
    home/{data,domain,presentation}/
    transactions/{data,domain,presentation}/
    savings/{data,domain,presentation}/
    statistics/{data,domain,presentation}/
    wrapped/{data,domain,presentation}/
    ai_coach/{data,domain,presentation}/
    notifications/{data,domain,presentation}/
    profile/{data,domain,presentation}/
test/
  core/
  features/
docs/adr/
```

Feature alt dizinleri ihtiyaç oldukça `presentation/screens`, `presentation/widgets`, `domain/models`, `domain/services`, `data/repositories` gibi parçalara ayrılır. Bu şema hedef yapıdır; henüz boş özellik modülleri oluşturulmamıştır.

`SavingsScreen`, `features/savings/presentation/screens` altında tutulur. Ana sayfa birikim kartı hedef oluşturma sheet'ini açar veya bu feature ekranına yönlendirir; ekranın uygulaması `home` feature'ına taşınmaz.

## Bağımlılık yönü

- Presentation, domain kavramlarını kullanır ve uygulama durumunu gösterir.
- Domain, Flutter UI veya platform plugin'lerine bağlı olmamalıdır.
- Data katmanı kalıcı depolama/API ayrıntılarını uygular ve domain'e veri sağlar.
- Özellikler birbirlerinin iç implementasyonlarına değil, açık arayüzlerine dayanır.
- Platform erişimi ve konfigürasyon `core`/`app` sınırlarında tutulur.

## Uygulama durumu ve yerelleştirme

Uygulama durumu Riverpod ile yönetilir. Provider/Notifier'lar ekranların ihtiyaç duyduğu durumu sağlar; widget'lar provider'a gereksiz yere doğrudan bağlanmadan, mümkün olduğunca parametre ve callback alan sunum bileşenleri olarak kalır. Görünen metinler `lib/l10n` altındaki ARB kaynaklarından üretilir. Şu an İngilizce ve Türkçe desteklenir; Rusça ve Azerice yeni ARB dosyaları ve çevirileri tamamlandığında eklenir.

## Uygulama sırası ve backend

Üretim veri akışı `Flutter → Node.js HTTP API → Supabase` şeklindedir. `backend/` dizini ayrı çalıştırılır ve Supabase yapılandırmasını kendi ortam değişkenlerinden okur. Flutter veri katmanı Node.js API'nin adresini kullanır.

E-posta ile kayıt, giriş ve oturum yenileme işlemleri Node.js üzerinden Supabase Auth'a gider. Flutter'daki `AuthRepository` HTTP yanıtlarını hesap ve oturum modellerine dönüştürür. Riverpod oturum durumunu yönetir. Mobil cihazda hesap bilgileri, erişim ve yenileme belirteçleri sunucu başına tek bir kayıt olarak işletim sisteminin güvenli deposunda saklanır. Yalnızca yenileme belirteci bulunan eski kayıtlar ilk başarılı yenilemede dönüştürülür.

Kayıtlı oturum okunduğunda ana ekranın yükleme görünümü açılır. `GET /api/v1/me` doğrulanana kadar kişisel bilgiler gösterilmez. Maaş yoksa kurulum ekranına geçilir. Maaş varsa hesap, kategoriler ve işlem geçmişi paralel yüklenir. Bakiye yanıtı geldiğinde gösterilir. Gezinme ve kayıt işlemleri ilk yükleme tamamlanınca etkinleşir.

Ana ekranı aşağı çekmek profil ile finans verilerini yeniden yükler. Yenileme sırasında önceki değerler görünür kalır. Tüm istekler başarılı olduğunda ekran güncellenir. Cihazdaki limit, abonelikler, borçlar ve birikimler korunur. İşlem listesinin sonraki sayfası yeni yanıttaki imleçle alınır.

Aynı oturumdaki eşzamanlı 401 yanıtları tek bir yenileme isteğini paylaşır. Geçici bağlantı hatalarında kayıt korunur ve yeniden deneme sunulur. Kullanıcı çıkış yaptığında veya yenileme isteği `401 session_expired` döndürdüğünde kayıt silinir.

Geçici bağlantı hatasında veya HTTP 408, 502, 503 ve 504 yanıtlarında yalnızca başarısız olan GET isteği mevcut zaman aşımı süresi içinde en fazla iki kez otomatik tekrarlanır. Bu kural oturum yenileme ve finansal kayıtları değiştiren istekler için geçerli değildir.

Google girişi ve şifre yenileme PKCE kullanır. Flutter geçici doğrulayıcıyı cihazın güvenli deposunda saklar. Dönüş kodunu ve doğrulayıcıyı Node.js API'ye gönderir. Şifre yenileme yetkisi yalnızca yenileme ekranında kullanılır ve uygulama oturumuna kaydedilmez.

Yönlendirme, yerel kalıcılık ve analitik seçimleri henüz yapılmadı. Gereksinim, bakım durumu, test edilebilirlik ve platform desteği karşılaştırıldıktan sonra karar ADR ile kaydedilecektir.
