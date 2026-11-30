# Finmanage

Finmanage, kişisel bütçe ve finans takibi için geliştirilecek Flutter mobil uygulamasıdır. Android ve iOS hedeflenir. Arayüz, kullanıcının sağladığı Fino web prototipindeki ekran düzenlerine sadık kalacak; renk paletleri mevcut `finance_management` uygulamasından taşınacaktır.

## Durum

Bu depo prototipten ana sayfaya geçişin başlangıç aşamasındadır. Ana sayfa yerleşimi tema renkleriyle kuruldu ve prototip verisiyle gösterilir. Diğer ekranlar, gerçek kimlik doğrulama, finansal veri katmanı ve backend henüz eklenmedi. Supabase bağlantısı UI tasarımı kabul edildikten sonra planlanmıştır.

## Başlangıç

Flutter SDK ve Android/iOS geliştirme araçlarını kurduktan sonra:

```sh
flutter pub get
flutter run
```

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

İlk iskelet Flutter'ın yerleşik widget ve test altyapısını kullanır. Durum yönetimi, yönlendirme, kalıcı veri, backend ve analitik seçimleri ilgili ihtiyaçlar netleştiğinde belgelenerek eklenecektir. Bu başlangıçta gereksiz bağımlılık eklenmemiştir.
