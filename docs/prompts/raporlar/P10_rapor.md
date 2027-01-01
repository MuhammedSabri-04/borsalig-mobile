# P10 raporu

Tarih: 1 Oca 2027 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `356409c`, kod `05dbf55`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller ve repository'ler | geçti | |
| 2 Provider'lar | geçti | Sapma 1, 2 |
| 3 Route, menü ve test altyapısı | geçti | Boş backend `test/support/empty_api.dart`'ta |
| 4 Ana sayfa | geçti | Sapma 3, 4 |
| 5 Profil ve şifre | geçti | Çıkış Profil'e taşındı |
| 6 Duyurular ve ayarlar | geçti | |
| 7 Giriş geçişi | geçti | Sapma 5, 6 |
| 8 Ölçü testleri | geçti | Ekranlara sahte veriyle açık ve koyu temada, 390×844'te ve 360×640'ta 1,3 kat yazıyla bakıldı. Sapma 7 |
| 9 [İNSAN] Deneme | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 10 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 10.9s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+995: All tests passed!` (P09B sonunda 847, yeni 148). 78 dosya, 75 saniye | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "RouteMeta.anyOf:"` | `13` | `13` | ✅ |
| K5 | `leagueDetailProvider` ana sayfada | Boş | Boş | ✅ |
| K6 | `kDebugMode` geçen dosyalar | `settings_providers.dart`, `settings_screen.dart` | Aynı iki dosya | ✅ |
| K7 | `welcomeProvider.notifier).start` | `auth_providers.dart`'ta tek satır | `lib/providers/auth_providers.dart:117` | ✅ |
| K8 | Hazır göstergeler, zaman dönüştürme | Boş | Boş | ✅ |
| K9 | Gereksinim numaraları | Hepsi "var" | 23 numaranın hepsi "var" | ✅ |
| K10 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K11 | [İNSAN] adım 9 | On madde görüldü | Kullanıcı: "hepsi çalıştı" | ✅ |

Ek kontrol: 32 kritik satır, projenin geçici kopyalarında tek tek bozuldu ve testlerin yakalayıp yakalamadığına bakıldı. İlk turda 26'sı yakalandı. Kaçanların beşi için test eklendi veya genişletildi, yeniden denenince beşi de yakalandı. Altıncısı `_open`'da karşılamanın `SignedIn`'den önce başlatılmasıdır: sıra değişince de ekranda fark olmuyor, çünkü Login o karede hâlâ çizili. Prompt'un istediği sıra korundu.

## Adım 9'da görülenler

Kullanıcı 1 Oca 2027'de denedi ve on maddenin tamamı için "hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Giriş geçişi lig satırına iner, uygulama yeniden açılınca oynamaz | ✅ |
| 2 Sıra, toplam ve kâr/zarar web ile aynı; kendi satırı Lig detayı'nı açar | ✅ |
| 3 Beş bağlantı doğru sayfayı açar | ✅ |
| 4 Uçak modunda çekince veri kalır ve ince şerit çıkar; bağlantı gelince şerit kalkar | ✅ |
| 5 Ad değişir; şifre önce yanlış, sonra doğru eski şifreyle; yeni şifreyle giriş | ✅ |
| 6 "Koyu" ve "3 saniye" uygulama kapanınca kalır | ✅ |
| 7 İzleyici'nin bölümleri | ✅ |
| 8 Geliştirici modunda İzleyici "Al" deyince 403 mesajı; kapanınca "Al" kaybolur | ✅ |
| 9 Piyasa Yöneticisi ve Admin: bugünkü işlem ve hacim | ✅ |
| 10 Animasyonlar kapalıyken geçiş oynamaz | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 25 dosya): 3 model, 4 provider dosyası, 2 repository ve impl'leri, ana sayfanın 9 parçası, 5 ekran (Duyurular, Duyuru detayı, Profil, Şifre değiştir, Ayarlar), 2 widget (`announcement_row`, `welcome_transition`)
- Değişen (`lib/`, 20 dosya): `app`, `app_config`, `app_router`, `routes`, `validators`, `market`, `auth_providers`, `periodic_refresh`, `watchlist_providers`, `auth_repository` ve impl'i, `login_screen`, `dashboard_screen`, `menu_items` ve altı ortak widget
- Oluşan (`test/`, 13 dosya): 10 test dosyası, `empty_api` ve iki sahte repository
- Değişen (`test/`, 19 dosya): aşağıdaki eski testler, kapsamı büyüyen testler ve sahte sınıflar
- Doküman: 05 bölüm 5, 06 bölüm 2'deki diyagram, 07 bölüm 5.8, 10, `modules/dashboard.md`, `modules/user-management.md`, `modules/watchlist-alerts.md`
- `pubspec.yaml` ve `android/` değişmedi

