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

`POST /api/v1/auth/register`, `/login`, `/refresh` ve `/logout` uçları kayıt ve oturum işlemlerini yürütür. Kayıt doğrulama bekliyorsa `202` döner. E-postadaki bağlantıyla adresi doğruladıktan sonra uygulamada giriş yap. Supabase Auth ayarlarındaki **Site URL** doğrulama sonrası tarayıcıda açılacak adresi belirler. Supabase'in varsayılan e-posta hizmetiyle ekip üyesinin adresini kullanarak test et. [Supabase e-posta gönderimi](https://supabase.com/docs/guides/auth/auth-smtp)

Android emülatörü debug modunda `http://10.0.2.2:3000` adresini kullanır. USB ile bağlı Android cihazında proje kökünden çalıştır:

```sh
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
```

Yayın derlemesine Node.js servisinin HTTPS adresini `API_BASE_URL` olarak ver. Mobil oturum yenileme anahtarı cihazın güvenli deposunda saklanır.

### Google girişi ve şifre yenileme

Android ve iOS'ta Google girişi sistem tarayıcısında açılır. Şifre yenileme bağlantısını isteği başlattığın cihazda aç. Her iki akış da uygulamaya tek kullanımlık kodla döner.

1. Supabase **Authentication → URL Configuration → Redirect URLs** listesine aşağıdaki iki adresi ekle. Mevcut **Site URL** ayarı e-posta ile hesap doğrulaması için kullanılmaya devam eder. [Supabase yönlendirme ayarları](https://supabase.com/docs/guides/auth/redirect-urls)

   ```text
   com.example.finmanage://auth/google
   com.example.finmanage://auth/reset
   ```

2. Google Auth Platform'da **Web application** türünde OAuth istemcisi oluştur. **Authorized redirect URIs** alanına Supabase Google sağlayıcı ekranında gösterilen `https://<project-ref>.supabase.co/auth/v1/callback` adresini ekle. Google onay ekranı test modundaysa giriş yapacağın hesabı test kullanıcılarına ekle. [Google sağlayıcı kurulumu](https://supabase.com/docs/guides/auth/social-sign-in/auth-google)
3. Google **Client ID** ve **Client Secret** değerlerini Supabase **Authentication → Providers → Google** ekranına kaydet ve sağlayıcıyı etkinleştir.

Yerel testi başlatmadan önce Node.js servisini yeniden çalıştır ve Flutter uygulamasını yeniden derle. Şifre yenilemeyi varsayılan SMTP ile test ederken Supabase proje ekibine ait bir e-posta adresi kullan. [Supabase e-posta gönderimi](https://supabase.com/docs/guides/auth/auth-smtp)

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
