# P10 – Ana sayfa, duyurular, profil ve ayarlar

| Alan | Değer |
|---|---|
| ID | P10 |
| Modül | dashboard, user-management (profil kısmı) |
| Bağımlılık | P07, P08, P09 (ana sayfada görünen veriler) |
| Girdi dokümanları | docs/modules/dashboard.md, docs/modules/user-management.md ("Profil (P10)" kısımları), docs/05-ui-ux-guidelines.md bölüm 4, 5, 7, 8, 11, 12, docs/06-authentication-authorization.md bölüm 6 ve 7, docs/07-coding-standards.md bölüm 5.8 ve 5.9, docs/09-api-specification.md bölüm 5.1, 5.12, 5.13 |
| Hedef | Giriş yapan kullanıcı, yetkisine göre ligini, portföyünü, takip ettiklerini ve günün özetini tek sayfada görür; adını, şifresini ve uygulama ayarlarını değiştirir |

## 1. Amaç ve kapsam

Ekranlar: 3 Dashboard (tam hâli, M31), Duyurular, Duyuru detayı, 13 Profil, Şifre değiştir, 19 Ayarlar. Girişten ana sayfaya geçiş. Karşılanan gereksinimler: FR-ANN-01 · FR-AUTH-12…15 · FR-MOB-06 (ad), 07, 09, 10, 12, 13 (anahtar), 14 (duyurular), 16 · ana sayfadaki özetleriyle FR-LGE-10, 12, FR-PRT-02, 03, 08, FR-WCH-02, FR-MKT-01, FR-RPT-01 · INV-01, 03, 05 · NFR-MOB-01, 02, 06, 11.

**Bu prompt'ta yoktur:** yönetim ekranları (P11–P13) · Raporlar ekranı ve grafikler (P14) · duyuru yazma (P13) · tablet düzeni (M40).

**Öncekinden gelir (P03–P09B):** `DashboardScreen` (basit hâli), `AuthNotifier`, `authProvider`, `currentUserProvider`, `IAuthRepository`, `permissionsProvider`, `developerModeProvider`, `settingsProvider`, `refreshSecondsProvider`, `AppConfig`, `menuItems`, `visibleSections`, `MenuSection`, `PagedNotifier`, `PagedListView`, `PeriodicRefresh`, `ILeagueRepository`, `LeagueRow`, `RankRow`, `portfoliosProvider`, `portfolioProvider`, `selectedPortfolioIdProvider`, `watchlistsProvider`, `marketsProvider`, `InstrumentRow`, `ProfitLossText`, `InfoRow`, `LinkRow`, `AppTabs`, `AppTextField`, `SubmitButton`, `InfoBox`, `ActionBarBody`, `SkeletonRow`, `RefreshBar`, `StaleBar`, `showConfirmDialog`, `DeveloperTag`, `RankBarsHeader`, `AppTopBar(showBell:)`, `AlertsShortcut`, `Formatters`, `Validators`, `messageProvider`; testte `pumpSession`, `FakeBackend`, `FakeAuthRepository`, `FakeSettingsStorage`, `FakeHttpAdapter`, `test_users.dart`.
**Sonrakine kalır:** `Announcement`, `IAnnouncementRepository`, `announcementsProvider`, `latestAnnouncementsProvider`, `AnnouncementRow` (P13) · `Report`, `IReportRepository`, `reportProvider` (P14) · yönetim kısayolları: P11–P14 menü öğesini ekleyince kendiliğinden görünür · `pumpSession`'ın boş backend'i.

