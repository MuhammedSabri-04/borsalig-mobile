# P12 – Rol ve yetki yönetimi

| Alan | Değer |
|---|---|
| ID | P12 |
| Modül | role-management |
| Bağımlılık | P04 (oturum ve yetki katmanı), P10 (ana sayfa kısayolu, test altyapısı) |
| Girdi dokümanları | docs/modules/role-management.md, docs/05-ui-ux-guidelines.md bölüm 5, 7, 8, docs/06-authentication-authorization.md bölüm 5, 6, 7, 9, docs/07-coding-standards.md bölüm 5 ve 7, docs/09-api-specification.md bölüm 5.3 |
| Hedef | Yetkili kullanıcı bir rolün yetki listesini görür ve değiştirir; değişiklik açık oturumlarda sıradaki istekte geçerli olur |

## 1. Amaç ve kapsam

Ekran: 15 Roller ve yetkiler. Karşılanan gereksinimler: FR-ROLE-01…06 · FR-MOB-05, 06 (kendi rolü), 08, 09, 13 · INV-08 · NFR-MOB-01, 02, 06. 06 bölüm 9'daki yetkilendirme demosu bu ekranla yapılır.

**Bu prompt'ta yoktur:** rol ekleme, silme, adlandırma (API'de yok, S9) · kullanıcıya rol verme (P11) · yetki kodları arasında bağımlılık uyarısı.

**Öncekinden gelir (P03–P10):** `Permissions` (22 sabit), `RoleName`, `AuthNotifier.refreshUser()`, `currentUserProvider`, `permissionsProvider`, `AppTabs`, `EqualColumns`, `SubmitButton`, `ActionBar`, `ActionBarBody`, `LoadingView`, `ErrorView`, `AppTopBar`, `showConfirmDialog`, `messageProvider`, `menuItems`, `RouteMeta.anyOf`; testte `pumpSession`, `refreshPermissions`, `FakeBackend`, `FakeAuthRepository`, `test_users.dart`.
**Sonrakine kalır:** `AppTabs(counts:)` · kapalı görünümlü `SubmitButton` (`onPressed: null`).

