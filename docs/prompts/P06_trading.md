# P06 – Emir verme, Emirlerim ve portföy

| Alan | Değer |
|---|---|
| ID | P06 |
| Modül | trading, portfolio |
| Bağımlılık | P05 (emülatör denemesi bitmiş olmalı) |
| Girdi dokümanları | docs/modules/trading.md, docs/modules/portfolio.md, docs/06-authentication-authorization.md bölüm 6 ve 7, docs/07-coding-standards.md, docs/09-api-specification.md bölüm 5.6 ve 5.7 |
| Hedef | Yatırımcı canlıda hisse alır ve satar, sonucunu, emirlerini ve portföyünün değişimini görür; yetkisi olmayan "Al"ı görmez |

## 1. Amaç ve kapsam

Uygulamanın asıl işi. Ekranlar: 6 Emir ver, Emir sonucu, 7 Emirlerim ("Emirler" ve "İşlemler"), 8 Portföy; ayrıca 5 Varlık detayına "Al", "Sat" ve pozisyon satırı. Karşılanan gereksinimler: FR-TRD-01…15, 17, 18, 22, 23, 25, 26, 29 · FR-PRT-01…05, 07, 08 · FR-MKT-07 · FR-LGE-09, 16, 18, 21, 23, 25 (portföye etkisi) · FR-MOB-08, 10, 13, 14 · INV-01, 02, 03, 06, 07, 08.

**Bu prompt'ta yoktur:** lig ekranları (P07) · emir bildirimleri ve zil (P09) · ana sayfadaki portföy özeti, geliştirici modunun anahtarı (P10) · limit emir (kapsam dışı).

**Öncekinden gelir (P04, P05):** `PagedNotifier`, `PagedListView`, `PeriodicRefresh`, `RefreshBar`, `StaleBar`, `PageResult`, `Formatters`, `AppTabs`, `SelectMenu`, `StatusBadge`, `InfoRow`, `PriceText`, `instrumentProvider(id)`, `marketsProvider`, `InstrumentDetailScreen`, `RouteMeta.anyOf`, `shellTabs`, `menuItems`, `PermissionGate`, `permissionsProvider`, `developerModeProvider`, `currentUserProvider`, `messageProvider`, `SubmitButton`, `InfoBox`, `showConfirmDialog`; testte `pumpSession(overrides:)`, `FakeInstrumentRepository`, `FakeMarketRepository`.
**Sonrakine kalır:** `portfoliosProvider`, `portfolioProvider(id)`, `selectedPortfolioIdProvider`, `LeagueStatus` (P07) · `ordersProvider`, `Routes.orders` (P09) · `ProfitLossText` (P07, P10) · `FakeOrderRepository`, `FakePortfolioRepository`.