Adlar 1 Oca'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/dashboard.md`: tamamı. Bölümlerin sırası, koşulları ve metinleri oradan alınır.
2. `docs/modules/user-management.md`: 13 Profil ve Şifre değiştir; bölüm 5, 6, 8, 10'daki "Profil (P10)" kısımları.
3. `docs/05`: bölüm 4, 5, 7, 8 (3, 13, 19), 11 (geçişin süreleri), 12.
4. `docs/06`: bölüm 6 ve 7. `docs/07`: bölüm 5.8, 5.9, 7, 9.
5. `docs/09`: bölüm 5.1, 5.12, 5.13.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Ana sayfada kişisel portföy `refreshSecondsProvider` aralığıyla, diğer veriler 60 saniyede bir okunur. Geçiş 0,5 + 1,2 + 0,6 saniyedir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Lig verisi | Tek provider: `homeLeaguesProvider` (`AsyncNotifier`, `PeriodicRefresh`, 60 sn). `LEAGUE_JOIN` varsa `scope: 'mine'`, ilk sayfadan devam eden ve ayrılınmamış ilk 3 lig, her biri için `getRanking`. Yoksa `scope: 'all', size: 3`. `leagueDetailProvider` izlenmez |
| Sıralaması 404 alan lig | O arada silinmiştir: atlanır, diğerleri gösterilir. Başka hata bütün lig bölümünün hatasıdır |
| `watchlistsProvider` | `FutureProvider`'dan `AsyncNotifier` + `PeriodicRefresh` (60 sn) hâline gelir, adı ve tipi aynı kalır. `invalidate` eden yerler değişmez |
| `reportProvider`, `latestAnnouncementsProvider` | Aynı kalıp, 60 sn. `announcementsProvider` `PagedNotifier`'dır, periyodik değildir |
| Yetkisiz bölüm | Widget ağacına girmez, provider'ı dinlenmez, isteği gitmez. Geliştirici modu bölümleri açmaz, sadece kısayolları etkiler |
| Aşağı çekme | Görünen bölümlerin `refresh()`'i birlikte beklenir. `refresh()` değeri olmayan veriyi okumaz: ilk okuması başarısız bölüm `invalidate` edilir |
| Bölüm çerçevesi | Ortak `HomeSection`: başlık, sağda bağlantı, `AsyncValue`, iskelet, "Bu bölüm okunamadı". Her bölüm bunu kullanır |
| Kısayollar | `visibleSections(...)[MenuSection.management]`. Liste boşsa bölüm yoktur, bu yüzden P10 bitince hiçbir rolde görünmez; testi verilen örnek öğelerle yapılır |
| Geçiş | `welcomeProvider` (`Notifier<String?>`): oynayacak ad veya null. Sadece `AuthNotifier._open` başlatır, `state = SignedIn` satırından önce. `restore` başlatmaz |
| Geçişin çizimi | `WelcomeTransition`, `MaterialApp.router`'ın `builder`'ında router'ın üstünde. Başlangıç yeri `RankBarsHeader(userBarKey:)`'den, bitiş yeri ana sayfadaki hedef widget'tan `GlobalKey` ile okunur. Başlangıç anahtarını sadece `LoginScreen` verir: Açılış da aynı bandı çizer, iki widget aynı anahtarı taşıyamaz |
| Geçiş iptali | Oturum kapanırsa örtü hemen kalkar. `MediaQuery.disableAnimationsOf` doğruysa hiç çizilmez, `welcomeProvider` temizlenir |
| Ad değiştirme | `AuthNotifier.updateDisplayName(String)`: `IAuthRepository.updateProfile` cevabı `_isCurrent(token)` ise oturumdaki kullanıcının yerine geçer. O sırada süren `refreshUser` cevabı atılır, yoksa eski ad geri gelirdi |
| Şifre değiştirme | `AuthNotifier.changePassword(...)` → `IAuthRepository.changePassword`. Oturum durumu değişmez |
| Sürüm ve sunucu | `AppConfig.version` sabiti; testi `pubspec.yaml`'daki `version:` ile karşılaştırır. `AppConfig.serverLabel(url)` saf fonksiyondur |
| Duyuru detayı | Kayıt `extra` ile gider. `redirect`: `state.extra is Announcement ? null : Routes.announcements` (`orderResult` kalıbı) |
| Testlerde ana sayfa | Her girişli test önce ana sayfayı açar. `pumpSession`, `apiClientProvider`'ı "boş backend" ile değiştirir: `FakeHttpAdapter` liste ve sayfa isteklerine boş, rapora sıfır döner. Sahtesi `overrides` ile verilen repository bundan etkilenmez. Aynı provider iki kez override edilemez: kendi `apiClientProvider`'ını veren test (`order_screen_test.dart`) bunu yeni `api` parametresiyle verir |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/announcement.dart`, `report.dart`, `home_leagues.dart` | yeni | dashboard.md bölüm 2 |
| `lib/repositories/announcement_repository.dart`, `report_repository.dart` ve `impl/` | yeni | `getAnnouncements({page, size})` · `getReport()` |
| `lib/repositories/auth_repository.dart` ve `impl/` | değişir | `updateProfile`, `changePassword` |
| `lib/providers/announcement_providers.dart`, `report_providers.dart`, `home_providers.dart`, `welcome_provider.dart` | yeni | 3.2 |
| `lib/providers/auth_providers.dart`, `watchlist_providers.dart` | değişir | 3.2 |
| `lib/core/config/app_config.dart`, `lib/core/utils/validators.dart` | değişir | `version`, `serverLabel` · `oldPassword`, `passwordRepeat` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/profile`, `/profile/password`, `/settings`, `/announcements`, `/announcements/detail`. Çerçevenin dışında, yetki kodu yok |
| `lib/screens/dashboard/` | değişir, yeni | `dashboard_screen`, `home_section` ve her bölüm için bir dosya |
| `lib/screens/announcements/` | yeni | `announcements_screen`, `announcement_screen` |
| `lib/screens/profile/`, `lib/screens/settings/` | yeni | `profile_screen`, `change_password_screen` · `settings_screen` |
| `lib/screens/menu/menu_items.dart` | değişir | Hesap: "Profil", "Ayarlar" |
| `lib/widgets/announcement_row.dart`, `welcome_transition.dart` | yeni | Duyuru satırı · geçiş |
| `lib/widgets/rank_row.dart`, `rank_bars_header.dart`, `lib/app.dart`, `lib/screens/auth/login_screen.dart` | değişir | `large` · `userBarKey` · `builder` · anahtar |
| `test/support/` | değişir, yeni | `pump_session`, `fake_auth_repository`, `fake_backend` (`announcements`, `reports`) · `empty_api.dart`, `fake_announcement_repository.dart`, `fake_report_repository.dart` |
| `test/…` | yeni, değişir | Adım 1–7'deki testler. Ana sayfanın eski içeriğine bakanlar: `dashboard_screen_test`, `session_flow_test`, `login_screen_test`, `register_screen_test`, `splash_screen_test`, `trading_flow_test`, `app_shell_test`, `app_router_test`, `menu_items_test` |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Bir bölüm hata alır | Diğerleri görünür, "Tekrar dene" sadece onu okur | Test, adım 4 |
| Kullanıcı birinci, sonuncu veya ligde tek | Olmayan komşu çizilmez | Test, adım 4 |
| Sıralamada kendi satırı yok (o anda çıkarıldı) | Lig atlanır | Test, adım 4 |
| 4 devam eden lig | 3 sıralama isteği, 4. lig yazılmaz | Test, adım 4 |
| Takip listesi yok · ilk liste boş · 6 varlık | "Takip listesi oluştur" · aynısı · ilk 4 | Test, adım 4 |
| Portföy'de lig portföyü seçiliyken "Portföye git" | Kişisel portföy açılır | Test, adım 4 |
| Açık ana sayfada yetki kalkar | Bölüm kaybolur, isteği durur | Test, adım 4 |
| Başka sekmeden veya arkadan dönüş | Görünen bölümler bir kez okunur | Test, adım 4 |
| Geçiş sürerken istekler | Ana sayfanın istekleri örtü kalkmadan gider | Test, adım 7 |
| Hedef bölüm okunmadı veya yok (İzleyici) | Örtü üst banda iner ve kaybolur | Test, adım 7 |
| Geçiş sürerken 401 | Örtü kalkar, Login görünür | Test, adım 7 |
| Ad kaydı sürerken çıkış | Eski kullanıcı geri gelmez | Test, adım 5 |
| Kaydet'e, "Şifreyi değiştir"e iki kez basılır | Tek istek | Test, adım 5 |
| Şifre isteğine cevap gelmez | Yinelenmez, ağ mesajı kutuda, alanlar dolu | Test, adım 5 |
| 360 dp, 1,3 kat yazı, 50 karakterlik ad ve lig adı, 100 karakterlik duyuru başlığı | Taşma yok | Test, adım 8 |

