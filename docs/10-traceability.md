---
tags: [borsalig, mobil, pdd, izlenebilirlik]
---

# 10 – İzlenebilirlik

Prompt: `prompts/02-documentation.md` (P-2.8). Durum: iskelet (21 Ara). 25 Ara'ya kadar adı `08-traceability.md` idi (M35). Satırlar modüller bittikçe eklenir.

## 1. Amaç

Her gereksinimin hangi modül dokümanında tarif edildiğini, hangi prompt'la üretildiğini, hangi koda dönüştüğünü ve hangi testle doğrulandığını tek tabloda göstermek:

```mermaid
flowchart LR
  R["Gereksinim<br/>web requirements.md + 02"] --> M["Modül dokümanı<br/>docs/modules/"]
  M --> P["Prompt<br/>docs/prompts/Pnn_*.md"]
  P --> C["Kod<br/>lib/ · borsalig-web"]
  C --> T["Test<br/>test/ · borsalig-web"]
  T --> K["Bitiş raporu<br/>docs/prompts/raporlar/"]
```

Bu, ödev metnindeki (Mobil.txt) izlenebilirlik şartının kanıtıdır. Zincirin her halkası git geçmişinde ayrı commit'tir: önce doküman, sonra kod (AGENTS.md PDD kuralı 1). Bir backend kuralı (ör. yetersiz bakiye) web reposunda kodlanır ve test edilir; mobil aynı satırda o kuralın ekrandaki karşılığını gösterir. Bu yüzden tabloda iki repo yan yanadır.

## 2. Doldurma kuralı

- **Ne zaman:** Bir modülün görevi bitince, bitiş raporuyla aynı anda (CLAUDE.md "Oturum akışı" 4). Faz bitmeden o fazın satırları tamamlanır.
- **Kim ekler:** Ajan. **Kim kontrol eder:** Kullanıcı; dosya, satır ve test adlarının gerçekten var olduğuna bakar.
- **Hangi satırlar:**
  - 02'de kendi satırı olan her ortak FR (mobilde karşılığı olanlar) bir satır alır.
  - Her FR-MOB ve NFR-MOB bir satır alır.
  - 02'de "Mobilde karşılığı yok" listesindeki FR'ler isteğe bağlıdır; yazılırsa sadece web sütunları dolar, mobil sütunlarda `—` olur.
  - Web NFR'leri (NFR-API, NFR-SEC …) sadece mobilde bir davranışa dönüşenler için kendi satırını alır (ör. NFR-API-04 sayfalama → FR-MOB-14 ile aynı kod).
  - INV-01…08 en sonda kendi bölümünde; web testi (integration, AI ajanı) ve mobilde göründüğü ekran yazılır.
- **Bir gereksinim birden çok dosyaya dağılıyorsa** hücrede ` · ` ile ayrılır. Satır bölünmez.
- **Henüz yapılmayan** hücre boş bırakılmaz, `⏳` yazılır. Faz sonunda `⏳` kalmamalıdır (kapsam dışına alınanlar `—` ve not).
- **Web sütunları** web reposundaki gerçek dosya ve sınıf adlarıyla yazılır; web o modülü bitirmediyse `⏳ web Faz N`.
- **Değişmezlik:** Gereksinim numarası ve prompt numarası (`P<nn>`) değişmez. Kod dosyası taşınırsa satır güncellenir, eski yol tutulmaz.

## 3. Atıf biçimi

| Sütun | Biçim | Örnek |
|---|---|---|
| Gereksinim | Numara + kısa ad (02'deki adla) | `FR-TRD-01 Yetersiz bakiyeyle alım reddedilir` |
| Modül | `modules/<modül>.md` | `modules/trading.md` |
| Mobil prompt | `prompts/P<nn>_<ad>.md (adım n)` | `prompts/P06_trading.md (adım 4)` |
| Web prompt | `borsalig-web: docs/prompts/NN-<ad>.md (P-x.y)` | `borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)` |
| Mobil kod | `lib/` altındaki yol | `lib/screens/trading/order_screen.dart` |
| Web kod | `Sınıf#metot` veya sınıf | `OrderServiceImpl#buy` |
| Mobil test | `test/` altındaki yol | `test/screens/order_screen_test.dart` |
| Web test | Test sınıfı | `OrderServiceTest` |

- Test adı gereksinim numarasıyla başlar (NFR-MOB-09): `test('FR-TRD-07 Elde olandan fazla satış formda engellenir', ...)`. Web testleri de aynı numarayı `@DisplayName` veya metot adında taşır. Bu yüzden test sütunu `grep` ile doğrulanabilir (bölüm 7).
- Her Dart dosyasının ilk satırı üreten prompt'u yazar (`// P06 – Emir ver ekranı`, NFR-MOB-10). "Mobil kod" sütunundaki dosyanın ilk satırı "Mobil prompt" sütunundaki numarayla aynı olmalıdır.

## 4. Modül → doküman ve prompt eşlemesi

Satırlar yazılırken hangi dosyaya bakılacağı. Web küme numaraları web `docs/prompts/README.md` "Prompt kümeleri" tablosundandır; web dosya adı o küme yazılınca kesinleşir.

| Gereksinim grubu | Mobil modül dokümanı | Mobil prompt | Web prompt kümesi |
|---|---|---|---|
| AUTH | `modules/user-management.md` (kayıt/giriş) | `prompts/P04_authentication.md` · `prompts/P10_dashboard.md` (profil) | 05 Kimlik doğrulama ve yetki |
| USR | `modules/user-management.md` (yönetim) | `prompts/P11_user-management.md` | 05 / 10 |
| ROLE | `modules/role-management.md` | `prompts/P12_role-management.md` | 05 (mekanizma) / 10 |
| MKT, SIM | `modules/market.md` | `prompts/P05_market.md` · `prompts/P13_market-management.md` (ekran 16) | 06 Piyasa, varlık ve fiyat simülatörü |
| TRD | `modules/trading.md` | `prompts/P06_trading.md` | 07 Emir ve portföy |
| PRT | `modules/portfolio.md` | `prompts/P06_trading.md` | 07 Emir ve portföy |
| LGE | `modules/league.md` | `prompts/P07_league.md` | 08 Ligler |
| WCH, ALR | `modules/watchlist-alerts.md` | `prompts/P08_watchlist-alerts.md` | 09 İzleme listesi, alarm, bildirim |
| NTF | `modules/notification.md` | `prompts/P09_notification.md` | 09 İzleme listesi, alarm, bildirim |
| ANN | `modules/dashboard.md` (gösterim) · `modules/market.md` (yönetim, ekran 16) | `prompts/P10_dashboard.md` · `prompts/P13_market-management.md` | 10 Duyuru, yönetim ve raporlar |
| RPT | `modules/reporting.md` | `prompts/P14_reporting.md` | 10 Duyuru, yönetim ve raporlar |
| FR-MOB, NFR-MOB | İlgili modül (ör. FR-MOB-04 → `user-management`), ortak widget'lar | `prompts/P03_mobile-skeleton.md`, `prompts/P04_authentication.md`, `prompts/P10_dashboard.md` (ayarlar) | — (mobile özel) |
| INV | — | `prompts/P15_testing.md` | 12 Selenium E2E, 13 AI test ajanı |

## 5. İzlenebilirlik tablosu

Sütunlar: `| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |`. Bölümler web `requirements.md` sırasıyla.

### Kimlik doğrulama (AUTH)

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-AUTH-01 Kayıt olunur, rol Yatırımcı | modules/user-management.md | prompts/P04_authentication.md (adım 3, 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6, P-5.7) | lib/screens/auth/register_screen.dart · lib/providers/auth_providers.dart (`register`) | AuthServiceImpl#register | test/screens/auth/register_screen_test.dart · test/providers/auth_providers_test.dart | AuthControllerTest · LeagueE2ETest |
| FR-AUTH-02 Kayıtta rol seçilemez | modules/user-management.md | prompts/P04_authentication.md (adım 1) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.5, P-5.6) | lib/models/register_request.dart (gövdede `role` yok) | AuthServiceImpl#register | test/repositories/auth_repository_impl_test.dart | AuthControllerTest |
| FR-AUTH-03 Aynı e-postayla ikinci kayıt reddedilir | modules/user-management.md | prompts/P04_authentication.md (adım 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6) | lib/screens/auth/register_screen.dart (`_showError`, 409) | UserServiceImpl#createUser | test/screens/auth/register_screen_test.dart | AuthControllerTest · AuthE2ETest |
| FR-AUTH-04 Kayıt alanları doğrulanır | modules/user-management.md | prompts/P04_authentication.md (adım 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.1, P-5.5) | lib/core/utils/validators.dart · lib/screens/auth/register_screen.dart | DtoRegisterIU · `@ValidPassword` | test/core/utils/validators_test.dart · test/screens/auth/register_screen_test.dart | AuthControllerTest · AuthE2ETest |
| FR-AUTH-05 Doğru bilgilerle giriş yapılır | modules/user-management.md | prompts/P04_authentication.md (adım 1, 3, 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6, P-5.7) | lib/screens/auth/login_screen.dart · lib/providers/auth_providers.dart (`login`) · lib/repositories/impl/auth_repository_impl.dart | AuthServiceImpl#login | test/screens/auth/login_screen_test.dart · test/providers/auth_providers_test.dart · test/repositories/auth_repository_impl_test.dart | AuthControllerTest |
| FR-AUTH-06 Yanlış şifre ve kayıtsız e-posta aynı reddedilir | modules/user-management.md | prompts/P04_authentication.md (adım 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6) | lib/screens/auth/login_screen.dart (`_showError`, 401) | AuthServiceImpl#login | test/screens/auth/login_screen_test.dart · test/providers/auth_providers_test.dart | AuthControllerTest · AuthE2ETest |
| FR-AUTH-07 Pasif kullanıcı giriş yapamaz | modules/user-management.md | prompts/P04_authentication.md (adım 6) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6) | lib/screens/auth/login_screen.dart (`_showError`, 401) | AuthServiceImpl#login | test/screens/auth/login_screen_test.dart | AuthControllerTest · AdminE2ETest |
| FR-AUTH-11 Pasifleştirilen veya silinen kullanıcının token'ı hemen geçersiz | modules/user-management.md | prompts/P04_authentication.md (adım 3) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.3) | lib/providers/auth_providers.dart (`_onUnauthorized`) | JwtAuthenticationFilter | FR-MOB-04 testleri (`1007` ve genel 401) | UserControllerTest · JwtAuthenticationFilterTest |
| FR-AUTH-12 Kullanıcı kendi bilgilerini okur | modules/user-management.md | prompts/P04_authentication.md (adım 1, 3, 5) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6, P-5.7) | lib/models/user.dart · lib/providers/auth_providers.dart (`restore`) · lib/screens/dashboard/dashboard_screen.dart · ⏳ Profil P10 | UserServiceImpl#getMe | test/models/user_test.dart · test/screens/auth/splash_screen_test.dart · test/screens/dashboard/dashboard_screen_test.dart | UserControllerTest · AuthE2ETest |
| FR-AUTH-15 Çıkış yapılır | modules/user-management.md | prompts/P04_authentication.md (adım 3, 5) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.7) | lib/providers/auth_providers.dart (`logout`) · lib/screens/dashboard/dashboard_screen.dart (P10'da Profil'e geçer) | AuthControllerImpl#logout | test/providers/auth_providers_test.dart · test/repositories/auth_repository_impl_test.dart · test/screens/dashboard/dashboard_screen_test.dart | AuthControllerTest · AuthE2ETest |

