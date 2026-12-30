# P04 – Kimlik doğrulama, yönlendirme ve alt menü

| Alan | Değer |
|---|---|
| ID | P04 |
| Modül | user-management (kayıt, giriş, oturum, çıkış) |
| Bağımlılık | P03 |
| Girdi dokümanları | docs/modules/user-management.md, docs/06-authentication-authorization.md, docs/05-ui-ux-guidelines.md, docs/07-coding-standards.md, docs/09-api-specification.md bölüm 5.1 |
| Hedef | Kullanıcı canlı backend'e kayıt olur, giriş yapar, uygulamayı kapatıp açınca girişli kalır, çıkış yapar; sayfalar ve menü oturum durumuna ve yetki koduna göre açılır |

## 1. Amaç ve kapsam

Uygulamanın ilk çalışan akışı ve sonraki bütün ekranların takılacağı çerçeve: `AuthNotifier`, router koruması, alt menü. Ekranlar: Açılış, 1 Login, 2 Register, 3 Dashboard (ilk hâli), Menü sayfası. Karşılanan gereksinimler: FR-AUTH-01…07, 11, 12, 15 · FR-MOB-01…09, FR-MOB-13 (route) · NFR-MOB-01, 02, 03, 04, 06, 09, 10, 11.

**Bu prompt'ta yoktur:** giriş geçişi (FR-MOB-16), Profil, Ayarlar ve ana sayfanın asıl içeriği (P10) · bildirim zili (P09) · alarm ve takip kısayolları (P08) · Piyasalar, Portföy ve Ligler sekmeleri (P05–P07) · 720 dp'lik yan yana düzen (P05).