## Değişen eski testler

Ana sayfa artık her girişli testte açılıyor ve kendi isteklerini atıyor. Hiçbir testin beklediği sonuç gevşetilmedi.

| Dosya | Ne değişti | Neden |
|---|---|---|
| `order_screen_test` | Kendi sahte HTTP'sini `api:` ile veriyor | Aynı provider iki kez değiştirilemez |
| `menu_items_test` | Menüde iki öğe daha bekleniyor | Profil ve Ayarlar eklendi |
| `watchlists_screen_test`, `add_to_watchlist_screen_test` | Listelerin 60 saniyede bir okunması bekleniyor | `watchlistsProvider` periyodik oldu |
| `markets_screen_test`, `instrument_detail_screen_test` | Alt menüdeki "Piyasalar" ayrıca seçiliyor | Ana sayfada aynı adlı bölüm var |
| `leagues_screen_test` | Ligler açılmadan önceki istek sayılmıyor | O istek ana sayfanındır |
| `session_flow_test`, `trading_flow_test` | Çıkış Menü → Profil'den yapılıyor | Çıkış butonu taşındı |
| `layout_test` | Çıkış penceresi ve uzun ad Profil'de ölçülüyor | Aynı |

## Prompt'tan sapmalar ve sebepleri

1. **P05'ten kalan bir hata düzeltildi.** Periyodik okuma sürerken veri `invalidate` edilirse, geç gelen eski cevap yeni verinin üstüne yazılıyordu. İzleme listeleri bu prompt'la periyodik olunca, yeni eklenen varlık ekrandan bir süre kaybolabilirdi. `PeriodicRefresh` artık böyle cevabı atıyor. 07 bölüm 5.8 ve kod birlikte değişti.
2. 06'daki şifre değiştirme diyagramı `ProfileNotifier` diyordu. Prompt'un kararı `AuthNotifier`'dır, diyagram düzeltildi.
3. **Lig bölümleri okunana kadar tek yerde bekler.** Kaç lig olduğu bilinmeden hangi bölümlerin çıkacağı belli değildir; 4. sırada "Liglerin" başlıklı tek iskelet durur. Okuma hatası da orada görünür.
4. `dashboard.md`'nin söylemediği üç durum eklendi: kişisel portföyü olmayanda bölüm çizilmez; raporu ve portföyü birlikte gören rolde sayıların üstünde "Bugün" yazar; kapanmayan piyasanın saati "Gün boyu"dur.
5. Geçişin `GlobalKey`'leri `static` değil, `welcomeAnchorsProvider`'dan geliyor. Böylece testler birbirinin widget'ını okumaz.
6. Örtü inişin son 0,2 saniyesinde soluklaşarak kalkar. Portföy bölümü, verisi okunmadan iniş yeri sayılmaz; yoksa örtü iskelet satırın üstüne inerdi.
7. **Dar ekranda kelime bölünüyordu.** 360 dp'de, büyük yazıyla ve üç haneli sırada ana sayfadaki "Sen" iki satıra ayrılıyordu. `SplitRow`'a `minWidth` eklendi, orada tutarlar alta iner. Ekran görüntüsünde bulundu, testi yazıldı.
8. Ortak parçalara küçük seçenekler eklendi: `RankRow.large` ve `onTap`, `ProfitLossText.withWord`, `LinkRow.icon`, `AppTopBar.height`. Listesi 05 bölüm 5'tedir.

## Düzeltme istekleri ve elle yapılan düzeltmeler

Yok.

## Kavramlar

- **`GlobalKey` ile yer okuma:** Bir widget'a verilen ve uygulamada tek olan anahtardır; anahtardan widget'ın ekrandaki yeri ve ölçüsü okunur. Geçiş, Login'deki çubuğun ve ana sayfadaki satırın yerini böyle öğrenir.
- **`MaterialApp.builder`:** Router'ın çizdiği sayfayı alıp onu saran bir widget döndürür. Örtü burada durduğu için altındaki sayfa Login'den ana sayfaya geçerken örtü kesilmez.
- **`AnimationController`:** Verilen sürede 0'dan 1'e giden bir sayaçtır, her karede ekranı yeniden çizdirir. Kaplama, yazı ve iniş aynı sayacın farklı aralıklarıdır (`Interval`).

## Açık sorular ve sorunlar

- Yönetim kısayolları bu aşamada hiçbir rolde görünmez; sayfaları P11–P14'te gelir. Düzenleri örnek öğelerle test edildi.
- Yeni backend isteği çıkmadı.
