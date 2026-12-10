# Arayüz Referansı ve Görsel Eşleşme

## Kaynak

Birincil görsel kaynak, kullanıcının paylaştığı Fino HTML mobil prototipidir. Prototip; telefon çerçevesi içinde 390×844 px iç ekran, tema/plan/sayfa kontrol çubuğu ve etkileşimli ekran örnekleri içerir. Kontrol çubuğu ile telefon kasası uygulamanın parçası değildir.

İstatistikler Genel Bakış kartları için v3, dönem seçimi ve AI Analiz için `Fino - AI Analiz v5.html` referans alınır.
Tanıtım, giriş, kayıt ve demo akışı için `Fino - Onboarding v6.html` referans alınır.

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

## İlk kullanım

- Tanıtım ekranı bütçe, birikim ve abonelik örneklerini beş saniyede bir döndürür. Kullanıcı gösterimi duraklatabilir veya elle ilerleyebilir.
- Demo modu üst şeritten kapatılabilir veya kayıt akışına geçilebilir. Demo verileri ayrı bir oturum kapsamında tutulur.
- Kayıt ve giriş Node.js API üzerinden Supabase Auth'a bağlıdır. E-posta doğrulaması bekleniyorsa kayıt işlemi kullanıcıyı giriş ekranına yönlendirir. İlk girişte aylık maaş kurulumu açılır. Maaş tutarı oturum boyunca kullanılır.
- Google düğmesi hesap seçimi için sistem tarayıcısını açar. Şifremi unuttum düğmesi e-posta formunu açar ve e-postadaki bağlantı yeni şifre ekranına döner.

## V3 kapsamı

- İstatistikler Genel Bakış ekranında harcanabilir alan ve hesap dökümü, günlük limit serisi, gider dağılımı, haftalık harcama grafiği ve aylık kategori karşılaştırması bulunur.

## İstatistiklerde dönem seçimi ve AI Analiz

- Bu ay ve Geçmiş sekmeleri iki rapor türünde de bulunur. Geçmiş ay ekranının üstünde dönem ve ay değiştirme aksiyonu gösterilir.
- Ücretsiz Genel Bakış bir önceki ayı açar. Ücretsiz AI Analiz, sabit örnek değerlerle cam efektli bir önizleme sunar. Premium demo modu güncel AI Analiz ve tüm örnek geçmiş raporları açar.
- AI Analiz mevcut örnek işlemleri ve abonelikleri yorumlar. Karşılaştırma bantları ve arşiv verileri örnektir. Premium demo erişimi oturumluk Riverpod durumudur.

Prototipteki ücretsiz/premium kontrolü bazı ekranların içerik ve özellik varyantlarını etkileyebilir. Görsel karşılaştırmalarda tema, plan, dil, cihaz ve uygulama durumu sabitlenmelidir.

## Görsel kabul ölçütleri

- Ekran görüntüleri aynı referans boyutunda ve aynı koşullarda alınır.
- Ana hizalar, içerik sırası, alt navigasyon, kart boyutları ve dikey ritim prototiple uyumlu olmalıdır.
- Uzun metin, büyük tutar, gizli tutar ve erişilebilir metin ölçeğinde taşma olmamalıdır.
- Dokunma alanları erişilebilir olmalı; görsel görünüm ve etkileşim alanı ayrı değerlendirilebilir.
- Bilerek bırakılan görsel farkların gerekçesi kaydedilir.