Adlar 1 Oca'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/role-management.md`: tamamı. Gruplar, metinler ve kurallar oradan alınır.
2. `docs/05`: bölüm 5, 7, 8 (ekran 15).
3. `docs/06`: bölüm 5 (22 kod), 6, 7, 9 (demo).
4. `docs/07`: bölüm 5, 7, 9.
5. `docs/09`: bölüm 5.3.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Ekranda periyodik yenileme yoktur. Grup sayıları 5, 5, 3, 3, 6'dır, toplam 22.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Veri | `roleSettingsProvider`: `AsyncNotifierProvider.autoDispose<RoleSettingsNotifier, RoleSettings>`. `build` iki isteği `Future.wait` ile birlikte atar. `autoDispose` sayesinde sayfa her açılışta yeniden okur |
| Kaydetme | `RoleSettingsNotifier.save(Role role, Set<String> codes)`: istek, cevaptaki rolü listede değiştirme, kaydedilen rol oturumdaki kullanıcınınkiyse `refreshUser()`. Hata ekrana fırlatılır, liste değişmez |
| Sayfa kapanırken kaydetme | İstek gittikten sonra sayfa kapanırsa `ref.mounted` denetlenir; `refreshUser()` yine çağrılır |
| Seçim | Ekranın `State`'inde `Set<String>`. "Değişti mi": `setEquals(seçim, rol.permissions)` ile, ayrı bayrak tutulmaz |
| Gönderilen liste | Seçimin tamamı, `permissions` açıklamalarının sırasıyla. Ekranda gösterilemeyen bir kod da (bilinmeyen) seçimde durur ve gider |
| Gruplar | `PermissionGroup` enum'u `lib/models/permission_group.dart`'ta, kodlar `Permissions` sabitleriyle. `PermissionGroup.of(code)`, tanınmayan kod → `other` |
| Grup başlığı | `ExpansionTile`; açık veya kapalı olması ekranda tutulur, rol değişince seçili kodu olan gruplar yeniden açılır |
| Kilitli satır | `role.code == RoleName.admin.code && code == Permissions.roleManage`. `CheckboxListTile(onChanged: null)`, değeri her zaman işaretli |
| Sekmeler | `AppTabs`'a isteğe bağlı `counts` (`List<int>?`) ve `semanticLabels` eklenir. Verilince sekme 72 dp, sayı üstte büyük. Verilmeyen yerlerde görünüm değişmez |
| Kısa ad | Sadece bu ekranda "Piyasa Yön.". `RoleName.label` değişmez, ekran okuyucu onu okur |
| "Kaydet"in kapalı hâli | `SubmitButton.onPressed` null olabilir: temanın soluk rengiyle çizilir. `busy` iken bugünkü gibi rengini korur |
| Çıkma uyarısı | `PopScope(canPop: !değişti \|\| kaydediliyor)`. Geri tuşu ve `AppTopBar`'ın oku (`Navigator.maybePop`) aynı yoldan geçer. Kayıt sürerken sorulmaz: istek gitmiştir, uyarı onu durduramaz. Rol sekmesi değişirken aynı diyalog sorulur |
| Route | `/roles`, `ROLE_MANAGE`, çerçevenin dışında. Yetki kalkınca router'ın yönlendirmesi uyarıyı beklemez |
| Menü | Yönetim: "Roller ve yetkiler", `Icons.admin_panel_settings_outlined`, `ROLE_MANAGE`. "Kullanıcılar"dan sonra |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/role.dart`, `permission_info.dart`, `role_settings.dart`, `permission_group.dart` | yeni | role-management.md bölüm 2 |
| `lib/repositories/role_repository.dart` ve `impl/` | yeni | `IRoleRepository`: `getRoles`, `getPermissions`, `updatePermissions` |
| `lib/providers/role_providers.dart` | yeni | `roleRepositoryProvider`, `roleSettingsProvider` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/roles` |
| `lib/screens/menu/menu_items.dart` | değişir | Bir öğe |
| `lib/widgets/app_tabs.dart`, `submit_button.dart` | değişir | `counts`, `semanticLabels` · null `onPressed` |
| `lib/screens/roles/` | yeni | `roles_screen`, `permission_group_tile` |
| `test/support/fake_role_repository.dart` | yeni | Dört rol ve 22 kod, başlangıç eşlemesiyle; istek kaydı, `error`, `writeError`, `gate`; `FakeBackend`'e `roles` eklenir |
| `test/screens/layout_test.dart` | değişir | Roller sayfası |
| `test/…` | yeni | Adım 1–4'teki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| İki istekten biri hata alır | `ErrorView`, kutular çizilmez | Test, adım 3 |
| Kutu açılıp geri kapatılır | "Kaydet" yeniden kapalı, çıkarken sorulmaz | Test, adım 3 |
| Bütün kutular boşaltılır (İzleyici) | Boş liste gider | Test, adım 3 |
| "Kaydet"e iki kez basılır | Tek istek | Test, adım 3 |
| Kaydederken rol sekmesi değiştirilir | Sekmeler ve kutular istek bitene kadar kapalı | Test, adım 3 |
| Kaydetme 422 veya ağ hatası | Mesaj, seçim ve "Kaydet" durur | Test, adım 3 |
| Değişiklik varken geri ve "Vazgeç" | Sayfa ve seçim kalır | Test, adım 3 |
| "Kaydediliyor" iken geri | Sormadan çıkılır, kayıt arkada tamamlanır, sonucu mesajla görünür | Test, adım 3 |
| Başka rol kaydedilir | `/users/me` istenmez | Test, adım 2 |
| Kendi rolü kaydedilir | `/users/me` bir kez istenir, menü değişir | Test, adım 2 ve 3 |
| Backend 23. kodu gönderir | "Diğer"in sonunda, kaydedince kaybolmaz | Test, adım 1 ve 3 |
| Sayfa kapatılıp açılır | Roller yeniden okunur | Test, adım 3 |
| Sayfa açıkken `ROLE_MANAGE` kalkar | Mesaj, Dashboard | Test, adım 3 |
| 360 dp, 1,3 kat yazı, en uzun açıklama | Taşma yok, kutu satırın başında kalır | Test, adım 4 |

### 3.5 YAPMA listesi

1. Yetki kodunu metin olarak yazma: `Permissions` sabitleri kullanılır.
2. Açıklamaları koda yazma, backend'inki gösterilir.
3. Sadece değişen kodları gönderme: gönderilmeyen kod rolden silinir.
4. Kaydetmeden önce listeyi kendiliğinden yenileme veya seçimi sessizce silme.
5. Bir kodu seçince başka bir kodu kendiliğinden seçme.
6. Ekranı veya butonu "ADMIN" rolüne göre açma. Rol karşılaştırması sadece kilitli satırdadır.
7. `AppTabs` veya `SubmitButton`'ın ikinci bir kopyasını yazma.

## 4. Adımlar

1. **[AJAN] Model ve repository**: modeller, gruplar, `IRoleRepository` ve impl, sahte repository. Testler: `test/models/role_test.dart` (FR-ROLE-02: 22 sabitin her biri tek grupta, sayılar, bilinmeyen kod), `test/repositories/role_repository_impl_test.dart` (FR-ROLE-01…03: yol, gövdede tam liste, boş liste).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Provider**: Testler `test/providers/role_providers_test.dart`: FR-ROLE-03 (cevaptaki rol, hatada liste aynı), FR-MOB-06 (kendi rolü, başka rol).
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Roller ekranı**: sekmeler, gruplar, kaydetme, uyarı, route, menü. Testler `test/screens/roles/roles_screen_test.dart`: role-management.md bölüm 10'daki FR-ROLE-01…06, FR-MOB-13, NFR-MOB-02 satırları ve 3.4. `AppTabs` ve `SubmitButton`'ın eski testleri değişmeden geçer.
   Kontrol: `flutter test test/screens test/widgets` → hepsi geçer
