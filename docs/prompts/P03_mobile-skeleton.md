# P03 – Mobil iskelet ve ortak widget'lar

| Alan | Değer |
|---|---|
| ID | P03 |
| Modül | Ortak altyapı (modül dokümanı yok; `docs/03`, `05`, `07`) |
| Bağımlılık | yok |
| Girdi dokümanları | AGENTS.md, docs/03-technical-architecture.md, docs/05-ui-ux-guidelines.md, docs/06-authentication-authorization.md, docs/07-coding-standards.md, docs/08-deployment.md, docs/09-api-specification.md |
| Hedef | Uygulama emülatörde "BorsaLig" adıyla açılır; API istemcisi, güvenli token deposu, ayarlar, tema ve ortak widget'lar testleriyle hazırdır |

## 1. Amaç ve kapsam

Bütün ekranların üstüne kurulacağı temel: Android ayarları, tema, `ApiClient`, `TokenStorage`, `SettingsStorage`, yükleme/hata/boş görünümleri ve `PermissionGate`. Karşılanan gereksinimler: FR-MOB-01 (depo), FR-MOB-12 (saklama), FR-MOB-13 (`PermissionGate`), NFR-MOB-02…08, 10, 11, NFR-API-03, NFR-API-05.

**Bu prompt'ta yoktur:** giriş, kayıt, `/users/me`, yönlendirme kuralları, alt menü, SnackBar'lar ve form widget'ları (P04) · periyodik yenileme (P05) · Ayarlar ekranı (P10) · uygulama simgesi ve imza (P16).

