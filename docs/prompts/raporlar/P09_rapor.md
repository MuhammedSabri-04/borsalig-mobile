# P09 raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `bbc8062`, kod `42533a4`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Model ve repository | geçti | |
| 2 Provider'lar | geçti | Sapma 1, 2, 3 |
| 3 Zil ve rozet | geçti | Sapma 4, 5, 6. Eski testlerin hepsi zille de geçti. İlk denemede "99+" ekranın sağından taşıyordu, test yakaladı (sapma 6) |
| 4 Bildirimler (12) | geçti | Sapma 7 |
| 5 Ölçü ve doküman eşitliği | geçti | Sahte veriyle çizilen ekranlara açık ve koyu temada, dikeyde ve yatayda bakıldı. Rozet zilin üst yarısını fazla kapatıyordu, yukarı alındı ve yeniden bakıldı |
| 6 [İNSAN] Deneme | geçti | Kullanıcı canlı sunucuyla denedi, aşağıdaki tablo |
| 7 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 806 test geçti, başarısız 0 (P08 sonunda 742, yeni 64). 67 dosya, dört grup hâlinde aynı anda çalıştırıldı: 252 + 219 + 156 + 179 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -rl "showBell: false"` | 3.2'deki yedi dosya | `alert_form`, `register`, `join_league`, `league_form`, `notifications`, `order`, `add_to_watchlist` ekranları | ✅ |
| K5 | `grep` "Bugün", "Dün", "önce" | Boş | Boş | ✅ |
| K6 | `grep -c` `RouteMeta.anyOf:` | `13` | `13` | ✅ |
| K7 | P05'teki K5 ve K6 | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 14 numaranın hepsi "var" | ✅ |
| K9 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 6 | Sekiz madde görüldü | Kullanıcı: "hepsi çalıştı" | ✅ |

INV-07'nin mobil testi yok: mobil başkasının bildirim id'sini istemez, kontrol backend'dedir.

Ek kontrol: 27 kritik satır, projenin geçici kopyalarında tek tek bozuldu ve testlerin yakalayıp yakalamadığına bakıldı. 27'si de yakalandı: yenileme aralığı, ilk okuma hatasında rozetsiz devam, eski sayının kalmaması, çift istek ve çift sayfa kilitleri, kapanmış listeye yazılmaması, "99+" sınırı, rozetin taşması, form sayfalarında zilin olmaması, yetkisi olmayan kullanıcıda sayfanın kalması, gün başlığı ve benzerleri.

## Adım 6'da görülenler

Kullanıcı 31 Ara'da canlı sunucuyla denedi ve sekiz maddenin tamamı için "hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Alarm tetiklenince zilde "1" | ✅ |
| 2 Bildirime dokunma, "Tetiklendi", dönünce okunmuş | ✅ |
| 3 "Emriniz gerçekleşti" → Emirlerim | ✅ |
| 4 "Lig bitti" → Ligler | ✅ |
| 5 "Tümünü okundu yap" | ✅ |
| 6 Öne gelince rozetin yenilenmesi | ✅ |
| 7 Form sayfalarında zil yok | ✅ |
| 8 Yeni hesapta "Bildirimin yok" | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 8 dosya): `app_notification`, `notification_repository` ve impl'i, `notification_providers`, `notification_bell`, `screens/notifications/` (`notifications_screen`, `notification_row`, `notification_target`)
- Değişen (`lib/`, 11 dosya): `app_router`, `routes`, `app_theme`, `app_top_bar`, `portfolio_screen` ve `showBell: false` alan altı ekran
- Test: 6 yeni dosya (biri sahte repository), `layout_test`, `pump_app` ve `pump_session` değişti
- Doküman: 05 bölüm 4 ve 5, `modules/notification.md`
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. **`ref.exists(...)` yerine `ref.read(provider.exists)`.** İlki Riverpod 3.5'te kullanımdan kalkmış, `flutter analyze` uyarı verirdi. Anlamı aynı.
2. **Okundu işleminden sonra sayı bazen iki kez okunuyor.** O sırada 30 saniyelik okuma sürüyorsa onun cevabı eski sayıdır ve rozette 30 saniye kalırdı. `UnreadCountNotifier.refreshAfterRead` süren okumanın bitmesini bekleyip yeniden okur.
3. `markRead` hata alınca da sayı okunuyor: cevap gelmese de istek işlenmiş olabilir. Emir bildirimi hem emirleri hem işlem geçmişini geçersiz sayar.
4. **`portfolio_screen.dart` da değişti.** Yatay telefonda Portföy'ün bandı `AppTopBar` değildir, zil oraya ayrıca kondu.
5. **`app_theme.dart` değişti.** Rozetin ölçüsü ve yazısı temada durur, çünkü widget'ta `fontSize` yazılmaz (07 bölüm 7).
6. **Rozetin yeri rakam sayısına göre değişiyor ve yazısı en fazla 1,3 kat büyüyor.** `Badge` sağa doğru büyür, "99+" 360 dp'lik ekranın kenarından taşıyordu.
7. Bildirimler ekranı "3 okunmamış" satırı için sayıyı kendisi de izliyor, bu yüzden sayı orada da 30 saniyede bir okunur. Yeni bildirim gelince sayı artar, liste ise aşağı çekilene kadar değişmez (liste periyodik değildir).
8. Bildirim satırının ve rozetin kontrastı ayrıca hesaplanıyor. Satır ekran okuyucuya tek cümle okunduğu için hazır denetim içindeki yazıları görmüyor.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı: "bildirim silme gibi bir şey yok, diğer sayfalar için de kontrol et". Kodda düzeltme yapılmadı, sonuç aşağıda.

## Kavramlar

- **`Badge`:** Bir widget'ın köşesine küçük bir etiket koyan hazır widget. `isLabelVisible: false` olunca etiket çizilmez, çocuğu (burada zil) yerinde kalır.
- **`provider.exists`** (prompt'ta `ref.exists`): Provider'ın o an bellekte olup olmadığını söyler, onu oluşturmaz. Kapalı bir listeyi sadece "yenile" demek için sunucudan okutmamaya yarar.
- **Beklenmeyen `Future` (`unawaited`):** `await` edilmeyen `Future` arkada sürer, kod sonucunu beklemeden devam eder; burada bildirimin sayfası böyle hemen açılır. `unawaited(...)` bunun unutma değil bilerek yapıldığını gösterir; hatası o işin içinde yakalanmalıdır.

## Açık sorular ve sorunlar

- **Bildirim silinemiyor.** Backend'de bildirim silme ucu yok (`NotificationControllerImpl`: liste, sayı, okundu, hepsini okundu). `PLAN.md`'ye B21 olarak yazıldı. Backend'e eklenirse mobil tarafı ayrı bir prompt'la yapılır.
- **Diğer sayfalar (P04–P09):** Backend'in bu modüllerdeki bütün yazma uçları ekranlarda var: emir iptali; lig düzenleme, silme, ayrılma ve üye çıkarma; takip listesi yeniden adlandırma, silme ve varlık çıkarma; alarm silme. Backend'in kuralı gereği olmayanlar: süren veya biten ligi silme (FR-LGE-21), alarm düzenleme (M25), emir ve işlem geçmişini silme.
- Profil, kullanıcı, varlık ve duyuru ekranlarının düzenleme ve silme uçları backend'de hazır, ekranları Faz 6'da yazılacak. Piyasa ve sektör düzenleme bilerek sadece web arayüzünde (M26).
