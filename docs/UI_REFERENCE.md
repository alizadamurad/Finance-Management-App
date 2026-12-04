# Arayüz Referansı ve Görsel Eşleşme

## Kaynak

Birincil görsel kaynak, kullanıcının paylaştığı Fino HTML mobil prototipidir. Prototip; telefon çerçevesi içinde 390×844 px iç ekran, tema/plan/sayfa kontrol çubuğu ve etkileşimli ekran örnekleri içerir. Kontrol çubuğu ile telefon kasası uygulamanın parçası değildir.

En güncel referans `v3` olarak adlandırılır. Ana sayfadaki günlük limit kartı ve günlük seri şeridi ile İstatistikler ekranı için v3 kullanılır. Önceki ekranlarda ilk prototip referansı geçerliliğini korur.

## Eşleşme yaklaşımı

- 390×844 px referans görüntü, Flutter'da mantıksal piksel olarak başlangıç karşılaştırma ölçüsüdür; farklı cihazlarda bu boyut zorla sabitlenmez.
- Durum çubuğu ve sistem güvenli alanları hesaba katılır. İçerik hizaları, alt navigasyon, kart sırası, boşluk, tipografi ve bileşen oranları prototipten ölçülür.
- Önce referansla aynı ekran ve aynı durum oluşturulur; ardından ekran görüntüleri aynı boyut ve tema ile karşılaştırılır.
- Bir ekranın varsayılan, loading, empty, error ve modal durumları ayrı referanslar olabilir.
- Mevcut projenin tema renkleri taşınacaktır. Prototipteki üç palet: `emerald_light`, `midnight_dark`, `warm_minimal`.
- Prototipteki Plus Jakarta Sans ve tabular sayı davranışı görsel eşleşme gereksinimidir. Fontların çevrimdışı paketlenmesi değerlendirilmelidir.

## Ekran envanteri

1. Onboarding
2. Kayıt ol
3. Giriş yap
4. Ana sayfa
5. İşlemler
6. Birikim
7. İstatistikler
8. AI Wrapped
9. AI Koç
10. Bildirimler
11. Profil

## V3 kapsamı

- Ana sayfa günlük limit kartının altına haftanın günlerini, limit uyumunu ve serinin durumunu gösteren şerit eklenir. Şeride dokunmak İstatistikler sekmesinin Genel Bakış ekranına gider.
- İstatistikler Genel Bakış ekranında harcanabilir alan ve hesap dökümü, günlük limit serisi, gider dağılımı, haftalık harcama grafiği ve aylık kategori karşılaştırması bulunur.
- AI Analiz sekmesinin başlığı ve sekme durumu vardır; içerik sonraki aşamaya kadar boş bırakılır.
- Bu ekranların sunum verileri prototip verisidir. Supabase bağlantısı kapsam dışıdır.

Prototipteki ücretsiz/premium kontrolü bazı ekranların içerik ve özellik varyantlarını etkileyebilir. Görsel karşılaştırmalarda tema, plan, dil, cihaz ve uygulama durumu sabitlenmelidir.

## Görsel kabul ölçütleri

- Ekran görüntüleri aynı referans boyutunda ve aynı koşullarda alınır.
- Ana hizalar, içerik sırası, alt navigasyon, kart boyutları ve dikey ritim prototiple uyumlu olmalıdır.
- Uzun metin, büyük tutar, gizli tutar ve erişilebilir metin ölçeğinde taşma olmamalıdır.
- Dokunma alanları erişilebilir olmalı; görsel görünüm ve etkileşim alanı ayrı değerlendirilebilir.
- Bilerek bırakılan görsel farkların gerekçesi kaydedilir.
