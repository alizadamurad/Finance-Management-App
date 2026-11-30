# Geliştirme Akışı ve Kalite Kapıları

## Yerel geliştirme

Flutter stable kanalındaki proje SDK kısıtını sağlayan sürüm kullanılmalıdır:

```sh
flutter pub get
flutter analyze
flutter test
```

Yeni bir dil için `lib/l10n/app_<locale>.arb` dosyası eklenir; mevcut dil dosyalarındaki bütün anahtarlar tamamlandıktan sonra `flutter gen-l10n` çalıştırılır. Dil seçimi uygulama içinde `appLocaleProvider` üzerinden yönetilir. Dil tercihinin kalıcı olarak saklanması, tercihler ekranı yapılırken eklenecektir.

Uygulama Android/iOS'u hedefler. iOS derleme ve imzalama için macOS/Xcode gerekir. Desteklenen minimum OS sürümleri ve cihaz listesi ürün kararı olarak belirlenecektir.

## Değişiklik akışı

1. Gereksinim ve ekran referansı belirlenir.
2. UI değişikliğinde prototip ekranı, tema, dil, cihaz ve durum kaydedilir.
3. Ekran, etkileşim ve hata durumları uygulanır.
4. Mantık için birim; kullanıcı akışı için widget veya integration testi eklenir.
5. Analyzer, testler ve hedef platform derlemesi çalıştırılır.
6. Görsel farklar aynı ölçekte karşılaştırılır; bilerek farklıysa gerekçesi yazılır.
7. Güvenlik/kişisel veri etkisi olan değişiklikler ayrıca gözden geçirilir.

## Kod ilkeleri

- Para için kayan nokta hesabı ve yerel sayı biçimi varsayımları gelişigüzel kullanılmamalıdır.
- Widget'lar finansal domain kurallarının sahibi olmamalıdır.
- Build metotları yan etkisiz olmalı; I/O ve zamanlayıcılar açık yaşam döngülerine sahip olmalıdır.
- Kullanıcıya görünen metinler yerelleştirme sisteminden gelmelidir.
- Renk, spacing ve tipografi değerleri onaylı tasarım token'larından gelmelidir.
- Secret, kişisel veri ve gerçek kullanıcı finansal verisi kaynak kontrolüne eklenmemelidir.

## Sürümleme ve dağıtım

Uygulama kimliği, signing anahtarları, flavor'lar, gizli değer yönetimi, store açıklamaları ve release pipeline henüz yapılandırılmadı. Gerçek dağıtım öncesinde ayrı bir release planında tamamlanmalıdır.