### 3.5 YAPMA listesi

1. Rol adına göre bölüm seçme. Her karar yetki koduyla verilir (M6).
2. Sıra, komşu farkı, kâr/zarar, yüzde veya "kaç gün kaldı" hesaplama.
3. Ana sayfaya bekleyen emir bölümü veya dokümanda olmayan bir özet ekleme.
4. Bütün bölümleri tek `when` ile bekletme.
5. Yönetim ekranı henüz yokken ona giden bağlantı koyma.
6. Yönetim kısayolları için `menuItems`'tan ayrı liste tutma.
7. Geçişi otomatik girişte veya animasyonu kapalı cihazda oynatma; `Navigator` ile ayrı sayfa olarak açma.
8. Eski şifrenin uzunluğunu denetleme, şifreyi kırpma, saklama veya loglama.
9. Zamanı "2 saat önce" gibi yazma (M27).
10. Sürüm için paket ekleme.

## 4. Adımlar

1. **[AJAN] Modeller ve repository'ler**: duyuru, rapor, `IAuthRepository`'nin iki metodu, sahte repository'ler. Testler: `test/models/announcement_test.dart`, `report_test.dart` (FR-ANN-01 `updatedAt` null, FR-RPT-01 alanlar, NFR-API-03), `test/repositories/announcement_repository_impl_test.dart`, `report_repository_impl_test.dart`, `auth_repository_impl_test.dart` (FR-AUTH-13, 14: yol ve gövde).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Provider'lar**: 3.2'deki sağlayıcılar, `AuthNotifier`'ın iki metodu. Testler `test/providers/home_providers_test.dart` (FR-LGE-10, 12: seçim, 3 sınırı, 404 alan lig, `LEAGUE_JOIN` yok; FR-MOB-10), `auth_providers_test.dart` (FR-AUTH-13, FR-MOB-06, 07).
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Test altyapısı ve route'lar**: `pumpSession`'ın boş backend'i, beş route, iki menü öğesi. İstek sayısı denetleyen eski testler ana sayfanın isteğini hesaba katar: beklenen sayı değiştirilmez, denenen ekran açılmadan önceki sayı çıkarılır. Değişen her test raporda yazılır.
   Kontrol: `flutter test` → hepsi geçer
