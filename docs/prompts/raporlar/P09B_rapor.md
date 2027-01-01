# P09B raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `b1d4365`, kod `b6e9e5e`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Repository | geçti | |
| 2 Sayfalı liste ve eylemler | geçti | Sapma 1, 2, 3 |
| 3 Satırı silme | geçti | Sapma 4, 5 |
| 4 Okunmuşları silme | geçti | Sapma 6. P09'un FR-NTF-03 testleri değişmeden geçti |
| 5 Ölçü ve doküman eşitliği | geçti | Ekranlara sahte veriyle açık ve koyu temada, dikeyde ve yatayda, satır yarı kaydırılmışken bakıldı. Üst satırın hizası ve boşluğu iki kez düzeltildi. Sapma 7 |
| 6 [İNSAN] Deneme | geçti | Kullanıcı canlı sunucuyla denedi, aşağıdaki tablo |
| 7 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 847 test geçti, başarısız 0 (P09 sonunda 806, yeni 41). 68 dosya, dört grup hâlinde aynı anda çalıştırıldı: 270 + 228 + 156 + 193 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "_api.delete"` | `2` | `2` | ✅ |
| K5 | 07 bölüm 5.9 ile `paged_notifier.dart` | `aynı` | `aynı` | ✅ |
| K6 | "Geri al" ve elle azaltma | Boş | Boş | ✅ |
| K7 | P05'teki K5 ve K6, P09'daki K5 | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 7 numaranın hepsi "var", "silme testleri var" | ✅ |
| K9 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 6 | Yedi madde görüldü | Kullanıcı: "Hepsi çalıştı" | ✅ |

INV-07'nin mobil testi yok: mobil sadece kendi listesindeki id'yi siler, kontrol backend'dedir.

Ek kontrol: 27 kritik satır, projenin geçici kopyalarında tek tek bozuldu ve testlerin yakalayıp yakalamadığına bakıldı. İlk turda 25'i yakalandı. Kaçan ikisi: biri gereksiz bir koşuldu, koddan çıkarıldı; öbüründe test butonun kapalı göründüğüne bakmıyordu, eklendi. İkisinin yeni hâli ve yakınındaki iki satır yeniden denendi, dördü de yakalandı.

## Adım 6'da görülenler

Kullanıcı 1 Oca 2027'de canlı sunucuyla denedi ve yedi maddenin tamamı için "Hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz. Web'in silme adresleri canlıda hesapla ilk kez burada denendi.

| Madde | Sonuç |
|---|---|
| 1 Sola kaydırınca silme, sayı bir azalır, sayfa açılmaz | ✅ |
| 2 "⋮" menüsünden silme | ✅ |
| 3 "Okunmuşları sil" → "Vazgeç" | ✅ |
| 4 "Okunmuşları sil" → onay, okunmamışlar kalır | ✅ |
| 5 Uçak modunda mesaj, satır yerine döner | ✅ |
| 6 Webde silinmiş bildirim: "Bildirim bulunamadı", satır kalkar | ✅ |
| 7 Hepsi silinince "Bildirimin yok", rozet yok | ✅ |

## Değişen ve oluşan dosyalar

- Değişen (`lib/`, 6 dosya): `notification_repository` ve impl'i, `paged_notifier`, `notification_providers`, `notification_row`, `notifications_screen`
- Oluşan: `test/providers/paged_notifier_test.dart`
- Değişen (`test/`, 6 dosya): sahte bildirim repository'si, bildirim repository, provider ve ekran testleri, `layout_test`, `instrument_providers_test`
- Doküman: 07 bölüm 5.9, `modules/notification.md` bölüm 4
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. **P05'ten kalan bir hata düzeltildi.** Listenin sonunda sonraki sayfa beklenirken veya hata almışken liste baştan okunursa "Yükleniyor" satırı takılı kalıyordu: o satır sayfayı bir kez ister, isteğin cevabı ise atılıyordu. "Tümünü okundu yap" ve "Okunmuşları sil" sabit üst satırdan listeyi tam o anda baştan okutabilir. `PagedNotifier.reload` artık o sayfayı yeniden istiyor. Önce testle gösterildi, sonra 07 bölüm 5.9 ve kod birlikte düzeltildi (YAPMA 9 gereği `PagedListView` değişmedi).
2. **`instrument_providers_test.dart` da değişti.** Bir P05 testi, bekleyen sayfanın hiç istenmemesini bekliyordu; sapma 1'deki hata buydu. Test artık sayfanın yeniden istendiğine ve eski cevabın listeye girmediğine bakıyor.
3. "Tümünü okundu yap" ile "Okunmuşları sil"in akışı aynı olduğu için `NotificationActions._sendForAll`'da birleşti. Ekranda da mesaj gösterme `_send`'de tektir.
4. Satırın içeriği `_Content` adlı ayrı bir widget oldu: kaydırma, zemin ve menü eklenince iç içe geçme okunmaz hâle geliyordu.
5. Satırın zemini `ColoredBox` değil `Material`. Dokunma rengi `Material`'ın üstüne çizilir, düz bir zemin onu örterdi.
6. **"Hepsini okudun" iki koşula bakıyor:** sayı 0 ve yüklü satırların hepsi okunmuş. Sayı hiç okunamadıysa 0 sayılır (P09), listede okunmamış varken bu yazı yanlış olurdu; o zaman yazı çizilmez.
7. "Hepsini okudun"un kontrastı ayrıca hesaplanıyor: hazır denetim ince harfin kenarını yazı rengi sanıp 3,45 ölçüyor. Sekme yazılarında da böyledir. `layout_test`'e istenenden fazla iki durum eklendi: silinmekte olan satır ve onay penceresi.

## Düzeltme istekleri ve elle yapılan düzeltmeler

Yok.

## Kavramlar

- **`Wrap`:** Çocuklarını yan yana dizer, sığmayanı alt satıra indirir; `Row` ise sığmayınca taşar. Burada dar telefonda butonlar bu sayede ikinci satıra geçer.

## Açık sorular ve sorunlar

- **Takip ettiklerim (17):** Kaydırılan satırın zemini orada `ColoredBox`, bu yüzden satıra basınca dokunma rengi görünmez (sapma 5). İşlev etkilenmez. Bu prompt'un dosyası olmadığı için değiştirilmedi.
