# P08 – İzleme listesi ve fiyat alarmı

| Alan | Değer |
|---|---|
| ID | P08 |
| Modül | watchlist-alerts |
| Bağımlılık | P05, P07 (ondalık alan) |
| Girdi dokümanları | docs/modules/watchlist-alerts.md, docs/modules/market.md bölüm 4, docs/05-ui-ux-guidelines.md bölüm 5, 7, 8, docs/06-authentication-authorization.md bölüm 6 ve 7, docs/07-coding-standards.md, docs/09-api-specification.md bölüm 5.9 ve 5.10 |
| Hedef | Yatırımcı varlıkları listelerde toplar, fiyat alarmı kurar ve siler; yetkisi olmayan bunları görmez |

## 1. Amaç ve kapsam

Ekranlar: 17 Takip ettiklerim, 18 Fiyat alarmları, Takip listesine ekle, Alarm kur. 5 Varlık detayına iki bağlantı, üst banda iki kısayol. Karşılanan gereksinimler: FR-WCH-01…06, 08 · FR-ALR-01, 03…07, 09 · FR-MKT-04 (P05'ten kalan iki bağlantı) · FR-MOB-08, 09, 13, 14 · INV-07 · NFR-MOB-01, 02, 06.

**Bu prompt'ta yoktur:** alarm bildirimi, zil ve rozet (P09) · ana sayfadaki takip bölümü (P10) · alarm düzenleme (M25).

**Öncekinden gelir (P04–P07):** `InstrumentRow`, `PriceText`, `InstrumentDetailScreen`, `instrumentProvider(id)`, `marketsProvider`, `PagedNotifier`, `PagedListView`, `AppTabs`, `AppTopBar(actions:)`, `ActionBar`, `ButtonPair`, `ActionBarBody`, `StatusBadge`, `SymbolLine`, `SplitRow`, `InfoBox`, `EmptyState`, `RefreshBar`, `StaleBar`, `AppTextField`, `SubmitButton`, `PermissionGate`, `showConfirmDialog`, `menuItems`, `RouteMeta.anyOf`, `messageProvider`, `orderActionsProvider` (kalıp), `Formatters`, `Validators`; P07'den `decimalInputFormatters`, `parseDecimal`; satır menüsü örneği `holding_row.dart`; testte `pumpSession`, `FakeBackend`, `FakeAuthRepository`, `test_market_data.dart`.
**Sonrakine kalır:** `Routes.alerts`, `alertsProvider` (P09) · `watchlistsProvider` (P10) · üst bant kısayolları, zil yanlarına gelir (P09) · `FakeWatchlistRepository`, `FakeAlertRepository`.

P07 çalıştırılınca `decimalInputFormatters` ve `parseDecimal` adları koddakiyle karşılaştırılır, farklıysa bu dosya düzeltilir. Diğer adlar 31 Ara'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/watchlist-alerts.md`: tamamı. Metinler, kurallar ve hata yerleri oradan alınır.
2. `docs/modules/market.md`: bölüm 4 (varlık detayı).
3. `docs/05`: bölüm 5, 7 ve 8 (ekran 5, 17, 18).
4. `docs/06`: bölüm 6 ve 7.
5. `docs/07`: bölüm 5.5–5.7, 5.9, 7, 9.
6. `docs/09`: bölüm 5.9 ve 5.10.
7. `docs/prompts/raporlar/P07_rapor.md`: sapmalar ve gerçek adlar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Bu modülde periyodik yenileme yoktur.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Yazma işlemleri | `watchlistActionsProvider` → `create`, `rename`, `delete`, `addItem`, `removeItem`. `alertActionsProvider` → `create`, `delete`. Sonuç ne olursa olsun `watchlistsProvider` veya `alertsProvider` geçersiz kılınır, hata ekrana fırlatılır |
| Seçili liste | Ekranın durumudur (`int?`). Listede yoksa ilk liste gösterilir. `create`'in döndürdüğü id seçilir |
| `InstrumentRow` | `Instrument` yerine alanlarını alır: `symbol`, `name`, `price`, `note` (piyasa kodu, isteğe bağlı), `isPassive` ("Pasif" rozeti), `direction`, `trailing`, `onTap`. Çünkü `WatchlistItem`'da piyasa ve sektör yoktur, sahte bir `Instrument` üretilmez. Piyasalar'ın görünüşü değişmez |
| `trailing` | Satırın dokunma alanının **dışında** durur (`HoldingRow`'daki gibi), yoksa `MergeSemantics` menüyü satırla birleştirir |
| "Geri al" | `AppMessage`'a isteğe bağlı `action` (`MessageAction(label, onPressed)`), `show(text, {action})`. `app.dart` bunu `SnackBarAction` ile çizer |
| Mesajın kapanması | `SnackBar(persist: false)`. Bu Flutter sürümünde eylemi olan SnackBar varsayılan olarak kendiliğinden kapanmaz (31 Ara'da denendi) |
| Kaydırarak çıkarma | `Dismissible.confirmDismiss` isteği gönderir ve her zaman `false` döner. Satırı kaldıran, yeniden okunan listedir. `onDismissed` kullanılmaz: satır ağaçta kalırsa Flutter hata verir |
| Ad penceresi | `showWatchlistNameDialog`: isteği pencere gönderir, 409 alanın altında kalır, sürerken butonlar kilitlidir. Başarıda `Watchlist` döner, vazgeçince null |
| Liste seçimi | `RadioGroup` ve `RadioListTile`. `RadioListTile`'ın kendi `groupValue`'su bu sürümde kullanımdan kalkmıştır |
| Koşul seçimi | `AppTabs`, emir formundaki "Al / Sat" gibi |
| Sayfalar | Dördü de çerçevenin dışında, `push` ile. "Varlık ekle" ve "Yeni alarm" `go(Routes.markets)` |
| Yetki | `/watchlists` ve `/instruments/:id/watchlist` `WATCHLIST_MANAGE`; `/alerts` ve `/instruments/:id/alert` `ALERT_MANAGE` |
| Kısayollar | `lib/widgets/top_bar_shortcuts.dart`: `WatchlistShortcut` (`Icons.star_outline`), `AlertsShortcut` (`Icons.alarm`). Zil simgesi P09'da bildirimindir, burada kullanılmaz |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/watchlist.dart`, `price_alert.dart`, `alert_request.dart` | yeni | Modül dokümanı bölüm 2. `WatchlistItem` ve `AlertCondition` kullanan modelin dosyasında |
| `lib/repositories/watchlist_repository.dart`, `alert_repository.dart` ve `impl/` | yeni | `IWatchlistRepository`: `getWatchlists`, `createWatchlist`, `renameWatchlist`, `deleteWatchlist`, `addItem`, `removeItem`. `IAlertRepository`: `getAlerts`, `createAlert`, `deleteAlert` |
| `lib/providers/watchlist_providers.dart`, `alert_providers.dart` | yeni | Repository, veri ve eylem provider'ları |
| `lib/providers/app_providers.dart`, `lib/app.dart` | değişir | `MessageAction`, `SnackBarAction` |
| `lib/core/utils/validators.dart` | değişir | `watchlistName`, `targetPrice` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | Dört yol |
| `lib/screens/menu/menu_items.dart` | değişir | İşlemler: "Emirlerim", "Takip ettiklerim", "Fiyat alarmları" |
| `lib/widgets/instrument_row.dart` | değişir | Alanlar ve `trailing` |
| `lib/widgets/top_bar_shortcuts.dart` | yeni | İki kısayol |
| `lib/screens/watchlist/` | yeni | `watchlists_screen`, `add_to_watchlist_screen`, `watchlist_name_dialog` |
| `lib/screens/alerts/` | yeni | `alerts_screen`, `alert_row`, `alert_form_screen` |
| `lib/widgets/instrument_summary.dart` | yeni | İki formun üstündeki varlık özeti |
| `lib/screens/markets/instrument_detail_screen.dart`, `markets_screen.dart`, `lib/screens/dashboard/dashboard_screen.dart`, `lib/screens/portfolio/portfolio_screen.dart` | değişir | İki bağlantı · kısayollar |
| `test/support/fake_watchlist_repository.dart`, `fake_alert_repository.dart` | yeni | İstekleri kaydeder; `error`, `gate` |
| `test/support/fake_backend.dart` | değişir | `watchlists`, `alerts` |
| `test/widgets/market_widgets_test.dart`, `test/screens/menu/menu_items_test.dart`, `test/screens/layout_test.dart` | değişir | Yeni satır alanları, üç menü öğesi, dört sayfa |
| `test/…` | yeni | Adım 1–7'deki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| "Alarm kur"a veya ekleme butonuna iki kez basılır | Tek istek | Test, adım 5 ve 6 |
| Cevap gelmez | Yinelenmez, belirsizlik mesajı, liste yeniden okunur | Test, adım 5 ve 6 |
| Satır iki kez hızlı kaydırılır | Tek çıkarma isteği | Test, adım 4 |
| Çıkarma hata alır | Satır yerine döner, mesaj | Test, adım 4 |
| "Geri al"a basıldığında ekran kapanmış | Varlık yine eklenir | Test, adım 4 |
| "Geri al" 409 alır (başka cihazdan eklendi) | Mesaj, liste yeniden okunur | Test, adım 4 |
| Seçili liste başka cihazdan silindi | İlk liste gösterilir | Test, adım 4 |
| Varlık bütün listelerde var | Buton kapalı, "Yeni liste" açık | Test, adım 5 |
| Hedef "318.40" veya "318,40" yazılır | İkisi de 318,40 | Test, adım 6 |
| Hedef şu anki fiyattan küçük, koşul "üstüne çıkınca" | Uyarı yok, istek gider | Test, adım 6 |
| Form açıkken varlık pasifleşir | 422 mesajı | Test, adım 6 |
| Alarm bu arada tetiklendi, silinir | Silinir | Test, adım 6 |
| Ekran açıkken yetki kalkar | Ana sayfa ve mesaj; varlık detayında bağlantı kaybolur | Test, adım 3 |
| Bilinmeyen alarm koşulu | Kod olduğu gibi | Test, adım 1 |
| 360 dp, 1,3 kat yazı, 50 karakterlik liste adı, 10 liste, `95.000,1234` | Taşma yok, fiyat tam | Test, adım 7 |

### 3.5 YAPMA listesi

1. Hedefi güncel fiyatla karşılaştırma, "zaten sağlanıyor" uyarısı yazma.
2. Alarma "Düzenle" veya "Yeniden etkinleştir" koyma (M25).
3. Listeyi veya alarmları dizme; varlık sayısından başka sayım gösterme.
4. Çıkarmada onay diyaloğu açma. Onay sadece liste ve alarm silmededir.
5. Seçili listeyi cihaza yazma.
6. Bu ekranlara periyodik yenileme ekleme.
7. Arayüzde "İzleme listesi" yazma. Ad "Takip ettiklerim" ve "Takip listesine ekle"dir (M32).
8. 401 ve 403 mesajını ekranda yeniden gösterme (`handledBySession`).

## 4. Adımlar

1. **[AJAN] Modeller ve repository'ler**: üç model, iki arayüz ve impl, iki doğrulama, iki sahte repository. Testler: `test/models/watchlist_alert_test.dart` (FR-ALR-03, 06, NFR-API-03), `test/repositories/watchlist_alert_repository_impl_test.dart` (FR-WCH-01…06 ve FR-ALR-01, 06, 07 yol, metot ve gövde), `test/core/utils/validators_test.dart`'a FR-WCH-01 ve FR-ALR-01 sınırları.
   Kontrol: `flutter test test/models test/repositories test/core/utils` → hepsi geçer
2. **[AJAN] Provider'lar ve mesaj eylemi**: iki provider dosyası, `MessageAction`. Testler: `test/providers/watchlist_alert_providers_test.dart` (FR-WCH-02, 06, FR-ALR-07: başarıda ve hatada yenileme), `test/app_test.dart`'a FR-WCH-06 (eylemli mesaj çizilir, basınca çalışır, kendiliğinden kapanır).
   Kontrol: `flutter test test/providers test/app_test.dart` → hepsi geçer
3. **[AJAN] Route'lar, menü, kısayollar, varlık detayı**: dört yol, iki menü öğesi, kısayollar, iki bağlantı, `InstrumentRow`. Testler: FR-MOB-08, FR-MOB-09, FR-WCH-08, FR-ALR-09 (dört rolde menü, kısayol, bağlantı, yol), FR-MKT-04, FR-MOB-13.
   Kontrol: `flutter test test/core/router test/screens/menu test/screens/markets test/widgets` → hepsi geçer
4. **[AJAN] Takip ettiklerim (17)**: sekmeler, liste menüsü, ad penceresi, çıkarma ve "Geri al". Testler `test/screens/watchlist/watchlists_screen_test.dart`: FR-WCH-01…04, 06, NFR-MOB-02.
   Kontrol: `flutter test test/screens/watchlist` → hepsi geçer
5. **[AJAN] Takip listesine ekle**: varlık özeti, seçenekler. Testler `test/screens/watchlist/add_to_watchlist_screen_test.dart`: FR-WCH-05.
   Kontrol: `flutter test test/screens/watchlist` → hepsi geçer
6. **[AJAN] Alarmlar (18) ve Alarm kur**: iki ekran. Testler `test/screens/alerts/`: FR-ALR-01, 03…07, FR-MOB-14, NFR-MOB-02.
   Kontrol: `flutter test test/screens/alerts` → hepsi geçer
7. **[AJAN] Ölçü ve doküman eşitliği**: dört sayfa `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema, klavye açık alarm formu ve ad penceresi. `docs/05` bölüm 5'te `InstrumentRow` satırı düzeltilir, `InstrumentSummary` ve kısayollar eklenir. Görüntülere açık ve koyu temada, dikey ve yatayda bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
8. **[İNSAN] Emülatör denemesi**, canlı backend'le, Yatırımcı hesabıyla. CRYPTO her gün açıktır, fiyatı birkaç saniyede bir değişir.
   1. Menü → "Takip ettiklerim": "Henüz listen yok". "Liste oluştur" → "Favoriler".
   2. Bir varlığın detayında "Takip listesine ekle" → "Favoriler listesine ekle". Listede görünür.
   3. Aynı varlıkta sayfayı yeniden aç: "Favoriler" seçilemez, "Listede var" yazar.
   4. Varlığı kaydırarak çıkar, "Geri al" de: geri gelir. Yeniden çıkar ve bekle: mesaj birkaç saniyede kapanır.
   5. İkinci liste oluştur, aynı adı ver: "Bu adla bir listeniz var" alanın altında. Listeyi yeniden adlandır ve sil.
   6. CRYPTO varlığında güncel fiyatın hemen üstüne ve hemen altına birer alarm kur. Bir dakika sonra 18'i aşağı çek: en az biri "Tetiklendi" ve zamanı görünür.
   7. Kapalı bir piyasanın varlığında "Alarm kur": iki not birlikte görünür.
   8. Bir alarmı sil. Tetiklenen alarmda "Düzenle" yok.
   9. İzleyici ile gir: menüde iki öğe, varlık detayında iki bağlantı ve üst bantta kısayollar yok.
9. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–7 | `flutter analyze` | `No issues found!` |
| K2 | 1–7 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–7 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 4–6 | Aşağıda | Boş: mobil fiyatı hedefle karşılaştırmaz, listeyi dizmez |
| K5 | 3–6 | Aşağıda | Boş: arayüzde "İzleme listesi" yok (M32) |
| K6 | 3 | Aşağıda | `13` |
| K7 | 1–7 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–7 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–7 | P03'teki K11 komutu | Boş |
| K10 | 8 | [İNSAN] adım 8 | Dokuz madde görüldü |

```bash
# K4
grep -rnE "\.sort\(|sortedBy|(targetPrice|currentPrice) (<|>|<=|>=|==) |PeriodicRefresh" lib/screens/watchlist lib/screens/alerts lib/providers/watchlist_providers.dart lib/providers/alert_providers.dart lib/models/watchlist.dart lib/models/price_alert.dart
# K5
grep -rnE "'[^']*[İi]zleme liste" lib
# K6
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K8
for n in FR-WCH-0{1,2,3,4,5,6,8} FR-ALR-0{1,3,4,5,6,7,9} FR-MKT-04 FR-MOB-{08,09,13,14} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-07'nin mobil testi yoktur: mobil başkasının liste veya alarm id'sini istemez, kontrol backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P08_rapor.md`. Ek olarak:

- Adım 8'in her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `Dismissible`, `SnackBarAction`, `RadioGroup`, sonucu olan `showDialog`.
- `docs/10`'a WCH ve ALR satırları, FR-MKT-04 ve FR-MOB-14'ün P08 kısmı. "⏳ … P08" yazan hücreler dolar. Web tarafının prompt'u: borsalig-web `docs/prompts/09-izleme-alarm-bildirim.md` (P-9.1 izleme listesi · P-9.3, P-9.4 alarm).
- `docs/PLAN.md` Faz 5'in izleme ve alarm kutuları, README indeksi.

## Sürüm notları

- v1 (31 Ara 2026): ilk yazım. Alanlar, sınırlar ve mesajlar backend kaynağından alındı. `InstrumentRow`'un `Instrument` istemesi `WatchlistItem`'a uymuyordu, satır alanlarla çizilecek biçime getirildi. Eylemli SnackBar'ın kendiliğinden kapanmadığı geçici bir testle görüldü.
