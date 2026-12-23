# Finmanage yol haritası

Son değerlendirme 23 Aralık 2026. Flutter uygulaması Node.js API üzerinden Supabase'e bağlanıyor. Şu anki öncelik, gerçek hesaplarda finansal işlemlerin tutarlılığı. Sonraki özellik grubu bildirimler.

## Mevcut uygulama

- [x] Tema sistemi, Riverpod, İngilizce ve Türkçe ARB kaynakları, onboarding ve demo modu.
- [x] E-posta ve Google girişi, e-posta doğrulama, şifre sıfırlama, profil adı, ilk maaş ve açılış bakiyesi.
- [x] Gelir ve giderler, bakiye düzeltmesi, silme ve aynı kaydı geri alma, günlük limit.
- [x] Abonelik planları (F04) Supabase'de hesaba bağlı. Flutter'da ekleme, düzenleme, duraklatma, sürdürme, silme ve yeniden açılış yerel testlerden geçti. Canlı API'de oturumla uçtan uca cihaz testi bekliyor.
- [x] Otomatik maaş ve abonelik işlemleri, sunucudan gelen ödeme tarihleri ve gerçekleşen giderlerin istatistiklere yansıması.
- [x] Birikim hedefleri, para ekleme ve çekme, tamamlanan hedefler, borç ve alacak ödemeleri.
- [x] Ana ekran yükleme iskeleti, çekerek yenileme, ihtiyaç duyulduğunda açılan sekmeler ve güncel istatistik görünümü.

## Son testlerin takibi

İlk bulgular [yerel test raporunda](QA_HOST_2026-12-17.md) ve [Android raporunda](QA_ANDROID_2026-12-18.md) yer alıyor. Aşağıdaki Flutter düzeltmeleri yerelde sınandı. Güncel sürümün cihaz testi henüz yapılmadı.

| Bulgu | Değişiklik | Kalan doğrulama |
| --- | --- | --- |
| F15 | Yazmayla çakışan eski yenileme sonuçları yok sayılıyor. | Android'de gecikmeli yanıtla bakiyeyi, birikimi ve borcu doğrula. |
| F16 | Hızlı eklemede belirsiz yanıt sonrası aynı işlem kimliğiyle tekrar deneniyor. Form kapansa da bekleyen işlem oturumda kalıyor. | Uygulama süreci kapanırsa bekleyen istek kayboluyor. Yeniden açılış için kullanıcıya özel güvenli saklama ve sunucuyla karşılaştırma ekle. |
| F17 | Gün değişiminde, uygulamaya dönüşte ve hızlı girişte tarih ve dönem toplamları güncelleniyor. | Gerçek gece yarısı, ay geçişi ve saat dilimi değişimini cihazda dene. |
| F05–F08 | Negatif bakiye için düzenlemede de onay isteniyor. Limite ulaşma ile aşma ayrıldı. Seri, mevcut geçmişten en fazla 30 gün üzerinden hesaplanıyor. | Eski limitler saklanmadığından karşılaştırma bugünkü limitle yapılıyor. Tarihsel kurallar için limit değişim tarihlerini sakla. |
| F09–F10 | Gerçek hesaptaki örnek bildirimler kaldırıldı. Arşiv örnek olarak etiketlendi. | Gerçek bildirimleri ve geçmiş raporları bağla. |
| F13–F14, F18–F20 | Büyük yazı ve klavye yerleşimi, eşit zamanlı işlemlerin sırası, arama ve para birimi gösterimi düzeltildi. | Dar ekran, sistem klavyesi ve %200 yazıyı Android ve iOS üzerinde doğrula. |
| F21–F22 | Çalışmayan biyometrik kilit devre dışı. Bildirim tercihleri cihazda hesap bazında tutuluyor. | Gerçek kilit ve bildirim gönderimini uygula. |

### 23 Aralık 2026 test sonuçları

- 66 Flutter testi ve 21 Node.js testi geçti. `dart analyze lib test` sorun bildirmedi.
- Yerel deneme sunucusuyla ve ekran testleriyle 61 ek senaryo geçti. Bunlar arasında 28 ekran, yazı boyutu ve klavye kombinasyonu vardı. Ek senaryolar geçici test dosyalarında çalıştırıldı.
- 100 ₼ ile başlayan ayrı denemelerde 15 ₼ gider sonrası 85 ₼, 5 ₼ borç ödemesi sonrası 95 ₼ görüldü. Yanıtı kaybolan 12,35 ₼ gider tekrar denendiğinde tek kayıt kaldı ve bakiye 87,65 ₼ oldu.
- Bu turda canlı Supabase'e yazılmadı ve Android emülatör testi tekrarlanmadı.

### Otomatik maaş ve abonelikler

Supabase'de zamanlama ve Render'da ödeme tarihleri etkinleştirildi. [Sınamalar ve canlı kontroller](QA_RECURRING_2026-12-23.md) ayrı kaydedildi. İlk gerçek ödeme gününde kayıt, bakiye ve cihazdaki tarihi birlikte doğrula.

## Sıradaki geliştirme

1. **Bildirimleri bağla.** Gerçek olayları, okunma durumunu, kullanıcı tercihlerini ve cihaz izinlerini birlikte ele al. Tekrarlanan görevler ikinci bildirim üretmemeli.
2. **Açılışı ve istatistikleri iyileştir (F12).** Özetleri işlem listesinden ayır. İlk ekran için 1.000 kaydın 20 sayfasını bekleme. Sayfalama, arama ve dönem toplamlarını aynı veriyle karşılaştır. Ücretsiz geçmiş ay ile Premium arşivinin erişimini sunucuda doğrula. AI analizini ve satın alma haklarını ayrı uygula.

## Yayın öncesi

- [ ] Profildeki dışa aktarma, yardım ve yasal metin önizlemelerini tamamla (F23). Hesap silme ve ilişkili verilerin saklama kurallarını doğrula.
- [ ] Azerice ve Rusça çeviriler, üç tema, erişilebilirlik ve ekran karşılaştırmalarını tamamla.
- [ ] Ortam ayrımı, değişikliklerin gözden geçirilmesi, RLS, gizlilik, yedekleme ve geri yüklemeyi doğrula.
- [ ] Android ve iOS sürüm paketlerinde giriş, bağlantılar, çevrimdışı davranış, hata izleme, performans, imzalama ve geri dönüş planını test et. Mağaza içeriklerini hazırla.

Bir aşamayı kapatırken test sonuçlarını, cihazı ve sınanmayan koşulları kaydet.