4. **[AJAN] Ölçü ve doküman eşitliği**: Sayfa `layout_test.dart`'a eklenir: Admin ve İzleyici sekmesi, üç ölçü, 1,3 kat yazı, iki tema. `docs/05` bölüm 5'te `AppTabs` ve `SubmitButton` satırları güncellenir. Görüntülere açık ve koyu temada bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
5. **[İNSAN] Emülatör denemesi**, canlı backend'le. Emülatörde Admin, ikinci cihazda veya web'de Yatırımcı oturumu açık olur. **Sonunda yetkiler ilk hâline getirilir.**
   1. Dört sekmede sayılar 15, 10, 8, 1. Admin'de `ROLE_MANAGE` kilitli.
   2. Yatırımcı'da "Emir verme" kutusunu kaldır, geri tuşuna bas: uyarı çıkar. "Vazgeç", sonra "Kaydet": "Yetkiler güncellendi", sayı 7.
   3. Yatırımcı oturumunda açık duran emir formunu gönder: "Bu işlem için yetkiniz yok", ardından "Al" ve "Sat" kaybolur.
   4. Yetkiyi geri ver, Yatırımcı uygulamasını arkaya alıp öne getir: "Al" geri gelir.
   5. Admin'de "Raporları görüntüleme"yi kaldırıp kaydet: kendi menünden "Raporlar" (P14 yazıldıysa) ve ana sayfadaki "Bugün" kalkar. Geri ver.
   6. Yatırımcı ile Menü'de "Roller ve yetkiler" yok.
   7. Dört rolün sayıları yeniden 15, 10, 8, 1.
6. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–4 | `flutter analyze` | `No issues found!` |
| K2 | 1–4 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–4 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3 | Aşağıda | `17` (P13 önce çalıştıysa `22`) |
| K5 | 1–3 | Aşağıda | Boş: kodlar metin olarak yazılmamış |
| K6 | 3 | Aşağıda | Boş: açıklamalar ve mesaj backend'den |
| K7 | 1–4 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–4 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–4 | P03'teki K11 komutu | Boş |
| K10 | 5 | [İNSAN] adım 5 | Yedi madde görüldü, yetkiler ilk hâlinde |

```bash
# K4
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K5
grep -rnE "'(USER|ROLE|MARKET|INSTRUMENT|ANNOUNCEMENT|REPORT|ORDER|PORTFOLIO|LEAGUE|WATCHLIST|ALERT)_[A-Z]+'" lib | grep -vE "constants/permissions.dart|models/(role_name|app_notification).dart"
# K6
grep -rnE "Emir verme|Rollerin yetki listesini|yetkisi çıkarılamaz" lib
# K8
for n in FR-ROLE-0{1,2,3,4,5,6} FR-MOB-{05,06,09,13} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-08'in mobil testi, kilitli satırı ve 422 mesajını FR-ROLE-05 ile gösterir; kural backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P12_rapor.md`. Ek olarak:

- Adım 5'in her maddesi için görülen sonuç. Hesap bilgisi yazılmaz. Yetkilerin ilk hâline döndüğü ayrıca belirtilir.
- İlk kez geçen kavramlar ikişer cümleyle: `PopScope`, `ExpansionTile`, `Set` karşılaştırma.
- `docs/10`'a FR-ROLE-01…06 satırları, FR-MOB-06'nın "kendi rolü P12" hücresi. Web tarafı: borsalig-web `docs/prompts/10-duyuru-yonetim-rapor.md` (P-10.3 rol ve yetki · P-10.5 ve P-10.6 testler).
- `docs/PLAN.md` Faz 6'nın "Rol ve yetki" kutusu, README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. Grupların kodları ve sayıları backend'deki 22 kayıtla karşılaştırıldı. `SubmitButton` bugün kapalıyken de rengini koruyor, "değişiklik yok" hâli için null `onPressed` kararı eklendi.
- v2 (1 Oca 2027): kodlamadan önce, kullanıcı onayıyla. "Kaydediliyor" iken geri basılınca uyarı çıkmaz (3.2 "Çıkma uyarısı", 3.4): istek gitmiş olduğu için "Değişiklikleri sil" kaydı durdurmazdı. Aynı incelemede modül dokümanındaki `PermissionInfo.id` çıkarıldı, backend'de ve 09'da yoktur.
