# P05 raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `ad6c8c7` (kod), `e540b7d` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller ve biçimler | geçti | |
| 2 Repository'ler | geçti | |
| 3 Yenileme ve sayfalama kalıbı | geçti | 07 bölüm 5.8 ve 5.9'daki kod aynen kullanıldı |
| 4 Ortak widget'lar | geçti | |
| 5 Route ve sekme | geçti | |
| 6 Piyasalar ekranı | geçti | Burada durulup görüntüler kullanıcıya gösterildi |
| 7 Varlık detayı | geçti | |
| 8 Ölçü testleri | geçti | Sahte veriyle çizilen görüntülere açık ve koyu temada, dikeyde ve yatayda, 360 dp genişlikte 1,3 kat yazıyla ayrıca bakıldı |
| 9 [İNSAN] Emülatör denemesi | geçti | Kullanıcı canlı sunucuyla denedi, aşağıdaki tablo |
| 10 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 281 test geçti, başarısız 0 (P04 sonunda 180). Üç parça hâlinde aynı anda çalıştırıldı: 52 + 64 + 165 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep` `Timer` | Dört dosya | `periodic_refresh.dart`, `markets_screen.dart`, `rank_bars_header.dart`, `wake_up_hint.dart` | ✅ |
| K5 | `grep` Flutter göstergeleri | Boş | Boş | ✅ |
| K6 | `grep` `toLocal`, `toUtc`, `DateTime.now` | Boş | Boş | ✅ |
| K7 | `grep` `toStringAsFixed`, `fl_chart` | `formatters.dart`; `price_chart.dart` | Aynı | ✅ |
| K8 | `grep` çalışmayan butonlar | Boş | Boş | ✅ |
| K9 | Gereksinim numaraları | Hepsi "var" | 15 numaranın hepsi "var" | ✅ |
| K10 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K11 | [İNSAN] adım 9 | Sekiz madde görüldü | Kullanıcı: "Hepsi çalıştı" | ✅ |

Ek kontrol: varlık detayında üç satır geçici olarak bozuldu. 404'te eski fiyatın kalması ve grafiğin yatay ekseninin kayıt sırasına çevrilmesi testlerde yakalandı. Detaya geçerken klavyenin kapanması önce yakalanmadı: aynı testteki kaydırma klavyeyi zaten kapatıyordu. Ayrı test yazıldı, sonra yakalandı. Satırlar geri alındı.

## Adım 9'da görülenler

Kullanıcı 31 Ara'da sekiz maddeyi emülatörde canlı sunucuyla denedi ve "Hepsi çalıştı" dedi. Maddeler için ayrı not vermedi.

| Madde | Sonuç |
|---|---|
| 1 Piyasalar sekmesi, 14 varlık | ✅ |
| 2 Arama, süzgeçler, "Filtreleri temizle" | ✅ |
| 3 CRYPTO'da fiyatın okla değişmesi | ✅ |
| 4 Varlık detayı, üç aralık, grafiğe dokunma | ✅ |
| 5 Uçak modu ve şerit | ✅ |
| 6 Arkaya alıp açma | ✅ |
| 7 Aşağı çekme, geri tuşu | ✅ |
| 8 Yatay ve koyu tema | ✅ |

## Değişen ve oluşan dosyalar

- Değişen: `lib/core/router/` (`app_router`, `routes`), `lib/widgets/` (`app_shell`, `app_top_bar`), `test/screens/layout_test.dart`, `test/support/pump_session.dart`, `test/widgets/app_shell_test.dart`
- Oluşan: `lib/` altında 29, `test/` altında 12 dosya. `screens/markets/` klasörü ilk kez bu prompt'ta oluştu
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. `AppTopBar`'a `bottom` alanı eklendi (3.3'te yoktu): arama kutusu üst bantın içinde durur.
2. `lib/widgets/equal_columns.dart` eklendi: piyasa süzgeci ve `AppTabs` aynı işi yapar, sütunlar sığarsa eşit genişler, sığmazsa yana kayar. Kopyası yazılmadı (README 3.3 kural 11).
3. `InstrumentRow`'da `trailing` alanı yok. İlk kullanan ekran izleme listesidir, P08'de eklenir.
4. Piyasa süzgecinde Flutter'ın hazır kontrast denetimi kullanılmadı: ince yazıda 4,02 ölçtü, gerçek renklerin oranı 16,63. Oran testte doğrudan hesaplanıyor (P04'teki 4. sapmayla aynı sebep).
5. Varlık detayına geçerken klavye kapatılır. Prompt'ta yazmıyordu; kapatılmasaydı geri dönünce klavye kendiliğinden açılıyordu.
6. `test/support/test_market_data.dart` eklendi: örnek piyasa, varlık ve fiyat kayıtları yedi test dosyasında ortaktır.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **`AsyncValue`:** Bir isteğin üç hâlini tek değerde tutar: yükleniyor, hata, veri. Ekran `when` ile üçünü de çizmek zorundadır; yenileme hata alınca eski veri de içinde durur.
- **`AsyncNotifier`:** İlk verisini `build` içinde sunucudan okuyan `Notifier`. `build` bitene kadar durum "yükleniyor"dur, hata fırlatırsa durum "hata" olur.
- **`family`:** Parametre alan provider. `instrumentProvider(1)` ile `instrumentProvider(8)` iki ayrı nesnedir, her varlığın verisi ayrı tutulur.
- **`autoDispose`:** Dinleyen ekran kalmayınca provider silinir. Detaydan çıkınca o varlığın verisi ve yenilemesi biter.
- **Mixin:** Bir sınıfa kalıtım olmadan eklenen hazır metotlar, Java'daki `default` metotlu arayüz gibi, ama alan da tutabilir. `PeriodicRefresh` her listeye ve detaya aynı yenilemeyi ekler.
- **Sliver:** Kaydırılan alanın bir parçası. Süzgeç, liste ve alttaki "Tekrar dene" aynı kaydırmanın sliver'larıdır; satırlar ekrana gelince çizilir.

## Açık sorular ve sorunlar

- Yok. P06'nın "Öncekinden gelir" satırındaki adlar koddakiyle karşılaştırıldı, hepsi aynı.
