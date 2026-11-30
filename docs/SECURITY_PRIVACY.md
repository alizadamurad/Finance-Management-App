# Güvenlik ve Gizlilik İlkeleri

Bu belge uygulamanın güvenli olduğu iddiası değildir; henüz veri/backend tasarımı yapılmamıştır. Gerçek finansal veriyi işleyen özellik eklenmeden önce ilkeler teknik tasarıma dönüştürülmelidir.

## Veri envanteri ve azaltma

- Hangi kişisel/finansal verinin, hangi amaçla, nerede ve ne kadar süre saklandığı belgelenmelidir.
- Gerekli olmayan veri toplanmamalıdır.
- Analitik, log, crash raporu ve destek kayıtlarına tutar, işlem açıklaması, hesap bilgisi veya erişim token'ı yazılmamalıdır.
- Silme, dışa aktarma, hesap kapatma ve saklama süresi ürün gereksinimleri olarak tanımlanmalıdır.

## Yerel ve uzak depolama

- Hassas sırlar güvenli platform depolarında tutulmalı; sıradan tercihler finansal kayıt depolamak için kullanılmamalıdır.
- Backend eklendiğinde kimlik doğrulama, yetkilendirme, aktarım şifrelemesi, sunucu tarafı erişim kontrolü, yedekleme ve anahtar yönetimi tasarlanmalıdır.
- İstemci içine servis anahtarı veya kalıcı gizli anahtar gömülmemelidir.
- Çevrimdışı veri, cihaz kaybı ve çoklu cihaz senkronizasyonu tehdit modeli içinde değerlendirilmelidir.

## Uygulama ve içerik güvenliği

- Deep link, clipboard, bildirim ve ekran görüntüsü gibi kanallar finansal veriyi istemeden açığa çıkarmamalıdır.
- Hassas ekranların uygulama değiştirici önizlemesi ve biyometrik kilit ihtiyacı ürün kararıyla değerlendirilmelidir.
- Yetki ve doğrulama yalnızca istemciye bırakılmamalıdır; bağımlılıklar ve platform izinleri düzenli incelenmelidir.
- Prototipteki KVKK, TLS/AES, destek ve abonelik ifadeleri doğrulanmış politika veya teknik garanti sayılmaz. Gerçek sürümde inceleme olmadan gösterilmemelidir.
- AI çıktıları finansal tavsiye gibi sunulmamalı; kapsam ve sınırlar açıkça belirtilmelidir.