**Öncekinden gelir (P03):** `ApiClient` (`onUnauthorized`, `onForbidden`, `wakeUpTimeout`), `TokenStorage`, `apiClientProvider`, `tokenStorageProvider`, `permissionsProvider` (boş), `developerModeProvider`, `Permissions.matches`, `Routes`, `routerProvider`, `SplashScreen`, `RankBarsIndicator`, `ErrorView`, `EmptyState`, `test/support/`.
**Sonrakine kalır:** `authProvider` ve `currentUserProvider`, `AuthNotifier.refreshUser()` (P10, P12), `appActiveProvider` (P05), `messageProvider`, `RouteMeta.anyOf` ve `appRoutes()` (her ekran kendi route'unu ekler), `shellTabs`, `menuItems`, `AppTopBar`, `AppTextField`, `SubmitButton`, `showConfirmDialog`, `WakeUpHint`, `RankBarsHeader` (P10 geçişi).

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/user-management.md`: tamamı. Metinler, form kuralları ve ekran davranışı oradan alınır.
2. `docs/06`: bölüm 2, 3, 4 ve 6.
3. `docs/05`: bölüm 4, 5, 7, 9, 11, 12, 13.
4. `docs/07`: bölüm 5.1, 5.4, 5.5, 5.7, 6, 9.
5. `docs/09`: bölüm 5.1.
6. `docs/prompts/raporlar/P03_rapor.md`: sapmalar ve gerçek adlar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Zaman aşımları modül dokümanı bölüm 6'dadır.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Oturum durumu | `sealed class AuthState`: `AuthChecking({error})`, `SignedOut`, `SignedIn(user)`. `AuthNotifier` bir `Notifier<AuthState>`'tir, `AsyncNotifier` değil: açılıştaki hata ile girişsiz olmak ayrı durumlardır |
| Başlangıç | `build()` geri çağrıları `ApiClient`'a bağlar, `appActiveProvider`'ı dinler, `restore()`'u `Future.microtask` ile başlatır ve `AuthChecking` döner |
| Token karşılaştırma | 401, 403 ve `/users/me` cevabında isteğin token'ı `TokenStorage.current` ile aynı değilse sonuç yok sayılır |
| 401 mesajı | `code` `1007` ise backend mesajı, değilse "Oturumun sona erdi, yeniden giriş yap". Çıkış sürerken gelen 401 mesaj üretmez |
| Açılıştaki 401 | `restore()` 401'de hata durumuna geçmez, oturumu kapatan geri çağrıdır. Böylece "Tekrar dene" bir an görünmez |
| Mesajlar | `messageProvider` son `AppMessage`'ı tutar. `BorsaLigApp` dinler ve kök `scaffoldMessengerKey` ile gösterir, yeni mesaj eskisini kapatır. `AppMessage` `const` değildir: aynı metin art arda iki kez de gösterilir |
| Router | `routerProvider` bir kez oluşur. `authProvider` `ref.watch` ile değil `ref.listen` ile dinlenir ve `refreshListenable` tetiklenir, yoksa her durum değişikliğinde sayfa geçmişi sıfırlanır |
| Gereken kod | `GoRoute.metadata: const {RouteMeta.anyOf: {Permissions.x}}`. Kodlardan biri yeter. Yazılmamışsa giriş yapmış herkes |
| Yönlendirme kuralı | Saf fonksiyon `redirectFor({auth, location, anyOf, developerMode})`, 06 bölüm 6'daki beş kural o sırayla |
| Üstteki sayfa | `redirect` sadece `go` ile gidilen yolu yeniden denetler, `push` ile açılmış sayfaya bakmaz. Bu yüzden router dinleyicisi en üstteki sayfayı (`router.state`) da `redirectFor` ile denetler ve gerekiyorsa `router.go(aynı yol)` çağırır |
| Test edilebilirlik | `createRouter(Ref ref, {required List<RouteBase> routes})`. Uygulama `appRoutes()` verir, test kendi korumalı sayfasını ekler |
| `go` ve `push` | Alt sayfa `push`, sekme değişimi `goBranch`. Giriş ve çıkışta ekranlar yol açmaz, router açar |
| Geri tuşu | Ana sayfa dışındaki sekmede önce Ana sayfa, oradan çıkış (`PopScope`) |
| Menü | Öğe, ekranı yazılınca eklenir. P04'te liste boştur; Menü'de `EmptyState` "Menü henüz boş" görünür. P10'da Profil gelince bu durum oluşmaz |

**`AuthNotifier` metotları:** `restore()`, `login(LoginRequest)`, `register(RegisterRequest)`, `logout()`, `discardSession()` (istek atmaz), `refreshUser()` (aynı anda tek istek; hata alırsa eski liste kalır).

**Çubukların sırası** (`RankBarsHeader`; tuvaldeki `A-Login` hareketi, 05 bölüm 11). 0–3 petrol çubuklar (`rankBars`), 4 kullanıcının kehribar çubuğu ("Sen"):

| Ne zaman | Sıralar |
|---|---|
| Sayfa açılınca (bir kez) | 2 0 1 3 4 → 2 0 1 4 3 → 0 2 1 4 3 → 0 1 4 2 3 |
| İstek sürerken (tekrarlı) | 1 0 2 4 3 → 1 2 0 3 4 → 2 1 0 4 3 → 0 1 4 2 3 |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/user.dart`, `role_name.dart`, `auth_result.dart`, `login_request.dart`, `register_request.dart` | yeni | Modül dokümanı bölüm 2 |
| `lib/repositories/auth_repository.dart`, `impl/auth_repository_impl.dart` | yeni | `IAuthRepository`: `register`, `login`, `logout`, `getMe({bool startup})` |
| `lib/providers/auth_providers.dart` | yeni | `AuthState`, `AuthNotifier`, `authRepositoryProvider`, `authProvider`, `currentUserProvider` |
| `lib/providers/app_providers.dart` | yeni | `AppMessage`, `messageProvider`, `appActiveProvider` (`AppLifecycleListener`) |
| `lib/providers/permission_providers.dart` | değişir | Yetkiler `authProvider`'dan |
| `lib/core/router/routes.dart` | değişir | `/`, `/login`, `/register`, `/dashboard`, `/menu` |
| `lib/core/router/route_guard.dart` | yeni | `RouteMeta`, `redirectFor` |
| `lib/core/router/app_router.dart` | değişir | `createRouter`, `appRoutes()`, `StatefulShellRoute.indexedStack` |
| `lib/core/utils/validators.dart` | yeni | Modül dokümanı bölüm 8'deki kurallar |
| `lib/screens/auth/splash_screen.dart` | değişir | Çubuklar, bekleme, hata |
| `lib/screens/auth/login_screen.dart`, `register_screen.dart` | yeni | Formlar |
| `lib/screens/dashboard/dashboard_screen.dart` | yeni | Ad, rol, "Çıkış yap" |
| `lib/screens/menu/menu_screen.dart`, `menu_items.dart` | yeni | `menuItems`, `visibleSections(items, owned, developerMode)` |
| `lib/widgets/` | yeni | `app_shell` (`shellTabs`), `app_top_bar`, `app_text_field`, `submit_button`, `info_box` (kırmızı tonuyla form hatası), `confirm_dialog`, `wake_up_hint`, `rank_bars_header` |
| `lib/app.dart` | değişir | `messageProvider` dinleme, `scaffoldMessengerKey` |
| `test/support/fake_auth_repository.dart` | yeni | Çağrı sayısı, hata ve bekletme ayarlı |
| `test/…` | yeni | Adım 1–8'deki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Aynı anda iki istek 401 alır | Oturum bir kez kapanır, tek SnackBar | Test, adım 3 |
| Eski token'ın 401'i yeni girişten sonra gelir | Yeni oturum açık kalır | Test, adım 3 |
| Çıkış sürerken `/users/me` cevabı veya 401 gelir | Atılır, mesaj yok | Test, adım 3 |
| Sunucu uyuyor | 10 saniyede uyanma metni, 150 saniyede hata | Test, adım 6 · [İNSAN] 9.2 |
| Kayıt isteğine cevap gelmez | Yinelenmez, form dolu kalır | Test, adım 6 |
| Butona iki kez basılır | Tek istek | Test, adım 6 |
| İstek sürerken ekran kapanır | Hata yok (`mounted`) | Test, adım 6 |
| `push` ile açılmış sayfanın yetkisi kalkar | Dashboard ve tek mesaj | Test, adım 4 |
| Açık sekmenin yetkisi kalkar | Sekme kaybolur, Dashboard açılır | Test, adım 5 |
| Kayıt sayfası Login'in üstündeyken giriş tamamlanır | Dashboard açılır, geri tuşu Login'e dönmez | Test, adım 6 |
| Backend bilinmeyen rol gönderir | Kod yazılır, çökme yok | Test, adım 1 |
| 360 dp, 1,3 kat yazı, 50 karakterlik ad, klavye açık | Taşma yok, buton kaydırınca görünür | Test, adım 8 · [İNSAN] 9.7 |

### 3.5 YAPMA listesi

1. Ekranda `context.go(Routes.dashboard)` veya `context.go(Routes.login)` ile giriş ve çıkış yönlendirmesi yapma.
2. `ref.watch(authProvider)`'ı `routerProvider` içinde kullanma.
3. Şifreyi `AuthState`'e, provider'a veya hata mesajına koyma. `ApiException` dışındaki hataları yakalama.
4. Ekranda `handledBySession` olan hatayı yeniden gösterme.
5. Rol adıyla karar verme. `RoleName` sadece etiket içindir.
6. Henüz ekranı olmayan sekme, menü öğesi, zil, kısayol veya "Şifremi unuttum" gibi çalışmayan bağlantı koyma.
7. `expiresAt`'ı okuma, cihaz saatiyle karşılaştırma.

## 4. Adımlar

1. **[AJAN] Modeller ve repository**: 3.3'teki beş model, `IAuthRepository` ve `AuthRepositoryImpl`. Login ve register `authenticated: false` ve `wakeUpTimeout`; `getMe(startup: true)` `wakeUpTimeout`. Testler: `test/models/user_test.dart` (NFR-API-03, FR-AUTH-12), `test/repositories/auth_repository_impl_test.dart` (FR-AUTH-02 gövdede `role` yok, NFR-MOB-03).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Uygulama geneli provider'lar**: `messageProvider`, `appActiveProvider`. Uygulama `paused` ve `hidden` durumunda arkadadır. `BorsaLigApp` mesajı gösterir.
   Kontrol: `flutter analyze` → `No issues found!`
3. **[AJAN] Oturum**: `AuthNotifier` ve `permissionsProvider`. Test `test/providers/auth_providers_test.dart`: FR-MOB-02 (dört açılış sonucu), FR-MOB-04 (iki 401, eski token, `1007`), FR-MOB-05 ve 06 (403 sonrası tek `/users/me`, öne gelince), FR-AUTH-15 ve FR-MOB-07 (logout hata alsa da çıkış, geç gelen cevap).
   Kontrol: `flutter test test/providers` → hepsi geçer
4. **[AJAN] Yönlendirme**: `redirectFor`, `createRouter`, `appRoutes()`. Testler: `test/core/router/route_guard_test.dart` (FR-MOB-08 beş kural, FR-MOB-13), `test/core/router/app_router_test.dart` (korumalı deneme sayfasıyla `go` ve `push`; yetki kalkınca Dashboard ve tek mesaj).
   Kontrol: `flutter test test/core/router` → hepsi geçer
5. **[AJAN] Çerçeve**: `AppShell` (alt menü, 600 dp'de `NavigationRail`, yükseklik 480 dp'den azsa etiketsiz), `AppTopBar`, `MenuScreen`, `DashboardScreen`, `showConfirmDialog`, `SubmitButton`. `AppTopBar` `AppBar` üstüne kurulur, `toolbarHeight` 74 dp'dir ve geri butonunun `tooltip`'i "Geri"dir. Testler: `test/widgets/app_shell_test.dart` (FR-MOB-09, NFR-MOB-01, geri tuşu; `shellTabs` sayısı dal sayısına eşit), `test/screens/menu/menu_items_test.dart` (FR-MOB-09, FR-MOB-13), `test/screens/dashboard/dashboard_screen_test.dart` (FR-AUTH-15: vazgeç, onayla).
   Kontrol: `flutter test test/widgets test/screens` → hepsi geçer
6. **[AJAN] Formlar ve açılış**: `Validators`, `AppTextField`, `InfoBox`, `WakeUpHint`, `RankBarsHeader`, Login, Register, `SplashScreen`. Register, Login'den `push` ile açılır. Klavyede "ileri" sonraki alana, "bitti" gönderime gider; `autofillHints` verilir. Testler: `test/core/utils/validators_test.dart` (FR-AUTH-04, sınır baytlar), `test/screens/auth/` altında üç dosya (modül dokümanı bölüm 10'daki FR-AUTH-01, 03, 04, 05, 06, 07, 12 ve FR-MOB-03 satırları).
   Kontrol: `flutter test test/core/utils test/screens/auth` → hepsi geçer