### Kullanıcı yönetimi (USR)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/10-duyuru-yonetim-rapor.md):

- **Kod:** `UserAdminServiceImpl#list`, `#get`, `#create`, `#changeRole`, `#setActive`, `#delete` (P-10.2).
- **Test:** `UserAdminServiceImplTest`, `AdminDtoValidationTest` (P-10.5) · `UserAdminControllerTest`, `AuthorizationTest`, `AdminAuthorizationTest` (P-10.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Rol ve yetki (ROLE)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/10-duyuru-yonetim-rapor.md):

- **Kod:** `RoleServiceImpl#listRoles`, `#listPermissions`, `#updatePermissions` (P-10.3).
- **Test:** `RoleServiceImplTest`, `AdminDtoValidationTest` (P-10.5) · `RoleControllerTest`, `AuthorizationTest`, `AdminAuthorizationTest` (P-10.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Piyasa ve varlık (MKT)

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-MKT-01 Piyasalar listelenir | modules/market.md | prompts/P05_market.md (adım 2, 3, 6) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.2) | lib/screens/markets/market_filter.dart · lib/providers/market_providers.dart (`marketsProvider`) · lib/models/market.dart | MarketServiceImpl#list | test/models/market_test.dart · test/repositories/market_repository_impl_test.dart · test/screens/markets/markets_screen_test.dart | MarketControllerTest · MarketAuthorizationTest |
| FR-MKT-02 Sektörler listelenir | modules/market.md | prompts/P05_market.md (adım 2, 4, 6) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.2) | lib/screens/markets/markets_screen.dart · lib/widgets/select_menu.dart · lib/providers/market_providers.dart (`sectorsProvider`) | SectorServiceImpl#list | test/repositories/market_repository_impl_test.dart · test/screens/markets/markets_screen_test.dart · test/widgets/market_widgets_test.dart | MarketControllerTest · MarketAuthorizationTest |
| FR-MKT-03 Varlıklar aranır ve süzülür | modules/market.md | prompts/P05_market.md (adım 1, 2, 6) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.4) | lib/screens/markets/markets_screen.dart · lib/models/instrument_filter.dart · lib/providers/instrument_providers.dart (`instrumentsProvider`) | InstrumentServiceImpl#search | test/models/market_test.dart · test/repositories/market_repository_impl_test.dart · test/screens/markets/markets_screen_test.dart · test/widgets/market_widgets_test.dart | InstrumentControllerTest · InstrumentServiceImplTest · MarketE2ETest |
| FR-MKT-04 Varlık detayı görülür | modules/market.md | prompts/P05_market.md (adım 2, 7) · prompts/P06_trading.md (adım 4) · prompts/P08_watchlist-alerts.md (adım 3) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.4) | lib/screens/markets/instrument_detail_screen.dart · lib/providers/instrument_providers.dart (`instrumentProvider`) · "Al", "Sat" ve pozisyon satırı · "Takip listesine ekle" ve "Alarm kur" bağlantıları | InstrumentServiceImpl#get | test/repositories/market_repository_impl_test.dart · test/screens/markets/instrument_detail_screen_test.dart | InstrumentControllerTest · MarketE2ETest |
| FR-MKT-05 Fiyat geçmişi görülür | modules/market.md | prompts/P05_market.md (adım 2, 7) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.4) | lib/screens/markets/price_chart.dart · lib/screens/markets/instrument_detail_screen.dart · lib/providers/instrument_providers.dart (`pricesProvider`) | InstrumentServiceImpl#prices | test/repositories/market_repository_impl_test.dart · test/screens/markets/price_chart_test.dart · test/screens/markets/instrument_detail_screen_test.dart | InstrumentControllerTest · InstrumentServiceImplTest |
| FR-MKT-07 Pasif piyasanın varlıklarına emir verilemez | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (`_Failure`) · lib/screens/trading/order_row.dart (ret nedeni) | OrderServiceImpl#rejectReason | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest · OrderQueueTest |

### Fiyat simülatörü (SIM)

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-SIM-01 Piyasanın açık olup olmadığı saate göre hesaplanır | modules/market.md | prompts/P05_market.md (adım 1, 6, 7) · prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/06-piyasa-ve-simulator.md (P-6.2) | lib/models/market.dart (`stateLabel`, `hoursLabel`) · lib/screens/markets/market_filter.dart · lib/screens/markets/instrument_detail_screen.dart · lib/screens/trading/order_screen.dart | MarketServiceImpl#isOpen | test/models/market_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/markets/markets_screen_test.dart | MarketServiceImplTest · MarketControllerTest |

### Emir (TRD)