P05 çalıştırılınca bu listedeki adlar koddakiyle karşılaştırılır, farklıysa bu dosya düzeltilir.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/trading.md` ve `docs/modules/portfolio.md`: tamamı. Metinler, kurallar ve hata yerleri oradan alınır.
2. `docs/modules/market.md`: bölüm 4 (liste durumları) ve 5 (yenileme).
3. `docs/06`: bölüm 6 ve 7, "Geliştirici modu".
4. `docs/07`: bölüm 5.1, 5.4–5.9, 7, 9.
5. `docs/09`: bölüm 5.6 ve 5.7.
6. `docs/prompts/raporlar/P05_rapor.md`: sapmalar ve gerçek adlar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Aralıklar: portföy `refreshSecondsProvider`, portföy listesi 60 sn. Emirler ve işlemler periyodik değildir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Seçili portföy | `selectedPortfolioIdProvider` (`Notifier<int?>`, `autoDispose` değil) `build` içinde `currentUserProvider`'ın sadece `id`'sini `select` ile izler, kullanıcı değişince sıfırlanır. `selectedPortfolioProvider` onu listeyle eşler, bulamazsa kişisel portföyü verir |
| Emir formundaki portföy | Ekranın kendi durumudur. İlk değeri seçili portföydür, emir gönderilince seçili portföy de o olur. Listeden düşerse boşalır |
| Emir gönderme | `orderActionsProvider` → `OrderActions.create(OrderRequest)`. Sonuç ne olursa olsun `portfoliosProvider`, `portfolioProvider`, `ordersProvider`, `tradesProvider` geçersiz kılınır (`ref.invalidate`), hata ekrana fırlatılır |
| İptal | `OrdersNotifier.cancel(id)`. Dönen emir satırın yerine konur; süzgeç `pending` ise `reload()` |
| `ordersProvider` parametresi | `({int portfolioId, OrderStatus? status})` kaydı. Dart kayıtları değer eşitliğine sahiptir, ayrı sınıf gerekmez |
| Sayfa geçişleri | Emir formu `push`; sonuç `pushReplacement(Routes.orderResult, extra: OrderOutcome(order, portfolioName))`. "Portföye git" `go(Routes.portfolio)`, "Emirlerim" `pushReplacement(Routes.orders)` |
| Sonuç sayfası `extra`'sız açılırsa | Route'un `redirect`'i `Routes.orders`'a gönderir |
| Emirlerim'in ilk sekmesi | `Routes.orders` "Emirler", `Routes.trades` (`/orders?tab=trades`) "İşlemler" |
| Yetki | Route: emir ve sonuç `ORDER_CREATE`; portföy ve emirlerim `PORTFOLIO_READ`. Buton: `PermissionGate` |
| `PORTFOLIO_READ` yoksa | Portföy provider'larına hiç dokunulmaz: varlık detayında pozisyon satırı, emir formunda seçici yoktur. Karar `permissionsProvider`'dan, geliştirici modundan değil |
| Geliştirici modunda emir | trading.md bölüm 7: kod yok ve mod açıksa istek `portfolioId: 0` ile gider. Mod kapalıyken "Emir verebileceğin bir portföyün yok." |
| Cevap gelmedi | `ApiException.isNetwork` → belirsizlik mesajı ve "Emirlerim'de gör" |
| Adet alanı | `QuantityField`: `FilteringTextInputFormatter.digitsOnly`, en fazla 9 hane, klavye tuşu "bitti" gönderir. "Tümünü sat" ve "+" de aynı `TextEditingController`'a yazar |
| Bantta kâr/zarar | portfolio.md bölüm 4: kelime ve `accent` / `onPrimary`. Beyaz zeminde `ProfitLossText` `profit` / `loss` renginde ve işaretli |
| Bilgi kutusu metni | `PortfolioSummary.notice`. Ekran lig durumunu yorumlamaz |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/order.dart`, `order_request.dart`, `portfolio_summary.dart`, `portfolio.dart`, `trade.dart`, `league_status.dart` | yeni | Modül dokümanları bölüm 2. `Holding` `portfolio.dart` içinde |
| `lib/repositories/order_repository.dart`, `portfolio_repository.dart` ve `impl/` | yeni | `IOrderRepository`: `createOrder`, `getOrders`, `cancelOrder`. `IPortfolioRepository`: `getPortfolios`, `getPortfolio`, `getTrades` |
| `lib/providers/order_providers.dart` | yeni | `orderRepositoryProvider`, `ordersProvider`, `orderActionsProvider` |
| `lib/providers/portfolio_providers.dart` | yeni | `portfolioRepositoryProvider`, `portfoliosProvider`, `selectedPortfolioIdProvider`, `selectedPortfolioProvider`, `portfolioProvider(id)`, `tradesProvider(id)` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/portfolio` (üçüncü dal), `/orders`, `/orders/result`, `/instruments/:id/order?side=` |
| `lib/widgets/app_shell.dart` | değişir | "Portföy" sekmesi (`PORTFOLIO_READ`) |
| `lib/screens/menu/menu_items.dart` | değişir | İşlemler → "Emirlerim" (`PORTFOLIO_READ`) |
| `lib/widgets/portfolio_picker.dart`, `profit_loss_text.dart` | yeni | 05 bölüm 5 |
| `lib/screens/trading/` | yeni | `order_screen`, `order_result_screen`, `orders_screen`, `order_row`, `trades_tab`, `quantity_field` |
| `lib/screens/portfolio/` | yeni | `portfolio_screen`, `holding_row` |
| `lib/screens/markets/instrument_detail_screen.dart` | değişir | Alt çubuk, pozisyon satırı |
| `test/support/fake_order_repository.dart`, `fake_portfolio_repository.dart` | yeni | İstekleri kaydeder; `error` ve `gate` |
| `test/widgets/app_shell_test.dart`, `test/screens/menu/menu_items_test.dart`, `test/screens/layout_test.dart` | değişir | Gerçek "Portföy" sekmesi, gerçek menü öğesi, dört yeni ekran |
| `test/…` | yeni | Adım 1–8'deki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| "Emri gönder"e iki kez basılır | Tek istek | Test, adım 5 |
| Emre cevap gelmez | Yinelenmez, belirsizlik mesajı, form dolu | Test, adım 5 |
| Form açıkken seçili lig biter | "Portföy seç" yazar, emir kişisel portföyden gitmez | Test, adım 5 |
| Form açıkken piyasa kapanır | Uyarı ve buton metni değişir, yazılan adet kalır | Test, adım 5 |
| Fiyat form açıkken değişir | Yaklaşık tutar değişir, adet ve imleç kalır | Test, adım 5 |
| Satımda adet, nakit okunamadı | "okunamadı"; istek engellenmez | Test, adım 5 |
| 422 döner | Mesaj, bağlantı; Emirlerim'de reddedilen emir görünür | Test, adım 5 · [İNSAN] 9.4 |
| Emir bu arada gerçekleşti, iptal 422 | Mesaj, liste yenilenir, "İptal et" kalkar | Test, adım 6 |
| İptalde 409 | Mesaj, liste yenilenir | Test, adım 6 |
| Seçili portföy silindi (404) | Liste yenilenir, kişisel portföy açılır | Test, adım 7 |
| Kullanıcı A çıkar, B girer | B'de kişisel portföy, A'nın verisi hiçbir karede yok | Test, adım 8 |
| Ekran açıkken `ORDER_CREATE` kalkar | "Al", "Sat" kaybolur; emir formundaysa Dashboard | Test, adım 4 |
| Bilinmeyen emir durumu | Kod gri rozetle | Test, adım 1 |
| Tutarsız veya eksi değer | Olduğu gibi yazılır | Test, adım 7 |
| 360 dp, 1,3 kat yazı, 100 karakterlik lig adı, `99.999.999,99 ₺` | Taşma yok, tutar tam | Test, adım 8 |

### 3.5 YAPMA listesi

1. Komisyonu, yeni bakiyeyi, toplamı, kâr/zararı veya yüzdeyi hesaplama. Tek çarpım yaklaşık tutardadır.
2. Alımda bakiye yetmiyor diye butonu kapatma veya uyarı yazma.
3. Emir isteğini kendiliğinden yeniden gönderme.
4. Ekranda `leagueStatus` veya `leftAt`'e bakma. `canTrade`, `statusLabel`, `notice` kullan.
5. Seçili portföyü cihaza yazma.
6. 401 ve 403 mesajını ekranda yeniden gösterme (`handledBySession`).
7. Emirlerim'e periyodik yenileme ekleme.
8. Emir onay diyaloğu ekleme. Onay sadece iptaldedir.

## 4. Adımlar

1. **[AJAN] Modeller ve repository'ler**: 3.3'teki altı model, iki arayüz ve impl, iki sahte repository. Testler: `test/models/` (NFR-API-03 bilinmeyen durum, yön ve lig durumu; FR-PRT-02, FR-LGE-25 `name`, `statusLabel`, `canTrade`, `notice`), `test/repositories/` (FR-TRD-09 gövde; FR-TRD-18 `status` sadece seçiliyken; FR-TRD-22; FR-PRT-07).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Provider'lar**: emir ve portföy. Testler `test/providers/`: FR-PRT-02 (başlangıç seçimi, hatırlama, kaybolan portföy), FR-MOB-07 (kullanıcı değişince sıfırlanma), FR-TRD-02 (başarıda ve 422'de dört provider yenilenir), FR-TRD-22 (satır yerinde değişir, `pending` süzgecinde liste yenilenir), FR-MOB-10 (portföy aralığı).
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Route'lar, sekme, menü**: dört route ve yetkileri, "Portföy" sekmesi, "Emirlerim" öğesi. P04'ün deneme sekmesiyle yazılmış testleri gerçek sekmeyle çalışacak biçimde güncellenir. Testler: FR-MOB-08, FR-MOB-09, FR-PRT-08 (İzleyicide sekme ve öğe yok, dört yol Dashboard'a döner), FR-MOB-13.
   Kontrol: `flutter test test/core/router test/widgets/app_shell_test.dart test/screens/menu` → hepsi geçer
4. **[AJAN] Varlık detayı**: alt çubuk ve pozisyon satırı. Testler: FR-TRD-17 (Yatırımcı görür, İzleyici görmez ve portföy isteği atılmaz; pasif varlıkta yok; geliştirici modunda "geliştirici" işaretiyle), FR-PRT-02 (pozisyon satırı seçili portföyden, pozisyon yoksa satır yok).
   Kontrol: `flutter test test/screens/markets` → hepsi geçer
5. **[AJAN] Emir formu ve sonucu**: `QuantityField`, `PortfolioPicker`, iki ekran. Testler `test/screens/trading/order_screen_test.dart`: trading.md bölüm 10'daki FR-TRD-01…15, 17, 25, 26, 29, FR-MKT-07, FR-LGE-18, INV-06 ve INV-08 satırları; `order_result_screen_test.dart`: FR-TRD-02, 03, 10 ve geri tuşunun varlık detayına dönmesi.
   Kontrol: `flutter test test/screens/trading` → hepsi geçer
6. **[AJAN] Emirlerim**: iki sekme, süzgeç, iptal. Testler `test/screens/trading/orders_screen_test.dart`: FR-TRD-18, 22, 23, 25, 26, FR-PRT-07, FR-MOB-14, NFR-MOB-02.
   Kontrol: `flutter test test/screens/trading` → hepsi geçer
7. **[AJAN] Portföy**: özet, bilgi kutusu, pozisyonlar, "⋮" menüsü. Testler `test/screens/portfolio/portfolio_screen_test.dart`: portfolio.md bölüm 10'daki FR-PRT, FR-TRD, FR-LGE, FR-MOB-10 ve INV satırları.
   Kontrol: `flutter test test/screens/portfolio` → hepsi geçer
8. **[AJAN] Uçtan uca ve ölçü**: `test/trading_flow_test.dart`: varlıktan "Al", sonuç, "Portföye git", yeni bakiye; kullanıcı değişimi. Dört ekran `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema, klavye açık form. Görüntülerine açık ve koyu temada, dikey ve yatayda bakılır.
   Kontrol: `flutter test test/trading_flow_test.dart test/screens/layout_test.dart` → hepsi geçer
