# P14 raporu

Tarih: 1 Oca 2027 · Prompt sürümü: v2 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `351a662`, kod `2cbb3fc`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Sayfa | geçti | |
| 2 Grafikler | geçti | İlk varlık kendiliğinden en üstte çıktı, `x` değerini ters vermek gerekmedi |
| 3 Ölçü ve doküman eşitliği | geçti | Ekrana sahte veriyle açık ve koyu temada, 360 dp'de 1,3 kat yazıyla, yatayda, uzun değerlerle, tek kayıtla ve işlem yokken bakıldı. Bir hata bulundu ve düzeltildi, aşağıda |
| 4 [İNSAN] Deneme | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 5 Doğrulama | geçti | |

Adım 3'te görüntüde çıkan hata: uzun tutarda ve büyük yazıda sayı satırlarının altında gereksiz boşluk kalıyor, yan yana iki ad farklı hizada duruyordu. Küçülen sayının tek satır olduğu belirtildi, adlar alta hizalandı. Bunu yakalayan kontrol `layout_test.dart`'a yazıldı.

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 88.2s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+1306: All tests passed!` (P13 sonunda 1274, yeni 32). 98 dosya | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "RouteMeta.anyOf:"` | `23` | `23` | ✅ |
| K5 | `fl_chart` kullanan dosyalar | Sadece `price_chart.dart` ve `report_charts.dart` | `lib/screens/markets/price_chart.dart`, `lib/screens/reports/report_charts.dart` | ✅ |
| K6 | Yüzde | Boş | Boş | ✅ |
| K7 | Hazır göstergeler, zaman dönüştürme | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 7 numaranın hepsi "var" | ✅ |
| K9 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 4 | Altı madde görüldü | Kullanıcı: "Hepsi çalıştı" | ✅ |

Ek kontrol: 22 satır geçici olarak bozuldu, testler 21'ini yakaladı: çubuğun en büyük değeri, grafiğin yönü, dilimin rengi ve yazısı, piyasa adı yerine kod, uzun sembol, büyük yazı, kapalı dokunma ve animasyon, ekran okuyucu cümlesi, "işlem yok" kararı, yenileme, iki şerit, hatada eski veri, açılışta ek istek, küçülen sayı (2 satır), menü ve sayfa yetkisi, ana sayfadaki bağlantı. Kaçan satır "Bugün" bölümündeki `MergeSemantics`'ti: bölüm onsuz da ekran okuyucuya tek buton olarak okunuyor. Gereksiz olduğu için silindi, "Bugün" başlığının göründüğü hâl de teste eklendi. Dosyalar aynen geri kondu. K1–K9 bundan sonra, son kodla çalıştırıldı.

## Adım 4'te görülenler

Kullanıcı 1 Oca 2027'de denedi ve altı maddenin tamamı için "Hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Menü'de ve ana sayfada "Raporlar"; "Bugün" aynı sayfayı açar | ✅ |
| 2 Sayılar, çubuklar ve tutarlar web'deki raporla aynı | ✅ |
| 3 Yeni alımdan sonra aşağı çekince işlem sayısı bir artar | ✅ |
| 4 Uçak modunda veriler kalır, ince şerit çıkar | ✅ |
| 5 Yatayda ve koyu temada okunur | ✅ |
| 6 Yatırımcı ve İzleyici'de yok; geliştirici modunda 403 mesajı | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 2 dosya): `screens/reports/reports_screen.dart`, `screens/reports/report_charts.dart`
- Değişen (`lib/`, 4 dosya): `app_router`, `routes`, `menu_items`, `screens/dashboard/today_section.dart`
- Oluşan (`test/`, 1 dosya): `screens/reports/reports_screen_test.dart`
- Değişen (`test/`, 3 dosya): aşağıdaki tablo
- Doküman: 05 bölüm 8, 10, `modules/reporting.md`, `modules/dashboard.md`
- `pubspec.yaml` ve `android/` değişmedi

## Değişen eski testler

| Dosya | Ne değişti | Neden |
|---|---|---|
| `menu_items_test` | Yeni test: "Raporlar" `REPORT_READ` ile görünür ve Yönetim'in sonundadır. "Piyasa yönetimi" testinde beklenen listeye "Raporlar" eklendi | Menü öğesi eklendi |
| `dashboard_screen_test` | Elle yazılmış "Raporlar" örneği kaldırıldı, gerçek menü kullanılıyor; "Bugün" bölümünün bağlantısı ve ekran okuyucu cümlesi için iki test | Gerçeği geldi |
| `layout_test` | Uzun değerli ve işlemsiz rapor; uzun hacim, uzun sembol ve açıklamanın yeri için ayrı test | Adım 3 |

## Prompt'tan sapmalar ve sebepleri

Yok. Kod bittikten sonra ekrandaki metinler ve davranışlar prompt v2 ve `reporting.md` ile tek tek karşılaştırıldı.

Kodlamadan önce üç nokta kullanıcıya soruldu, cevabına göre önce prompt ve dokümanlar düzeltildi (v2, Sürüm notları): "Raporlara git"in yeri, ana sayfadan açılışta yenileme, 05 ile `reporting.md`'deki uyuşmayan satırlar. Bunlar sapma değildir.

Prompt'un ölçü vermediği yerlerde tuvaldeki Raporlar ekranı kullanıldı: pastanın çapı 132 dp, ilk dilim saat 12'den başlar, dört sayının arasında ve grafiklerin arasında ince çizgi vardır.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı kodda elle düzeltme yapmadı.

## Kavramlar

- **`BarChart`'ı döndürme:** `fl_chart` çubukları hep aşağıdan yukarı çizer; `rotationQuarterTurns: 1` bitmiş grafiği çeyrek tur sağa yatırır, böylece alt eksen sola, üst eksen sağa gelir. Eksen yazıları da birlikte döneceği için `SideTitleWidget` onları ters yöne çevirip düz tutar.
- **`FittedBox`:** İçindeki widget'ı önce kendi doğal boyunda ölçer, yer yetmezse resim gibi küçültür. `BoxFit.scaleDown` sadece küçültür, büyütmez; bu yüzden uzun hacim kesilmeden sığar, kısa sayılar aynı boyda kalır.

## Açık sorular ve sorunlar

- `docs/09-api-specification.md`'de bir tablonun (bölüm 5.4) boşlukları değişmiş durumda. Bu işte değiştirilmedi, içeriği aynı; büyük olasılıkla bir düzenleyici hizalamış.
- Yeni backend isteği çıkmadı.
