# P06 raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `ad6c8c7` (kod), `e540b7d` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller ve repository'ler | geçti | |
| 2 Provider'lar | geçti | P05'in yenileme kalıbında bir hata çıktı, sapma 1 |
| 3 Route'lar, sekme, menü | geçti | |
| 4 Varlık detayı | geçti | |
| 5 Emir formu ve sonucu | geçti | |
| 6 Emirlerim | geçti | |
| 7 Portföy | geçti | |
| 8 Uçtan uca ve ölçü | geçti | Sahte veriyle çizilen görüntülere açık ve koyu temada, dikeyde ve yatayda, 360 dp genişlikte 1,3 kat yazıyla ayrıca bakıldı. Üç kusur bulundu, sapma 7–9 |
| 9 [İNSAN] Emülatör denemesi | geçti | Kullanıcı canlı sunucuyla denedi, aşağıdaki tablo |
| 10 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 428 test geçti, başarısız 0 (P05 sonunda 281, yeni 147). Dört parça hâlinde aynı anda çalıştırıldı: 187 + 164 + 39 + 38 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep` çarpma ve bölme | Tek satır: `order_screen.dart` | İki satır. Biri beklenen yaklaşık tutar (`order_screen.dart`). Öbürü `paged_notifier.dart`'ta sayfa sayısı × sayfa boyutu: para hesabı değil, desen `requireValue` sözcüğüne takılıyor | ✅ (not ile) |
| K5 | `grep` lig durumu | Boş | Boş | ✅ |
| K6 | `grep -c` `RouteMeta.anyOf:` | `4` | `4` | ✅ |
| K7 | P05'teki K5 ve K6 | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | 41 numaranın hepsi "var" | ✅ |
| K9 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 9 | On madde görüldü | Kullanıcı: "hepsi çalıştı" | ✅ |

Ek kontrol: sekiz kritik satır, projenin geçici bir kopyasında tek tek bozuldu. Yedisini testler yakaladı: emirden sonra portföyün yenilenmemesi, pasif varlıkta buton, yenileme döngüsü, listeden düşen portföyün yerine başkasının geçmesi, kullanıcı değişince seçimin kalması, İzleyici'de portföy isteği, reddedilen iptalden sonra listenin yenilenmemesi. Sekizincisi (başarıdan sonra formu ayrıca kilitleyen satır) yakalanmadı. İncelenince satırın hiçbir etkisi olmadığı görüldü: cevap gelene kadar buton zaten kapalıdır, sonraki karede de form kalkar. Satır silindi, cevap ile yeni sayfa arasındaki dokunuşu deneyen satır teste eklendi.

## Adım 9'da görülenler

Kullanıcı 31 Ara'da on maddeyi canlı sunucuyla denedi ve "hepsi çalıştı" dedi. Maddeler için ayrı not vermedi. Hesap bilgisi yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Kişisel portföy ve nakit | ✅ |
| 2 CRYPTO'dan alım, "Portföye git" | ✅ |
| 3 "Tümünü sat" | ✅ |
| 4 Çok büyük adetle alım, ret nedeni | ✅ |
| 5 Kapalı piyasada alım, "Bloke" | ✅ |
| 6 Bekleyen emri iptal | ✅ |
| 7 Beş süzgeç ve "İşlemler" | ✅ |
| 8 Elindekinden fazla satım | ✅ |
| 9 Web arayüzünde aynı değerler | ✅ |
| 10 İzleyici: "Al", "Sat", "Portföy", "Emirlerim" yok | ✅ |

## Değişen ve oluşan dosyalar

- Değişen: `lib/core/router/` (`app_router`, `routes`), `lib/providers/periodic_refresh.dart`, `lib/screens/markets/instrument_detail_screen.dart`, `lib/screens/menu/` (`menu_items`, `menu_screen`), `lib/widgets/` (`app_shell`, `app_top_bar`, `empty_state`, `permission_gate`, `select_menu`), beş test dosyası
- Oluşan: `lib/` altında 25, `test/` altında 14 dosya. `screens/trading/` ve `screens/portfolio/` klasörleri ilk kez bu prompt'ta oluştu
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. **P05'in yenileme kalıbı düzeltildi** (`periodic_refresh.dart`, 07 bölüm 5.8). Bir provider, periyodik yenilenen başka bir provider'ı izleyince (`selectedPortfolioProvider` → `portfoliosProvider`) Riverpod dinlemeyi her yenilemede bir kare kesip geri açar. Eski kod bunu "ekran geri geldi" sayıp yeni istek atıyordu, o istek de aynı şeyi yapıyordu: istekler hiç durmuyordu. Artık 1 saniyeden kısa kesinti ekranın gizlenmesi sayılmaz. P05'in ekranları etkilenmiyordu, onlarda provider'ı izleyen provider yoktur.
2. Tabloda olmayan üç widget eklendi: `symbol_line.dart`, `split_row.dart`, `action_bar.dart`. Her biri en az iki ekranda aynıdır (README 3.3 kural 11).
3. `SelectMenu` genişletildi (satır sonu etiketi, çerçeve, bant rengi, kilit, hata). `PortfolioPicker` onun üstüne kuruldu, kopyası yazılmadı.
4. `EmptyState.message` isteğe bağlı oldu: "Bu durumda emir yok" görünümünün açıklaması yoktur.
5. Sonuç sayfasının bandında "Emir sonucu" yazar. Nakit veya adet henüz okunurken sayının yerinde "yükleniyor" yazar. İkisi trading.md'de yoktu, eklendi.
6. `test/support/fake_backend.dart` ve `test_portfolio_data.dart` eklendi: dört sahte repository'yi birlikte kuran kod dokuz test dosyasında ortaktır.
7. "geliştirici" etiketi Flutter'ın `Badge`'i yerine kendi çizimimizdir: `Badge` etiketi öğenin sağından dışarı yazıyor, "Al" butonunda ekranın kenarında kesiliyordu.
8. `AppTopBar`'ın bandı bir piksel aşağı taşar. Ekran ölçeği kesirli telefonlarda (2,625 ve 2,75) bant ile altındaki bant arasında ince bir çizgi görünüyordu, düzeltmeden sonra denenen beş ölçeğin hiçbirinde yok.
9. Portföy seçicinin açılır listesi, uzun lig adında ekrandan geniş çiziliyordu. Satır artık seçicinin genişliğindedir, uzun ad kısalır. `layout_test.dart`'ta ekran dışına düşen dokunuş artık testi düşürür, önce sadece uyarı yazıyordu.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **`ref.invalidate`:** Provider'ın elindeki değeri geçersiz sayar. Ekranda onu izleyen varsa hemen yeniden okunur, yoksa bir sonraki açılışta okunur. Emirden sonra portföy böyle yenilenir.
- **`TextEditingController`:** Metin alanının içindeki yazıyı ve imleci tutan nesne. "+", "−" ve "Tümünü sat" aynı nesneye yazar; fiyat yenilenip ekran yeniden çizilince yazılan adet bu yüzden silinmez.
- **`select`:** Bir provider'ın sadece bir alanını izler. Seçili portföy kullanıcının `id`'sini izler: yetkiler yenilenince seçim kalır, başka kullanıcı girince sıfırlanır.
- **`pushReplacement` ve `extra`:** `pushReplacement` açık sayfanın yerine yenisini koyar, geri tuşu forma dönmez. `extra` yeni sayfaya adres yerine nesne taşır; bellektedir, bu yüzden nesnesiz açılan sonuç sayfası Emirlerim'e yönlendirilir.
- **Kayıt tipi (record):** `({int portfolioId, OrderStatus? status})` gibi sınıfsız küçük değer. Java'daki `record` gibi alanları eşitse iki kayıt eşittir, bu yüzden `family` parametresi olabilir.

## Açık sorular ve sorunlar

- Yok. Yeni backend isteği çıkmadı.
