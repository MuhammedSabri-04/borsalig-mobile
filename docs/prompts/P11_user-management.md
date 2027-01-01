# P11 – Kullanıcı yönetimi

| Alan | Değer |
|---|---|
| ID | P11 |
| Modül | user-management (yönetim kısmı) |
| Bağımlılık | P04, P09B (`removeItem`), P10 (ana sayfa kısayolu, test altyapısı) |
| Girdi dokümanları | docs/modules/user-management.md ("Yönetim (P11)" kısımları), docs/05-ui-ux-guidelines.md bölüm 5, 7, 8, docs/06-authentication-authorization.md bölüm 6 ve 7, docs/07-coding-standards.md bölüm 5.9, docs/09-api-specification.md bölüm 5.2 |
| Hedef | Yetkili kullanıcı hesapları arar, yeni hesap açar, rolü ve aktifliği değiştirir, geçmişi olmayan hesabı siler |

## 1. Amaç ve kapsam

Ekranlar: 14 Kullanıcılar, Kullanıcı detayı, Kullanıcı ekle. Karşılanan gereksinimler: FR-USR-01…08 · FR-MOB-06 (kalkan yetki), 08, 09, 13, 14 · INV-08 · NFR-MOB-01, 02, 06.

**Bu prompt'ta yoktur:** rolün yetki listesi (P12) · başka kullanıcının adını, e-postasını veya şifresini değiştirme (API'de yok) · tablet düzeni (M40).

**Öncekinden gelir (P04–P10):** `RoleName`, `Validators.newEmail`, `newPassword`, `displayName`, `currentUserProvider`, `permissionsProvider`, `PermissionGate`, `PagedNotifier` (`reload`, `removeItem`), `NotificationsNotifier.replace` (satırı yerinde değiştirme örneği), `NotificationActions` (silme ve 404 kalıbı), `PagedListView`, `SelectMenu`, `SelectOption`, `StatusBadge`, `InfoRow`, `EmptyState`, `ActionBar`, `ActionBarBody`, `AppTextField`, `SubmitButton`, `InfoBox`, `showConfirmDialog`, `messageProvider`, `markets_screen.dart` içindeki `_SearchBar`, `menuItems`, `alert_form_screen.dart` (form kalıbı), `add_to_watchlist_screen.dart` (`RadioGroup` örneği); testte `pumpSession`, `FakeBackend`, `test_users.dart`.
**Sonrakine kalır:** `RoleName.description` · ortak `SearchField`.

