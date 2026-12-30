# P05 – Piyasalar ve varlık detayı

| Alan | Değer |
|---|---|
| ID | P05 |
| Modül | market (piyasalar ve varlık detayı) |
| Bağımlılık | P04 |
| Girdi dokümanları | docs/modules/market.md, docs/05-ui-ux-guidelines.md, docs/07-coding-standards.md, docs/09-api-specification.md bölüm 5.4, docs/03-technical-architecture.md bölüm 7 |
| Hedef | Kullanıcı canlı backend'deki varlıkları arar, süzer, fiyatlarının değişimini izler ve bir varlığın grafiğini açar; periyodik yenileme ve sayfalı liste kalıpları sonraki ekranlar için hazırdır |

## 1. Amaç ve kapsam

İlk tam veri ekranı ve sonrakilerin kalıbı. Ekranlar: 4 Piyasalar, 5 Varlık detayı. Karşılanan gereksinimler: FR-MKT-01…05 · FR-SIM-01 · FR-MOB-10, 14, 15 · NFR-MOB-01, 02, 11 · NFR-API-03, 07, 08.

**Bu prompt'ta yoktur:** "Al", "Sat" ve varlıktaki pozisyon (P06) · "Takip listesine ekle", "Alarm kur" ve üst banttaki kısayolları (P08) · bildirim zili (P09) · yenileme aralığını değiştiren Ayarlar ekranı (P10) · varlık yönetimi (P13) · tablet düzeni (M40).

**Öncekinden gelir (P04):** `ApiClient.get(path, query:)`, `ApiException` (`status`, `handledBySession`, `isNetwork`), `apiClientProvider`, `appActiveProvider`, `refreshSecondsProvider`, `appRoutes()`, `Routes`, `AppShell` ve `shellTabs`, `AppTopBar`, `LoadingView`, `ErrorView`, `EmptyState`, `RankBarsIndicator`, `AppColors`; testte `pumpSession`, `pumpApp`, `setDevice`, `FakeAuthRepository`, `investor`, `viewer`.
**Sonrakine kalır:** `PageResult`, `PagedNotifier`, `PagedListView`, `PeriodicRefresh`, `RefreshBar`, `StaleBar`, `Formatters`, `AppTabs`, `SelectMenu`, `StatusBadge`, `InfoRow`, `PriceText` (P06 ve sonrası) · `instrumentProvider`, `marketsProvider` (P06, P07) · `InstrumentRow` (P08, P10, P13) · `Routes.instrument(id)` · `pumpSession`'ın `overrides` parametresi, `FakeMarketRepository`, `FakeInstrumentRepository`.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/market.md`: tamamı. Metinler, ekran durumları ve aralıklar oradan alınır.
2. `docs/07`: bölüm 5.1, 5.2, 5.4, 5.5, 5.6, **5.8 ve 5.9** (iki kalıbın kodu), 7, 9.
3. `docs/05`: bölüm 2, 3, 4, 5, 6, 9, 11, 12.
4. `docs/09`: bölüm 5.4.
5. `docs/02`: "Mobilde ortak kurallar" (para, fiyat, zaman biçimi).
6. `docs/prompts/raporlar/P04_rapor.md`: sapmalar ve gerçek adlar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