Web tarafı hazır (web Faz 6): `OrderServiceImpl#buy` ve `#sell` (P-7.3), `#cancel` (P-7.4), `#processPendingOrder` (bekleyen emrin açılışta işlenmesi, P-7.5) · web Faz 7: `#cancelPendingOrders` (lig bitince veya üye ayrılınca bekleyen emirlerin iptali, P-8.1).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-TRD-01 Yetersiz bakiyeyle alım reddedilir | modules/trading.md | prompts/P06_trading.md (adım 2, 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (`_Failure`) · lib/providers/order_providers.dart (`create`) · lib/screens/trading/order_row.dart (ret nedeni) | OrderServiceImpl#buyRejectReason | test/providers/order_providers_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/trading/order_screen_test.dart | OrderServiceImplTest · ConstraintTest · OrderControllerTest · TradingE2ETest |
| FR-TRD-02 Piyasa açıkken alım hemen gerçekleşir | modules/trading.md | prompts/P06_trading.md (adım 2, 5, 8) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart · lib/screens/trading/order_result_screen.dart · lib/providers/order_providers.dart (`create`) | OrderServiceImpl#createOrder · #buy | test/models/order_test.dart · test/providers/order_providers_test.dart · test/screens/trading/order_result_screen_test.dart · test/screens/trading/order_screen_test.dart · test/trading_flow_test.dart | OrderServiceImplTest · LeagueConcurrencyTest · OrderControllerTest · TradingE2ETest |
| FR-TRD-03 Komisyon piyasanın oranıyla alınır | modules/trading.md | prompts/P06_trading.md (adım 5, 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (oran bilgisi) · lib/screens/trading/order_result_screen.dart · lib/screens/trading/order_row.dart | OrderServiceImpl#commission | test/screens/trading/order_result_screen_test.dart · test/screens/trading/order_screen_test.dart | OrderServiceImplTest · FrTrd03ApiTest |
| FR-TRD-04 Alımda ortalama maliyet yeniden hesaplanır | modules/portfolio.md | prompts/P06_trading.md (adım 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/portfolio/holding_row.dart | OrderServiceImpl#buy | test/screens/portfolio/portfolio_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-05 Eldeki adet kadar satım gerçekleşir | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart ("Tümünü sat") · lib/screens/trading/quantity_field.dart | OrderServiceImpl#sell | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest · TradingE2ETest |
| FR-TRD-06 Adedi 0'a inen pozisyon silinir | modules/portfolio.md | prompts/P06_trading.md (adım 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/portfolio/portfolio_screen.dart | OrderServiceImpl#sell | test/screens/portfolio/portfolio_screen_test.dart | OrderServiceImplTest · OrderControllerTest · TradingE2ETest |
| FR-TRD-07 Elde olandan fazla satış reddedilir | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (`_validate`) | OrderServiceImpl#sellRejectReason | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-08 Miktar en az 1 tam sayı | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/quantity_field.dart · lib/screens/trading/order_screen.dart (`_validate`) | DtoOrderIU | test/screens/trading/order_screen_test.dart | OrderDtoValidationTest · OrderControllerTest |
| FR-TRD-09 Sadece piyasa emri | modules/trading.md | prompts/P06_trading.md (adım 1) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/models/order_request.dart | DtoOrderIU | test/models/order_test.dart · test/repositories/order_repository_impl_test.dart | OrderDtoValidationTest · OrderControllerTest |
| FR-TRD-10 Kapalı piyasada emir kuyruğa alınır | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3, P-7.5) | lib/screens/trading/order_screen.dart · lib/screens/trading/order_result_screen.dart | OrderServiceImpl#reserve · #processPendingOrder | test/screens/trading/order_result_screen_test.dart · test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest · OrderQueueTest · TradingE2ETest |
| FR-TRD-11 Pasif varlık için emir reddedilir | modules/trading.md | prompts/P06_trading.md (adım 4, 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart · lib/screens/markets/instrument_detail_screen.dart (`_OrderBar`) | OrderServiceImpl#rejectReason | test/screens/markets/instrument_detail_screen_test.dart · test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-12 Olmayan varlık veya portföyle emir reddedilir | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart · lib/providers/order_providers.dart (`create`) | OrderServiceImpl#createOrder · PortfolioServiceImpl#findOwned | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-13 Bitmiş ligin portföyüyle emir reddedilir | modules/trading.md | prompts/P06_trading.md (adım 1, 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/models/portfolio_summary.dart (`canTrade`) · lib/screens/trading/order_screen.dart · lib/widgets/portfolio_picker.dart | OrderServiceImpl#leagueRejectReason | test/screens/trading/order_screen_test.dart · test/widgets/trading_widgets_test.dart | OrderServiceImplTest · LeagueConcurrencyTest · LeagueFinishTest · OrderControllerTest |
| FR-TRD-14 Başlamamış ligin portföyüyle emir reddedilir | modules/trading.md | prompts/P06_trading.md (adım 1, 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/models/portfolio_summary.dart (`canTrade`) · lib/screens/trading/order_screen.dart | OrderServiceImpl#leagueRejectReason | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-15 Ligin izin vermediği piyasada emir reddedilir | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (`_Failure`) | OrderServiceImpl#leagueRejectReason | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-17 `ORDER_CREATE` yetkisi olmayan emir veremez | modules/trading.md | prompts/P06_trading.md (adım 3, 4, 5, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/markets/instrument_detail_screen.dart (`_OrderBar`) · lib/screens/portfolio/holding_row.dart · lib/core/router/app_router.dart | OrderControllerImpl (`@PreAuthorize`) | test/screens/markets/instrument_detail_screen_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/order_screen_test.dart | OrderAuthorizationTest · TradingE2ETest |
| FR-TRD-18 Kendi portföyünün emirlerini listeler | modules/trading.md | prompts/P06_trading.md (adım 1, 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.4) | lib/screens/trading/orders_screen.dart · lib/screens/trading/order_row.dart · lib/providers/order_providers.dart (`ordersProvider`) | OrderServiceImpl#list | test/core/router/app_router_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/trading/order_result_screen_test.dart · test/screens/trading/orders_screen_test.dart | OrderServiceImplTest · OrderAuthorizationTest · OrderControllerTest |
| FR-TRD-22 Kendi bekleyen emrini iptal eder | modules/trading.md | prompts/P06_trading.md (adım 2, 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.4) | lib/providers/order_providers.dart (`cancel`) · lib/screens/trading/order_row.dart · lib/screens/trading/orders_screen.dart | OrderServiceImpl#cancel | test/providers/order_providers_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/trading/orders_screen_test.dart | OrderServiceImplTest · LeagueConcurrencyTest · OrderAuthorizationTest · OrderConcurrencyTest · OrderControllerTest · OrderQueueTest · TradingE2ETest |
| FR-TRD-23 Bekleyen olmayan emir iptal edilemez | modules/trading.md | prompts/P06_trading.md (adım 2, 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.4) | lib/screens/trading/order_row.dart · lib/providers/order_providers.dart (`cancel`) | OrderServiceImpl#cancel | test/providers/order_providers_test.dart · test/screens/trading/orders_screen_test.dart | OrderServiceImplTest · OrderControllerTest |
| FR-TRD-25 Bekleyen alım tutarı nakitte bloke edilir | modules/trading.md | prompts/P06_trading.md (adım 5, 6, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_row.dart · lib/screens/trading/order_result_screen.dart · lib/screens/portfolio/portfolio_screen.dart | OrderServiceImpl#reserve | test/models/order_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/orders_screen_test.dart | OrderServiceImplTest · ConstraintTest · OrderConcurrencyTest · OrderControllerTest · OrderQueueTest · TradingE2ETest |
| FR-TRD-26 Bekleyen satış adedi bloke edilir | modules/trading.md | prompts/P06_trading.md (adım 5, 6, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_row.dart · lib/screens/trading/order_screen.dart · lib/screens/portfolio/holding_row.dart | OrderServiceImpl#reserve | test/screens/trading/order_screen_test.dart · test/screens/trading/orders_screen_test.dart | OrderServiceImplTest · OrderControllerTest · OrderQueueTest |
| FR-TRD-29 Tutarı 0,00'a yuvarlanan alım reddedilir | modules/trading.md | prompts/P06_trading.md (adım 5) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart (`_Failure`) | OrderServiceImpl#buyRejectReason | test/screens/trading/order_screen_test.dart | OrderServiceImplTest · OrderControllerTest |

### Portföy ve işlem geçmişi (PRT)

Web tarafı hazır (web Faz 6): `PortfolioServiceImpl#get` (P-7.2).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-PRT-01 Her kullanıcının kişisel portföyü var | modules/portfolio.md | prompts/P06_trading.md (adım 7) | borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md (P-5.6) | lib/screens/portfolio/portfolio_screen.dart · lib/models/portfolio_summary.dart (`name`) | UserServiceImpl#createUser | test/screens/portfolio/portfolio_screen_test.dart | UserServiceImplTest · AuthControllerTest · ConstraintTest · UserAdminControllerTest · LeagueE2ETest |
| FR-PRT-02 Portföyler listelenir | modules/portfolio.md | prompts/P06_trading.md (adım 1, 2, 4, 5, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/widgets/portfolio_picker.dart · lib/providers/portfolio_providers.dart (`selectedPortfolioProvider`) · lib/models/portfolio_summary.dart | PortfolioServiceImpl#list | test/models/portfolio_test.dart · test/providers/order_providers_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/order_screen_test.dart · test/screens/trading/orders_screen_test.dart · test/widgets/trading_widgets_test.dart | PortfolioServiceImplTest · PortfolioControllerTest |
| FR-PRT-03 Portföy detayı görülür | modules/portfolio.md | prompts/P06_trading.md (adım 1, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/screens/portfolio/portfolio_screen.dart · lib/screens/portfolio/holding_row.dart · lib/models/portfolio.dart | PortfolioServiceImpl#get | test/models/portfolio_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/portfolio/portfolio_screen_test.dart | PortfolioControllerTest · TradingE2ETest |
| FR-PRT-04 Değerler güncel fiyatla hesaplanır | modules/portfolio.md | prompts/P06_trading.md (adım 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/screens/portfolio/portfolio_screen.dart · lib/widgets/profit_loss_text.dart | PortfolioServiceImpl#get · #totalValues | test/screens/portfolio/portfolio_screen_test.dart · test/widgets/trading_widgets_test.dart | PortfolioServiceImplTest · PortfolioControllerTest · TradingE2ETest |
| FR-PRT-05 Bloke tutarlar ayrıca gösterilir | modules/portfolio.md | prompts/P06_trading.md (adım 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/screens/portfolio/portfolio_screen.dart · lib/screens/trading/order_screen.dart | PortfolioServiceImpl#get | test/screens/portfolio/portfolio_screen_test.dart | PortfolioServiceImplTest · PortfolioControllerTest |
| FR-PRT-07 İşlem geçmişi görülür | modules/portfolio.md | prompts/P06_trading.md (adım 1, 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/screens/trading/trades_tab.dart · lib/providers/portfolio_providers.dart (`tradesProvider`) | PortfolioServiceImpl#trades | test/models/order_test.dart · test/repositories/order_repository_impl_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/orders_screen_test.dart | ConstraintTest · PortfolioControllerTest |
| FR-PRT-08 `PORTFOLIO_READ` olmayan portföy okuyamaz | modules/portfolio.md | prompts/P06_trading.md (adım 3) · prompts/P07_league.md (adım 6) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.2) | lib/core/router/app_router.dart · lib/widgets/app_shell.dart · lib/screens/menu/menu_items.dart · ⏳ Dashboard özeti P10 · lib/screens/leagues/league_info_tab.dart | PortfolioControllerImpl (`@PreAuthorize`) | test/core/router/app_router_test.dart · test/screens/menu/menu_items_test.dart · test/widgets/app_shell_test.dart · test/screens/leagues/league_detail_screen_test.dart | OrderAuthorizationTest |

### Ligler (LGE)

Web tarafı hazır (web Faz 7, borsalig-web: docs/prompts/08-ligler.md):

- **Kod:** `LeagueServiceImpl#create`, `#list`, `#get`, `#update`, `#delete` (P-8.2) · `#join`, `#removeMember`, `#leave` (P-8.3) · `#ranking` (P-8.4) · `#finish` ve `LeagueFinishServiceImpl#finishDue` (P-8.5) · `OrderServiceImpl#cancelPendingOrders` (P-8.1).
- **Test:** `LeagueServiceImplTest` (P-8.6) · `LeagueControllerTest`, `LeagueRankingTest`, `LeagueFinishTest`, `LeagueConcurrencyTest`, `LeagueAuthorizationTest` (P-8.7).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-LGE-01 Yatırımcı lig kurar | modules/league.md | prompts/P07_league.md (adım 2, 4, 5) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/screens/leagues/league_form_screen.dart · lib/providers/league_providers.dart (`LeagueActions.create`) | LeagueServiceImpl#create | test/providers/league_providers_test.dart · test/screens/leagues/league_form_screen_test.dart · test/screens/leagues/leagues_screen_test.dart | LeagueServiceImplTest · ConstraintTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-02 Lig alanları doğrulanır | modules/league.md | prompts/P07_league.md (adım 1, 5) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/screens/leagues/league_form_screen.dart · lib/screens/leagues/date_time_field.dart · lib/core/utils/validators.dart · lib/models/league_request.dart | LeagueServiceImpl#create | test/core/utils/validators_test.dart · test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_form_screen_test.dart | LeagueServiceImplTest · LeagueDtoValidationTest · LeagueControllerTest |
| FR-LGE-03 Davet koduyla katılma | modules/league.md | prompts/P07_league.md (adım 1, 2, 5, 8) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/screens/leagues/join_league_screen.dart · lib/providers/league_providers.dart (`LeagueActions.join`) · lib/core/utils/validators.dart (`inviteCode`) | LeagueServiceImpl#join | test/core/utils/validators_test.dart · test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/join_league_screen_test.dart · test/league_flow_test.dart | LeagueServiceImplTest · LeagueDtoValidationTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-04 Geçersiz kod reddedilir | modules/league.md | prompts/P07_league.md (adım 5) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/screens/leagues/join_league_screen.dart | LeagueServiceImpl#join | test/screens/leagues/join_league_screen_test.dart | LeagueServiceImplTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-05 Başlamış veya bitmiş lige katılınamaz | modules/league.md | prompts/P07_league.md (adım 5) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/screens/leagues/join_league_screen.dart | LeagueServiceImpl#join | test/screens/leagues/join_league_screen_test.dart | LeagueServiceImplTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-06 Bir lige iki kez katılınamaz | modules/league.md | prompts/P07_league.md (adım 5) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/screens/leagues/join_league_screen.dart | LeagueServiceImpl#join | test/screens/leagues/join_league_screen_test.dart | LeagueServiceImplTest · ConstraintTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-07 OWNER başlamadan ayarları düzenler | modules/league.md | prompts/P07_league.md (adım 1, 2, 5, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/screens/leagues/league_form_screen.dart · lib/models/league_request.dart · lib/providers/league_providers.dart (`LeagueActions.update`) | LeagueServiceImpl#update | test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/leagues/league_form_screen_test.dart | LeagueServiceImplTest · LeagueDtoValidationTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-08 OWNER olmayan veya başlamış ligde düzenleme yok | modules/league.md | prompts/P07_league.md (adım 1, 2, 5, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/models/league.dart (`canManage`) · lib/screens/leagues/league_detail_screen.dart · lib/screens/leagues/league_form_screen.dart | LeagueServiceImpl#update | test/models/league_test.dart · test/providers/league_providers_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/leagues/league_form_screen_test.dart | LeagueServiceImplTest · LeagueControllerTest |
| FR-LGE-09 OWNER başlamadan üye çıkarır | modules/portfolio.md · modules/league.md | prompts/P06_trading.md (adım 2, 7) · prompts/P07_league.md (adım 1, 2, 5, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/providers/portfolio_providers.dart · lib/screens/portfolio/portfolio_screen.dart · lib/widgets/league_members_section.dart · lib/screens/leagues/league_dialogs.dart · lib/providers/league_providers.dart (`LeagueActions.removeMember`) | LeagueServiceImpl#removeMember | test/screens/portfolio/portfolio_screen_test.dart · test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/leagues/league_form_screen_test.dart | LeagueServiceImplTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-10 Ligler listelenir (`scope`) | modules/league.md | prompts/P07_league.md (adım 1, 2, 4) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/screens/leagues/leagues_screen.dart · lib/screens/leagues/league_row.dart · lib/providers/league_providers.dart (`leaguesProvider`) · lib/models/league_summary.dart | LeagueServiceImpl#list | test/models/league_test.dart · test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/leagues_screen_test.dart | LeagueDtoValidationTest · LeagueControllerTest · LeagueAuthorizationTest |
| FR-LGE-11 Lig detayı | modules/league.md | prompts/P07_league.md (adım 1, 4, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/screens/leagues/league_info_tab.dart · lib/widgets/league_members_section.dart · lib/screens/leagues/league_detail_screen.dart · lib/models/league.dart | LeagueServiceImpl#get | test/models/league_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/leagues/leagues_screen_test.dart | LeagueControllerTest · LeagueAuthorizationTest · LeagueE2ETest |
| FR-LGE-12 Sıralama toplam varlığa göre | modules/league.md | prompts/P07_league.md (adım 1, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.4) | lib/screens/leagues/league_ranking_tab.dart · lib/widgets/rank_row.dart · lib/models/league_rank.dart | LeagueServiceImpl#ranking | test/models/league_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/widgets/rank_row_test.dart | LeagueServiceImplTest · LeagueRankingTest · LeagueAuthorizationTest · LeagueE2ETest |
| FR-LGE-13 Sıralama güncel fiyatla | modules/league.md | prompts/P07_league.md (adım 2, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.4) | lib/providers/league_providers.dart (`LeagueDetailNotifier`) · lib/providers/periodic_refresh.dart (`shouldPoll`) · lib/screens/leagues/league_detail_screen.dart | LeagueServiceImpl#ranking | test/providers/league_providers_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueServiceImplTest · LeagueRankingTest · LeagueE2ETest |
| FR-LGE-14 Başlamadan herkes aynı değerle | modules/league.md | prompts/P07_league.md (adım 2, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.4) | lib/screens/leagues/league_ranking_tab.dart · lib/providers/league_providers.dart (`shouldPoll`) | LeagueServiceImpl#ranking | test/providers/league_providers_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueRankingTest |
| FR-LGE-16 Biten ligin sıralaması sabitlenir | modules/portfolio.md · modules/league.md | prompts/P06_trading.md (adım 1, 7) · prompts/P07_league.md (adım 1, 2, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.5) | lib/models/portfolio_summary.dart (`notice`) · lib/screens/portfolio/portfolio_screen.dart · lib/models/league_detail.dart (`resultsReady`, `winner`) · lib/providers/league_providers.dart (`LeagueDetailNotifier`) · lib/screens/leagues/league_ranking_tab.dart | LeagueServiceImpl#finish | test/screens/portfolio/portfolio_screen_test.dart · test/models/league_test.dart · test/providers/league_providers_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueServiceImplTest · LeagueFinishTest · LeagueE2ETest |
| FR-LGE-18 Bitiş zamanı geçmiş ligde emir verilemez | modules/portfolio.md | prompts/P06_trading.md (adım 1, 5, 7) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/models/portfolio_summary.dart (`canTrade`) · lib/screens/trading/order_screen.dart | League#statusAt · OrderServiceImpl#leagueRejectReason | test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/order_screen_test.dart | LeagueTest · OrderServiceImplTest · LeagueFinishTest · OrderControllerTest |
| FR-LGE-20 Yetkisi olmayan rol lig kuramaz ve katılamaz | modules/league.md | prompts/P07_league.md (adım 3, 4) | borsalig-web: docs/prompts/08-ligler.md (P-8.2, P-8.3) | lib/screens/leagues/leagues_screen.dart · lib/core/router/app_router.dart | LeagueController (`@PreAuthorize`) | test/screens/leagues/leagues_screen_test.dart | LeagueAuthorizationTest |
| FR-LGE-21 OWNER başlamamış ligi siler | modules/portfolio.md · modules/league.md | prompts/P06_trading.md (adım 2, 7) · prompts/P07_league.md (adım 1, 2, 6, 8) | borsalig-web: docs/prompts/08-ligler.md (P-8.2) | lib/providers/portfolio_providers.dart (404) · lib/screens/portfolio/portfolio_screen.dart · lib/screens/leagues/league_detail_screen.dart · lib/screens/leagues/league_dialogs.dart · lib/providers/league_providers.dart (`LeagueActions.delete`) | LeagueServiceImpl#delete | test/providers/order_providers_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/league_flow_test.dart | LeagueServiceImplTest · ConstraintTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-22 Üye başlamamış ligden ayrılır | modules/league.md | prompts/P07_league.md (adım 1, 2, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/screens/leagues/league_info_tab.dart · lib/screens/leagues/league_dialogs.dart · lib/providers/league_providers.dart (`LeagueActions.leave`) | LeagueServiceImpl#leave | test/providers/league_providers_test.dart · test/repositories/league_repository_impl_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueServiceImplTest · LeagueControllerTest · LeagueE2ETest |
| FR-LGE-23 Üye süren ligden ayrılır | modules/portfolio.md · modules/league.md | prompts/P06_trading.md (adım 1, 7) · prompts/P07_league.md (adım 1, 2, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/models/portfolio_summary.dart (`statusLabel`, `notice`) · lib/screens/portfolio/portfolio_screen.dart · lib/screens/leagues/league_info_tab.dart · lib/screens/leagues/league_dialogs.dart · lib/providers/league_providers.dart (`LeagueActions.leave`) | LeagueServiceImpl#leave | test/screens/portfolio/portfolio_screen_test.dart · test/providers/league_providers_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueServiceImplTest · OrderServiceImplTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueRankingTest · OrderControllerTest · PortfolioControllerTest |
| FR-LGE-24 OWNER ve biten ligin üyesi ayrılamaz | modules/league.md | prompts/P07_league.md (adım 1, 6) | borsalig-web: docs/prompts/08-ligler.md (P-8.3) | lib/models/league.dart (`canLeave`) · lib/screens/leagues/league_info_tab.dart | LeagueServiceImpl#leave | test/models/league_test.dart · test/screens/leagues/league_detail_screen_test.dart | LeagueServiceImplTest · LeagueControllerTest |
| FR-LGE-25 API'deki lig durumu saate göre | modules/portfolio.md · modules/league.md | prompts/P06_trading.md (adım 1) · prompts/P07_league.md (adım 1, 4) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.1, P-7.2) | lib/models/league_status.dart · lib/models/portfolio_summary.dart · lib/models/league.dart (`statusLabel`) · lib/models/league_summary.dart · lib/widgets/league_status_badge.dart | League#statusAt | test/models/portfolio_test.dart · test/models/league_test.dart · test/screens/leagues/leagues_screen_test.dart | LeagueTest · LeagueControllerTest · PortfolioControllerTest · LeagueE2ETest |

### İzleme listesi (WCH)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md):

- **Kod:** `WatchlistServiceImpl#list`, `#create`, `#rename`, `#delete`, `#addItem`, `#removeItem` (P-9.1).
- **Test:** `WatchlistServiceImplTest`, `WatchlistAlertDtoValidationTest` (P-9.5) · `WatchlistControllerTest`, `WatchlistAlertAuthorizationTest` (P-9.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-WCH-01 İzleme listesi oluşturulur | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 4, 5) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/watchlist_name_dialog.dart · lib/screens/watchlist/watchlists_screen.dart · lib/core/utils/validators.dart (`watchlistName`) · lib/providers/watchlist_providers.dart (`WatchlistActions.create`) | WatchlistServiceImpl#create | test/core/utils/validators_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/watchlists_screen_test.dart | WatchlistAlertDtoValidationTest · WatchlistServiceImplTest · ConstraintTest · WatchlistControllerTest · MarketE2ETest |
| FR-WCH-02 Listeler varlıklarıyla görülür | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1–4) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/watchlists_screen.dart · lib/models/watchlist.dart · lib/widgets/instrument_row.dart · lib/providers/watchlist_providers.dart (`watchlistsProvider`) | WatchlistServiceImpl#list | test/models/watchlist_alert_test.dart · test/providers/watchlist_alert_providers_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/watchlists_screen_test.dart · test/widgets/market_widgets_test.dart | WatchlistServiceImplTest · WatchlistControllerTest |
| FR-WCH-03 Listenin adı değişir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 4) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/watchlist_name_dialog.dart · lib/screens/watchlist/watchlists_screen.dart · lib/providers/watchlist_providers.dart (`WatchlistActions.rename`) | WatchlistServiceImpl#rename | test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/watchlists_screen_test.dart | WatchlistAlertDtoValidationTest · WatchlistServiceImplTest · WatchlistControllerTest |
| FR-WCH-04 Liste silinir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 4) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/watchlists_screen.dart · lib/providers/watchlist_providers.dart (`WatchlistActions.delete`) | WatchlistServiceImpl#delete | test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/watchlists_screen_test.dart | WatchlistServiceImplTest · WatchlistControllerTest |
| FR-WCH-05 Listeye varlık eklenir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 5) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/add_to_watchlist_screen.dart · lib/widgets/instrument_summary.dart · lib/providers/watchlist_providers.dart (`WatchlistActions.addItem`) | WatchlistServiceImpl#addItem | test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/add_to_watchlist_screen_test.dart | WatchlistAlertDtoValidationTest · WatchlistServiceImplTest · ConstraintTest · WatchlistControllerTest · MarketE2ETest |
| FR-WCH-06 Listeden varlık çıkarılır | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 4) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/screens/watchlist/watchlists_screen.dart · lib/providers/watchlist_providers.dart (`WatchlistActions.removeItem`) · lib/providers/app_providers.dart (`MessageAction`) · lib/app.dart | WatchlistServiceImpl#removeItem | test/app_test.dart · test/providers/watchlist_alert_providers_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/watchlist/watchlists_screen_test.dart | WatchlistServiceImplTest · WatchlistControllerTest · MarketE2ETest |
| FR-WCH-08 Yetkisi olmayan izleme listesi kullanamaz | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 3) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.1) | lib/core/router/app_router.dart · lib/screens/menu/menu_items.dart · lib/widgets/top_bar_shortcuts.dart · lib/screens/markets/instrument_detail_screen.dart | WatchlistControllerImpl (`WATCHLIST_MANAGE`) | test/core/router/app_router_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/menu/menu_items_test.dart · test/widgets/top_bar_shortcuts_test.dart | WatchlistAlertAuthorizationTest |

### Fiyat alarmı (ALR)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md):

- **Kod:** `PriceAlertServiceImpl#create`, `#list`, `#delete` (P-9.3) · `#checkAlerts` (P-9.4).
- **Test:** `PriceAlertServiceImplTest`, `PriceServiceImplTest`, `WatchlistAlertDtoValidationTest` (P-9.5) · `PriceAlertControllerTest`, `PriceAlertTest`, `WatchlistAlertAuthorizationTest` (P-9.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-ALR-01 Fiyat alarmı kurulur | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 3, 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.3) | lib/screens/alerts/alert_form_screen.dart · lib/models/alert_request.dart · lib/core/utils/validators.dart (`targetPrice`) · lib/providers/alert_providers.dart (`AlertActions.create`) | PriceAlertServiceImpl#create | test/core/utils/validators_test.dart · test/providers/watchlist_alert_providers_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/alerts/alert_form_screen_test.dart · test/screens/markets/instrument_detail_screen_test.dart | PriceAlertServiceImplTest · WatchlistAlertDtoValidationTest · PriceAlertControllerTest · MarketE2ETest |
| FR-ALR-03 Tetiklenen alarm bildirim oluşturur ve pasifleşir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.4) | lib/models/price_alert.dart (`statusLabel`) · lib/screens/alerts/alert_row.dart · ⏳ bildirim P09 | PriceAlertServiceImpl#checkAlerts | test/models/watchlist_alert_test.dart · test/screens/alerts/alerts_screen_test.dart | PriceAlertServiceImplTest · PriceAlertTest · UserAdminControllerTest · MarketE2ETest |
| FR-ALR-04 Alarm bir kez tetiklenir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.4) | lib/screens/alerts/alert_row.dart (menüde sadece "Sil") | PriceAlertServiceImpl#checkAlerts | test/screens/alerts/alerts_screen_test.dart | PriceAlertTest |
| FR-ALR-05 Kurulduğu anda koşulu sağlanan alarm ilk fiyat denetiminde tetiklenir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.3, P-9.4) | lib/screens/alerts/alert_form_screen.dart (notlar, hedef karşılaştırılmaz) | PriceAlertServiceImpl#create, #checkAlerts | test/screens/alerts/alert_form_screen_test.dart | PriceAlertServiceImplTest · PriceAlertTest |
| FR-ALR-06 Alarmlar listelenir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.3) | lib/screens/alerts/alerts_screen.dart · lib/screens/alerts/alert_row.dart · lib/providers/alert_providers.dart (`alertsProvider`) | PriceAlertServiceImpl#list | test/models/watchlist_alert_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/alerts/alerts_screen_test.dart | PriceAlertControllerTest |
| FR-ALR-07 Alarm silinir | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 1, 2, 6) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.3) | lib/screens/alerts/alerts_screen.dart · lib/providers/alert_providers.dart (`AlertActions.delete`) | PriceAlertServiceImpl#delete | test/providers/watchlist_alert_providers_test.dart · test/repositories/watchlist_alert_repository_impl_test.dart · test/screens/alerts/alerts_screen_test.dart | PriceAlertServiceImplTest · PriceAlertControllerTest |
| FR-ALR-09 Yetkisi olmayan alarm kullanamaz | modules/watchlist-alerts.md | prompts/P08_watchlist-alerts.md (adım 3) | borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md (P-9.3) | lib/core/router/app_router.dart · lib/screens/menu/menu_items.dart · lib/widgets/top_bar_shortcuts.dart · lib/screens/markets/instrument_detail_screen.dart | PriceAlertControllerImpl (`ALERT_MANAGE`) | test/core/router/app_router_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/menu/menu_items_test.dart · test/widgets/top_bar_shortcuts_test.dart | WatchlistAlertAuthorizationTest |

