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

Sütunlar: `| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |`. Bölümler web `requirements.md` sırasıyla. İlk satır biçimi göstermek için **örnektir**, gerçek dosyalar yazılınca değiştirilir.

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

### Fiyat simülatörü (SIM)

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Emir (TRD)

Web tarafı hazır (web Faz 6): `OrderServiceImpl#buy` ve `#sell` (P-7.3), `#cancel` (P-7.4), `#processPendingOrder` (bekleyen emrin açılışta işlenmesi, P-7.5) · web Faz 7: `#cancelPendingOrders` (lig bitince veya üye ayrılınca bekleyen emirlerin iptali, P-8.1).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|
| FR-TRD-01 Yetersiz bakiyeyle alım reddedilir *(örnek)* | modules/trading.md | prompts/P06_trading.md (adım 4) | borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | lib/screens/trading/order_screen.dart | OrderServiceImpl#buy | test/screens/order_screen_test.dart | OrderServiceImplTest |

### Portföy ve işlem geçmişi (PRT)

Web tarafı hazır (web Faz 6): `PortfolioServiceImpl#get` (P-7.2).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Ligler (LGE)

Web tarafı hazır (web Faz 7, borsalig-web: docs/prompts/08-ligler.md):

- **Kod:** `LeagueServiceImpl#create`, `#list`, `#get`, `#update`, `#delete` (P-8.2) · `#join`, `#removeMember`, `#leave` (P-8.3) · `#ranking` (P-8.4) · `#finish` ve `LeagueFinishServiceImpl#finishDue` (P-8.5) · `OrderServiceImpl#cancelPendingOrders` (P-8.1).
- **Test:** `LeagueServiceImplTest` (P-8.6) · `LeagueControllerTest`, `LeagueRankingTest`, `LeagueFinishTest`, `LeagueConcurrencyTest`, `LeagueAuthorizationTest` (P-8.7).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### İzleme listesi (WCH)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md):

