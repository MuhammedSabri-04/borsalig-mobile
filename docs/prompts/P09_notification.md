# P09 – Bildirimler ve okunmamış rozeti

| Alan | Değer |
|---|---|
| ID | P09 |
| Modül | notification |
| Bağımlılık | P06, P07, P08 (bildirimin açtığı ekranlar) |
| Girdi dokümanları | docs/modules/notification.md, docs/05-ui-ux-guidelines.md bölüm 4, 7, 8, 12, docs/06-authentication-authorization.md bölüm 6, docs/07-coding-standards.md bölüm 5.8 ve 5.9, docs/09-api-specification.md bölüm 5.11 |
| Hedef | Kullanıcı alarmının, liginin ve bekleyen emrinin sonucunu bildirimlerde görür; zil her ekranda okunmamış sayısını gösterir |

## 1. Amaç ve kapsam

Ekran: 12 Bildirimler. Girişli ekranların üst bandına zil ve rozet. Karşılanan gereksinimler: FR-NTF-01…06 · FR-ALR-03 (bildirim tarafı) · FR-MOB-07, 11, 14 · INV-07 · NFR-API-08 · NFR-MOB-01, 02, 06.

**Bu prompt'ta yoktur:** push bildirim (kapsam dışı) · bildirimden doğrudan o emre veya lige gitme (API id göndermez) · ana sayfanın tam hâli (P10).

**Öncekinden gelir (P04–P08):** `AppTopBar`, `PeriodicRefresh`, `PagedNotifier` (satırı yerinde değiştirme örneği `OrdersNotifier._replace`), `PagedListView`, `EmptyState`, `Formatters.shortDateTime`, `appActiveProvider`, `permissionsProvider`, `Permissions.matches`, `messageProvider`, `orderActionsProvider` (kalıp), `ordersProvider`, `Routes.orders`, `AppColors`; P07'den `Formatters.date`, `Routes.leagues`, `leaguesProvider`; P08'den `Routes.alerts`, `alertsProvider`, `top_bar_shortcuts.dart`; testte `pumpSession`, `pumpApp`, `FakeBackend`, `FakeAuthRepository`.
**Sonrakine kalır:** `NotificationBell` ve `AppTopBar(showBell:)` (P10 ve sonrasındaki bütün ekranlar) · `FakeNotificationRepository`.