### Bildirim (NTF)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md):

- **Kod:** `NotificationServiceImpl#list`, `#markRead`, `#markAllRead`, `#unreadCount` ve `OrderServiceImpl#processPendingOrder` (P-9.2).
- **Test:** `NotificationServiceImplTest`, `OrderServiceImplTest` (P-9.5) · `NotificationControllerTest`, `OrderQueueTest`, `WatchlistAlertAuthorizationTest` (P-9.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Duyuru (ANN)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/10-duyuru-yonetim-rapor.md):

- **Kod:** `AnnouncementServiceImpl#list`, `#create`, `#update`, `#delete` (P-10.1).
- **Test:** `AnnouncementServiceImplTest`, `AdminDtoValidationTest` (P-10.5) · `AnnouncementControllerTest`, `AdminAuthorizationTest` (P-10.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Raporlar (RPT)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/10-duyuru-yonetim-rapor.md):

- **Kod:** `ReportServiceImpl#get` (P-10.4).
- **Test:** `ReportServiceImplTest` (P-10.5) · `ReportControllerTest`, `AdminAuthorizationTest` (P-10.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Mobile özel (FR-MOB, NFR-MOB)

Web sütunları `—` (M13).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-MOB-01 Token güvenli saklanır | modules/user-management.md | prompts/P03_mobile-skeleton.md (adım 6) · prompts/P04_authentication.md (adım 3) | — | lib/services/token_storage.dart · lib/providers/auth_providers.dart | — | test/services/token_storage_test.dart | — |
| FR-MOB-02 Açılışta otomatik giriş | modules/user-management.md | prompts/P04_authentication.md (adım 3, 6) | — | lib/providers/auth_providers.dart (`restore`) · lib/screens/auth/splash_screen.dart | — | test/providers/auth_providers_test.dart · test/screens/auth/splash_screen_test.dart | — |
| FR-MOB-03 Sunucu uyanırken bekleme mesajı | modules/user-management.md | prompts/P04_authentication.md (adım 6) | — | lib/widgets/wake_up_hint.dart · lib/screens/auth/ (üç ekran) | — | test/screens/auth/splash_screen_test.dart · test/screens/auth/login_screen_test.dart | — |
| FR-MOB-04 Korunan istekte 401 oturumu kapatır | modules/user-management.md | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 3) | — | lib/services/api_client.dart (`onUnauthorized`) · lib/providers/auth_providers.dart (`_onUnauthorized`) | — | test/services/api_client_test.dart · test/providers/auth_providers_test.dart · test/core/router/app_router_test.dart | — |
| FR-MOB-05 403 oturumu kapatmaz | modules/user-management.md | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 2, 3, 5) · prompts/P07_league.md (adım 5, 6) | — | lib/services/api_client.dart (`onForbidden`) · lib/providers/auth_providers.dart (`_onForbidden`) · lib/providers/app_providers.dart · lib/app.dart | — | test/services/api_client_test.dart · test/providers/auth_providers_test.dart · test/widgets/app_shell_test.dart · test/app_test.dart · test/screens/leagues/league_form_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart | — |
| FR-MOB-06 Yetki listesi yenilenir | modules/user-management.md | prompts/P04_authentication.md (adım 2, 3) | — | lib/providers/auth_providers.dart (`refreshUser`) · lib/providers/app_providers.dart (`appActiveProvider`) · ⏳ ad değişince P10, kendi rolü kaydedilince P12 | — | test/providers/auth_providers_test.dart | — |
| FR-MOB-07 Çıkışta kullanıcı verisi temizlenir | modules/user-management.md | prompts/P04_authentication.md (adım 3, 7) · prompts/P06_trading.md (adım 2, 8) | — | lib/providers/auth_providers.dart · lib/providers/portfolio_providers.dart (`selectedPortfolioIdProvider`) | — | test/providers/auth_providers_test.dart · test/providers/order_providers_test.dart · test/session_flow_test.dart · test/trading_flow_test.dart | — |
| FR-MOB-08 Route koruması | modules/user-management.md | prompts/P04_authentication.md (adım 4) · prompts/P06_trading.md (adım 3) · prompts/P07_league.md (adım 3) · prompts/P08_watchlist-alerts.md (adım 3) | — | lib/core/router/route_guard.dart · lib/core/router/app_router.dart | — | test/core/router/app_router_test.dart · test/core/router/route_guard_test.dart | — |
| FR-MOB-09 Menü yetki koduna göre | modules/user-management.md | prompts/P04_authentication.md (adım 5) · prompts/P06_trading.md (adım 3) · prompts/P07_league.md (adım 3) · prompts/P08_watchlist-alerts.md (adım 3) | — | lib/widgets/app_shell.dart · lib/screens/menu/menu_items.dart · lib/screens/menu/menu_screen.dart · lib/providers/permission_providers.dart | — | test/screens/menu/menu_items_test.dart · test/widgets/app_shell_test.dart | — |
| FR-MOB-10 Fiyatlar ekran açıkken periyodik yenilenir | modules/market.md | prompts/P05_market.md (adım 3, 6, 7) · prompts/P06_trading.md (adım 2, 5, 7) · prompts/P07_league.md (adım 2, 6) | — | lib/providers/periodic_refresh.dart · lib/providers/instrument_providers.dart · lib/providers/market_providers.dart · lib/widgets/refresh_bar.dart (`StaleBar`) · lib/providers/portfolio_providers.dart · lib/providers/league_providers.dart (`LeagueDetailNotifier`) | — | test/providers/instrument_providers_test.dart · test/providers/order_providers_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/markets/markets_screen_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/order_screen_test.dart · test/screens/trading/orders_screen_test.dart · test/widgets/paged_list_view_test.dart · test/providers/league_providers_test.dart | — |
| FR-MOB-12 Ayarlar cihazda | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 6, 8, 10) | — | lib/services/settings_storage.dart · lib/models/app_settings.dart · lib/providers/settings_providers.dart · lib/app.dart · ⏳ Ayarlar ekranı P10 | — | test/services/settings_storage_test.dart · test/providers/settings_providers_test.dart · test/app_test.dart | — |
| FR-MOB-13 Geliştirici modu | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 4, 8, 9) · prompts/P04_authentication.md (adım 4, 5) · prompts/P06_trading.md (adım 3, 4, 5) · prompts/P07_league.md (adım 3, 4, 6) · prompts/P08_watchlist-alerts.md (adım 3, 4) | — | lib/widgets/permission_gate.dart · lib/core/constants/permissions.dart · lib/providers/settings_providers.dart · lib/core/router/route_guard.dart · lib/screens/menu/menu_screen.dart · ⏳ anahtar P10 · lib/screens/trading/order_screen.dart · lib/screens/leagues/leagues_screen.dart · lib/screens/leagues/league_detail_screen.dart · lib/widgets/top_bar_shortcuts.dart | — | test/core/constants/permissions_test.dart · test/core/router/app_router_test.dart · test/core/router/route_guard_test.dart · test/providers/settings_providers_test.dart · test/screens/markets/instrument_detail_screen_test.dart · test/screens/menu/menu_items_test.dart · test/widgets/app_shell_test.dart · test/widgets/permission_gate_test.dart · test/screens/leagues/leagues_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/widgets/top_bar_shortcuts_test.dart · test/screens/watchlist/watchlists_screen_test.dart | — |
| FR-MOB-14 Sayfalı listeler sonsuz kaydırmayla yüklenir | modules/market.md | prompts/P05_market.md (adım 1, 3, 4, 6) · prompts/P06_trading.md (adım 2, 6) · prompts/P07_league.md (adım 2, 4) · prompts/P08_watchlist-alerts.md (adım 2, 6) | — | lib/providers/paged_notifier.dart · lib/widgets/paged_list_view.dart · lib/models/page_result.dart · lib/providers/order_providers.dart · lib/providers/portfolio_providers.dart (`tradesProvider`) · lib/providers/league_providers.dart (`leaguesProvider`) · lib/providers/alert_providers.dart (`alertsProvider`) · ⏳ diğer listeler kendi prompt'unda | — | test/models/market_test.dart · test/providers/instrument_providers_test.dart · test/screens/markets/markets_screen_test.dart · test/screens/trading/orders_screen_test.dart · test/widgets/paged_list_view_test.dart · test/providers/league_providers_test.dart · test/screens/leagues/leagues_screen_test.dart · test/screens/alerts/alerts_screen_test.dart | — |
| FR-MOB-15 Fiyatın yönü son yenilemeye göre gösterilir | modules/market.md | prompts/P05_market.md (adım 1, 3, 4) | — | lib/models/priced_instrument.dart · lib/providers/instrument_providers.dart (`fetch`) · lib/widgets/price_text.dart | — | test/models/market_test.dart · test/providers/instrument_providers_test.dart · test/widgets/market_widgets_test.dart | — |
| NFR-MOB-01 Telefon ve tablet düzeni | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 9) · prompts/P05_market.md (adım 8) · prompts/P06_trading.md (adım 8) · prompts/P07_league.md (adım 8) · prompts/P08_watchlist-alerts.md (adım 4, 7) | — | lib/widgets/ (ortak görünümler) · ⏳ ekranlar kendi prompt'unda, tablet M40 | — | test/screens/layout_test.dart · test/widgets/app_shell_test.dart · test/widgets/layout_test.dart · test/widgets/market_widgets_test.dart · test/widgets/paged_list_view_test.dart · test/widgets/trading_widgets_test.dart · test/screens/leagues/leagues_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/watchlist/watchlists_screen_test.dart | — |
| NFR-MOB-02 Loading, Error, Empty | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7, 9) · prompts/P05_market.md (adım 4, 6, 7) · prompts/P06_trading.md (adım 5, 6, 7) · prompts/P07_league.md (adım 4, 5, 6) · prompts/P08_watchlist-alerts.md (adım 4, 5, 6) | — | lib/widgets/loading_view.dart · error_view.dart · empty_state.dart · skeleton_row.dart · lib/services/api_client.dart | — | test/screens/markets/instrument_detail_screen_test.dart · test/screens/markets/markets_screen_test.dart · test/screens/portfolio/portfolio_screen_test.dart · test/screens/trading/order_screen_test.dart · test/screens/trading/orders_screen_test.dart · test/services/api_client_test.dart · test/widgets/error_view_test.dart · test/widgets/loading_view_test.dart · test/widgets/paged_list_view_test.dart · test/screens/leagues/leagues_screen_test.dart · test/screens/leagues/league_form_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart · test/screens/watchlist/watchlists_screen_test.dart · test/screens/watchlist/add_to_watchlist_screen_test.dart · test/screens/alerts/alerts_screen_test.dart · test/screens/alerts/alert_form_screen_test.dart | — |
| NFR-MOB-03 Zaman aşımları | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) | — | lib/services/api_client.dart (`defaultTimeout`, `wakeUpTimeout`) · lib/repositories/impl/auth_repository_impl.dart | — | test/services/api_client_test.dart · test/repositories/auth_repository_impl_test.dart | — |
| NFR-MOB-04 Token ve şifre loglanmaz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) | — | lib/core/errors/api_exception.dart · lib/services/api_client.dart | — | test/services/api_client_test.dart · test/screens/auth/login_screen_test.dart (şifre gizli) · ortak denetim 3 (README 3.5) | — |
| NFR-MOB-05 Canlıda HTTPS | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 1, 4, 10) | — | lib/core/config/app_config.dart · lib/main.dart · android/app/src/debug/AndroidManifest.xml | — | test/core/config/app_config_test.dart · test/app_test.dart · ortak denetim 4 | — |
| NFR-MOB-06 Türkçe arayüz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 10) | — | lib/app.dart (`locale`, M39) · ⏳ ekran metinleri kendi prompt'unda | — | test/app_test.dart | — |
| NFR-MOB-07 Android | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 1, 10) | — | android/app/src/main/AndroidManifest.xml · lib/main.dart | — | test/app_test.dart · P03 K4–K6 ve K12 | — |
| NFR-MOB-08 Statik analiz temiz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 12) | — | analysis_options.yaml | — | `flutter analyze` (her prompt'un K1'i) | — |
| NFR-MOB-10 Kodun prompt'a izlenebilmesi | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 12) | — | Her Dart dosyasının ilk satırı | — | Ortak denetim 6 (README 3.5) | — |
| NFR-MOB-11 Tek yükleme göstergesi | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 9) · prompts/P05_market.md (adım 4) · prompts/P07_league.md (adım 8) · prompts/P08_watchlist-alerts.md (adım 7) | — | lib/widgets/rank_bars_indicator.dart · lib/widgets/submit_button.dart · lib/widgets/refresh_bar.dart | — | test/widgets/loading_view_test.dart · test/widgets/paged_list_view_test.dart · test/screens/auth/splash_screen_test.dart · test/screens/layout_test.dart · P03 K8 | — |
| NFR-API-03 `/api/v1` sözleşmesi sadece genişler | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 1) · prompts/P05_market.md (adım 1) · prompts/P06_trading.md (adım 1) · prompts/P07_league.md (adım 1) · prompts/P08_watchlist-alerts.md (adım 1) | — | lib/services/api_client.dart · lib/models/ (bilinmeyen alan ve rol yok sayılır) | — | test/models/market_test.dart · test/models/order_test.dart · test/models/portfolio_test.dart · test/models/user_test.dart · test/services/api_client_test.dart · test/models/league_test.dart · test/models/watchlist_alert_test.dart | — |
| NFR-API-05 Validasyon hatası alan bazlı liste döner | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 6) | — | lib/core/errors/api_exception.dart (`fieldErrors`) · lib/screens/auth/register_screen.dart | — | test/services/api_client_test.dart | — |
| NFR-API-07 Para ve fiyat biçimi | Ortak altyapı | prompts/P05_market.md (adım 1) · prompts/P07_league.md (adım 1) | — | lib/core/utils/formatters.dart · lib/core/utils/decimal_input.dart | — | test/core/utils/formatters_test.dart · test/core/utils/decimal_input_test.dart | — |
| NFR-API-08 Zaman İstanbul saatiyle, ofsetsiz | Ortak altyapı | prompts/P05_market.md (adım 1) · prompts/P07_league.md (adım 1, 5) | — | lib/core/utils/formatters.dart (`dateTime`, `shortDateTime`) · lib/models/price_point.dart · lib/models/league_request.dart · lib/screens/leagues/date_time_field.dart | — | test/core/utils/formatters_test.dart · test/models/market_test.dart | — |