- **Kod:** `WatchlistServiceImpl#list`, `#create`, `#rename`, `#delete`, `#addItem`, `#removeItem` (P-9.1).
- **Test:** `WatchlistServiceImplTest`, `WatchlistAlertDtoValidationTest` (P-9.5) · `WatchlistControllerTest`, `WatchlistAlertAuthorizationTest` (P-9.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

### Fiyat alarmı (ALR)

Web tarafı hazır (web Faz 8, borsalig-web: docs/prompts/09-izleme-alarm-bildirim.md):

- **Kod:** `PriceAlertServiceImpl#create`, `#list`, `#delete` (P-9.3) · `#checkAlerts` (P-9.4).
- **Test:** `PriceAlertServiceImplTest`, `PriceServiceImplTest`, `WatchlistAlertDtoValidationTest` (P-9.5) · `PriceAlertControllerTest`, `PriceAlertTest`, `WatchlistAlertAuthorizationTest` (P-9.6).

| Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |
|---|---|---|---|---|---|---|---|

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
| FR-MOB-05 403 oturumu kapatmaz | modules/user-management.md | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 2, 3, 5) | — | lib/services/api_client.dart (`onForbidden`) · lib/providers/auth_providers.dart (`_onForbidden`) · lib/providers/app_providers.dart · lib/app.dart | — | test/services/api_client_test.dart · test/providers/auth_providers_test.dart · test/widgets/app_shell_test.dart · test/app_test.dart | — |
| FR-MOB-06 Yetki listesi yenilenir | modules/user-management.md | prompts/P04_authentication.md (adım 2, 3) | — | lib/providers/auth_providers.dart (`refreshUser`) · lib/providers/app_providers.dart (`appActiveProvider`) · ⏳ ad değişince P10, kendi rolü kaydedilince P12 | — | test/providers/auth_providers_test.dart | — |
| FR-MOB-07 Çıkışta kullanıcı verisi temizlenir | modules/user-management.md | prompts/P04_authentication.md (adım 3, 7) | — | lib/providers/auth_providers.dart | — | test/providers/auth_providers_test.dart · test/session_flow_test.dart | — |
| FR-MOB-08 Route koruması | modules/user-management.md | prompts/P04_authentication.md (adım 4) | — | lib/core/router/route_guard.dart · lib/core/router/app_router.dart | — | test/core/router/route_guard_test.dart · test/core/router/app_router_test.dart | — |
| FR-MOB-09 Menü yetki koduna göre | modules/user-management.md | prompts/P04_authentication.md (adım 5) | — | lib/widgets/app_shell.dart · lib/screens/menu/menu_items.dart · lib/screens/menu/menu_screen.dart · lib/providers/permission_providers.dart | — | test/widgets/app_shell_test.dart · test/screens/menu/menu_items_test.dart | — |
| FR-MOB-12 Ayarlar cihazda | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 6, 8, 10) | — | lib/services/settings_storage.dart · lib/models/app_settings.dart · lib/providers/settings_providers.dart · lib/app.dart · ⏳ Ayarlar ekranı P10 | — | test/services/settings_storage_test.dart · test/providers/settings_providers_test.dart · test/app_test.dart | — |
| FR-MOB-13 Geliştirici modu | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 4, 8, 9) · prompts/P04_authentication.md (adım 4, 5) | — | lib/widgets/permission_gate.dart · lib/core/constants/permissions.dart · lib/providers/settings_providers.dart · lib/core/router/route_guard.dart · lib/screens/menu/menu_screen.dart · ⏳ anahtar P10 | — | test/widgets/permission_gate_test.dart · test/core/constants/permissions_test.dart · test/providers/settings_providers_test.dart · test/core/router/route_guard_test.dart · test/widgets/app_shell_test.dart · test/screens/menu/menu_items_test.dart | — |
| NFR-MOB-01 Telefon ve tablet düzeni | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 9) | — | lib/widgets/ (ortak görünümler) · ⏳ ekranlar kendi prompt'unda, tablet M40 | — | test/widgets/layout_test.dart · test/screens/layout_test.dart · test/widgets/app_shell_test.dart | — |
| NFR-MOB-02 Loading, Error, Empty | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7, 9) | — | lib/widgets/loading_view.dart · error_view.dart · empty_state.dart · skeleton_row.dart · lib/services/api_client.dart | — | test/widgets/error_view_test.dart · test/widgets/loading_view_test.dart · test/services/api_client_test.dart | — |
| NFR-MOB-03 Zaman aşımları | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) | — | lib/services/api_client.dart (`defaultTimeout`, `wakeUpTimeout`) · lib/repositories/impl/auth_repository_impl.dart | — | test/services/api_client_test.dart · test/repositories/auth_repository_impl_test.dart | — |
| NFR-MOB-04 Token ve şifre loglanmaz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) | — | lib/core/errors/api_exception.dart · lib/services/api_client.dart | — | test/services/api_client_test.dart · test/screens/auth/login_screen_test.dart (şifre gizli) · ortak denetim 3 (README 3.5) | — |
| NFR-MOB-05 Canlıda HTTPS | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 1, 4, 10) | — | lib/core/config/app_config.dart · lib/main.dart · android/app/src/debug/AndroidManifest.xml | — | test/core/config/app_config_test.dart · test/app_test.dart · ortak denetim 4 | — |
| NFR-MOB-06 Türkçe arayüz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 10) | — | lib/app.dart (`locale`, M39) · ⏳ ekran metinleri kendi prompt'unda | — | test/app_test.dart | — |
| NFR-MOB-07 Android | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 1, 10) | — | android/app/src/main/AndroidManifest.xml · lib/main.dart | — | test/app_test.dart · P03 K4–K6 ve K12 | — |
| NFR-MOB-08 Statik analiz temiz | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 12) | — | analysis_options.yaml | — | `flutter analyze` (her prompt'un K1'i) | — |
| NFR-MOB-10 Kodun prompt'a izlenebilmesi | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 12) | — | Her Dart dosyasının ilk satırı | — | Ortak denetim 6 (README 3.5) | — |
| NFR-MOB-11 Tek yükleme göstergesi | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 9) | — | lib/widgets/rank_bars_indicator.dart · lib/widgets/submit_button.dart | — | test/widgets/loading_view_test.dart · test/screens/auth/splash_screen_test.dart · test/screens/layout_test.dart · P03 K8 | — |
| NFR-API-03 `/api/v1` sözleşmesi sadece genişler | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 1) | — | lib/services/api_client.dart · lib/models/user.dart (bilinmeyen alan ve rol yok sayılır) | — | test/services/api_client_test.dart · test/models/user_test.dart | — |
| NFR-API-05 Validasyon hatası alan bazlı liste döner | Ortak altyapı | prompts/P03_mobile-skeleton.md (adım 7) · prompts/P04_authentication.md (adım 6) | — | lib/core/errors/api_exception.dart (`fieldErrors`) · lib/screens/auth/register_screen.dart | — | test/services/api_client_test.dart | — |

### Invariant'lar (INV-01…08)

| Invariant | Mobilde göründüğü ekran (02) | Mobil test | Web test (integration · E2E · AI ajanı) |
|---|---|---|---|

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
| `modules/market.md`, `modules/trading.md`, `modules/portfolio.md`, `prompts/P05_market.md`, `prompts/P06_trading.md` | `prompts/02-documentation.md` (P-2.16) | ✅ 30 Ara | ⏳ |
| Diğer `docs/modules/*.md` ve kod prompt'ları | İlgili fazın başında (Faz 5–6) | ⏳ | |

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
