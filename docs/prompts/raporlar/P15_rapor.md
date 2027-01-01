# P15 raporu

Tarih: 2 Oca 2027 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `b50a837` (adım 1–3), kod ve rapor (commit'ten sonra)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Metin ve adlar | geçti | |
| 2 Tablet kararı | geçti | |
| 3 İzlenebilirlik | geçti | 24 ad, NFR-MOB-09 satırı, yanlış dosya ve prompt hücreleri. Betikler 10 bölüm 7'de |
| 4 [İNSAN] Doküman commit'i | geçti | `b50a837` |
| 5 `InstrumentRow` | geçti | Kısa sembollü satırdaki küçülme kullanıcı kararıyla kaldı, aşağıda |
| 6 Dört rolün menüsü | geçti | Beklenen liste 06 bölüm 6'daki tablodan okunur, test dosyasına kopyalanmadı |
| 7 Geçersiz oturum | geçti | |
| 8 Ana sayfada invariant'lar | geçti | |
| 9 800×1280 | geçti | 81 ekran, 1,0 ve 1,3 kat yazıyla |
| 10 Testlerin denenmesi | geçti | Yedi bozmanın yedisi yakalandı |
| 11 [İNSAN] Telefon ölçüleri | geçti | Kullanıcı denedi, aşağıdaki tablo |
| 12 Doğrulama | geçti | |

Yeni testler uygulamada hata bulmadı. Menü testi ilk yazıldığında yazıları widget ağacının sırasıyla okuyordu (`Scaffold`'da gövde başlıktan önce gelir) ve kaldı; ekrandaki yukarıdan aşağı sırayla okuyacak biçimde düzeltildi.

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 25.2s)` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 1400 test geçti, başarısız 0: `+1065`, `+168` ve `+167: All tests passed!` (P14 sonunda 1306, yeni 94). 99 dosya, üç parça hâlinde, aşağıda "sapmalar" | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `menu_screen_test.dart` | `+4: All tests passed!` | `+4: All tests passed!` | ✅ |
| K5 | Gereksinim numaraları | Hepsi "var" | 5 numaranın hepsi "var" | ✅ |
| K6 | 10'un betiği | `fark yok` | `fark yok (160 satır, 99 test dosyası)` | ✅ |
| K7 | Yetki, adres, ekran, menü | `fark yok (22, 62, 20, 33, 9)` | `fark yok (22 yetki, 62 adres, 20 ekran, 33 ekran dosyası, 9 menü öğesi)` | ✅ |
| K8 | Eski ifadeler | Üçü de boş | Üçü de boş | ✅ |
| K9 | 800×1280 ve üç ekran | `81`, `+81`, `+6` | `81`, `+81: All tests passed!`, `+6: All tests passed!` | ✅ |
| K10 | `lib/`'de değişen dosya | Sadece `instrument_row.dart` | `lib/widgets/instrument_row.dart` | ✅ |
| K11 | Gereksinim numarasız test adı | Boş | Boş | ✅ |
| K12 | Adım 10 | Yedi bozma yakalandı | 7 / 7, aşağıdaki tablo | ✅ |
| K13 | [İNSAN] adım 11 | Üç madde görüldü | Kullanıcı: "çalıştı" | ✅ |

## Adım 10: testlerin denenmesi

Her bozma projenin ayrı bir geçici kopyasında yapıldı, kopyalar silindi. Projenin dosyaları bozulmadı.

| Bozulan satır | Düşen test |
|---|---|
| `menu_items.dart`: "Fiyat alarmları" silindi | FR-MOB-09 Yatırımcı |
| `menu_items.dart`: Hesap'a fazladan "Yardım" eklendi | FR-MOB-09, dört rolün dördü |
| `auth_providers.dart`: `1007`'de backend mesajı yerine genel metin | FR-AUTH-11 pasifleştirilen hesap |
| `portfolio_section.dart`: eksi nakit sıfır yazıldı | INV-01 |
| `portfolio_section.dart`: toplam, nakit + hisseden yeniden hesaplandı | INV-03, eski FR-PRT-03 testi |
| `home_leagues.dart`: sıralama `rank`'a göre yeniden dizildi | INV-05 |
| `instrument_row.dart`: `FittedBox` kaldırıldı | NFR-MOB-01, menülü ve menüsüz satır |

## Adım 11'de görülenler

Kullanıcı 2 Oca 2027'de denedi ve üç madde için "çalıştı" dedi. Maddelere ayrı ayrı sonuç ve denediği cihazı yazmadı.

| Madde | Sonuç |
|---|---|
| 1 Piyasalar: en büyük yazıyla ve yatayda yazılar kesilmez, fiyatlar sağda hizalı | ✅ |
| 2 Varlık detayı: grafik, butonlar ve iki bağlantı görünür | ✅ |
| 3 Portföy: özet ve pozisyonlar okunur | ✅ |

## Değişen ve oluşan dosyalar

- Değişen (`lib/`, 1 dosya): `widgets/instrument_row.dart`
- Oluşan (`test/`, 1 dosya): `screens/menu/menu_screen_test.dart`
- Değişen (`test/`, 5 dosya): `widgets/market_widgets_test.dart` (4 test), `core/router/app_router_test.dart` (2), `screens/dashboard/dashboard_screen_test.dart` (3), `screens/layout_test.dart` (81), `support/pump_app.dart` (`tablet` ölçüsü)
- Var olan testlerin adı, beklenen değeri ve ölçüsü değişmedi
- Doküman: AGENTS, 02, 03, 05, 06, 07, 10, beş modül dokümanı, P14 raporundaki commit
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

- **Tam testin çalıştırılması:** `flutter test` tek komut yerine aynı anda üç parça hâlinde çalıştırıldı: `test/screens/layout_test.dart` projenin iki temiz kopyasında ikiye bölündü (`--total-shards 2`), kalan 98 dosya proje klasöründe. Proje klasöründe aynı anda tek test çalıştı. K2'deki sayı üç parçanın toplamıdır.
- **P14 raporunun commit alanı:** Prompt sadece `2cbb3fc` diyordu. Diğer raporlarla aynı olsun diye doküman commit'i (`351a662`) de yazıldı.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı kodda elle düzeltme yapmadı.

## Kavramlar

- **`LayoutBuilder`:** Widget'ı çizmeden önce ona kalan genişliği verir. `InstrumentRow` böylece ekranın ölçüsünü değil, menü ve boşluklar düşüldükten sonra satırda gerçekten kalan yeri bilir ve fiyatın üst sınırını ona göre koyar.
- **Testin testi (mutasyon):** Test geçiyor diye bir şeyi koruduğu kesin değildir. Koruduğu satır bilerek bozulur; test düşmüyorsa o hatayı gerçekte de yakalayamaz.

## Açık sorular ve sorunlar

- **Kısa sembolde çok uzun fiyat:** Prompt 3.3 fiyatın sınırını sembolün **en büyük** genişliğine göre hesaplatıyor, aynı satırda "sığan satırın görünüşü değişmez" de diyor. 360 dp ekranda 1,3 kat yazıyla, `THYAO` gibi kısa bir sembolde 1 milyon ve üstü dört haneli fiyatlar (9.999.999,9999) eskiden tam boy sığıyordu, şimdi en çok %17 küçülüyor. 95.000,1234'e kadar olan fiyatlarda ve normal yazıda fark yoktur. Kullanıcıya soruldu, böyle kalmasına karar verdi (2 Oca). Kapandı.
- **NFR-CI-11:** Web reposuna P15 yazıldıktan sonra eklendi (test kapsamı). 10 bölüm 2'deki "burada satırı yoktur" notu prompt'taki dokuz numarayı sayıyor, bu onuncudur. Eklenmedi, kullanıcıya söylendi.
- `docs/09-api-specification.md`, `P03_mobile-skeleton.md` ve `P15_testing.md`'de sadece tablo boşlukları değişmiş durumda. Bu işte değiştirilmedi, metinleri aynı; büyük olasılıkla bir düzenleyici hizalamış.
- Yeni backend isteği çıkmadı.