7. **[AJAN] Uçtan uca oturum testi**: `test/session_flow_test.dart`: kullanıcı A girer, çıkar, kullanıcı B girer. A'nın adı hiçbir karede görünmez (FR-MOB-07), B her zaman Ana sayfa'dan başlar.
   Kontrol: `flutter test test/session_flow_test.dart` → geçer
8. **[AJAN] Ölçü testleri**: Beş ekran 360×640, 390×844, 844×390 boyutlarında ve 360 dp'de 1,3 kat yazıyla taşma vermez (NFR-MOB-01). Dokunma alanı ve kontrast iki temada denetlenir. Dosya `test/screens/layout_test.dart`.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
9. **[İNSAN] Emülatör denemesi**, canlı backend'le:
   1. Yeni bir örnek e-postayla kayıt ol. Ana sayfada adın ve "Yatırımcı" görünür.
   2. Sunucu 15 dakikadan uzun süre kullanılmamışsa ilk istekte 10 saniye sonra "Sunucu uyanıyor…" görünür.
   3. Uygulamayı tamamen kapat, aç. Login görünmeden Ana sayfa açılır.
   4. Uçak modunu aç, uygulamayı kapatıp aç. "Tekrar dene" ve "Çıkış yap" görünür. Uçak modunu kapat, "Tekrar dene"ye bas: Ana sayfa açılır.
   5. Çıkış yap, yanlış şifreyle gir: "E-posta veya şifre hatalı", e-posta yerinde, şifre boş. Aynı e-postayla kayıt dene: "Bu e-posta kayıtlı".
   6. Girişliyken web arayüzünde Admin ile bu hesabı pasifleştir. Uygulamayı arkaya alıp öne getir: Login açılır, "Hesabınız pasif" görünür. Hesabı yeniden aktifleştir.
   7. Klavye açıkken Kayıt formunun butonuna kaydırarak ulaşılır. E-posta alanındaki yazıya uzun basınca menü Türkçedir. Koyu temada ekranlar okunur.
   8. Demo hesaplarının rolleriyle gir, her birinde doğru rol adı yazar. Şifreler rapora yazılmaz.
   9. Release APK'yı 08 bölüm 6'daki komutla derle, `flutter install --release` ile kur ve giriş yap. `INTERNET` izninin çalıştığı ilk kez burada görülür.
   10. (İsteğe bağlı) Yerel backend açıkken debug uygulama `http://10.0.2.2:8080/api/v1` adresiyle giriş yapar.
10. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–8 | `flutter analyze` | `No issues found!` |
| K2 | 1–8 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–8 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş (7 için P03 commit'lenmiş olmalı). 2: sadece `lib/models/role_name.dart` |
| K4 | 6 | Aşağıda | Boş: giriş ve çıkış yönlendirmesi ekranda değil |
| K5 | 2 | Aşağıda | Sadece `lib/app.dart` |
| K6 | 3 | Aşağıda | Sadece `api_client.dart`, `token_storage.dart`, `core_providers.dart`, `auth_providers.dart` |
| K7 | 1 | Aşağıda | Boş |
| K8 | 1–8 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–8 | P03'teki K11 komutu | Boş |
| K10 | 9 | [İNSAN] adım 9 | İlk dokuz madde görüldü |

```bash
# K4
grep -rnE "go\(Routes\.(dashboard|login)\)" lib/screens lib/widgets
# K5
grep -rl "showSnackBar" lib
# K6
grep -rlE "TokenStorage|tokenStorageProvider" lib
# K7
grep -rnE "expiresAt|'role': " lib
# K8
for n in FR-AUTH-0{1,2,3,4,5,6,7} FR-AUTH-12 FR-AUTH-15 FR-MOB-0{1,2,3,4,5,6,7,8,9} FR-MOB-13 NFR-MOB-0{1,3} NFR-API-03; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P04_rapor.md`. Ek olarak:

- Adım 9'un her maddesi için görülen sonuç. E-posta ve şifre yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `Notifier`, `ref.watch` ile `ref.listen` farkı, `redirect`, `StatefulShellRoute`, `mounted`.
- `docs/10`'a AUTH ve FR-MOB satırları; P03'ün `⏳` hücreleri kapanır. FR-AUTH-11 satırının mobil testi FR-MOB-04 testleridir.
- `docs/PLAN.md` Faz 3 kutuları ve "Şu an" satırı.

## Sürüm notları

- v1 (30 Ara 2026): ilk yazım. Oturum, 401/403 ve yönlendirme önce git'e girmeyen geçici bir projede 36 testle denendi. Deneme, `push` ile açılmış sayfanın yetki kalkınca kapanmadığını gösterdi; 3.2'deki "Üstteki sayfa" kararı bundan çıktı.
- v2 (30 Ara 2026): adım 9.7'den tablet denemesi çıkarıldı (M40). Yan menü yatay telefon için kalır.
- v3 (30 Ara 2026): adım 8'deki 800×1280 tablet ölçüsü çıkarıldı (M40). Kodlamadan önce düzeltildi.
