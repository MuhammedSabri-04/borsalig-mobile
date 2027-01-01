# P14 – Raporlar

| Alan | Değer |
|---|---|
| ID | P14 |
| Modül | reporting |
| Bağımlılık | P05 (grafik kalıbı, piyasalar), P10 (`reportProvider`) |
| Girdi dokümanları | docs/modules/reporting.md, docs/05-ui-ux-guidelines.md bölüm 2, 5, 7, 8, 14, docs/06-authentication-authorization.md bölüm 6, docs/07-coding-standards.md bölüm 5.8, docs/09-api-specification.md bölüm 5.13 |
| Hedef | Yetkili kullanıcı günün özetini dört sayı ve iki grafikle görür |

## 1. Amaç ve kapsam

Ekran: 20 Raporlar. Ana sayfadaki "Bugün" bölümü bu sayfaya bağlanır. Karşılanan gereksinimler: FR-RPT-01, 04 · FR-MOB-08, 09, 13 · NFR-MOB-01, 02, 06, 11.

**Bu prompt'ta yoktur:** tarih seçimi, geçmiş günler, dışa aktarma (API'de yok) · değerlerin hesabı (FR-RPT-02, 03 backend'dedir) · tablet düzeni (M40).

**Öncekinden gelir (P05–P10):** P10'dan `Report`, `TopInstrument`, `MarketVolume`, `IReportRepository`, `reportProvider`, `FakeReportRepository`, ana sayfanın "Bugün" bölümü; `price_chart.dart` (`fl_chart` ve `Semantics` kalıbı), `marketsProvider`, `AppColors.marketColor`, `Formatters.money`, `portfolio_screen.dart` (aşağı çekilen sayfa kalıbı: `RefreshBar`, `StaleBar`, `RefreshIndicator.noSpinner`), `LoadingView`, `ErrorView`, `EqualColumns`, `AppTopBar`, `menuItems`; testte `pumpSession`, `pumpApp`, `FakeBackend`.
**Sonrakine kalır:** Faz 6'nın son ekranıdır. P15 dört rolün menüsünü birlikte dener.

P10 çalıştırılınca ondan gelen adlar koddakiyle karşılaştırılır. Diğer adlar 1 Oca'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/reporting.md`: tamamı.
2. `docs/05`: bölüm 2 (piyasa renkleri), 5, 7, 8 (ekran 20), 14 (3. satır: yüzde yazılmaz).
3. `docs/06`: bölüm 6. `docs/07`: bölüm 5.8, 7, 9.
4. `docs/09`: bölüm 5.13.
5. `fl_chart` 1.3.2 kaynağı: `BarChartData.rotationQuarterTurns`, `SideTitleWidget`, `PieChartSectionData`.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur (`fl_chart` 1.3.2 zaten var), `pubspec.yaml` ve `android/` değişmez. `reportProvider`'ın aralığı P10'daki gibi 60 saniyedir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Veri | P10'un `reportProvider`'ı değişmeden kullanılır. Ana sayfayla ortaktır: sayfa açılınca eldeki değer hemen görünür, 60 saniyelik sırası gelince yenilenir. Ana sayfadan açılışta ayrıca istek atılmaz. Ana sayfa bir süredir görünmüyorsa (Menü'den açılış) provider'ın kendi kuralıyla hemen okunur |
| Piyasa adı | `marketsProvider`'ın `value`'su, kod eşleşmezse kod. Yüklenirken veya hatada sayfa beklemez |
| Grafikler | `lib/screens/reports/report_charts.dart`: `TopInstrumentsChart(items)` ve `MarketVolumeChart(items, nameOf)`. Ekran `fl_chart` import etmez |
| Çubuk grafik | `BarChart`, `rotationQuarterTurns: 1`. Sembol ve işlem sayısı eksen başlığıdır (`SideTitleWidget` metni düz tutar). Yükseklik satır sayısına göre: her çubuk 24 dp, aralarında boşluk. `maxY` ilk varlığın sayısı |
| Sıra | Yatay çizimde ilk varlık en üstte olmalıdır. Ters çıkarsa liste çevrilmez, grubun `x` değeri ters verilir; testte en üstteki sembol denetlenir |
| Pasta grafik | `PieChart`, `showTitle: false`, `value: volume`. Renk `marketColor(code)`. Açıklama ayrı widget'tır: renk karesi, ad, tutar |
| Dokunma | İki grafikte `touchData` kapalıdır |
| Animasyon | Cihazda animasyon kapalıysa grafiklerin geçiş süresi sıfırdır |
| "İşlem yok" | `topInstruments` ve `volumeByMarket` ikisi de boşsa. Biri doluysa dolu olan çizilir |
| Dört sayı | `GridView` değil, iki satır iki sütun (`Row` + `Expanded`). Uzun hacim `FittedBox(fit: BoxFit.scaleDown)` ile küçülür |
| Route | `/reports`, `REPORT_READ`, çerçevenin dışında |
| Menü | Yönetim'in son öğesi: "Raporlar", `Icons.bar_chart_outlined`, `REPORT_READ` |
| Ana sayfa | "Bugün" bölümünün tamamı dokunulabilir, `Routes.reports`'u açar. Sayıların altında ayrı satır: solda "Raporlara git", sağda ok |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/screens/reports/reports_screen.dart` | yeni | Dört sayı, grafikler, yenileme |
| `lib/screens/reports/report_charts.dart` | yeni | İki grafik ve açıklama |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/reports` |
| `lib/screens/menu/menu_items.dart` | değişir | Bir öğe |
| `lib/screens/dashboard/` ("Bugün" bölümü) | değişir | Bağlantı |
| `test/screens/reports/reports_screen_test.dart` | yeni | Adım 1 ve 2 |
| `test/screens/dashboard/dashboard_screen_test.dart`, `menu_items_test.dart` | değişir | Bağlantı, kısayol, menü |
| `test/screens/layout_test.dart` | değişir | Dolu ve boş rapor |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Bugün işlem yok | "Bugün henüz işlem yok", dört sayı durur, grafik çizilmez | Test, adım 2 |
| Tek varlık, tek piyasa | Tek çubuk; tam daire ve tek açıklama satırı | Test, adım 2 |
| 20 karakterlik sembol | Sembol sığar veya kısalır, çubuk kaybolmaz | Test, adım 3 |
| Hacim 1.234.567.890,12 ₺ | Kesilmez, küçülür | Test, adım 3 |
| Piyasalar okunamaz veya kod listede yok | Kodun kendisi yazılır | Test, adım 2 |
| Bilinmeyen piyasa kodu | `marketColor`'ın varsayılan rengi, hata yok | Test, adım 2 |
| Yenileme hata alır | Son veri ve "Rapor güncellenemiyor" | Test, adım 1 |
| Gün değişir | Yenilemede gelen değer yazılır, mobil tarih denetlemez | Test, adım 1 (değer değişince ekran değişir) |
| Ana sayfadan açılış | Eldeki rapor hemen görünür, ikinci istek atılmaz | Test, adım 1 |
| Yetkisiz, geliştirici modu açık | 403 mesajı, `ErrorView`, istek yinelenmez | Test, adım 1 |
| Sayfa açıkken `REPORT_READ` kalkar | Dashboard, "Bugün" de yok | Test, adım 1 |

### 3.5 YAPMA listesi

1. Yüzde yazma veya hesaplama (M38, B11). Dilimin oranını `fl_chart` bulur.
2. Listeleri yeniden sıralama, toplama veya eksik piyasayı sıfırla ekleme.
3. Ekranda bugünün tarihini veya "son güncelleme" saatini yazma (M27).
4. `reportProvider`'ın ikinci kopyasını yazma.
5. Sabit renk kullanma, renkler temadan gelir.
6. Boş listeyle grafik çizme.

## 4. Adımlar

1. **[AJAN] Sayfa**: route, menü, dört sayı, üç durum, yenileme, ana sayfa bağlantısı. Testler: FR-RPT-01 (sayılar, yenileme), FR-RPT-04, FR-MOB-09, 13, NFR-MOB-02, 11.
   Kontrol: `flutter test test/screens/reports test/screens/menu test/screens/dashboard` → hepsi geçer
2. **[AJAN] Grafikler**: `report_charts.dart`. Testler: FR-RPT-01 (çubuk sayısı ve sırası, dilim sayısı ve değeri, açıklama metni, "%" yok, işlem yok, kod yedeği), ekran okuyucu cümleleri.
   Kontrol: `flutter test test/screens/reports` → hepsi geçer
3. **[AJAN] Ölçü ve doküman eşitliği**: dolu ve boş rapor `layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema. Görüntülere bakılır: sıra, yazıların düz durması, koyu temada dilim renkleri.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
4. **[İNSAN] Emülatör denemesi**, canlı backend'le.
   1. Piyasa Yöneticisi ile gir: Menü'de ve ana sayfada "Raporlar". "Bugün"e dokun: aynı sayfa.
   2. Dört sayı, çubuklar ve piyasa tutarları web arayüzündeki raporla aynı.
   3. Başka bir oturumda küçük bir alım yap, aşağı çek: işlem sayısı bir artar.
   4. Uçak modunda aşağı çek: veriler kalır, ince şerit çıkar.
   5. Yatay tut ve koyu temaya geç: grafikler ve yazılar okunur.
   6. Yatırımcı ve İzleyici'de "Raporlar" yok. İzleyici'de geliştirici moduyla açınca 403 mesajı.
5. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–3 | `flutter analyze` | `No issues found!` |
| K2 | 1–3 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–3 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 1 | Aşağıda | `23` (P10–P13 çalıştırıldıktan sonra) |
| K5 | 2 | Aşağıda | Sadece `price_chart.dart` ve `report_charts.dart` |
| K6 | 2 | Aşağıda | Boş: yüzde yazılmıyor |
| K7 | 1–3 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–3 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–3 | P03'teki K11 komutu | Boş |
| K10 | 4 | [İNSAN] adım 4 | Altı madde görüldü |

```bash
# K4
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K5
grep -rl "package:fl_chart" lib
# K6
grep -rnE "%|percent" lib/screens/reports
# K8
for n in FR-RPT-0{1,4} FR-MOB-{09,13} NFR-MOB-0{1,2} NFR-MOB-11; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P14_rapor.md`. Ek olarak:

- Adım 4'ün her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `BarChart`'ı döndürme, `FittedBox`.
- `docs/10`'a FR-RPT-01 ve FR-RPT-04 satırları. Web tarafı: borsalig-web `docs/prompts/10-duyuru-yonetim-rapor.md` (P-10.4 özet rapor · P-10.5 ve P-10.6 testler).
- `docs/PLAN.md` Faz 6'nın "Raporlar" kutusu ve fazın "Bitti sayılır" koşulu (dört rol, dört menü), README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. Yatay çubuğun yazılarının düz kaldığı `fl_chart` 1.3.2 kaynağından doğrulandı, ek çizim kodu gerekmiyor.
- v2 (1 Oca 2027): kod yazılmadan önce koda ve tasarım tuvaline bakılarak netleştirildi, kararları kullanıcı verdi. (1) "Raporlara git"in yeri belirsizdi ("yanında"): sayıların altında ayrı satırdır, bölümün tamamı dokunulabilir. (2) Ana sayfadan açılışta rapor hemen yeniden okunmaz, ortak 60 saniyelik sıra yeter. (3) 05'te ekran 20'nin ortak widget'ı `InfoRow` yazıyordu, pastanın açıklaması ayrı widget olduğu için düzeltildi; reporting.md'ye tuvalden ayrılan üç yer daha yazıldı.