### Invariant'lar (INV-01…08)

| Invariant | Mobilde göründüğü ekran (02) | Mobil test | Web test (integration · E2E · AI ajanı) |
|---|---|---|---|
| INV-01 Nakit negatif olmaz | 8 Portföy, 6 Emir ver · ⏳ 3 Dashboard P10 | test/screens/portfolio/portfolio_screen_test.dart | ConstraintTest · LeagueControllerTest · OrderConcurrencyTest · OrderControllerTest |
| INV-02 Adet negatif olmaz, elde olandan fazla satılamaz | 8, 6, 7 | test/screens/trading/order_screen_test.dart | ConstraintTest · OrderConcurrencyTest · OrderControllerTest |
| INV-03 Toplam varlık = nakit + hisselerin güncel değeri | 8, 11 · ⏳ 3 P10 | test/screens/portfolio/portfolio_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart | PortfolioServiceImplTest · LeagueRankingTest · PortfolioControllerTest |
| INV-04 Ligdeki herkes aynı başlangıç bakiyesiyle başlar | 10, 11 | test/screens/leagues/league_form_screen_test.dart | LeagueServiceImplTest · LeagueControllerTest · LeagueRankingTest |
| INV-05 Sıralama toplam varlığa göre, büyükten küçüğe | 11 · ⏳ 3 P10 | test/screens/leagues/league_detail_screen_test.dart · test/widgets/rank_row_test.dart | LeagueServiceImplTest · PortfolioServiceImplTest · LeagueConcurrencyTest · LeagueFinishTest · LeagueRankingTest |
| INV-06 Biten ligde işlem yapılamaz, kapalı piyasada işlem gerçekleşmez | 6, 8, 11 | test/screens/trading/order_screen_test.dart · test/screens/leagues/league_detail_screen_test.dart | OrderServiceImplTest · LeagueConcurrencyTest · LeagueControllerTest · LeagueFinishTest · OrderControllerTest · OrderQueueTest |
| INV-08 Yetkisi olmayan rol emir veremez; backend 403 döner | 4, 5, 6, 8 | test/screens/trading/order_screen_test.dart | AdminAuthorizationTest · AuthorizationTest · LeagueAuthorizationTest · MarketAuthorizationTest · OrderAuthorizationTest · WatchlistAlertAuthorizationTest · TradingE2ETest |