Adlar 1 Oca'da koddan alındı; P10 çalıştırılınca ondan gelenler koddakiyle karşılaştırılır.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/user-management.md`: "Yönetim (P11)" ve "14 …" başlıklı kısımlar. Metinler, onaylar ve hata yerleri oradan alınır.
2. `docs/05`: bölüm 5, 7, 8 (ekran 14'ün üç satırı).
3. `docs/06`: bölüm 6 (menü, alt ekranların kodları), 7 (kendi hesabı).
4. `docs/07`: bölüm 5.9, 7, 9.
5. `docs/09`: bölüm 5.2.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Liste periyodik yenilenmez. Arama beklemesi 400 ms'dir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Liste provider'ı | `usersProvider`: `family`, parametresi `UserFilter` (değer eşitliği). Süzgeç değişince eski cevap kendiliğinden elenir |
| Ekranın süzgeci | `userFilterProvider` (`Notifier`, `autoDispose`). Detayda yapılan işlem, altta açık duran listeyi bu süzgeçle bulur |
| İşlemler | `userActionsProvider` → `UserActions`: `create`, `changeRole`, `setActive`, `delete`. Uygulamanın ömründedir, ekran kapansa da tamamlanır (`NotificationActions` kalıbı). Liste ve detay sadece `exists` ise değiştirilir |
| Başarıdan sonra liste | Ekleme: `reload()`. Rol, aktiflik: `replace(AdminUser)`; yeni rol süzgece uymuyorsa `reload()`. Silme: `removeItem()` |
| 404 | `delete` satırı kaldırır, diğerleri `reload()` eder; hata yine ekrana fırlatılır |
| Cevabı gelmeyen istek | Yinelenmez. `isNetwork` hatasında liste ve detay yeniden okunur |
| Detay | `userProvider(id)`, `GET /admin/users/{id}`. Cevaplar `replace` ile işlenir |
| Arama kutusu | `_SearchBar` `lib/widgets/search_field.dart`'a taşınır: `SearchField(controller, hint, onSearch)`. 400 ms bekleme ve "ara" tuşu da içine girer. Piyasalar aynı widget'ı kullanır, davranışı ve testleri değişmez |
| Rol seçenekleri | `RoleOptions(selected, onChanged)`: `RadioGroup` ve dört `RadioListTile`, ad ve `RoleName.description`. Form ve "Rolü değiştir" diyaloğu aynısını kullanır |
| Rol diyaloğu | `showRoleDialog(context, current)` → seçilen `RoleName` veya null. Onay bu diyaloğun kendisidir, ikinci diyalog açılmaz. İstek diyalog kapanınca gider |
| Kendi hesabı | `user.id == currentUserProvider.id` ise üç buton çizilmez, `PermissionGate`'e girilmez: geliştirici modunda da görünmez |
| Route'lar | `/users`, `/users/new`, `/users/:id`. Çerçevenin dışında; `new`, `:id`'den önce yazılır |
| Menü | Yönetim: "Kullanıcılar", `Icons.group_outlined`, `USER_READ`. Ana sayfadaki kısayol bundan gelir |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/admin_user.dart`, `user_create_request.dart`, `user_filter.dart` | yeni | user-management.md bölüm 2 |
| `lib/models/role_name.dart` | değişir | `description` |
| `lib/repositories/user_repository.dart` ve `impl/` | yeni | `IUserRepository`: `getUsers`, `getUser`, `createUser`, `changeRole`, `setActive`, `deleteUser` |
| `lib/providers/user_providers.dart` | yeni | 3.2'deki provider'lar |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | Üç route ve kodları: `USER_READ`, `USER_CREATE`, `USER_READ` |
| `lib/screens/menu/menu_items.dart` | değişir | Bir öğe |
| `lib/widgets/search_field.dart` | yeni | Arama kutusu |
| `lib/screens/markets/markets_screen.dart` | değişir | `_SearchBar` yerine `SearchField` |
| `lib/screens/users/` | yeni | `users_screen`, `user_row`, `user_detail_screen`, `user_form_screen`, `role_options`, `role_dialog` |
| `test/support/fake_user_repository.dart` | yeni | İstek kaydı, `error`, `writeError`, `gate`; `FakeBackend`'e `users` eklenir |
| `test/screens/layout_test.dart` | değişir | Üç sayfa |
| `test/…` | yeni | Adım 1–5'teki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Hızlı yazma: "a", "al", "ali" | 400 ms sonra tek istek | Test, adım 3 |
| Eski aramanın cevabı geç gelir | Son aramanın sonucu kalır | Test, adım 3 |
| Süzgeç "Yatırımcı" iken rol İzleyici yapılır | Satır listeden kalkar | Test, adım 4 |
| Kendi hesabı, geliştirici modu açık | Üç buton yok, not var | Test, adım 4 |
| Detay açıkken kullanıcı başka yerden silinir | İşlemde mesaj, liste yenilenir; ilk okumada `ErrorView` | Test, adım 4 |
| Son aktif Admin'i pasifleştirme | 422 mesajı aynen, rozet değişmez | Test, adım 4 |
| Geçmişi olan kullanıcıyı silme | 422 mesajı aynen, satır kalır, öneri yok | Test, adım 4 |
| Silme cevabı gelmez | Yinelenmez, liste yeniden okunur | Test, adım 2 |
| "Kullanıcıyı ekle"ye iki kez basılır | Tek istek | Test, adım 5 |
| Kayıtlı e-posta | 409 mesajı alanın altında, diğer alanlar dolu | Test, adım 5 |
| Bilinmeyen rol kodu gelir | Satırda kod yazar; diyalogda seçili rol yoktur | Test, adım 1 ve 4 |
| Sayfa açıkken `USER_READ` kalkar | Mesaj, Dashboard açılır | Test, adım 4 |
| 360 dp, 1,3 kat yazı, 50 karakterlik ad, 254 karakterlik e-posta | Taşma yok | Test, adım 6 |

### 3.5 YAPMA listesi

1. Butonu rol adına göre gösterme veya gizleme (M6). `RoleName` sadece etiket, açıklama ve istek değeridir.
2. 422 mesajını değiştirme, kısaltma, kodundan anlam çıkarma.
3. "Son Admin" veya "geçmişi var" denetimini mobilde yapma.
4. Silinemeyen kullanıcı için "Pasifleştir" önerme (FR-USR-07).
5. Şifreyi loglama, SnackBar'da gösterme, formda saklama; üretilmiş şifre önerme.
6. Yazma isteğini kendiliğinden yineleme.
7. Arama kutusunun ikinci kopyasını yazma.
8. Testlere veya raporlara gerçek e-posta yazma: `example.com` adresleri kullanılır.

## 4. Adımlar

1. **[AJAN] Model ve repository**: modeller, `IUserRepository` ve impl, sahte repository. Testler: `test/models/admin_user_test.dart` (NFR-API-03 bilinmeyen rol), `test/repositories/user_repository_impl_test.dart` (FR-USR-01…05, 07: yol, metot, parametre, gövde; seçilmeyen rol gönderilmez).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Provider'lar**: liste, süzgeç, detay, işlemler. Testler `test/providers/user_providers_test.dart`: FR-USR-03…05, 07 (liste yenileme, yerinde değişme, süzgece uymayan satır, 404, ağ hatası, liste kapalıyken).
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Kullanıcılar listesi**: `SearchField` taşınır, ekran, satır, route, menü. Testler `test/screens/users/users_screen_test.dart`: FR-USR-01, 08, FR-MOB-09, 14, NFR-MOB-02.
   Kontrol: `flutter test test/screens/users test/screens/markets test/screens/menu` → hepsi geçer
4. **[AJAN] Kullanıcı detayı**: butonlar, diyaloglar, kendi hesabı. Testler `user_detail_screen_test.dart`: FR-USR-02, 04…08, FR-MOB-06, 13.
   Kontrol: `flutter test test/screens/users` → hepsi geçer
5. **[AJAN] Kullanıcı ekle**: Testler `user_form_screen_test.dart`: FR-USR-03, 08.
   Kontrol: `flutter test test/screens/users` → hepsi geçer
6. **[AJAN] Ölçü ve doküman eşitliği**: üç sayfa ve rol diyaloğu `layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema. `docs/05` bölüm 5'e `SearchField` yazılır. Görüntülere açık ve koyu temada bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
7. **[İNSAN] Emülatör denemesi**, canlı backend'le, Admin hesabıyla. Deneme için kendi açtığın hesap kullanılır, başkasının hesabı değiştirilmez.
   1. Ana sayfada ve Menü'de "Kullanıcılar" var. Yatırımcı, İzleyici ve Piyasa Yöneticisi'nde yok.
   2. Adının bir parçasıyla ara, rol süzgecini değiştir, sonuç olmayan bir şey yaz: "Aramana uyan kullanıcı yok".
   3. "Kullanıcı ekle" ile İzleyici rolünde bir deneme hesabı aç: listede en üstte. Aynı e-postayla yeniden dene: mesaj alanın altında.
   4. Deneme hesabıyla ikinci cihazda veya web'de gir. Admin'den rolünü Yatırımcı yap: deneme hesabı öne alınınca menüsü değişir.
   5. Deneme hesabını pasifleştir: o hesap sıradaki istekte çıkar, yeniden giremez. Aktifleştir: girer.
   6. Deneme hesabını sil: satır kalkar.
   7. Emri olan bir hesabı silmeyi dene: backend'in mesajı görünür, satır durur.
   8. Kendi hesabının detayında üç buton yok.
8. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–6 | `flutter analyze` | `No issues found!` |
| K2 | 1–6 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–6 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3–5 | Aşağıda | `16` |
| K5 | 3 | Aşağıda | Boş: arama kutusunun tek kopyası var |
| K6 | 4 | Aşağıda | Boş: backend mesajları kodda yazılı değil |
| K7 | 1–6 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–6 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–6 | P03'teki K11 komutu | Boş |
| K10 | 7 | [İNSAN] adım 7 | Sekiz madde görüldü |

```bash
# K4
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K5
grep -rn "_SearchBar" lib
# K6
grep -rnE "aktif Admin|silinemez|hesabınızda" lib
# K8
for n in FR-USR-0{1,2,3,4,5,6,7,8} FR-MOB-{06,09,13,14} NFR-API-03 NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-08'in mobil testi, yetkisiz butonun ve sayfanın görünmediğini ve backend'in 403 ile 422'sinin gösterildiğini FR-USR-06 ve FR-USR-08 testleriyle gösterir; kural backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P11_rapor.md`. Ek olarak:

- Adım 7'nin her maddesi için görülen sonuç. Ad, e-posta ve şifre yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `RadioGroup`, değer döndüren diyalog.
- `docs/10`'a FR-USR-01…08 satırları. Web tarafı: borsalig-web `docs/prompts/10-duyuru-yonetim-rapor.md` (P-10.2 kullanıcı yönetimi · P-10.5 ve P-10.6 testler).
- `docs/PLAN.md` Faz 6'nın "Kullanıcı yönetimi" kutusu, README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. Mesajlar ve sıralama backend kaynağından alındı. Arama kutusu ikinci kez gerektiği için Piyasalar'dan ortak widget'a taşınıyor.