4. **[AJAN] Ana sayfa**: bölümler, başlık kuralı, yenileme, "Portföye git". Eski "Merhaba" içeriği ve "Çıkış yap" kalkar. Testler `test/screens/dashboard/dashboard_screen_test.dart`: dashboard.md bölüm 10'daki 3 satırları ve 3.4.
   Kontrol: `flutter test test/screens/dashboard` → hepsi geçer
5. **[AJAN] Profil ve şifre**: iki ekran, çıkış buraya taşınır. Testler `test/screens/profile/`: FR-AUTH-12…15.
   Kontrol: `flutter test test/screens/profile test/session_flow_test.dart` → hepsi geçer
6. **[AJAN] Duyurular ve Ayarlar**: Testler `test/screens/announcements/`, `test/screens/settings/`: FR-ANN-01, FR-MOB-12…14; `app_config_test.dart`: sürüm ve sunucu adı.
   Kontrol: `flutter test test/screens/announcements test/screens/settings test/core` → hepsi geçer
7. **[AJAN] Giriş geçişi**: `welcomeProvider`, `WelcomeTransition`. Testler `test/widgets/welcome_transition_test.dart` (`animations: true`, `pump(Duration)` ile): FR-MOB-16'nın modül dokümanındaki satırı ve 3.4.
   Kontrol: `flutter test test/widgets/welcome_transition_test.dart` → hepsi geçer