| Öğe | Değer |
|---|---|
| Paketler | Yeni paket yok. Grafik `fl_chart` 1.3.2 ile (kurulu). `pubspec.yaml` ve `android/` değişmez |
| Sayfa | 20 satır, yenilemede en fazla 100 |
| Aralıklar | Fiyat `refreshSecondsProvider`, piyasalar ve grafik 60 sn |
| Arama beklemesi | 400 ms |

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Yenileme kalıbı | `PeriodicRefresh` mixin'i 07 bölüm 5.8'deki gibi. `build` içinde `refreshEvery(aralık)`, `fetch()` yeni veriyi okur |
| Sayfalama kalıbı | `PagedNotifier` 07 bölüm 5.9'daki gibi. Sıradaki sayfa numarası `pages`'tir, satır sayısından hesaplanmaz |
| Hatanın görünmesi | Yenileme hatası `AsyncError` yazar, Riverpod eski değeri saklar. `hasValue && hasError` → `StaleBar`. 404'te eski değer yerine `ErrorView` |
| Süzgeç | `InstrumentFilter` ekranın durumudur ve `instrumentsProvider(filter)` parametresidir. Eski cevap bu yüzden ekrana ulaşamaz |
| Fiyatın yönü | `InstrumentsNotifier.fetch()` yeni fiyatı aynı id'li eski satırınkiyle karşılaştırır ve `PricedInstrument` üretir. İlk sayfa, sonraki sayfa ve elle yenileme `none` verir |
| Aşağı çekme | `RefreshIndicator.noSpinner` ve kendi `RefreshBar`'ımız. Flutter'ın yuvarlak göstergesi kullanılmaz (M33) |
| Sonraki sayfa | Listenin son satırı çizilince istenir. Hata varsa kendiliğinden denenmez |
| Süzgeçler ve liste | İkisi de tek `CustomScrollView`'dedir. Yükseklik 480 dp ve üstündeyse süzgeç üstte sabit, altındaysa listeyle kayar |
| Seçim listesi | `SelectMenu<T>`, `MenuAnchor` ile. `PopupMenuButton` "Tüm sektörler"in `null` değerini "vazgeçildi" sayar |
| Piyasa süzgeci | `AppTabs` değil, kendi widget'ı: iki satırlı sütunlar yalnız burada var |
| Grafik ekseni | X, `recordedAt`'in dakikasıdır. Y'nin alt ve üst sınırına en düşük ve en yüksek değerin farkının %5'i kadar boşluk eklenir; bütün fiyatlar eşitse fiyatın %1'i |
| Grafik ve ekran okuyucu | Grafik `ExcludeSemantics` içinde, dışında tek cümlelik `Semantics` |
| Sayı biçimi | `Formatters`: `money`, `price`, `signedMoney`, `percent`, `quantity`, `dateTime`, `shortDateTime`, `commissionRate`. Eksi işareti "−" (U+2212), iki yazı tipinde de var |
| Alt sayfa | Varlık detayı kabuğun dışında bir route'tur, `context.push` ile açılır |

**Komisyon oranı:** `commissionRate(0.002)` → "binde 2", `0.0005` → "binde 0,5".

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/market.dart`, `sector.dart`, `instrument.dart`, `price_point.dart`, `page_result.dart` | yeni | Modül dokümanı bölüm 2 |
| `lib/models/instrument_filter.dart`, `priced_instrument.dart` | yeni | Süzgeç; `PriceDirection` ve yönlü satır |
| `lib/repositories/market_repository.dart`, `instrument_repository.dart` ve `impl/` | yeni | `IMarketRepository`: `getMarkets`, `getSectors`. `IInstrumentRepository`: `getInstruments(filter, page:, size:)`, `getInstrument(id)`, `getPrices(id, limit:)` |
| `lib/providers/periodic_refresh.dart`, `paged_notifier.dart` | yeni | Kalıplar |
| `lib/providers/market_providers.dart` | yeni | `marketRepositoryProvider`, `marketsProvider`, `sectorsProvider` |
| `lib/providers/instrument_providers.dart` | yeni | `instrumentRepositoryProvider`, `instrumentsProvider(filter)`, `instrumentProvider(id)`, `pricesProvider((id:, limit:))` |
| `lib/core/utils/formatters.dart` | yeni | 3.2'deki metotlar |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/markets` (ikinci dal), `/instruments/:id`, `Routes.instrument(int id)` |
| `lib/widgets/app_shell.dart` | değişir | `shellTabs`'a ikinci sırada "Piyasalar" |
| `lib/widgets/` | yeni | `refresh_bar` (`RefreshBar`, `StaleBar`), `paged_list_view`, `app_tabs`, `select_menu`, `price_text`, `instrument_row`, `info_row`, `status_badge` |
| `lib/screens/markets/` | yeni | `markets_screen`, `market_filter`, `instrument_detail_screen`, `price_chart` |
| `test/support/pump_session.dart` | değişir | `overrides` parametresi |
| `test/support/fake_market_repository.dart`, `fake_instrument_repository.dart` | yeni | İstekleri kaydeder; `error` ve `gate` `FakeAuthRepository`'deki gibi |
| `test/widgets/app_shell_test.dart`, `test/screens/layout_test.dart` | değişir | Üç sekme; iki yeni ekran |
| `test/…` | yeni | Adım 1–8'deki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Eski aramanın cevabı yenisinden sonra gelir | Son aramanın sonucu kalır | Test, adım 6 |
| Hızlı yazılır | 400 ms sonra tek istek | Test, adım 6 |
| Başka sekme, üstte sayfa, uygulama arkada | İstek yok; dönünce hemen bir istek | Test, adım 3 ve 7 · [İNSAN] 9.6 |
| Yenileme hata alır, sonra düzelir | Son fiyat kalır, şerit çıkar ve kalkar | Test, adım 3 · [İNSAN] 9.5 |
| Önceki yenileme bitmeden süre dolar | İkinci istek atılmaz | Test, adım 3 |
| İlk yükleme hata aldı | Periyodik istek yok, "Tekrar dene" beklenir | Test, adım 3 |
| Liste kayar: iki sayfa arasında yeni varlık eklenir | Tekrar eden satır ve sonsuz istek yok | Test, adım 3 |
| Sonraki sayfa beklerken aşağı çekilir | Eski sayfa yeni listeye eklenmez | Test, adım 3 |
| Sonraki sayfa hata aldı, sonra fiyatlar yenilendi | Alttaki mesaj kalır, sayfa kendiliğinden istenmez | Test, adım 3 |
| Varlık ekran açıkken silinir (404) | `ErrorView`, yenileme durur | Test, adım 7 |
| Piyasa listede yok | Durum, saat ve para birimi yazılmaz | Test, adım 7 |
| Geçmiş boş, tek kayıt, bütün fiyatlar eşit | Metin; nokta; düz çizgi. Hata yok | Test, adım 7 |
| Cihaz saat dilimi UTC | "24.12 14:12" değişmez | Test, adım 1 |
| 360 dp, 1,3 kat yazı, 100 karakterlik ad, `95.000,00` fiyat | Taşma yok, fiyat tam | Test, adım 8 |

