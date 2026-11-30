# Ürün Özeti

## Vizyon

Kullanıcıların gelir ve giderlerini takip etmesine, bütçelerini anlamasına ve birikim hedeflerini yönetmesine yardımcı olan anlaşılır bir kişisel finans uygulaması.

## Ürün ilkeleri

1. Finansal tutarlar doğru, tutarlı ve kullanıcının seçtiği para birimi/yerel ayara uygun gösterilir.
2. Arayüz, onaylanan web prototipinin ekran düzenini ve görsel hiyerarşisini yakından izler.
3. Gizlilik, erişilebilirlik ve hataların anlaşılır biçimde ele alınması ilk sürümden itibaren gözetilir.
4. AI özellikleri açıklanabilir ve kullanıcı onayına dayalı olmalıdır; finansal/yatırım tavsiyesi gibi sunulmamalıdır.

## Diller

İlk arayüz dili desteği İngilizce ve Türkçedir. Rusça ve Azerice sonraki yerelleştirme adımında eklenecektir. Görünen arayüz metinleri kod içinde dil koşullarıyla yazılmayacak; ARB kaynaklarıyla yönetilecektir.

## İlk sürüm için planlanan ekran alanları

Prototipte görülen navigasyon ve ekranlar kapsamı belirlemek için başlangıç referansıdır:

- Onboarding
- Kayıt ol ve giriş yap
- Ana sayfa
- İşlem listesi ve işlem ekleme
- Birikim hedefleri
- İstatistikler
- AI Wrapped
- AI Koç
- Bildirimler
- Profil ve tercihler

Bu liste işlevlerin tamamlandığı anlamına gelmez. Her ekranın etkileşimleri, veri gereksinimleri ve loading/empty/error durumları uygulamaya geçmeden önce netleştirilecektir.

## Sonraki teknik aşama

Öncelik önce tasarım sistemi ve prototip ekranlarının Flutter'da tamamlanmasıdır. Görsel tasarım aşaması kabul edildikten sonra backend bağlantısı Supabase ile kurulacaktır. Supabase çalışması auth, şema, erişim kuralları, depolama ve senkronizasyon kararlarını içerecek; finansal kayıtlar için istemci tarafı erişim kontrolü yeterli sayılmayacaktır.

## Henüz kararlaştırılmamış kapsam

- Banka hesabı bağlama veya açık bankacılık entegrasyonu.
- Gerçek ödeme, para transferi veya yatırım alım satım işlevi.
- Supabase proje/ortam yapısı, abonelik ve AI servis sağlayıcısı.
- Başarı metriklerinin hedef değerleri.

Prototipteki örnek finansal rakamlar ve yasal metinler doğrulanmış ürün verisi değildir. Hassas finansal veriler analitik olaylarına eklenmemelidir.
