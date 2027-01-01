# P13 raporu

Tarih: 1 Oca 2027 · Prompt sürümü: v2 (kod), v3 (koddan sonra, sapma 1) · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `4819cec`, kod `61924a3`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Model ve repository | geçti | |
| 2 Form kuralları | geçti | |
| 3 Sayfa ve Varlıklar sekmesi | geçti | |
| 4 Varlık formları | geçti | |
| 5 Piyasa olayı sekmesi | geçti | |
| 6 Duyurular sekmesi, form ve ana sayfa bağlantısı | geçti | |
| 7 Ölçü ve doküman eşitliği | geçti | Ekranlara sahte veriyle açık ve koyu temada, 360 dp'de 1,3 kat yazıyla bakıldı. Bir taşma açık soru olarak aşağıda |
| 8 [İNSAN] Deneme | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 9 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 6.4s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+1274: All tests passed!` (P12 sonunda 1139, yeni 135). 97 dosya | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "RouteMeta.anyOf:"` | `22` | `22` | ✅ |
| K5 | Piyasa ve sektör yazma ucu | Boş | Boş | ✅ |
| K6 | `maxLength:` | Boş | Boş | ✅ |
| K7 | Hazır göstergeler, zaman dönüştürme | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 17 numaranın hepsi "var" | ✅ |
| K9 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 8 | Sekiz madde görüldü, deneme kayıtları silindi | Kullanıcı: "hepsi çalıştı" | ✅ |

Ek kontrol: 13 kritik satır geçici olarak bozuldu. Testler 12'sini yakaladı: silmede ve duyuruda 404, pasifleştirirken süren yenileme, pasif varlıkta öneri, pasifleştirme onayı, 409'un yeri, eksi yüzde, hedefin sıfırlanması, ana sayfa duyurularının yenilenmesi, kırpılmış sayaç, "(geliştirici)" etiketi, kalan ilk sekme. Kaçan satır, hatalı yüzde alanını görünür yere kaydıran satırdı: testin ekranı yüksek olduğu için alan zaten görünüyordu. Test alçak ekrana alındı, o da yakalanıyor. Dosyalar aynen geri kondu, K1–K9 bundan sonra, son kodla baştan çalıştırıldı.

Sonradan iki forma kaydırma testi eklendi. Kaydırma satırları form kuralında ve backend hatasında ayrı ayrı bozuldu, iki test de ikisini yakaladı. `lib/` aynen geri kondu; K1, K2, K9 ve K3'ün 6. maddesi yeniden çalıştırıldı, ötekiler `lib/`'e bakar ve `lib/` değişmedi (K8'in numaraları duruyor).

## Adım 8'de görülenler

Kullanıcı 1 Oca 2027'de denedi ve sekiz maddenin tamamı için "hepsi çalıştı" dedi. Maddelere ve deneme kayıtlarının (`DENEME1`, deneme duyurusu) silinmesine ayrı ayrı sonuç yazmadı; silme 4. ve 7. maddenin içindedir. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 "Piyasa yönetimi" ve üç sekme; Yatırımcı ve İzleyici'de yok | ✅ |
| 2 Deneme varlığı eklenir, aynı sembolde mesaj alanın altında | ✅ |
| 3 Düzenleme, pasifleştirme, yeniden aktifleştirme | ✅ |
| 4 Deneme varlığı silinir; emri olan varlıkta "Pasifleştir" önerisi | ✅ |
| 5 +5 olay, fiyat değişir, alarm bildirimi gelir | ✅ |
| 6 Simülatör durur ve başlar | ✅ |
| 7 Duyuru yazılır, düzenlenir, silinir | ✅ |
| 8 İzleyici geliştirici modunda yetki mesajını görür | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 16 dosya): `symbol_input`, 4 model (`instrument_request`, `simulator_status`, `market_event`, `announcement_request`), `simulator_repository` ve impl'i, `simulator_providers`, `screens/management/` altında 8 dosya
- Değişen (`lib/`, 15 dosya): `app_router`, `routes`, `formatters`, `validators`, `instrument_filter`, `instrument_providers`, `announcement_providers`, varlık ve duyuru repository'leri ile impl'leri (4 dosya), `announcements_section`, `menu_items`, `announcement_row`, `app_text_field`
- Oluşan (`test/`, 10 dosya): 9 test dosyası ve `fake_simulator_repository`
- Değişen (`test/`, 11 dosya): 3 sahte (`fake_backend`, `fake_instrument_repository`, `fake_announcement_repository`), `formatters_test`, `validators_test`, iki repository testi ve aşağıdaki dört test
- Doküman: 05 bölüm 5, 10, `modules/market.md`, `modules/dashboard.md`
- `pubspec.yaml` ve `android/` değişmedi