9. **[İNSAN] Emülatör denemesi**, canlı backend'le, Yatırımcı hesabıyla. CRYPTO haftanın her günü ve bütün gün açıktır; BIST hafta içi 10:00–18:00.
   1. Portföy: kişisel portföy ve nakit görünür.
   2. CRYPTO'dan bir varlık al: "Emir gerçekleşti", fiyat ve komisyon. "Portföye git": pozisyon var, nakit azalmış.
   3. Aynı varlığı "Tümünü sat" ile sat: pozisyon kalkar.
   4. Çok büyük adetle alım dene: "Yetersiz bakiye…" mesajı, "Emirlerim'de gör" → reddedilen emir nedeniyle.
   5. Kapalı bir piyasada (akşam BIST) alım yap: sarı uyarı, "Emrin kuyruğa alındı". Portföyde "Bloke" artar.
   6. Emirlerim'de o emri iptal et: "İptal edildi", "Bloke" düşer.
   7. Emirlerim'de beş süzgeci ve "İşlemler" sekmesini dene.
   8. Satımda elindekinden fazla adet yaz: "En fazla … adet satabilirsin", istek gitmez.
   9. Web arayüzünde aynı hesapla portföye bak: değerler aynı.
   10. İzleyici hesabıyla gir: "Al", "Sat", "Portföy" ve "Emirlerim" yok.
10. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–8 | `flutter analyze` | `No issues found!` |
| K2 | 1–8 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–8 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 5–7 | Aşağıda | Tek satır: `order_screen.dart`'taki yaklaşık tutar (B11, M24) |
| K5 | 5–7 | Aşağıda | Boş: lig durumunu sadece model yorumlar |
| K6 | 3 | Aşağıda | `4` |
| K7 | 1–8 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–8 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–8 | P03'teki K11 komutu | Boş |
| K10 | 9 | [İNSAN] adım 9 | On madde görüldü |

```bash
# K4
grep -rnE " [*/] " lib/models lib/providers lib/widgets lib/screens/trading lib/screens/portfolio | grep -E "uantity|rice|ommission|Value|ash|alance|rofitLoss"
# K5
grep -rnE "leagueStatus|leftAt|LeagueStatus\." lib/screens lib/widgets
# K6
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K8
for n in FR-TRD-0{1,2,3,4,5,6,7,8,9} FR-TRD-1{0,1,2,3,4,5,7,8} FR-TRD-2{2,3,5,6,9} FR-PRT-0{1,2,3,4,5,7,8} FR-MKT-07 FR-LGE-{09,16,18,21,23,25} INV-0{1,2,3,6,8}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-07'nin mobil testi yoktur: mobil başka bir portföy id'si istemez, kontrol backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P06_rapor.md`. Ek olarak:

- Adım 9'un her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `ref.invalidate`, `TextEditingController`, `select`, `pushReplacement` ve `extra`, kayıt tipi (record).
- `docs/10`'a TRD, PRT, FR-MKT-07 ve ilgili INV satırları. Web tarafının prompt ve testleri: borsalig-web `docs/prompts/07-emir-ve-portfoy.md` (P-7.2, P-7.3, P-7.4).
- `docs/PLAN.md` Faz 4'ün kalan kutuları ve "Şu an" satırı, README indeksi.

## Sürüm notları

- v1 (30 Ara 2026): ilk yazım. Emir kuralları ve 422 mesajları backend kaynağından, alanlar canlı şemadan okundu. Form → sonuç geçişi ve geri tuşu P05 denemesinin 6. testinde görüldü. İzleyici'nin 403 denemesi (06 bölüm 7) için `portfolioId: 0` kararı yazılırken çıktı: İzleyici portföylerini de okuyamıyor.
