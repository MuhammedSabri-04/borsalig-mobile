# P09B – Bildirim silme

| Alan | Değer |
|---|---|
| ID | P09B |
| Modül | notification |
| Bağımlılık | P09, web B21 (canlıda, `0d3e96e`) |
| Girdi dokümanları | docs/modules/notification.md, docs/05-ui-ux-guidelines.md bölüm 5 ve 12, docs/07-coding-standards.md bölüm 5.7 ve 5.9, docs/09-api-specification.md bölüm 5.11 |
| Hedef | Kullanıcı bir bildirimini veya okunmuşların hepsini siler, liste ve rozet doğru kalır |

## 1. Amaç ve kapsam

Ekran: 12 Bildirimler. İstek P09'un denemesinde kullanıcıdan geldi (`docs/PLAN.md` B21). Karşılanan gereksinimler: FR-NTF-07, 08 · FR-NTF-04 (silmeden sonra sayı) · FR-MOB-14 (silmeden sonra sayfalar) · INV-07 · NFR-MOB-01, 02, 06.

**Bu prompt'ta yoktur:** silineni geri getirme (API'de yok) · çoklu seçim · diğer listelerde kaydırarak silme.

**Öncekinden gelir (P04–P09):** `INotificationRepository`, `NotificationRepositoryImpl`, `NotificationActions` (`_refreshCount`, `markAllRead`), `NotificationsNotifier`, `NotificationsScreen` (`_UnreadBar`, `_isMarkingAll`, `firstOfDayIds`), `NotificationRow`, `PagedNotifier`, `PagedListView`, `RowMenu`, `showConfirmDialog`, `messageProvider`, `ApiException.writeMessage` ve `handledBySession`; kaydırma örneği `watchlists_screen.dart` içindeki `_ItemRow`; testte `FakeNotificationRepository`, `notification(...)`, `pumpSession`.
**Sonrakine kalır:** `PagedNotifier.removeItem` (P11 kullanıcı silme, P13 varlık ve duyuru silme).