## Değişen eski testler

| Dosya | Ne değişti | Neden |
|---|---|---|
| `menu_items_test` | Yeni test: "Piyasa yönetimi" kodlardan biriyle görünür | Menü öğesi eklendi |
| `dashboard_screen_test` | Elle yazılmış "Piyasa yönetimi" örneği kaldırıldı; "geliştirici" etiketi 5 yerine 6 | Gerçeği geldi; "Yeni duyuru" butonu eklendi |
| `settings_screen_test` | "geliştirici" etiketi bir fazla beklenir | "Yeni duyuru" butonu eklendi |
| `layout_test` | 10 yeni ekran hâli, form klavyesi, sekme kontrastı; uzun varlık detayı route ile açılır | Adım 7; sahte liste artık pasif varlıkları gizliyor |

## Prompt'tan sapmalar ve sebepleri

1. **Hatalı alana kaydırma:** Formda hata çıkınca ekran kayar, hatalı alan alttaki sabit butonun arkasında kalmasın diye. Varlık formlarında, duyuru formunda ve Piyasa olayı sekmesinde vardır. Kod yazılırken prompt'ta ve `market.md`'de yoktu, kullanıcıya sorulmadan eklenmişti. Kriterler tekrar kontrol edilirken bulundu ve soruldu. Kullanıcı kalmasını ve yazılmasını istedi; prompt v3 ve `market.md` bölüm 8, 10 güncellendi, kod değişmedi.
2. **Dosya tablosunda adı geçmeyen test:** `settings_screen_test.dart` değişti. "Yeni duyuru" butonu geliştirici modunda etiket taşıdığı için beklenen etiket sayısı bir arttı.

Kodlamadan önce dört nokta kullanıcıya soruldu, cevabına göre önce prompt ve modül dokümanı düzeltildi (v2, Sürüm notları): adım 8'in 8. maddesi, "Pasifleştir"den sonra listenin hemen okunması, izinsiz sekmenin "(geliştirici)" etiketi, dosya tablosu. Bunlar sapma değildir.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- "Kabul kriterlerini son hâlde çalıştır", raporu ve kayıtları tekrar kontrol et: K1–K9 baştan çalıştırıldı, "Sapma yok" yazan bölüm düzeltildi.
- "Kalsın, yazılsın": hatalı alana kaydırma prompt'a (v3) ve `market.md`'ye yazıldı.
- "Testleri ekle": varlık ve duyuru formuna hatalı alana kaydırma testi, önce prompt'a (v3, adım 4 ve 6) sonra teste yazıldı.
- Kullanıcı kodda elle düzeltme yapmadı.

## Kavramlar

- **Kendi `TextInputFormatter`'ın:** Alana yazılan her değişiklik ekrana gelmeden önce bu sınıftan geçer; `formatEditUpdate` eski ve yeni metni alır, gösterilecek metni döner. Sembol alanında harfler yazılırken büyütülür, kullanıcı gönderilecek hâli görür.
- **`ValueListenableBuilder`:** Tek bir değeri dinler ve değer değişince sadece kendi parçasını yeniden çizer. Böylece yazı yazılırken bütün form baştan çizilmez.

## Açık sorular ve sorunlar

- **`InstrumentRow` taşması:** 360 dp ekran, 1,3 kat yazı, 20 harfli sembol, 9.999.999.999,9999 fiyat ve "⋮" birlikteyken satır 37 piksel taşıyor. Dosya (`lib/widgets/instrument_row.dart`) P13'ün tablosunda olmadığı için dokunulmadı, karar kullanıcının. Testte 9.999.999,9999 kullanıldı, o sığıyor.
- Yeni backend isteği çıkmadı.
