# P12 raporu

Tarih: 1 Oca 2027 · Prompt sürümü: v2 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `38f288d`, kod `b1c341a`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Model ve repository | geçti | |
| 2 Provider | geçti | |
| 3 Roller ekranı | geçti | `AppTabs` ve `SubmitButton`'ın eski testleri değişmeden geçti |
| 4 Ölçü ve doküman eşitliği | geçti | Ekrana sahte veriyle açık ve koyu temada, 360 dp'de 1,3 kat yazıyla ve yatay telefonda bakıldı |
| 5 [İNSAN] Deneme | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 6 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 9.4s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+1139: All tests passed!` (P11 sonunda 1091, yeni 48). 88 dosya, 94 saniye | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "RouteMeta.anyOf:"` | `17` | `17` | ✅ |
| K5 | Metin olarak yazılmış yetki kodu | Boş | Boş | ✅ |
| K6 | Açıklama ve mesajın kopyası | Boş | Boş | ✅ |
| K7 | Hazır göstergeler, zaman dönüştürme | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 12 numaranın hepsi "var" | ✅ |
| K9 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 5 | Yedi madde görüldü, yetkiler ilk hâlinde | Kullanıcı: "Hepsi çalıştı" | ✅ |

Ek kontrol: 8 kritik satır tek tek bozuldu. Testler yedisini yakaladı: kendi rolünde yenileme, sayfa kapanınca `ref.mounted`, bilinmeyen kodun gönderilmesi, kaydederken geri, çift dokunma, kaydederken sekme, kilitli satır. Sekizincisi (kaydedince kutuların cevaba göre çizilmesi) kaçtı, kod doğruydu ama testi yoktu. Test eklendi, o da yakalanıyor. Dosyalar aynen geri kondu, K2 bundan sonra çalıştırıldı.

## Adım 5'te görülenler

Kullanıcı 1 Oca 2027'de denedi ve yedi maddenin tamamı için "Hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Yetkilerin ilk hâline döndüğü 7. maddedir, o da bu cevabın içindedir. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Sayılar 15, 10, 8, 1. Admin'de `ROLE_MANAGE` kilitli | ✅ |
| 2 "Emir verme" kaldırılınca geri tuşunda uyarı; "Kaydet"ten sonra mesaj ve sayı 7 | ✅ |
| 3 Yatırımcı'nın açık emir formu reddedilir, "Al" ve "Sat" kaybolur | ✅ |
| 4 Yetki geri verilince "Al" geri gelir | ✅ |
| 5 Admin'de "Raporları görüntüleme" kaldırılınca "Bugün" kalkar, geri verilir | ✅ |
| 6 Yatırımcı'nın Menü'sünde "Roller ve yetkiler" yok | ✅ |
| 7 Sayılar yeniden 15, 10, 8, 1: yetkiler ilk hâlinde | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 9 dosya): 4 model (`role`, `permission_info`, `permission_group`, `role_settings`), repository ve impl'i, `role_providers`, `screens/roles/` altında 2 dosya
- Değişen (`lib/`, 5 dosya): `routes`, `app_router`, `menu_items`, `app_tabs` (`counts`, `semanticLabels`), `submit_button` (sadece açıklama satırı, null `onPressed` P11'de gelmişti)
- Oluşan (`test/`, 5 dosya): 4 test dosyası ve `fake_role_repository`
- Değişen (`test/`, 4 dosya): `fake_backend` ve aşağıdaki üç test
- Doküman: 05 bölüm 5, 10, `modules/role-management.md`
- `pubspec.yaml` ve `android/` değişmedi

## Değişen eski testler

Hiçbir testin beklediği sonuç gevşetilmedi.

| Dosya | Ne değişti | Neden |
|---|---|---|
| `menu_items_test` | Bir yeni test: "Roller ve yetkiler" sadece `ROLE_MANAGE` ile, "Kullanıcılar"dan sonra | Menü öğesi eklendi |
| `dashboard_screen_test` | Örnek menüdeki elle yazılmış "Roller ve yetkiler" kaldırıldı | Gerçeği geldi, kısayol iki kez çiziliyordu |
| `layout_test` | Admin ve İzleyici sekmesi, sayılı sekmelerin kontrastı, en uzun açıklamada kutunun yeri | Adım 4 |

## Prompt'tan sapmalar ve sebepleri

Sapma yok. Kodlamadan önce iki nokta kullanıcıya soruldu ve cevabına göre önce prompt ve modül dokümanı düzeltildi (v2):

1. "Kaydediliyor" iken geri basılınca uyarı çıkmaz.
2. `PermissionInfo`'da `id` yoktur, backend göndermiyor.

Prompt'un rengini yazmadığı "Değişiklikleri sil" butonu kırmızıdır: 05 bölüm 1'in 3. kuralı geri alınamayan silme için bunu ister.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **`PopScope`:** Sayfanın geri tuşuyla kapanıp kapanamayacağını `canPop` ile söyler; telefonun tuşu ve üst banttaki ok aynı yoldan geçer. `canPop` false iken sayfa kapanmaz, `onPopInvokedWithResult` çağrılır ve uyarı orada sorulur.
- **`ExpansionTile`:** Dokununca altındaki satırları açıp kapatan başlıktır, açık olup olmadığını kendisi tutar. `initiallyExpanded` sadece ilk çizimde okunur; bu yüzden rol değişince yeni bir `key` verilir ve grup baştan kurulur.
- **`Set` karşılaştırma:** Dart'ta iki `Set` aynı elemanları taşısa da `==` ile eşit çıkmaz, çünkü aynı nesne olup olmadıklarına bakılır. İçeriği `setEquals` karşılaştırır; "Kaydet" bununla açılıp kapanır.

## Açık sorular ve sorunlar

- Yeni backend isteği çıkmadı.
- Cevabı gelmeyen kayıt aslında yapılmış olabilir. Ekran eski listeyi göstermeye devam eder, gerçek durum sayfa yeniden açılınca görünür. Aynı listeyi yeniden kaydetmek zararsızdır.
- Admin kendi rolünü kaydettiği anda `/users/me` zaten okunuyorsa (P04'ün kuralı: aynı anda tek okuma) ikinci istek atılmaz ve menü eski kalabilir. Uygulama öne gelince veya ilk 403'te düzelir. Çok dar bir an olduğu için P04'ün kuralına dokunulmadı.