Adlar 31 Ara'da koddan alındı.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/notification.md`: bölüm 4 (metinler), 5 ("Silme"), 6, 8, 10.
2. `docs/07`: bölüm 5.9. `PagedNotifier`'ın yeni hâli oradadır, aynen kullanılır.
3. `docs/09`: bölüm 5.11.
4. `docs/05`: bölüm 5 (`RowMenu`, `showConfirmDialog`), 12.
5. `docs/prompts/raporlar/P09_rapor.md`: sapmalar. P08 raporu sapma 3 ve 5: `RowMenu`'nün ve kaydırılan satırın davranışı.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket ve yeni route yoktur, `pubspec.yaml` ve `android/` değişmez.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Repository | `delete(int id)` ve `deleteRead()`, ikisi de `Future<void>`. `data` null'dır, modele çevrilmez |
| Eylemler | `NotificationActions.delete(AppNotification)` ve `deleteRead()`. İkisi de hatayı ekrana fırlatır, sonuç ne olursa olsun sayıyı `_refreshCount` ile okur |
| Tek silmede liste | Yeniden okunmaz. 200'de ve 404'te satır, `notificationsProvider` bellekteyse `removeItem` ile çıkarılır. Diğer hatalarda liste değişmez |
| Tek silmede sayı | Beklenmeden okunur (`unawaited`), mesaj hemen görünür |
| Toplu silmede liste | Başarıda `reload()`, sayıyla birlikte beklenir. `markAllRead` ile aynı akış |
| Satır silme kilidi | Ekranda `_deleting` id kümesi. Kümedeki satırın menüsü kapalıdır, ikinci istek gitmez |
| Kaydırma | `Dismissible`, `endToStart`. `confirmDismiss` isteği bekler ve hep `false` döner, satırı liste kaldırır. Zemin `error` / `onError` |
| Satır menüsü | `RowMenu`, satırın sağında. Satırın `MergeSemantics`'inin **dışında** durur: içinde olsaydı ekran okuyucu ayrı bir buton bulamazdı |
| Üst satır | `Wrap`: 360 dp'de ve 1,3 kat yazıda iki buton yan yana sığmaz, alt satıra iner |
| Toplu işlem kilidi | `_isMarkingAll` yerine ortak `_isBusy`: "Tümünü okundu yap" ve "Okunmuşları sil" birbirini de kilitler |
| Onay | Sadece toplu silmede. Diyalog açıkken ekran kapanırsa istek gitmez (`mounted`) |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/repositories/notification_repository.dart` ve `impl/` | değişir | `delete`, `deleteRead` |
| `lib/providers/paged_notifier.dart` | değişir | 07 bölüm 5.9: `removeItem`, silinen id'lerin elenmesi |
| `lib/providers/notification_providers.dart` | değişir | `NotificationActions.delete`, `deleteRead` |
| `lib/screens/notifications/notification_row.dart` | değişir | Kaydırma, `RowMenu`, `isDeleting`, `onDelete` |
| `lib/screens/notifications/notifications_screen.dart` | değişir | Üst satır, onay, kilitler, mesajlar |
| `test/support/fake_notification_repository.dart` | değişir | `deletedIds`, `deleteReadCount`; silme listeyi gerçekten değiştirir |
| `test/providers/paged_notifier_test.dart` | yeni | `removeItem` |
| `test/repositories/notification_repository_impl_test.dart`, `test/providers/notification_providers_test.dart`, `test/screens/notifications/notifications_screen_test.dart`, `test/screens/layout_test.dart` | değişir | Adım 1–5'teki testler |

Değişen dosyanın ilk satırına `, P09B – …` eklenir.

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| 45 bildirimden biri, 20'si yüklüyken silinir | Sona kadar kaydırınca kalan 44'ün hepsi vardır | Test, adım 2 |
| Sonraki sayfa beklenirken satır silinir | Eski cevap atılır, sayfa yeniden istenir | Test, adım 2 |
| Aşağı çekme sürerken satır silinir | Geç gelen cevap satırı geri getirmez | Test, adım 2 |
| Yüklü 20 satırın hepsi silinir, sonrası var | Sonrakiler gelir, "Bildirimin yok" görünmez | Test, adım 2 |
| Sonraki sayfa boş gelir (başka cihazda silinmiş) | Liste biter, hata görünmez | Test, adım 2 |
| Aynı satırda iki kez silme | Tek istek | Test, adım 3 |
| Okunmamış satır silinir | Okundu isteği gitmez, sayfa açılmaz, rozet yenilenir | Test, adım 3 |
| Başka cihazda silinmiş (404) | Backend mesajı, satır kalkar | Test, adım 3 · [İNSAN] 6.6 |
| 500 veya cevap yok | Mesaj, satır yerine döner, istek tekrarlanmaz | Test, adım 3 · [İNSAN] 6.5 |
| Silme sürerken ekran kapanır | Hata oluşmaz, sonuç mesajı görünür | Test, adım 3 |
| Günün ilk satırı silinir | Gün başlığı kalan ilk satırın üstünde; günde satır kalmadıysa başlık da kalkar | Test, adım 3 |
| Son bildirim silinir | "Bildirimin yok", üst satır çizilmez | Test, adım 3 |
| Hepsi okunmamış | "Okunmuşları sil" yok | Test, adım 4 |
| Hepsi okunmuş | "Hepsini okudun", sadece "Okunmuşları sil" | Test, adım 4 |
| Onayda "Vazgeç" | İstek gitmez | Test, adım 4 |
| "Tümünü okundu yap" sürüyor | "Okunmuşları sil" kapalı | Test, adım 4 |
| 360 dp, 1,3 kat yazı, uzun başlık, iki buton | Taşma yok, dokunma alanları en az 48 dp | Test, adım 5 |

### 3.5 YAPMA listesi

1. "Geri al" gösterme: silinen bildirim geri getirilemez.
2. Satırı cevap gelmeden listeden kaldırma.
3. Okunmamış sayısını elle azaltma.
4. Sayfa numarasını satır sayısından hesaplama (07 bölüm 5.9).
5. "Okunmuşları sil"i yüklü id'leri tek tek silerek yapma, tek istek `DELETE /notifications/read`'dir.
6. Cevap gelmeyen silmeyi kendiliğinden tekrarlama.
7. Silme butonunu yetki koduna bağlama: herkes kendi bildirimini siler.
8. 401 ve 403 mesajını ekranda yeniden gösterme (`handledBySession`).
9. `PagedListView`'i değiştirme.

## 4. Adımlar

1. **[AJAN] Repository**: `delete`, `deleteRead` ve sahte repository. Testler: FR-NTF-07 ve 08 için metot, yol ve gövdesiz istek.
   Kontrol: `flutter test test/repositories` → hepsi geçer
2. **[AJAN] Sayfalı liste ve eylemler**: `removeItem` 07'den aynen; `NotificationActions.delete`, `deleteRead`. Testler: `test/providers/paged_notifier_test.dart` (FR-MOB-14: 3.4'ün ilk beş satırı), `notification_providers_test.dart` (FR-NTF-07: 200, 404 ve 500'de liste ve sayı, sayfa kapanmış; FR-NTF-08: başarı ve hata).
   Kontrol: `flutter test test/providers test/widgets/paged_list_view_test.dart` → hepsi geçer
3. **[AJAN] Satırı silme**: kaydırma, menü, kilit, mesajlar. Testler `notifications_screen_test.dart`: 3.4'ün "adım 3" satırları, FR-NTF-07 ile. Menü ekran okuyucuda ayrı bir buton olarak bulunur.
   Kontrol: `flutter test test/screens/notifications` → hepsi geçer
4. **[AJAN] Okunmuşları silme**: üst satır, onay, ortak kilit. Testler aynı dosyada: 3.4'ün "adım 4" satırları, FR-NTF-08 ile. P09'un FR-NTF-03 testleri değişmeden geçmelidir.
   Kontrol: `flutter test test/screens/notifications` → hepsi geçer
5. **[AJAN] Ölçü ve doküman eşitliği**: `layout_test.dart`'taki "Bildirimler, uzun metin" iki butonu da gösterir; "Hepsini okudun" hâli eklenir. Üç ölçü, 1,3 kat yazı, iki tema. Görüntülere açık ve koyu temada, dikey ve yatayda, satır yarı kaydırılmışken de bakılır. 07 bölüm 5.9 koddaki `PagedNotifier` ile aynı olmalıdır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
6. **[İNSAN] Telefonda deneme**, canlı backend'le, birkaç bildirimi olan Yatırımcı hesabıyla. Web'in silmesi canlıda hesapla ilk kez burada denenir.
   1. Okunmamış bir bildirimi sola kaydır: "Bildirim silindi", satır kalkar, "N okunmamış" bir azalır, başka sayfa açılmaz.
   2. Başka bir satırda "⋮" → "Sil": aynı sonuç.
   3. En az bir okunmuş ve bir okunmamış varken "Okunmuşları sil" → "Vazgeç": hiçbir şey değişmez.
   4. Yeniden "Okunmuşları sil" → onayla: sadece okunmamışlar kalır, zildeki sayı değişmez.
   5. Uçak modunu aç, bir satırı kaydır: "Sunucudan cevap gelmedi. İşlem yapılmış olabilir.", satır yerine döner. Uçak modunu kapat.
   6. Telefonda liste açıkken aynı hesapla web arayüzünde bir bildirimi sil, sonra telefonda aynı satırı sil: "Bildirim bulunamadı", satır kalkar.
   7. Kalanların hepsini sil: "Bildirimin yok", üst satır ve rozet yok.
7. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–5 | `flutter analyze` | `No issues found!` |
| K2 | 1–5 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda (P09 sonunda 806) |
| K3 | 1–5 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 1 | Aşağıda | `2` |
| K5 | 2, 5 | Aşağıda | `aynı` |
| K6 | 3, 4 | Aşağıda | Boş: "Geri al" ve elle azaltma yok |
| K7 | 1–5 | P05'teki K5 ve K6, P09'daki K5 komutları | Boş |
| K8 | 1–5 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–5 | P03'teki K11 komutu | Boş |
| K10 | 6 | [İNSAN] adım 6 | Yedi madde görüldü |

```bash
# K4
grep -c "_api.delete" lib/repositories/impl/notification_repository_impl.dart
# K5
python -I -X utf8 -c '
k = open("lib/providers/paged_notifier.dart", encoding="utf-8").read().strip()
print("aynı" if k in open("docs/07-coding-standards.md", encoding="utf-8").read() else "FARKLI")'
# K6
grep -rnE "Geri al|unread(Count)? *- *1|count *- *1" lib/screens/notifications lib/providers/notification_providers.dart
# K8
for n in FR-NTF-0{3,4,7,8} FR-MOB-14 NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
grep -qE "'FR-NTF-07 " test/providers/notification_providers_test.dart && grep -qE "'FR-NTF-08 " test/screens/notifications/notifications_screen_test.dart && echo "silme testleri var"
```

INV-07'nin mobil testi yoktur: mobil sadece kendi listesindeki id'yi siler, kontrol backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P09B_rapor.md`. Ek olarak:

- Adım 6'nın her maddesi için görülen sonuç. Hesap bilgisi yazılmaz.
- İlk kez geçen kavram iki cümleyle: `Wrap`.
- `docs/10`'a FR-NTF-07 ve 08 satırları; FR-NTF-04, FR-MOB-14 ve NFR-MOB satırlarına P09B. Web tarafı: borsalig-web `docs/prompts/09-izleme-alarm-bildirim.md` (P-9.7), `NotificationServiceImpl#delete` ve `#deleteRead`; testler `NotificationServiceImplTest` (sadece FR-NTF-07), `NotificationControllerTest`, `WatchlistAlertAuthorizationTest`, `SecurityConfigTest`.
- `docs/PLAN.md` Faz 5'teki "Bildirim silme" kutuları, `modules/notification.md`'nin parça tablosu, README indeksi.

## Sürüm notları

- v1 (31 Ara 2026): ilk yazım. Adresler canlı şemadan, mesajlar ve hata kodları web kaynağından doğrulandı. `removeItem` geçici bir kopyada denendi: sayfa numarası aynı kalsaydı her silmeden sonra bir bildirim atlanırdı; yenileme sürerken yapılan silme de aynı açığı veriyordu, ikisi 07'deki kalıpta kapalıdır.