## 6. Doküman izlenebilirliği

Temel dokümanların (M35) hangi prompt'la yazıldığı. Commit sütunu commit'ten sonra dolar.

| Doküman | Prompt | Durum | Commit |
|---|---|---|---|
| `01-project-overview.md` | `prompts/02-documentation.md` (P-2.5) | ✅ 21 Ara | `b4eeefd` |
| `02-functional-requirements.md` | `prompts/02-documentation.md` (P-2.7) | ✅ 21 Ara | `b4eeefd` |
| `03-technical-architecture.md` | `prompts/02-documentation.md` (P-2.6) | ✅ 21 Ara | `b4eeefd` |
| `04-database-design.md` | `prompts/02-documentation.md` (P-2.3) | ✅ 21 Ara | `1f0a763` |
| `05-ui-ux-guidelines.md` | `prompts/02-documentation.md` (P-2.11) | ✅ 30 Ara | `6fdffc3` |
| `06-authentication-authorization.md` | `prompts/02-documentation.md` (P-2.4) | ✅ 21 Ara | `1f0a763` |
| `07-coding-standards.md` | `prompts/02-documentation.md` (P-2.12) | ✅ 30 Ara | `6fdffc3` |
| `08-deployment.md` | `prompts/02-documentation.md` (P-2.13) | ✅ 30 Ara | `6fdffc3` |
| `09-api-specification.md` | `prompts/02-documentation.md` (P-2.14) | ✅ 30 Ara | `6fdffc3` |
| `10-traceability.md` (bu dosya, iskelet) | `prompts/02-documentation.md` (P-2.8) | ✅ 21 Ara | `b4eeefd` |
| `PLAN.md`, `AGENTS.md`, `CLAUDE.md`, `prompts/README.md` | `prompts/01-project-setup.md`, `prompts/02-documentation.md` (P-2.2; yapı ve prompt biçimi P-2.9, şablon eklemeleri P-2.10) | ✅ | `f690c08`, `7bc8b17` |
| `modules/user-management.md` (kayıt, giriş, oturum), `prompts/P03_mobile-skeleton.md`, `prompts/P04_authentication.md` | `prompts/02-documentation.md` (P-2.15) | ✅ 30 Ara | `a2c339d` |
| `modules/market.md`, `modules/trading.md`, `modules/portfolio.md`, `prompts/P05_market.md`, `prompts/P06_trading.md` | `prompts/02-documentation.md` (P-2.16) | ✅ 30 Ara | `9934477` |
| `modules/league.md`, `modules/watchlist-alerts.md`, `modules/notification.md`, `prompts/P07_league.md`, `prompts/P08_watchlist-alerts.md`, `prompts/P09_notification.md` | `prompts/02-documentation.md` (P-2.17) | ✅ 31 Ara | `d10f81b` |
| Diğer `docs/modules/*.md` ve kod prompt'ları | İlgili fazın başında (Faz 6) | ⏳ | |

