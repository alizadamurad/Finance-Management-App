# Finmanage

Finmanage, kişisel bütçe ve finans takibi için geliştirilecek Flutter mobil uygulamasıdır. Android ve iOS hedeflenir. Arayüz, kullanıcının sağladığı Fino web prototipindeki ekran düzenlerine sadık kalacak; renk paletleri mevcut `finance_management` uygulamasından taşınacaktır.

## Durum

E-posta kaydı, Google ile giriş, şifre yenileme ve oturum yönetimi Node.js API üzerinden Supabase Auth'a bağlıdır. Demo oturumu örnek verileri kullanır. Maaş, açılış bakiyesi, manuel gelir ve giderler, bakiye düzeltmeleri ve para birimi tercihi [finans API'si](docs/FINANCE_DATABASE.md) üzerinden kaydedilir.

## Başlangıç

Flutter SDK ve Android/iOS geliştirme araçlarını kurduktan sonra:

```sh
flutter pub get
flutter run
```

Android ve iOS uygulaması varsayılan olarak `https://finmanage-api.onrender.com` adresine bağlanır. Normal kullanımda bilgisayarda sunucu çalıştırman gerekmez. Bağlantıyı [servis durumu](https://finmanage-api.onrender.com/health) üzerinden kontrol edebilirsin.

### Yerel Node.js API (isteğe bağlı)

Node.js 22.11 veya üzerini kullan. `backend/.env.example` dosyasını `backend/.env` olarak kopyala. `SUPABASE_URL` ve `SUPABASE_PUBLISHABLE_KEY` değerlerini Supabase proje panelindeki **Connect** bölümünden al. Yerel `.env` dosyası Git tarafından izlenmez.

```sh
cd backend
npm start
```

API varsayılan olarak `http://127.0.0.1:3000` adresinde dinler. `GET /health` Supabase Auth bağlantısı için `200` veya `503` döndürür.

`POST /api/v1/auth/register`, `/login`, `/refresh` ve `/logout` uçları kayıt ve oturum işlemlerini yürütür. Kayıt doğrulama bekliyorsa `202` döner. E-postadaki bağlantıyla adresi doğruladıktan sonra uygulamada giriş yap. [E-posta şablonları ve hedef sayfalar](#e-posta-şablonları-ve-hedef-sayfalar) bölümünde tarayıcı dönüşü için gereken ayarlar bulunur.

Yerel API'yi Android emülatöründe denemek için proje kökünde `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000` çalıştır. USB ile bağlı Android cihazında ise şu komutları kullan:

```sh
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
```

Farklı bir sunucu kullanmak için `API_BASE_URL` değerini derleme sırasında verebilirsin. Yayın derlemesi yalnızca HTTPS bağlantılarını kabul eder. Mobil uygulama oturumu her sunucu için ayrı bir güvenli kayıtta saklar ve açılışta `/me` ile doğrular. Sunucu değiştiğinde tekrar giriş yapman gerekebilir.

### Render

Mevcut `finmanage-api` servisi GitHub'daki `main` dalına bağlıdır. Kök dizindeki `render.yaml` yalnızca `backend` klasörünü dağıtır. Node.js servisi harici paket kullanmadığı için derleme adımında doğrudan `npm test` çalışır. Testler geçince Render servisi `npm start` ile başlatır.

Yeniden kurulum gerekirse Render panelinde **New → Blueprint** üzerinden GitHub deposunu ve `main` dalını seç. `SUPABASE_URL` ve `SUPABASE_PUBLISHABLE_KEY` değerlerini Render'a gir. `PORT` değerini Render belirler. E-posta bağlantıları Netlify'da açılmaya devam eder. Dağıtım tamamlandığında servisin HTTPS adresinde `/health` isteğinin `200` döndürdüğünü doğrula.

Ücretsiz servis uykuya geçebildiği için uygulama `*.onrender.com` isteklerinde 90 saniyeye kadar bekler.

### Kullanıcı profili ve maaş

Supabase projesine `supabase/migrations` altındaki migrasyonları sırayla uygula. `GET /api/v1/me` kullanıcı oturumunu doğrular, adı ve e-posta adresini Supabase Auth’tan, kayıtlı maaşı `salaries` tablosundan okur. `PUT /api/v1/me/salary` tutarı en küçük para biriminde tam sayı olarak, para birimi kodu, maaş günü ve tekrar ayarıyla kaydeder. Her iki işlemde de maaş satırlarına erişim kullanıcının oturum belirteciyle sınırlandırılır.

Flutter ana ekranı `/me` yanıtındaki maaş kaydına göre açar. Daha önce yalnızca cihazda kurulum tamamlandı işareti bulunan hesaplar, Supabase’de maaş kaydı oluşana kadar maaş ekranını görür.

`PUT /api/v1/me/name`, kullanıcının seçtiği adı Supabase Auth’ta `user_metadata` içindeki `name`, `full_name` ve `display_name` alanlarına tek istekte kaydeder. Supabase paneli `name` alanına, `GET /api/v1/me` ise `display_name` alanına öncelik verir. Flutter ana ekran ve profil ekranı aynı kullanıcı modelini kullanır.

### Android release imzası

Debug derlemeleri Android SDK'nın yerel debug anahtarını kullanır. Doğrudan dağıtılan release APK'ları ve yükleme paketleri için Gradle varsayılan olarak kullanıcı dizinindeki `.android/finmanage/` klasörünü okur. Başka bir dizin kullanmak için `FINMANAGE_SIGNING_DIR` değişkenini o klasörün tam yoluna ayarla.

- `finmanage-release.p12` dosyası `finmanage-release` takma adlı PKCS12 anahtarını içerir.
- `key.properties` dosyasındaki `storePassword` hem depo hem de anahtar parolasıdır. Parola bu dosyada açık metindir. Dosyaları Git'e ekleme, mesajla gönderme veya herkese açık bir dizine koyma.
- Her iki dosyanın şifreli yedeğini sakla. Başka bir bilgisayarda aynı dosyaları güvenli şekilde geri yükle. Dosyalar eksikse release derlemesi durur, debug derlemesi çalışmaya devam eder.

`flutter build apk --release` komutundan sonra Android SDK Build Tools içindeki `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk` komutuyla sertifikayı doğrula. Doğrudan dağıtılan APK'nın SHA-1 değeri `01:1A:1F:11:93:77:D1:8B:A8:BF:BC:15:37:BF:4F:BF:FC:3D:C2:AA` olmalı. Google Play üzerinden dağıtımda Play Console'daki uygulama imzalama sertifikasını ayrıca kaydet.

Android farklı imzalı sürümleri birbirinin üzerine kurmaz. Önceki debug imzalı sürümün yerel verilerini kaybetmemek için ayrı bir test cihazı kullan veya kaldırmadan önce verilerini yedekle.

### Android ve iOS’ta Google girişi

Flutter, `google_sign_in` ile Google hesap seçicisini açar ve Google belirteçlerini `POST /api/v1/auth/google/sign-in` üzerinden Node.js API’ye gönderir. API bu belirteçleri Supabase oturumuyla değiştirir. Flutter oturumu e-posta girişindeki güvenli depoda saklar.

1. Google Auth Platform’un **Clients** bölümünde Web, Android ve iOS istemcilerini aynı Google Cloud projesinde tut. Android istemcisi `com.example.finmanage` paket adıyla her imzalama sertifikasının SHA‑1 parmak izini eşleştirir. Başka bir geliştirme anahtarı veya doğrudan dağıtılan bir sürüm kullanılıyorsa onun SHA‑1’i için ayrı Android istemcisi oluştur. Google Play dağıtımı için **Play App Signing** sertifikasının SHA‑1’ini kullan. [Android kurulumu](https://pub.dev/packages/google_sign_in_android)
2. iOS istemcisinin bundle kimliği `com.example.finmanage`. Farklı bir iOS istemcisiyle derlerken `--dart-define=GOOGLE_IOS_CLIENT_ID=<ios-client-id>` kullan ve `ios/Runner/Info.plist` içindeki ters URL şemasını buna göre güncelle. [iOS kurulumu](https://pub.dev/packages/google_sign_in_ios)
3. Supabase **Authentication → Sign In / Providers → Google** ekranında Web istemci kimliğini ilk sırada tut, Android ve iOS kimliklerini virgülle ekle. Flutter varsayılan olarak projenin Web istemcisini kullanır. Farklı bir Google Cloud projesiyle derlerken `--dart-define=GOOGLE_WEB_CLIENT_ID=<web-client-id>` kullan. Google OAuth projesi test modundaysa test cihazındaki Google hesabını Google Auth Platform’un **Audience → Test users** listesine ekle. [Supabase Google kurulumu](https://supabase.com/docs/guides/auth/social-sign-in/auth-google?platform=flutter)

Yerel testi başlatmadan önce Node.js servisini yeniden başlat ve Flutter uygulamasını yeniden derle. Daha önce kurulmuş sürümlerin Google girişi için mevcut Google Web istemcisinin Supabase callback adresi, Supabase’in `com.example.finmanage://auth/google` yönlendirmesi ve Node.js’in `/google/start` ile `/google/complete` uçları kullanılmaya devam eder.

Tarayıcı dönüş sayfası yapılandırılmamış şifre yenileme akışında `com.example.finmanage://auth/reset` adresini Supabase **Authentication → URL Configuration → Redirect URLs** listesinde tut. [Supabase yönlendirme ayarları](https://supabase.com/docs/guides/auth/redirect-urls)

### E-posta şablonları ve hedef sayfalar

Proje kökünden `npm --prefix backend run auth:preview` komutunu çalıştır. [Yerel önizleme](http://127.0.0.1:4173) iki e-postayı ve bağlantılarının açtığı tarayıcı sayfalarını gösterir. Önizleme örnek bağlantılar kullanır ve `.env` gerektirmez. Dosyaları düzenledikten sonra önizleme sunucusunu yeniden başlat.

| Akış | Türkçe e-posta konusu | Şablon | Tarayıcı sayfası |
| --- | --- | --- | --- |
| E-posta doğrulama | Finmanage e-posta adresini doğrula | [confirm-email.html](backend/auth-design/emails/confirm-email.html) | [email-confirmed.html](backend/auth-design/pages/email-confirmed.html) |
| Şifre sıfırlama | Finmanage şifreni sıfırla | [reset-password.html](backend/auth-design/emails/reset-password.html) | [reset-password.html](backend/auth-design/pages/reset-password.html) |

1. Supabase **Authentication → Emails → Templates** bölümünde **Confirm sign up** ve **Reset password** için tablodaki konuyu ve HTML’yi kaydet. `{{ .ConfirmationURL }}` bağlantısını koru. Yeni Free projelerde markalı şablonlar için özel SMTP gerekir. [E-posta şablonları](https://supabase.com/docs/guides/auth/auth-email-templates) · [SMTP kuralı](https://supabase.com/changelog/46599-changes-to-email-template-customisation-on-free-tier)

`AUTH_CALLBACK_ORIGIN`, aşağıda yayımlanan dönüş sayfalarının HTTPS adresidir. Yerel geliştirmede de aynı adresi kullan. Bu ayar olmadan kayıt için Supabase **Site URL**, şifre sıfırlama için mevcut mobil bağlantı kullanılır.

#### HTTPS dönüş sayfalarını yayımlama

`npm --prefix backend run auth:export` komutu `build/finmanage-auth-pages` klasörünü oluşturur. Bu klasörü Netlify Drop gibi bir statik barındırma hizmetine yükle. İki dönüş sayfası, cihazda kurulu Finmanage’i açar. Kayıt ve şifre yenileme isteklerini Flutter’dan alan Node.js API kendi adresinde çalışır. [Netlify Drop](https://docs.netlify.com/start/quickstarts/netlify-drop-quickstart/)

1. Barındırma hizmetinin verdiği HTTPS adresine `/auth/email-confirmed` ve `/auth/reset-password` yollarını ekle. İki tam URL’yi Supabase **Redirect URLs** listesine kaydet.
2. `backend/.env` içindeki `AUTH_CALLBACK_ORIGIN` değerini bu HTTPS adresine ayarla ve API’yi yeniden başlat. Supabase şablonları aynı `{{ .ConfirmationURL }}` alanını kullanır.
3. Kayıt ve şifre sıfırlama e-postalarını bir test hesabıyla aç. **Finmanage’i aç** düğmesini kurulu uygulamada dene. Şifre sıfırlama bağlantısını isteğin başlatıldığı cihazda aç.

### Flutter doğrulaması

Statik analiz ve test komutları:

```sh
flutter analyze
flutter test
```

## Belgeler

- [Ürün özeti ve kapsam](docs/PRODUCT.md)
- [Prototip ve görsel eşleşme ilkeleri](docs/UI_REFERENCE.md)
- [Mimari ve klasör yapısı](docs/ARCHITECTURE.md)
- [Geliştirme ve kalite akışı](docs/DEVELOPMENT.md)
- [Güvenlik ve gizlilik ilkeleri](docs/SECURITY_PRIVACY.md)
- [Aşamalar ve tamamlanma ölçütleri](docs/ROADMAP.md)
- [Mimari karar kayıtları](docs/adr/README.md)

## Teknoloji kararları

Flutter arayüzü ve oturumu Riverpod ile yönetilir. Flutter, Node.js API ile HTTP üzerinden iletişim kurar. Supabase yapılandırması Node.js servisinde tutulur.