### 3.5 YAPMA listesi

1. Ekranda veya widget'ta istek için `Timer` kurma. Tek istisna aramanın 400 ms beklemesidir.
2. `CircularProgressIndicator`, `RefreshIndicator(` ve `LinearProgressIndicator` kullanma.
3. `DateTime.now()`, `toLocal()`, `toUtc()` kullanma. Piyasanın açık olduğunu saatten hesaplama.
4. Fiyat farkını, yüzdeyi veya "günlük değişim"i yazma.
5. "Al", "Sat", takip, alarm veya zil için boş ya da çalışmayan buton koyma.
6. Süzgeç değişince eski isteği elle iptal etmeye veya numaralamaya çalışma, `family` bunu yapar.
7. `includeInactive` parametresini gönderme.

## 4. Adımlar

1. **[AJAN] Modeller ve biçimler**: beş model, süzgeç, `Formatters`. Testler: `test/models/` (NFR-API-03 bilinmeyen alan; FR-MKT-01 saat etiketi; FR-MOB-14 `hasMore`), `test/core/utils/formatters_test.dart` (NFR-API-07: `1.234,56 ₺`, `43,1234`, `95.000,00`, eksi, sıfır; NFR-API-08).
   Kontrol: `flutter test test/models test/core/utils` → hepsi geçer
2. **[AJAN] Repository'ler**: iki arayüz ve impl. Boş süzgeç alanı sorguya eklenmez. Test `test/repositories/`: FR-MKT-02 ve 03 (sorgu), FR-MKT-05 (`limit`).
   Kontrol: `flutter test test/repositories` → hepsi geçer
3. **[AJAN] Kalıplar ve provider'lar**: `PeriodicRefresh`, `PagedNotifier`, `marketsProvider`, `sectorsProvider`, `instrumentsProvider`, `instrumentProvider`, `pricesProvider`; sahte repository'ler. Testler `test/providers/`: FR-MOB-10 (aralık, hata ve düzelme, 404, süren istek, ilk hata), FR-MOB-14 (3.4'teki dört sayfalama satırı, 100'den fazla satır), FR-MOB-15 (üç yön, ilk yükleme).
   Kontrol: `flutter test test/providers` → hepsi geçer
4. **[AJAN] Ortak widget'lar**: 3.3'teki sekiz dosya. `AppTabs` seçiliyi `Semantics(selected:)` ile bildirir. `PriceText`'te yön okunur: "318,40 lira, yükseldi". Testler `test/widgets/`: FR-MOB-15 (`PriceText`), FR-MOB-14 (`PagedListView`: son satır, alttaki hata, aşağı çekme şeridi), NFR-MOB-11 (Flutter göstergesi yok).
   Kontrol: `flutter test test/widgets` → hepsi geçer
5. **[AJAN] Route'lar ve sekme**: `/markets`, `/instruments/:id`, `shellTabs`. Yetki kodu yoktur. Geri tuşu detaydan listeye döner, listenin yeri korunur. P04'ün etkilenen testleri güncellenir, silinmez.
   Kontrol: `flutter test test/core/router test/widgets/app_shell_test.dart` → hepsi geçer
6. **[AJAN] Piyasalar ekranı**: modül dokümanı bölüm 4. Test `test/screens/markets/markets_screen_test.dart`: FR-MKT-01, 02, 03, FR-SIM-01, FR-MOB-14 (eski cevap), NFR-MOB-02 (Loading, Error, Empty; süzgeç okunamadı).
   Kontrol: `flutter test test/screens/markets/markets_screen_test.dart` → hepsi geçer
