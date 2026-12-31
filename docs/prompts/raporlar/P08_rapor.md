# P08 raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `5835a7a` (kod), `3208fe1` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller ve repository'ler | geçti | |
| 2 Provider'lar ve mesaj eylemi | geçti | |
| 3 Route'lar, menü, kısayollar, varlık detayı | geçti | Sapma 1, 2 |
| 4 Takip ettiklerim (17) | geçti | Sapma 3–6. İlk denemede "Listeden çıkar" hiç çalışmıyordu, testler yakaladı (sapma 3) |
| 5 Takip listesine ekle | geçti | Sapma 7 |
| 6 Alarmlar (18) ve Alarm kur | geçti | Sapma 8 |
| 7 Ölçü ve doküman eşitliği | geçti | Sahte veriyle çizilen ekranlara açık ve koyu temada, dikeyde ve yatayda bakıldı. İki küçük kusur düzeltildi: "Listede var" sağ kenara fazla yakındı, seçilemeyen listenin adı soluk değildi. Bu iki düzeltmeden sonra ölçü testleri yeniden geçti, görüntü yeniden çizilmedi |
| 8 [İNSAN] Deneme | geçti | Kullanıcı canlı sunucuyla, telefonda denedi, aşağıdaki tablo |
| 9 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 742 test geçti, başarısız 0 (P07 sonunda 614, yeni 128). 62 dosya, dört grup hâlinde aynı anda çalıştırıldı: 233 + 194 + 156 + 159 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep` karşılaştırma ve sıralama | Boş | Boş | ✅ |
| K5 | `grep` "İzleme listesi" | Boş | Boş | ✅ |
| K6 | `grep -c` `RouteMeta.anyOf:` | `13` | `13` | ✅ |
| K7 | P05'teki K5 ve K6 | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 21 numaranın hepsi "var" | ✅ |
| K9 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 8 | Dokuz madde görüldü | Kullanıcı: "Hepsi çalıştı" | ✅ |

K2'nin ilk denemesi sonuç vermedi: testler `--shard-index` ile bölününce dört süreç aynı derleme önbelleğine yazmaya çalıştı, biri başlamadan takıldı (`PathExistsException`, `build/test_cache`). Testlerin kendisinde hata yoktu. Süreç durduruldu, testler klasöre göre bölünüp baştan çalıştırıldı.

Ek kontrol: 21 kritik satır, projenin geçici kopyalarında tek tek bozuldu ve testlerin yakalayıp yakalamadığına bakıldı.

- 19'u yakalandı: çift istek kilitleri, kaydırılan satırın cevapla kalkması, seçili liste kuralı, penceredeki kilit, listede olan varlığın seçilememesi, yazmadan sonra yenileme, eylemli mesajın kapanması, pasif varlıkta "Alarm kur"un olmaması, sayfa yetkisi ve benzerleri.
- Biri kaçtı: son listeyi silince ilk sekmenin ekrana gelmesi. Testi yazıldı, şimdi o da yakalanıyor.
- Biri bu ekranda davranışı değiştirmiyor (alarm formundaki `skipLoadingOnReload`). Ona bakarken eksik bir test bulundu ve yazıldı: fiyat yenilemesi hata alınca yazılan hedef kaybolmamalı.

## Adım 8'de görülenler

Kullanıcı 31 Ara'da canlı sunucuyla, telefonda denedi ve dokuz maddenin tamamı için "Hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Boş durum ve ilk liste | ✅ |
| 2 Varlık detayından ekleme | ✅ |
| 3 "Listede var" | ✅ |
| 4 Kaydırarak çıkarma, "Geri al", mesajın kapanması | ✅ |
| 5 Aynı ad hatası, yeniden adlandırma, silme | ✅ |
| 6 Fiyata yakın iki alarm, "Tetiklendi" | ✅ |
| 7 Kapalı piyasada iki not | ✅ |
| 8 Alarm silme, "Düzenle" yok | ✅ |
| 9 İzleyici | ✅ |

## Değişen ve oluşan dosyalar

- Değişen: `lib/app.dart`, `lib/core/` (`api_exception`, `app_router`, `routes`, `validators`), `lib/providers/app_providers.dart`, `lib/screens/` (`dashboard_screen`, `league_info_tab`, `leagues_screen`, `instrument_detail_screen`, `markets_screen`, `menu_items`, `holding_row`, `portfolio_screen`), `lib/widgets/` (`action_bar`, `app_tabs`, `instrument_row`, `permission_gate`, `symbol_line`), dokuz test ve yardımcı dosyası
- Oluşan: `lib/` altında 19, `test/` altında 10 dosya. `screens/watchlist/` ve `screens/alerts/` klasörleri ilk kez bu prompt'ta oluştu
- Doküman: 05 bölüm 5 ve 8, `modules/watchlist-alerts.md` bölüm 4
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. **Tabloda olmayan iki ortak widget eklendi.** `LinkRow` (başka sayfayı açan satır) Portföy ve Lig detayında iki kez yazılmıştı, varlık detayı üçüncüsü olacaktı. `RowMenu` ("⋮" menüsü) Portföy'de vardı, iki yeni ekranda da gerekiyordu. Eski kopyalar silindi, bu yüzden `holding_row`, `portfolio_screen` ve `league_info_tab` da değişti.
2. **`permission_gate.dart` değişti.** Geliştirici etiketi, üst banttaki 48 dp'lik simgeden genişti ve yandaki simgenin üstüne taşardı. Dar öğede etiket artık küçülüyor.
3. **`PopupMenuButton` null değeri "vazgeçildi" sayar.** Tek seçenekli "Listeden çıkar" menüsüne değer olarak null verilmişti, seçince hiçbir şey olmuyordu. `RowMenu` artık değer değil, yapılacak işi alıyor.
4. **`AppTabs`'a `equalWidth` eklendi.** Eşit genişlikte, 50 karakterlik tek bir liste adı bütün sekmeleri genişletirdi. Takip ettiklerim'de her sekme kendi adı kadar geniştir ve seçilen sekme ekrana gelir.
5. **Kaydırılan satır, liste yeniden okunana kadar çekili kalıyor** ve altında "Çıkarılıyor" yazıyor. Yoksa satır bir an yerine döner, sonra kaybolurdu.
6. **Alçak ekranda** (yatay telefon) alt butonlar listenin üstünde ve onunla kayıyor. Ligler'deki ölçü `ActionBar.isPinned`'e taşındı, `leagues_screen` bu yüzden değişti.
7. **"Liste oluşturuldu" mesajı ekleme formunda gösterilmiyor.** Mesaj birkaç saniye "… listesine ekle" butonunun üstünü kapatıyordu, testte dokunma butona ulaşmadı. Mesajı pencere değil, Takip ettiklerim ekranı gösteriyor.
8. Yazma isteğine cevap gelmediğinde görünen metin `ApiException.writeMessage`'a yazıldı, yedi yerde aynı metin gerekiyordu. Lig formunun metni farklıdır ("Liglerim'e bak"), ona dokunulmadı.
9. `SymbolLine`'a `color` eklendi: tetiklenen alarmın satırı soluk çizilir. Saydamlık kullanılmadı, küçük yazının kontrastı 4,5'in altına inerdi.
10. Menülü satırda sembol sütunu en fazla 100 dp (menüsüzde 140). 20 karakterlik sembol, 1,3 kat yazıda 360 dp'lik ekrana sığmıyordu. Piyasalar'ın görünüşü değişmedi.
11. Hazır kontrast denetimi ince yazının yumuşatılmış kenarını yine yazı rengi sandı (P05 ve P07'deki gibi). Sekmelerin ve menü öğelerinin kontrastı renklerden ayrıca hesaplanıyor, sayfaların diğer yazıları hazır denetimde kaldı.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **`Dismissible`:** Çocuğunu parmakla yana kaydırtan ve altındaki zemini gösteren widget. `confirmDismiss` kaydırma bitince çağrılır; burada isteği gönderir ve hep `false` döner, satırı kaldıran yeniden okunan listedir.
- **`SnackBarAction`:** Alttaki kısa mesajın içindeki buton ("Geri al"). Basınca verilen iş çalışır ve mesaj kapanır; ekran kapanmış olsa da çalışması için iş, ekranın değil provider'ın nesnelerini kullanır.
- **`RadioGroup`:** Tek seçimli bir grubun seçili değerini tutar. İçindeki `RadioListTile`'lar sadece kendi değerini bilir, seçili olup olmadığını gruptan öğrenir.
- **Sonucu olan `showDialog`:** Pencere bir `Future` döndürür. `Navigator.pop(context, liste)` ile kapanınca `await` eden kod o listeyi alır; vazgeçilince null gelir.

## Açık sorular ve sorunlar

- Yok. Yeni backend isteği çıkmadı.
