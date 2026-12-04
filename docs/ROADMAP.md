# Aşamalar ve Tamamlanma Ölçütleri

## Aşama 0 — Proje temeli

- [x] Ayrı `finmanage` Flutter projesi oluşturuldu.
- [x] Başlangıç dokümanları eklendi.
- [ ] Analyzer, test ve Android debug çalıştırması doğrulanacak.
- [ ] Kaynak kontrol deposu ve branch politikası kurulacak.

## Aşama 1 — Tasarım sistemi ve prototip UI

- [x] Eski projedeki tema paletleri ve tasarım token'ları yeni projeye taşındı.
- [x] Başlangıç ThemeData'sı ve prototipteki zümrüt teması ana sayfaya bağlandı.
- [x] Ana sayfanın kart sırası, demo verisi ve alt gezinme iskeleti oluşturuldu.
- [x] V3 prototipindeki günlük seri şeridi ana sayfa günlük limit kartına eklendi.
- [x] İstatistikler Genel Bakış ekranı prototip verileriyle uygulandı; AI Analiz sekmesi şimdilik boş.
- [x] Riverpod state management ve İngilizce/Türkçe ARB yerelleştirme temeli eklendi.
- [ ] Üç tema aynı referans görüntüyle karşılaştırılır.
- [x] Prototipteki 11 ekranın envanteri çıkarıldı; her ekranın görsel eşleştirmesi sırayla yapılacak.
- [ ] Ana sayfa 390×844 referansta görsel karşılaştırmayla eşleştirilir; sonra diğer ekranlar sırayla uygulanır.
- [ ] UI akışları sahte/prototip verisiyle çalışır; gerçek backend bağlantısı kurulmaz.
- [ ] Rusça/Azerice kaynaklar ve dil seçimi tamamlanır; erişilebilirlik görsel çalışma boyunca korunur.

## Aşama 2 — Supabase backend

- [ ] Tasarım aşaması ve UI kapsamı kullanıcı tarafından kabul edilir.
- [ ] Supabase development/staging/production ortamları ve auth yaklaşımı tasarlanır.
- [ ] Finansal veri şeması, migration, Row Level Security ve yedekleme planı hazırlanır.
- [ ] UI, repository arayüzleri üzerinden Supabase veri kaynağına bağlanır.
- [ ] Senkronizasyon, offline davranışı, hata/yeniden deneme ve veri dışa aktarma ele alınır.

## Aşama 3 — İleri deneyimler ve production hazırlığı

- [ ] İstatistikler, AI Wrapped ve AI Koç için kapsam/veri kaynakları kararlaştırılır.
- [ ] Bildirim izinleri ve içerikleri değerlendirilir.
- [ ] Tehdit modeli, güvenlik ve gizlilik incelemesi tamamlanır.
- [ ] Kritik birim/widget/integration testleri ve hata izleme hazırlanır.
- [ ] Cihaz/OS matrisi ve performans hedefleri ölçülür.
- [ ] Store materyalleri, signing ve release/rollback akışı hazırlanır.
- [ ] Gizlilik metinleri ve finansal/AI içerikleri doğrulanır.

Bir aşama yalnızca kod yazıldığı için tamamlanmış sayılmaz; kabul ölçütü ve kanıt (test, ekran karşılaştırması, karar kaydı veya release çıktısı) gerekir.
