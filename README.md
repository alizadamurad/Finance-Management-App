# Finmanage

Finmanage, kişisel bütçe ve finans takibi için geliştirilecek Flutter mobil uygulamasıdır. Android ve iOS hedeflenir. Arayüz, kullanıcının sağladığı Fino web prototipindeki ekran düzenlerine sadık kalacak; renk paletleri mevcut `finance_management` uygulamasından taşınacaktır.

## Durum

E-posta kaydı, Google ile giriş, şifre yenileme ve oturum yönetimi Node.js API üzerinden Supabase Auth'a bağlıdır. Demo oturumu örnek verileri kullanır. Finans verileri henüz API üzerinden kaydedilmez.

## Başlangıç

Flutter SDK ve Android/iOS geliştirme araçlarını kurduktan sonra:

```sh
flutter pub get
flutter run
```

### Node.js API

Node.js 22.11 veya üzerini kullan. `backend/.env.example` dosyasını `backend/.env` olarak kopyala. `SUPABASE_URL` ve `SUPABASE_PUBLISHABLE_KEY` değerlerini Supabase proje panelindeki **Connect** bölümünden al. Yerel `.env` dosyası Git tarafından izlenmez.

```sh
cd backend
npm start
```

API varsayılan olarak `http://127.0.0.1:3000` adresinde dinler. `GET /health` Supabase Auth bağlantısı için `200` veya `503` döndürür.

`POST /api/v1/auth/register`, `/login`, `/refresh` ve `/logout` uçları kayıt ve oturum işlemlerini yürütür. Kayıt doğrulama bekliyorsa `202` döner. E-postadaki bağlantıyla adresi doğruladıktan sonra uygulamada giriş yap. [E-posta şablonları ve hedef sayfalar](#e-posta-şablonları-ve-hedef-sayfalar) bölümünde tarayıcı dönüşü için gereken ayarlar bulunur.

Android emülatörü debug modunda `http://10.0.2.2:3000` adresini kullanır. USB ile bağlı Android cihazında proje kökünden çalıştır:

```sh
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
```

Yayın derlemesine Node.js servisinin HTTPS adresini `API_BASE_URL` olarak ver. Mobil oturum yenileme anahtarı cihazın güvenli deposunda saklanır.

### Google girişi ve şifre yenileme

Android ve iOS'ta Google girişi sistem tarayıcısında açılır. Şifre yenileme bağlantısını isteği başlattığın cihazda aç. Her iki akış da uygulamaya tek kullanımlık kodla döner.

1. Supabase **Authentication → URL Configuration → Redirect URLs** listesine aşağıdaki iki adresi ekle. Bunlar Google girişi ve tarayıcı ara sayfası yapılandırılmamış şifre yenileme akışı için kullanılır. [Supabase yönlendirme ayarları](https://supabase.com/docs/guides/auth/redirect-urls)

   ```text
   com.example.finmanage://auth/google
   com.example.finmanage://auth/reset
   ```

2. Google Auth Platform'da **Web application** türünde OAuth istemcisi oluştur. **Authorized redirect URIs** alanına Supabase Google sağlayıcı ekranında gösterilen `https://<project-ref>.supabase.co/auth/v1/callback` adresini ekle. Google onay ekranı test modundaysa giriş yapacağın hesabı test kullanıcılarına ekle. [Google sağlayıcı kurulumu](https://supabase.com/docs/guides/auth/social-sign-in/auth-google)
3. Google **Client ID** ve **Client Secret** değerlerini Supabase **Authentication → Providers → Google** ekranına kaydet ve sağlayıcıyı etkinleştir.

Yerel testi başlatmadan önce Node.js servisini yeniden çalıştır ve Flutter uygulamasını yeniden derle. Şifre yenilemeyi varsayılan SMTP ile test ederken Supabase proje ekibine ait bir e-posta adresi kullan. [Supabase e-posta gönderimi](https://supabase.com/docs/guides/auth/auth-smtp)

### E-posta şablonları ve hedef sayfalar

Proje kökünden `npm --prefix backend run auth:preview` komutunu çalıştır. [Yerel önizleme](http://127.0.0.1:4173) iki e-postayı ve bağlantılarının açtığı tarayıcı sayfalarını gösterir. Önizleme örnek bağlantılar kullanır ve `.env` gerektirmez. Dosyaları düzenledikten sonra önizleme sunucusunu yeniden başlat.

| Akış | Türkçe e-posta konusu | Şablon | Tarayıcı sayfası |
| --- | --- | --- | --- |
| E-posta doğrulama | Finmanage e-posta adresini doğrula | [confirm-email.html](backend/auth-design/emails/confirm-email.html) | [email-confirmed.html](backend/auth-design/pages/email-confirmed.html) |
| Şifre sıfırlama | Finmanage şifreni sıfırla | [reset-password.html](backend/auth-design/emails/reset-password.html) | [reset-password.html](backend/auth-design/pages/reset-password.html) |

1. Supabase **Authentication → Emails → Templates** bölümünde **Confirm sign up** ve **Reset password** için tablodaki konuyu ve HTML’yi kaydet. `{{ .ConfirmationURL }}` bağlantısını koru. Yeni Free projelerde markalı şablonlar için özel SMTP gerekir. [E-posta şablonları](https://supabase.com/docs/guides/auth/auth-email-templates) · [SMTP kuralı](https://supabase.com/changelog/46599-changes-to-email-template-customisation-on-free-tier)
2. Supabase **Authentication → URL Configuration → Redirect URLs** listesine Node.js sunucusunun tarayıcıdan erişilebilen adresiyle iki tam yönlendirme adresini ekle. USB ile bağlı Android için yerel değerler aşağıdadır. Yayında aynı yolları API’nin HTTPS adresiyle ekle. [Yönlendirme ayarları](https://supabase.com/docs/guides/auth/redirect-urls)

   ```text
   http://localhost:3000/auth/email-confirmed
   http://localhost:3000/auth/reset-password
   ```

3. `backend/.env` dosyasına `AUTH_CALLBACK_ORIGIN=http://localhost:3000` ekle ve API’yi yeniden başlat. Android’de `adb reverse tcp:3000 tcp:3000` çalıştır ve uygulamayı güncel derle. E-postayı aynı cihazın tarayıcısında aç. iOS veya USB bağlantısı olmayan cihaz için tarayıcıdan erişilebilen HTTPS adresini kullan.
4. Kontrol ettiğin bir test adresiyle kayıt ol. Doğrulama e-postasından **Finmanage’i aç** düğmesine basıp giriş yap. Ardından uygulamadan şifre sıfırlama iste ve ikinci e-postayı aynı cihazda aç. Düğme yeni şifre ekranını açar. Yeni şifreyle giriş yaparak testi tamamla.

`AUTH_CALLBACK_ORIGIN` tanımlandığında yeni kayıt ve şifre sıfırlama e-postaları Node.js’in tarayıcı sayfalarına döner. Bu ayar olmadan kayıt için Supabase **Site URL**, şifre sıfırlama için mevcut mobil bağlantı kullanılır. `auth:preview` komutu tasarımları örnek bağlantılarla ayrı olarak gösterir.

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