7. **[AJAN] Varlık detayı**: `PriceChart` ve ekran. Testler `test/screens/markets/`: `instrument_detail_screen_test.dart` (FR-MKT-04, 05, FR-SIM-01, FR-MOB-10: listeden detaya geçince liste isteği durur, dönünce sürer; başka sekme; arka plan), `price_chart_test.dart` (FR-MKT-05: boş, tek kayıt, eşit fiyat, 1.000 kayıt, ekran okuyucu cümlesi).
   Kontrol: `flutter test test/screens/markets` → hepsi geçer
8. **[AJAN] Ölçü ve görüntü**: iki ekran `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema, dolu / boş / hata. Ayrıca iki ekranın sahte veriyle çizilen görüntüsüne açık ve koyu temada, dikey ve yatayda bakılır. Görüntüler `build/` altında kalır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
9. **[İNSAN] Emülatör denemesi**, canlı backend'le:
   1. "Piyasalar" sekmesi: 14 varlık görünür, piyasaların durumu web arayüzündekiyle aynıdır.
   2. "tür" yaz: Türk Hava Yolları gelir. BIST'i ve bir sektörü seç, liste daralır. Eşleşmeyen bir şey yaz, "Filtreleri temizle" hepsini geri getirir.
   3. CRYPTO'yu seçip bekle: fiyatlar 5 saniyede bir değişir, değişenler renkli ve oklu olur.
   4. Bir varlığa dokun: fiyat ve grafik gelir. Üç aralığı dene, grafiğe dokununca fiyat ve zaman çıkar.
   5. Uçak modunu aç: fiyatlar kalır, "Fiyatlar güncellenemiyor" çıkar. Kapatınca şerit kalkar.
   6. Uygulamayı arkaya al, bir dakika sonra aç: fiyatlar hemen yenilenir.
   7. Listeyi aşağı çek: "Fiyatlar yenileniyor". Geri tuşu detaydan listeye aynı yere döner.
   8. Telefonu yan çevir ve koyu temaya geç: iki ekran da okunur.
10. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–8 | `flutter analyze` | `No issues found!` |
| K2 | 1–8 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–8 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3, 6 | Aşağıda | Sadece `periodic_refresh.dart`, `markets_screen.dart`, `rank_bars_header.dart`, `wake_up_hint.dart` |
| K5 | 4 | Aşağıda | Boş (NFR-MOB-11) |
| K6 | 1–7 | Aşağıda | Boş (M27) |
| K7 | 1, 7 | Aşağıda | Önce sadece `formatters.dart`, sonra sadece `price_chart.dart` |
| K8 | 6, 7 | Aşağıda | Boş: çalışmayan buton yok |
| K9 | 1–8 | Aşağıda | Listedeki her numara için "var" |
| K10 | 1–8 | P03'teki K11 komutu | Boş |
| K11 | 9 | [İNSAN] adım 9 | Sekiz madde görüldü |

```bash
# K4
grep -rlE "\bTimer\b" lib
# K5
grep -rnE "CircularProgressIndicator|LinearProgressIndicator|RefreshProgressIndicator|RefreshIndicator\(" lib
# K6
grep -rnE "toLocal\(|toUtc\(|DateTime\.now" lib
# K7
grep -rl "toStringAsFixed" lib; echo "---"; grep -rl "fl_chart" lib
# K8
grep -rnE "'(Al|Sat|Alarm kur|Takip listesine ekle)'|includeInactive" lib
# K9
for n in FR-MKT-0{1,2,3,4,5} FR-SIM-01 FR-MOB-1{0,4,5} NFR-MOB-0{1,2} NFR-MOB-11 NFR-API-0{3,7,8}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P05_rapor.md`. Ek olarak:

- Adım 9'un her maddesi için görülen sonuç.
- İlk kez geçen kavramlar ikişer cümleyle: `AsyncValue`, `AsyncNotifier`, `family`, `autoDispose`, mixin, sliver.
- `docs/10`'a MKT, SIM ve FR-MOB satırları. Web tarafının prompt ve testleri: borsalig-web `docs/prompts/06-piyasa-ve-simulator.md` (P-6.2, P-6.4).
- `docs/PLAN.md` Faz 4'ün ilk iki kutusu ve "Şu an" satırı, README indeksi.

## Sürüm notları

- v1 (30 Ara 2026): ilk yazım. Yenileme ve sayfalama kalıbı git'e girmeyen `build/` klasöründe 10 testle denendi. Deneme iki şey gösterdi: sıradaki sayfa satır sayısından hesaplanırsa araya kayıt girince aynı sayfa sürekli istenir; aşağı çekme hata alınca bekleyen sayfa atılırsa liste "yükleniyor"da takılır. 07 bölüm 5.9'daki kod ikisini de çözer.