**Öncekinden gelir:** Flutter'ın sayaç şablonu (`lib/main.dart`, `test/widget_test.dart`) ve hazır `pubspec.yaml`. İkisi de bu prompt'ta gider.
**Sonrakine kalır (P04):** `ApiClient` (`onUnauthorized`, `onForbidden`), `TokenStorage`, `apiClientProvider`, `tokenStorageProvider`, `permissionsProvider` (şimdilik boş), `developerModeProvider`, `Permissions.matches`, `Routes`, `routerProvider`, `SplashScreen`, bütün ortak widget'lar.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `AGENTS.md`: klasör yapısı, ekran kuralları, bilinen tuzaklar.
2. `docs/07`: bölüm 3 ve 4 (ad ve katman), 5.3 (`ApiException`), 6, 8, 9, 10.
3. `docs/05`: bölüm 2, 3, 4 (renk, yazı, ölçü), 5 (widget'lar), 6 (durumlar), 11, 12.
4. `docs/09`: bölüm 2 ve 3 (`RootEntity`, `ApiError`, kodlar).
5. `docs/06`: bölüm 3 (token), 4 (HTTP durumları), 5 (22 yetki kodu), 7 (geliştirici modu).
6. `docs/08`: bölüm 3, 4 ve 6.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

| Öğe | Değer |
|---|---|
| Paketler | 07 bölüm 2. İki yeni paket: `shared_preferences: ^2.5.6` (M4) ve `flutter_localizations` (`sdk: flutter`, sürüm yazılmaz, M39) |
| Zaman aşımı | Varsayılan 30 sn, uyanma 150 sn. Bağlantı ve cevap için aynı değer |
| Ayar anahtarları | `theme_mode` (`system`, `light`, `dark`), `refresh_seconds` (3 veya 5), `developer_mode` |
| Ayar varsayılanları | Sistem teması (öneri), 5 saniye (tuval), geliştirici modu kapalı |
| Token anahtarı | `auth_token` |

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Adres kontrolü | `AppConfig` adresi `String.fromEnvironment('API_BASE_URL')` ile okur. Boşsa veya release derlemede `https` değilse uygulama yerine tek sayfalık hata açılır. Dart'ın ağ kütüphanesi Android'in cleartext kuralına bakmaz, bu yüzden NFR-MOB-05'i asıl bu kontrol sağlar. Karşılaştırma `Uri.scheme` iledir, koda adres yazılmaz |
| Android | `main` manifest: `INTERNET` izni, `android:label="BorsaLig"`, `android:allowBackup="false"` (yedekten dönen şifreli token okunamaz). `debug` manifest: `<application android:usesCleartextTraffic="true"/>` |
| Token deposu | `FlutterSecureStorage()` varsayılan ayarlarıyla (06 bölüm 3). Okunan token bellekte de tutulur, interceptor beklemeden okur. Okuma `PlatformException` verirse token silinir ve yok sayılır |
| Ayar deposu | `SharedPreferencesWithCache`. `main`'de bir kez açılır, sonra beklemeden okunur |
| `services/` provider bilmez | `ApiClient` 401 ve 403'ü `onUnauthorized` ve `onForbidden` geri çağrılarıyla bildirir. P04 bağlar |
| Login ve register | Repository `authenticated: false` verir: token eklenmez, 401 geri çağrısı çalışmaz (M27). `ApiClient` modüle özel yol bilmez |
| Mesajı kim gösterir | Token'lı istekteki 401 ve 403'te `ApiException.handledBySession` doğrudur. Ekran bu hatayı ikinci kez göstermez (07 bölüm 5.6) |
| Yeniden deneme | `ProviderScope(retry: (_, _) => null)` |
| Arayüz dili | `BorsaLigApp`'te `locale: const Locale('tr')`, `supportedLocales: const [Locale('tr')]`, `localizationsDelegates: GlobalMaterialLocalizations.delegates`. Flutter'ın kendi metinleri ("Kes / Kopyala / Yapıştır" menüsü, tarih seçici) Türkçe olur (NFR-MOB-06). Çoklu dil desteği değildir: cihazın dili ne olursa olsun Türkçe kalır |
| Yazı tipi | Değişken yazı tipi dosyası. Kalınlığı `FontWeight` belirler, her kalınlık için ayrı dosya gerekmez |

**`ApiClient` sözleşmesi:**

```dart
typedef AuthErrorCallback = void Function(String token, ApiException error);

ApiClient({required String baseUrl, required TokenStorage tokenStorage, HttpClientAdapter? httpAdapter});
static const defaultTimeout = Duration(seconds: 30);
static const wakeUpTimeout = Duration(seconds: 150);
AuthErrorCallback? onUnauthorized;   // token: isteğin gittiği token
AuthErrorCallback? onForbidden;
Future<dynamic> get(String path, {Map<String, dynamic>? query, Duration timeout, bool authenticated});
// post, put, delete: ayrıca {Object? data}
```

| Cevap | Sonuç |
|---|---|
| 200 ve `RootEntity` | `data` döner (null olabilir) |
| 200 ama gövde `RootEntity` değil | `ApiException`, "Sunucudan beklenmeyen bir cevap geldi" |
| 4xx, `message` düz metin | `status`, `code`, `message` |
| 4xx, `message` liste | `fieldErrors` dolar, `message` satırların birleşimidir |
| 4xx, `ApiError` okunamıyor | `status` dolu, "Sunucudan beklenmeyen bir cevap geldi" |
| 5xx | "Sunucuda bir hata oluştu". Gövde gösterilmez |
| Cevap yok, zaman aşımı | `status` null, "Sunucuya ulaşılamadı" |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `pubspec.yaml` | değişir | `shared_preferences`, `flutter_localizations`, iki yazı tipi ailesi, açıklama ("Sanal bakiyeyle yatırım ligi") |
| `android/app/src/main/AndroidManifest.xml`, `…/debug/AndroidManifest.xml` | değişir | 3.2 "Android" |
| `assets/fonts/` | yeni | `SofiaSans.ttf`, `SofiaSansExtraCondensed.ttf`, `OFL-SofiaSans.txt`, `OFL-SofiaSansExtraCondensed.txt` |
| `lib/main.dart` | değişir | Adres kontrolü, `SettingsStorage`, `ProviderScope` |
| `lib/app.dart` | yeni | `BorsaLigApp` (`MaterialApp.router`, tema, Türkçe), `ConfigErrorApp` |
| `lib/core/config/app_config.dart` | yeni | `AppConfig.apiBaseUrl`, `AppConfig.validate(url, {release})` |
| `lib/core/constants/permissions.dart` | yeni | 22 kod, `Permissions.matches(Set<String> anyOf, Set<String> owned)`: `anyOf` boşsa doğru |
| `lib/core/errors/api_exception.dart` | yeni | 07 bölüm 5.3 |
| `lib/core/theme/app_colors.dart`, `app_theme.dart` | yeni | `AppColors` (`ThemeExtension`), `AppTheme.light`, `AppTheme.dark` |
| `lib/core/router/routes.dart`, `app_router.dart` | yeni | `Routes.splash = '/'`, `routerProvider` (tek route) |
| `lib/services/api_client.dart`, `token_storage.dart`, `settings_storage.dart` | yeni | Somut sınıflar |
| `lib/models/app_settings.dart` | yeni | `AppSettings`, `ThemeChoice` (kod ve etiket: Açık, Koyu, Sistem) |
| `lib/providers/core_providers.dart` | yeni | `tokenStorageProvider`, `settingsStorageProvider` (`main`'de verilir), `apiClientProvider` |
| `lib/providers/settings_providers.dart` | yeni | `settingsProvider`, `refreshSecondsProvider`, `developerModeProvider` (`kDebugMode` değilse hep yanlış) |
| `lib/providers/permission_providers.dart` | yeni | `permissionsProvider`: `Set<String>`, şimdilik boş |
| `lib/screens/auth/splash_screen.dart` | yeni | Petrol zemin, uygulama adı, slogan. P04 tamamlar |
| `lib/widgets/` | yeni | `rank_bars_indicator`, `loading_view`, `skeleton_row`, `error_view`, `empty_state`, `permission_gate` |
| `test/flutter_test_config.dart` | yeni | Yazı tiplerini `FontLoader` ile yükler, taşma testleri gerçek genişlikle ölçer |
| `test/support/` | yeni | `fake_http_adapter.dart`, `fake_settings_storage.dart`, `pump_app.dart` (boyut, yazı ölçeği, animasyon ve tema seçen yardımcı; dil ayarı uygulamayla aynı) |
| `test/…` | yeni | Adım 4–10'daki testler. `test/widget_test.dart` silinir |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| `API_BASE_URL` verilmedi | "API adresi verilmedi" ve nasıl verileceği yazar, uygulama çökmez | Test (adım 4), [İNSAN] 11.4 |
| Release derlemede `http` adresi | Uygulama yerine hata sayfası | Test (adım 4) |
| Sunucu HTML döner (uyanırken ara sayfa) | Çökmez, `ApiException` | Test (adım 7) |
| Bilinmeyen alan veya kod gelir | Yok sayılır, çökmez | Test (adım 7) |
| Saklanan token okunamıyor | Silinir, token yok sayılır | Test (adım 6) |
| Cihazda animasyonlar kapalı | Gösterge hareketsiz, metin görünür | Test (adım 9) |
| 360 dp ekran, 1,3 kat yazı | Taşma yok | Test (adım 9) |
| `RankBarsIndicator` ekrandayken `pumpAndSettle` | Hiç bitmez. Testte animasyon kapatılır veya `pump(süre)` kullanılır | — |

### 3.5 YAPMA listesi

1. `shared_preferences` ve `flutter_localizations` dışında paket ekleme. `intl`'i `pubspec.yaml`'a yazma, `.arb` dosyası ve `l10n.yaml` oluşturma. `shared_preferences_platform_interface` sadece testte, dosya başında gerekçeli `// ignore_for_file: depend_on_referenced_packages` ile kullanılır.
2. Yazı tiplerini kullanıcı onaylamadan indirme.
3. Cleartext iznini `main` manifest'ine koyma.
4. `CircularProgressIndicator`, `Card`, `elevation` kullanma.
5. Tema dışında `Color(0x…)`, `Colors.…` ve `fontSize` yazma.
6. `print`, `debugPrint`, `LogInterceptor` ekleme. `ApiException.toString()` başlık veya gövde içermez.
7. `/auth/login` gibi bir adresi `services/` altına yazma.
8. 05 bölüm 5'teki diğer widget'ları önceden yazma. İlk gereken prompt'ta yazılır.

## 4. Adımlar

1. **[AJAN] Paket ve Android ayarları**: `pubspec.yaml`'a iki paket ve açıklama, iki manifest 3.2'deki gibi.
   Kontrol: `flutter pub get` → hatasız; `grep -c "INTERNET" android/app/src/main/AndroidManifest.xml` → `1`
2. **[İNSAN] İndirme onayı**: Ajan iki yazı tipini ve lisanslarını indirmek için onay ister. Kaynak `raw.githubusercontent.com/google/fonts` (`ofl/sofiasans`, `ofl/sofiasansextracondensed`), lisans SIL OFL, toplam yaklaşık 700 KB. Onay yoksa adım 3 atlanır, uygulama Android'in yazı tipiyle çalışır ve raporda açık soru olur.
3. **[AJAN] Yazı tipleri**: `SofiaSans[wght].ttf` ve `SofiaSansExtraCondensed[wght].ttf` 3.3'teki adlarla kaydedilir, `pubspec.yaml`'da `SofiaSans` ve `SofiaSansExtraCondensed` aileleri tanımlanır.
   Kontrol: `ls assets/fonts` → 4 dosya
4. **[AJAN] Yapılandırma ve sabitler**: `AppConfig`, `Permissions`, `ApiException`. Testler: `test/core/config/app_config_test.dart` (NFR-MOB-05), `test/core/constants/permissions_test.dart` (22 kod, FR-MOB-13).
   Kontrol: `flutter test test/core` → hepsi geçer
5. **[AJAN] Tema**: 05 bölüm 2'deki bütün adlar iki temada, bölüm 3'teki `textTheme` ve tablodaki ölçüler (`FilledButton`, `OutlinedButton`, `InputDecoration`, `AppBar`, `NavigationBar`, `SnackBar`). Rakamlar eşit genişliktedir. Durum çubuğu simgeleri bantta açık renktir.
   Kontrol: `flutter analyze` → `No issues found!`
6. **[AJAN] Depolar**: `TokenStorage` (`read`, `write`, `delete`, `current`), `SettingsStorage` (`create()`, üç okuma, üç yazma). Testler: `test/services/token_storage_test.dart` (FR-MOB-01; `FlutterSecureStorage.setMockInitialValues`), `test/services/settings_storage_test.dart` (FR-MOB-12: yeniden açılınca korunur; `InMemorySharedPreferencesAsync`).
   Kontrol: `flutter test test/services` → hepsi geçer
7. **[AJAN] `ApiClient`**: 3.2'deki sözleşme. Test `test/services/api_client_test.dart`, sahte `HttpClientAdapter` ile: 3.2'deki tablonun her satırı (NFR-MOB-02, NFR-API-03, NFR-API-05), Bearer başlığı ve `authenticated: false` (FR-MOB-04), geri çağrının isteğin token'ını vermesi, 403 (FR-MOB-05), 30 ve 150 saniye (NFR-MOB-03).
   Kontrol: `flutter test test/services/api_client_test.dart` → hepsi geçer
8. **[AJAN] Provider'lar**: `core_providers`, `settings_providers`, `permission_providers`. Test `test/providers/settings_providers_test.dart` (FR-MOB-12): varsayılanlar, değişince saklama, bozuk değerde varsayılana dönme.
   Kontrol: `flutter test test/providers` → hepsi geçer
9. **[AJAN] Ortak widget'lar**: 05 bölüm 5'teki parametrelerle altı widget. `ErrorView` başlığını 05 bölüm 6'nın son satırına göre seçer, `ApiException` olmayan hatada "Beklenmeyen bir hata oluştu" yazar. `PermissionGate` kod yoksa hiçbir şey çizmez; geliştirici modunda öğeyi üstünde "geliştirici" etiketiyle (`Badge`) çizer. Testler `test/widgets/` altında: dört `ErrorView` durumu ve "Tekrar dene" (NFR-MOB-02), gösterge (NFR-MOB-11), `PermissionGate`'in üç hâli (FR-MOB-13), 360×640'ta 1,3 kat yazıyla taşma (NFR-MOB-01), iki temada `textContrastGuideline` ve `androidTapTargetGuideline`.
   Kontrol: `flutter test test/widgets` → hepsi geçer
10. **[AJAN] Uygulama ve açılış**: `main.dart` sırası: `WidgetsFlutterBinding.ensureInitialized()`, adres kontrolü, `SettingsStorage.create()`, `runApp`. `BorsaLigApp` tema seçimini `settingsProvider`'dan alır. `test/app_test.dart`: açılışta "BorsaLig" görünür (NFR-MOB-07), koyu tema seçilince uygulanır (FR-MOB-12), `MaterialLocalizations.of(context).copyButtonLabel` "Kopyala"dır (NFR-MOB-06), `ConfigErrorApp` nedenini yazar (NFR-MOB-05). `test/widget_test.dart` silinir.
    Kontrol: `flutter test test/app_test.dart` → hepsi geçer
11. **[İNSAN] Emülatör denemesi**:
    1. `flutter emulators --launch Pixel_8`, sonra `flutter run --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1`
    2. Uygulama açılır, petrol zeminde "BorsaLig" yazar, konsolda hata yoktur.
    3. Ana ekranda simgenin altında "BorsaLig" yazar.
    4. `flutter run` adres verilmeden çalıştırılınca hata sayfası görünür.
    5. Android Studio'nun Device Manager'ından bir tablet emülatörü eklenir (ör. Pixel Tablet).
12. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır. 08 bölüm 6'daki "Denendi" sütunu güncellenir.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–10 | `flutter analyze` | `No issues found!` |
| K2 | 4–10 | `flutter test` | Başarısız 0; toplam sayı raporda |
| K3 | 1–10 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1–6 beklenen sonuçta. 7: sadece iki paket, açıklama ve yazı tipleri |
| K4 | 1 | Aşağıda | Debug APK hatasız derlenir |
| K5 | 1 | Aşağıda | Release APK'nın izinlerinde `android.permission.INTERNET` var |
| K6 | 1 | Aşağıda | `label` "BorsaLig", `allowBackup` `0x0`, cleartext satırı yok |
| K7 | 1 | Aşağıda | Sadece `android/app/src/debug/AndroidManifest.xml` |
| K8 | 5, 9 | Aşağıda | Boş |
| K9 | 4 | Aşağıda | `22` |
| K10 | 7 | Aşağıda | Boş |
| K11 | 4–10 | Aşağıda | Boş (her test adı gereksinim numarasıyla başlıyor, NFR-MOB-09) |
| K12 | 11 | [İNSAN] adım 11 | Beş madde de görüldü |

```bash
U=https://borsalig.onrender.com/api/v1
A="$LOCALAPPDATA/Android/Sdk/build-tools/36.0.0/aapt.exe"
R=build/app/outputs/flutter-apk/app-release.apk
# K4
flutter build apk --debug --dart-define=API_BASE_URL=$U
# K5
flutter build apk --release --dart-define=API_BASE_URL=$U && "$A" dump permissions "$R"
# K6
"$A" dump xmltree "$R" AndroidManifest.xml | grep -iE "android:label|allowBackup|cleartext"
# K7
grep -rl "usesCleartextTraffic" android/app/src
# K8
grep -rnE "CircularProgressIndicator|Card\(|elevation: [1-9]" lib --include=*.dart
# K9
grep -cE "= '[A-Z_]+';" lib/core/constants/permissions.dart
# K10
grep -rnE "'/(auth|users)" lib/services
# K11
find test -name "*_test.dart" -exec cat {} + | tr '\n' ' ' | grep -oE "(test|testWidgets)\( *'[^']*" | grep -vE "'(N?FR|INV)-"
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P03_rapor.md`. Ek olarak:

- Yazı tiplerinin indirildiği adres, dosya boyutları ve kullanıcının onayı.
- 08 bölüm 6'da "Denenmedi" yazan emülatör ve çalıştırma komutlarının sonucu (`flutter install --release` ve yerel backend P04'te denenir).
- İlk kez geçen kavramlar ikişer cümleyle: widget ağacı, `ThemeExtension`, provider, interceptor.
- İzlenebilirlik: `docs/10`'a FR-MOB ve NFR-MOB satırları. P04'te tamamlanacak hücre `⏳`.

## Sürüm notları

- v1 (30 Ara 2026): ilk yazım. `ApiClient`, depolar ve gösterge önce git'e girmeyen geçici bir projede denendi (`flutter analyze` temiz, testler geçti). Commit'ten önce `flutter_localizations` eklendi (M39); metin menüsünün ve tarih seçicinin Türkçe çıktığı aynı yolla denendi.
