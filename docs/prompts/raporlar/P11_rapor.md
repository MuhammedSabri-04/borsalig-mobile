# P11 raporu

Tarih: 1 Oca 2027 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `414467d`, kod `39fadd3`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Model ve repository | geçti | |
| 2 Provider'lar | geçti | Sapma 1, 2 |
| 3 Kullanıcılar listesi | geçti | `SearchField` taşındı, Piyasalar'ın testleri değişmeden geçti |
| 4 Kullanıcı detayı | geçti | Sapma 3, 4, 5 |
| 5 Kullanıcı ekle | geçti | Sapma 4 |
| 6 Ölçü ve doküman eşitliği | geçti | Ekranlara sahte veriyle açık ve koyu temada, bir de 360 dp'de 1,3 kat yazıyla bakıldı |
| 7 [İNSAN] Deneme | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 8 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 4.1s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+1091: All tests passed!` (P10 sonunda 995, yeni 96). 84 dosya, 89 saniye | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep -c "RouteMeta.anyOf:"` | `16` | `16` | ✅ |
| K5 | `_SearchBar` | Boş | Boş | ✅ |
| K6 | Backend mesajının kopyası | Boş | Boş | ✅ |
| K7 | Hazır göstergeler, zaman dönüştürme | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 15 numaranın hepsi "var" | ✅ |
| K9 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 7 | Sekiz madde görüldü | Kullanıcı: "hepsi çalıştı" | ✅ |

Tam testin ilk çalıştırmasında bir eski test kaldı (`+1090 -1`, `settings_screen_test`). Nedeni aşağıda, "Değişen eski testler"de. Düzeltildikten sonra bütün testler yeniden çalıştırıldı, K2 o sonuçtur.

Ek kontrol: 7 kritik satır tek tek bozuldu, testler yedisini de yakaladı: eskiyen okumanın yinelenmesi, 404'te satırın listeden kalkması, silinen kullanıcıda `ErrorView`, silme sürerken başka sayfanın kapanmaması, diğer butonların kilidi, çift dokunma, hatada formun başa kayması. Dosyalar sonra aynen geri kondu.

## Adım 7'de görülenler

Kullanıcı 1 Oca 2027'de denedi ve sekiz maddenin tamamı için "hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Ad, e-posta ve şifre yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 "Kullanıcılar" ana sayfada ve Menü'de sadece Admin'de var | ✅ |
| 2 Ad parçasıyla arama, rol süzgeci, boş sonuç | ✅ |
| 3 İzleyici deneme hesabı listede en üstte; aynı e-postada mesaj alanın altında | ✅ |
| 4 Rolü Yatırımcı yapılınca deneme hesabının menüsü değişir | ✅ |
| 5 Pasifleşen hesap çıkar ve giremez; aktifleşince girer | ✅ |
| 6 Silinen hesabın satırı kalkar | ✅ |
| 7 Emri olan hesap silinmez, backend'in mesajı görünür | ✅ |
| 8 Kendi hesabının detayında üç buton yok | ✅ |

## Değişen ve oluşan dosyalar

- Oluşan (`lib/`, 13 dosya): 3 model (`admin_user`, `user_create_request`, `user_filter`), repository ve impl'i, `user_providers`, `screens/users/` altında 6 dosya, `widgets/search_field`
- Değişen (`lib/`, 7 dosya): `routes`, `app_router`, `menu_items`, `role_name` (açıklama ve sıra), `markets_screen`, `info_row`, `submit_button`
- Oluşan (`test/`, 7 dosya): 6 test dosyası ve `fake_user_repository`
- Değişen (`test/`, 5 dosya): `fake_backend` ve aşağıdaki dört test
- Doküman: 05 bölüm 5 ve 8, 10, `modules/user-management.md`
- `pubspec.yaml` ve `android/` değişmedi

## Değişen eski testler

Hiçbir testin beklediği sonuç gevşetilmedi.

| Dosya | Ne değişti | Neden |
|---|---|---|
| `menu_items_test` | Bir yeni test: "Kullanıcılar" sadece Admin'in menüsünde | Menü öğesi eklendi |
| `dashboard_screen_test` | Yönetim bölümü gerçek menü öğesiyle deneniyor; "öğe yokken bölüm yok" testi öğesiz bir menü veriyor | İlk yönetim kısayolu geldi |
| `settings_screen_test` | "geliştirici" işareti alarm simgesinde ve her yönetim kısayolunda bekleniyor | Aynı |
| `layout_test` | Üç sayfa, rol diyaloğu, pasifleştirme onayı ve klavye açık hâller eklendi | Adım 6 |

## Prompt'tan sapmalar ve sebepleri

Hepsi modül dokümanına ve 05'e işlendi.

1. **Geç gelen okuma yinelenir.** Liste veya detay okunurken rol değişirse, yoldaki eski cevap yeni rolün üstüne yazılırdı. `_ReadAfterChange` böyle cevabı atıp yeniden ister.
2. Değişen kullanıcı listede yoksa da liste baştan okunur. Prompt sadece süzgece uymayan satırı söylüyordu.
3. **Silinmiş kullanıcının eski bilgisi ekranda kalmaz.** Yeniden okuma 404 alırsa detayda `ErrorView` görünür. Ağ hatasında ise son bilgiler kalır, üstte "Kullanıcı güncellenemiyor" şeridi çıkar.
4. Dokümanda olmayan metinler eklendi: bekleme metinleri ("Rol değiştiriliyor", "Pasifleştiriliyor" …) ve rol diyaloğunun başlığı. Formda hata varsa sayfa başa kayar.
5. Ortak parçalara küçük seçenekler eklendi: `SubmitButton.outlined` ve kilitli hâli, `InfoRow.tone`. Detayın üç butonu ve "Durum" satırı bunları kullanır.
6. `RoleName`'in sırası değişti (Yatırımcı, İzleyici, Piyasa Yöneticisi, Admin). Seçenekler formda, diyalogda ve süzgeçte modül dokümanındaki açıklama sırasıyla görünür.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı, prompt'ta olmayan davranışların kendisine sorulmadan eklenmesini istemedi (sapma 1, 3, 6). Farklar şimdilik kaldı, prompt v1 olarak duruyor. Bundan sonra böyle bir durumda önce kullanıcıya sorulur.

## Kavramlar

- **`RadioGroup`:** Birbirini dışlayan seçenekleri saran widget'tır; seçili değeri ve değişince ne olacağını tek yerde tutar. İçindeki her `RadioListTile` sadece kendi değerini bilir.
- **Değer döndüren diyalog:** `showDialog` bir `Future` döndürür, diyalog `Navigator.pop(context, rol)` ile kapanınca o `Future` seçilen rolle tamamlanır. "Vazgeç" değersiz kapatır, ekran `null` görünce istek atmaz.

## Açık sorular ve sorunlar

- Yeni backend isteği çıkmadı.