P07 ve P08 çalıştırılınca onlardan gelen adlar koddakiyle karşılaştırılır, farklıysa bu dosya düzeltilir. Diğer adlar 31 Ara'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/notification.md`: tamamı. Metinler, kurallar ve hata yerleri oradan alınır.
2. `docs/05`: bölüm 4 (rozet ölçüsü), 7, 8 (ekran 12), 12 (`tooltip`).
3. `docs/06`: bölüm 6 ("Bildirimler").
4. `docs/07`: bölüm 5.8 (periyodik yenileme), 5.9 (sayfalı liste), 7, 9.
5. `docs/09`: bölüm 5.11.
6. `docs/prompts/raporlar/P07_rapor.md` ve `P08_rapor.md`: sapmalar ve gerçek adlar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Okunmamış sayısı 30 saniyede bir istenir (`refreshSecondsProvider`'a bağlı değildir).

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Sayı | `unreadCountProvider`: `AsyncNotifierProvider.autoDispose<UnreadCountNotifier, int>`, `PeriodicRefresh` ile. Zil görünmeyince duran, dönünce süren davranış mixin'den gelir |
| İlk okuma hatası | `build` içindeki ilk okuma `ApiException` alırsa 0 döner. Mixin ilk değeri olmayan veriyi yenilemez; yoksa zilde "Tekrar dene" olmadığı için rozet hiç gelmezdi |
| Zilin yeri | `AppTopBar`'ın içinde, `actions`'tan sonra. Yeni parametre `showBell` (varsayılan `true`). `AppTopBar` `StatelessWidget` kalır, zil ayrı `ConsumerWidget`'tır |
| `showBell: false` | Yedi yer: `register_screen`, `order_screen`, `join_league_screen`, `league_form_screen`, `add_to_watchlist_screen`, `alert_form_screen`, `notifications_screen` |
| Kayıt ekranı | Zil orada çizilirse girişsiz istek 401 alır. Bu yüzden ayrıca test edilir |
| Rozet | Flutter'ın `Badge` widget'ı, etiketi elle verilir. Renk `accent` / `onAccent`, ölçü 05 bölüm 4 |
| Okundu işlemleri | `notificationActionsProvider` → `markRead(AppNotification)`, `markAllRead()`. Sayfa kapanmış olabilir: satır `ref.exists(notificationsProvider)` ise değiştirilir, sayı `ref.exists(unreadCountProvider)` ise `refresh()` ile okunur |
| `markRead` hatası | `ApiException` yakalanır ve yutulur. "Tümünü okundu yap" hatası ekrana fırlatılır |
| Tür → simge, hedef | Tek dosya: `notification_target.dart`. Hedef: yol, gereken kod, `push` veya `go`, geçersiz sayılacak provider |
| Geçiş | 18 ve 7 `push` (geri tuşu bildirimlere döner), 9 `go` (sekme). Yetki `Permissions.matches` ile, geliştirici modundan bağımsız |
| Gün başlığı | Yüklü satırların `createdAt` yıl, ay, gününden hesaplanır: bir öncekinden farklı günse başlık çizilir. `PagedListView` değişmez, ekran günün ilk satırlarının id kümesini verir |
| Testlerde zil | `pumpSession` ve `pumpApp` yeni bir `notifications` parametresi alır, verilmezse boş `FakeNotificationRepository` kullanır. `FakeBackend.overrides`'a **eklenmez**: Riverpod aynı provider iki kez override edilirse hata verir |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/app_notification.dart` | yeni | `AppNotification`, `NotificationType` |
| `lib/repositories/notification_repository.dart` ve `impl/` | yeni | `INotificationRepository`: `getNotifications`, `getUnreadCount`, `markRead`, `markAllRead` |
| `lib/providers/notification_providers.dart` | yeni | `notificationRepositoryProvider`, `unreadCountProvider`, `notificationsProvider`, `notificationActionsProvider` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | `/notifications`, çerçevenin dışında, yetki kodu yok |
| `lib/widgets/notification_bell.dart` | yeni | Zil ve rozet |
| `lib/widgets/app_top_bar.dart` | değişir | `showBell` |
| 3.2'de sayılan yedi ekran | değişir (12 yeni) | `showBell: false` |
| `lib/screens/notifications/` | yeni | `notifications_screen`, `notification_row`, `notification_target` |
| `test/support/fake_notification_repository.dart` | yeni | Sayı, liste, istek kaydı, `error`, `gate` |
| `test/support/pump_session.dart`, `pump_app.dart` | değişir | `notifications` parametresi |
| `test/screens/layout_test.dart` | değişir | 12 ve rozetli üst bant |
| `test/…` | yeni | Adım 1–5'teki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Sayının ilk okuması hata alır | Rozet yok, 30 sn sonra gelir | Test, adım 2 |
| Sonraki okuma hata alır | Son sayı kalır, mesaj yok | Test, adım 2 |
| İki ekran üst üste, ikisinde de zil var | 30 saniyede tek istek | Test, adım 3 |
| Form sayfası açık veya uygulama arkada | İstek yok, dönünce bir istek | Test, adım 3 |
| Kayıt ol ve Giriş | Sayı istenmez | Test, adım 3 |
| A çıkar, B girer | A'nın rozeti hiçbir karede yok | Test, adım 3 |
| Bildirime iki kez basılır | Tek okundu isteği, tek sayfa | Test, adım 4 |
| Okundu isteği sürerken sayfa değişir | Hata oluşmaz, rozet yenilenir | Test, adım 4 |
| İzleyici'nin eski alarm bildirimi | Okundu olur, sayfa yerinde, yetki mesajı yok | Test, adım 4 |
| 18 altta açıkken alarm bildirimine basılır | Yeni açılan liste günceldir | Test, adım 4 |
| Aynı günün satırları iki sayfaya bölünür | Gün başlığı bir kez | Test, adım 4 |
| Bilinmeyen tür | Bilgi simgesi, dokununca sadece okundu | Test, adım 1 ve 4 |
| 360 dp, 1,3 kat yazı, "99+", iki kısayol, uzun başlık | Taşma yok | Test, adım 5 |

### 3.5 YAPMA listesi

1. Push bildirim, yerel bildirim veya arka plan görevi ekleme.
2. Başlığı veya metni mobilde kurma, kısaltma ya da "sen" diline çevirme.
3. "Bugün", "Dün", "5 dk önce" yazma (M27).
4. Okunmamış sayısını yüklü satırlardan hesaplama veya elle azaltma.
5. Bildirim listesine periyodik yenileme ekleme.
6. Bildirim metninden sembol veya lig adı ayıklayıp o kayda gitmeye çalışma.
7. Sayı okunamayınca SnackBar gösterme: 30 saniyede bir mesaj çıkardı.
8. 401 ve 403 mesajını ekranda yeniden gösterme (`handledBySession`).

## 4. Adımlar

1. **[AJAN] Model ve repository**: `AppNotification`, `INotificationRepository` ve impl, sahte repository. Testler: `test/models/app_notification_test.dart` (NFR-API-03 bilinmeyen tür, FR-NTF-05, 06 etiketler), `test/repositories/notification_repository_impl_test.dart` (FR-NTF-01…04 yol, metot, `count`).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Provider'lar**: sayı, liste, eylemler. Testler `test/providers/notification_providers_test.dart`: FR-MOB-11 (30 sn, öne gelince, ilk okuma hatası, sonraki hata), FR-NTF-02 (satır yerinde değişir, sayı yenilenir, sayfa kapanmış, hata yutulur), FR-NTF-03.
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Zil ve rozet**: `NotificationBell`, `showBell`, yedi ekran, test yardımcıları. Mevcut testler yeni parametreyle geçmelidir. Testler `test/widgets/notification_bell_test.dart`: FR-NTF-04 (0, 3, 99, 100 ve `tooltip`), FR-MOB-11 (form sayfası, üst üste ekranlar, girişsiz ekran), FR-MOB-07.
   Kontrol: `flutter test` → hepsi geçer (zil her ekranı etkiler)
4. **[AJAN] Bildirimler (12)**: route, ekran, satır, hedefler. Testler `test/screens/notifications/notifications_screen_test.dart`: notification.md bölüm 10'daki FR-NTF-01…03, 05, 06, FR-ALR-03, FR-MOB-14, NFR-API-08 ve NFR-MOB-02 satırları.
   Kontrol: `flutter test test/screens/notifications` → hepsi geçer
5. **[AJAN] Ölçü ve doküman eşitliği**: 12 ve en dolu üst bant (Piyasalar, "99+") `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema. `docs/05` bölüm 5'e `NotificationBell` ve `showBell` eklenir. Görüntülere açık ve koyu temada, dikey ve yatayda bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
6. **[İNSAN] Emülatör denemesi**, canlı backend'le, Yatırımcı hesabıyla.
   1. CRYPTO varlığında güncel fiyata çok yakın bir alarm kur. Tetiklenince en geç 30 saniyede zilde "1" görünür.
   2. Zile bas: "Fiyat alarmı: …" kalın ve noktalı. Dokun: 18 açılır, alarm "Tetiklendi". Geri dön: satır okunmuş, rozet kalkmış.
   3. Kapalı bir piyasada emir ver ve açılışı bekle (BIST hafta içi 10:00): "Emriniz gerçekleşti". Dokununca Emirlerim.
   4. P07'nin denemesinde biten lig için "Lig bitti". Dokununca Ligler.
   5. İki okunmamış varken "Tümünü okundu yap": noktalar ve rozet kalkar.
   6. Uygulamayı arka plana al, bu sırada bir alarm tetiklensin, geri dön: rozet hemen güncellenir.
   7. Emir formunda, "Lig oluştur"da ve "Alarm kur"da zil yok; varlık detayında var.
   8. Yeni kayıt olan hesapta: "Bildirimin yok".
7. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–5 | `flutter analyze` | `No issues found!` |
| K2 | 1–5 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–5 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3 | Aşağıda | 3.2'deki yedi dosya |
| K5 | 4 | Aşağıda | Boş (M27) |
| K6 | 4 | Aşağıda | `13`: bildirimlerin yetki kodu yok |
| K7 | 1–5 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–5 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–5 | P03'teki K11 komutu | Boş |
| K10 | 6 | [İNSAN] adım 6 | Sekiz madde görüldü |

```bash
# K4
grep -rl "showBell: false" lib/screens
# K5
grep -rnE "'(Bugün|Dün)'|önce'" lib/screens/notifications lib/widgets/notification_bell.dart
# K6
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K8
for n in FR-NTF-0{1,2,3,4,5,6} FR-ALR-03 FR-MOB-{07,11,14} NFR-API-0{3,8} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-07'nin mobil testi yoktur: mobil başkasının bildirim id'sini istemez, kontrol backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P09_rapor.md`. Ek olarak:

- Adım 6'nın her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: `Badge`, `ref.exists`, beklenmeyen `Future` (`unawaited`).
- `docs/10`'a NTF satırları, FR-MOB-11 ve FR-MOB-14, FR-ALR-03'ün P09 kısmı. "⏳ … P09" yazan hücreler dolar. Web tarafının prompt'u: borsalig-web `docs/prompts/09-izleme-alarm-bildirim.md` (P-9.2 okuma ve emir bildirimi · P-9.4 alarm) ve `08-ligler.md` (P-8.1 bildirim kaydı, P-8.5 bitiş).
- `docs/PLAN.md` Faz 5'in bildirim kutusu, "Şu an" satırı ve fazın "Bitti sayılır" koşulu, README indeksi.

## Sürüm notları

- v1 (31 Ara 2026): ilk yazım. Türler, başlıklar ve davranış backend kaynağından alındı. İki nokta koddan çıktı: `AppTopBar`'ı girişsiz Kayıt ol ekranı da kullanıyor, zil orada kapatılmalı; `PeriodicRefresh` ilk okuması hata alan veriyi yenilemiyor, rozet için bu durum ayrıca karara bağlandı.