8. **[AJAN] Ölçü ve doküman eşitliği**: yeni altı sayfa (ana sayfa Yatırımcı ve Admin olarak iki kez) `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema. `docs/05` bölüm 5'e yeni widget'lar yazılır. Görüntülere açık ve koyu temada bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
9. **[İNSAN] Emülatör denemesi**, canlı backend'le.
   1. Yatırımcı ile giriş yap: çubuk ekranı kaplar, "Hoş geldin, …", lig satırına oturur. Uygulamayı kapatıp aç: geçiş oynamaz.
   2. Ana sayfadaki sıra, toplam ve kâr/zarar web arayüzündekiyle aynı. Kendi satırına dokun: lig detayı.
   3. "Portföye git", "Listeyi aç", "Liglere git", "Varlıkları gör", "Tümünü gör" doğru sayfayı açar.
   4. Uçak modunda aşağı çek: veriler kalır, üstte ince şerit. Uçak modunu kapat, yeniden çek: şerit kalkar.
   5. Profil'de adını değiştir: Menü'nün bandında yeni ad. Şifreyi önce yanlış eski şifreyle dene: mesaj alanın altında, oturum açık. Doğrusuyla değiştir, çık, yeni şifreyle gir.
   6. Ayarlar'da "Koyu"yu ve "3 saniye"yi seç, uygulamayı kapatıp aç: ikisi de durur.
   7. İzleyici ile gir: lig sırası, portföy ve takip bölümü yok; son ligler, piyasalar, duyurular var.
   8. İzleyici'de geliştirici modunu aç, bir varlıkta "Al"a bas, emri gönder: "Bu işlem için yetkiniz yok". Modu kapat: "Al" kaybolur.
   9. Piyasa Yöneticisi ve Admin ile gir: üstte bugünkü işlem ve hacim.
   10. Emülatörün ayarından animasyonları kapat, yeniden gir: geçiş oynamadan ana sayfa açılır.
10. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–8 | `flutter analyze` | `No issues found!` |
| K2 | 1–8 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–8 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3 | Aşağıda | `13`: yeni beş sayfanın yetki kodu yok |
| K5 | 4 | Aşağıda | Boş: ana sayfa lig detayını izlemez |
| K6 | 6 | Aşağıda | Sadece `settings_providers.dart` ve `settings_screen.dart` |
| K7 | 7 | Aşağıda | Sadece `auth_providers.dart` içinde bir satır |
| K8 | 1–8 | P05'teki K5 ve K6 komutları | Boş |
| K9 | 1–8 | Aşağıda | Listedeki her numara için "var" |
| K10 | 1–8 | P03'teki K11 komutu | Boş |
| K11 | 9 | [İNSAN] adım 9 | On madde görüldü |

```bash
# K4
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K5
grep -rn "leagueDetailProvider" lib/screens/dashboard lib/providers/home_providers.dart
# K6
grep -rln "kDebugMode" lib
# K7
grep -rn "welcomeProvider.notifier).start" lib
# K9
for n in FR-ANN-01 FR-AUTH-1{2,3,4,5} FR-LGE-1{0,2} FR-PRT-0{2,3,8} FR-WCH-02 FR-MKT-01 FR-RPT-01 \
         FR-MOB-0{6,7,9} FR-MOB-1{0,2,3,4,6} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-01, 03 ve 05'in mobil testi, değerlerin sahte cevaptaki gibi yazıldığını FR-PRT ve FR-LGE testleriyle gösterir; hesap backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P10_rapor.md`. Ek olarak:

- Adım 9'un her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- Ana sayfanın değişmesiyle güncellenen eski testler ve nedeni.
- İlk kez geçen kavramlar ikişer cümleyle: `GlobalKey` ile yer okuma, `MaterialApp.builder`, `AnimationController`.
- `docs/10`: ANN-01, FR-AUTH-13, 14 ve FR-MOB-16 satırları eklenir; "⏳ … P10" yazan hücreler dolar. Web tarafı: borsalig-web `docs/prompts/10-duyuru-yonetim-rapor.md` (P-10.1, P-10.4) ve `05-kimlik-dogrulama-ve-yetki.md` (P-5.5, P-5.6).
- `docs/PLAN.md` Faz 6'nın Dashboard, Profil ve Ayarlar kutuları, README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. Metinler tuvalden, adlar koddan alındı. Üç nokta koddan çıktı: girişli her test önce ana sayfayı açıyor, test altyapısı ayrı adım oldu; `PeriodicRefresh` değeri olmayan veriyi yenilemiyor, aşağı çekme buna göre yazıldı; çubuklu bandı Açılış ve Login birlikte kullanıyor, geçişin anahtarını sadece Login veriyor.