## 7. Doğrulama

Bash aracında, proje kökünden. İskelet aşamasında 1. kontrol bütün numaraları "eksik" listeler; bu beklenir. Faz 7 sonunda (PLAN "Teslim") çıktı boş olmalıdır.

```bash
t=docs/10-traceability.md; m=docs/02-functional-requirements.md
# 1. 02'de satırı olan her numaranın (ortak FR, FR-MOB, NFR-MOB) 10'da satırı var mı
grep -oE "^\| N?FR-[A-Z]+-[0-9]{2}" $m | cut -c3- | while read n; do grep -q "^| $n " $t || echo "$n 10'da yok"; done
# 2. 10'daki her numara 02'de veya web requirements.md'de var mı
grep -oE "^\| (N?FR|INV)-[A-Z0-9-]+" $t | cut -c3- | sort -u | while read n; do grep -q "$n" $m /c/borsalig-web/docs/requirements.md || echo "$n tanımsız"; done
# 3. 10'da yazılı mobil test dosyalarında o satırın numarası test adında geçiyor mu
grep -E "^\| N?FR-|^\| INV-" $t | while IFS='|' read -r _ g _ _ _ _ _ mt _; do n=$(echo $g | grep -oE "(N?FR|INV)-[A-Z0-9-]+[0-9]"); for f in $(echo $mt | grep -oE "test/[^ ·]+\.dart"); do grep -q "'$n " $f 2>/dev/null || echo "$n testte yok: $f"; done; done
# 4. Test adlarında geçen ama 10'da satırı olmayan numaralar
grep -rhoE "test\('(N?FR|INV)-[A-Z0-9-]+[0-9]" test/ 2>/dev/null | cut -c7- | sort -u | while read n; do grep -q "^| $n " $t || echo "$n testte var, 10'da yok"; done
# 5. lib/ ve test/ altındaki her Dart dosyasının ilk satırı prompt numarası mı (NFR-MOB-10)
for f in $(find lib test -name "*.dart" 2>/dev/null); do head -1 $f | grep -qE "^// P[0-9]{2}[A-Z]? " || echo "$f ilk satır yok"; done
```
