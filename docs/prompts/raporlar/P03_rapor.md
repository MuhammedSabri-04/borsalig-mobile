# P03 raporu

Tarih: 30 Ara 2026 · Prompt sürümü: v2 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `de1448b` (kod), `5caf059` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Paket ve Android ayarları | geçti | `shared_preferences` 2.5.6, `flutter_localizations` (SDK) |
| 2 [İNSAN] İndirme onayı | geçti | Kullanıcı 30 Ara'da onayladı ("İndir") |
| 3 Yazı tipleri | geçti | 4 dosya, ayrıntı aşağıda. Diğer adımlardan sonra yapıldı, bütün testler yeniden çalıştırıldı |
| 4 Yapılandırma ve sabitler | geçti | 22 kod 06 bölüm 5 ile karşılaştırıldı, aynı |
| 5 Tema | geçti | |
| 6 Depolar | geçti | |
| 7 `ApiClient` | geçti | |
| 8 Provider'lar | geçti | |
| 9 Ortak widget'lar | geçti | |
| 10 Uygulama ve açılış | geçti | `test/widget_test.dart` silindi |
| 11 [İNSAN] Emülatör denemesi | geçti | 11.1–11.3: kullanıcı 30 Ara'da Android Studio'dan `Pixel_8`'de çalıştırdı; petrol zeminde "BorsaLig" yeni yazı tipiyle göründü, günlükte hata yok. 11.4 (adressiz çalıştırma) 2 Oca'da emülatörde görüldü (P16 adım 7). Kablolu telefonda 31 Ara'da çalıştı (P07). Önceki not: Ajan yazı tiplerinden önce `Pixel_8`'de release APK ile ön deneme yaptı: açıldı, hata yok, uygulama listesinde "BorsaLig" yazıyor. Adres verilmeden çalıştırma emülatörde denenmedi, widget testi var |
| 12 Doğrulama | geçti | K12 dışında |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+67: All tests passed!` (yazı tipleri eklendikten sonra da) | ✅ |
| K3 | README 3.5 ortak denetim | 1–6 boş, 7 sadece paket ve açıklama | 2–6 boş. 1, `AppColors.of` satırlarını da yakaladı; desen düzeltilince boş. 7: `pubspec.yaml`'da iki paket, açıklama ve yazı tipleri | ✅ |
| K4 | `flutter build apk --debug …` | Hatasız | `√ Built build\app\outputs\flutter-apk\app-debug.apk` | ✅ |
| K5 | `flutter build apk --release …`, `aapt dump permissions` | `INTERNET` var | `uses-permission: name='android.permission.INTERNET'`. Yazı tipleriyle yeniden derlendi: 47,3 MB, iki `.ttf` APK'nın içinde | ✅ |
| K6 | `aapt dump xmltree` | `BorsaLig`, `0x0`, cleartext yok | `label="BorsaLig"`, `allowBackup=0x0`, cleartext satırı yok | ✅ |
| K7 | `grep -rl "usesCleartextTraffic"` | Sadece debug manifest | `android/app/src/debug/AndroidManifest.xml` | ✅ |
| K8 | `grep` gösterge, `Card`, gölge | Boş | Boş | ✅ |
| K9 | `grep -c` yetki kodu | `22` | `22` | ✅ |
| K10 | `grep` modül adresi | Boş | Boş | ✅ |
| K11 | `grep` test adı | Boş | Boş | ✅ |
| K12 | [İNSAN] adım 11 | Dört madde görüldü | Üçü 30 Ara'da, 11.4 2 Oca'da görüldü (P16 adım 7). Aynı sayfanın testi de var (`test/app_test.dart`, NFR-MOB-05) | ✅ |

## Değişen ve oluşan dosyalar

- Değişen: `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/debug/AndroidManifest.xml`, `lib/main.dart`
- Silinen: `test/widget_test.dart` (Flutter'ın sayaç testi)
- Oluşan: `lib/` altında 22, `test/` altında 15, `assets/fonts/` altında 4 dosya. Klasörler hocanın örneğindeki gibi (`core`, `models`, `services`, `providers`, `screens`, `widgets`); `repositories/` ilk repository ile P04'te gelir

## Prompt'tan sapmalar ve sebepleri

1. Adım 3, onay sonradan geldiği için adım 10'dan sonra yapıldı.
2. `ErrorView`'da 5xx için "Biraz sonra yeniden dene." cümlesi eklendi (05'te açıklama yazmıyordu, öneri).

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı: kod hocanın klasör yapısına uysun. M3 zaten o yapıdır, değişiklik gerekmedi.
- Kullanıcı: şimdilik sadece telefon (M40). Tablet emülatörü maddesi çıkarıldı.
- Elle yapılan düzeltme yok.

## Yazı tipleri

Kaynak: `raw.githubusercontent.com/google/fonts/main/ofl/` altında `sofiasans` ve `sofiasansextracondensed`. Lisans SIL OFL 1.1, lisans metinleri dosyaların yanında.

| Dosya | Boyut (bayt) | SHA-256 (ilk 16) |
|---|---|---|
| `SofiaSans.ttf` | 345.684 | `a3e1019b8867e21b` |
| `SofiaSansExtraCondensed.ttf` | 345.304 | `69b42c883ad334de` |
| `OFL-SofiaSans.txt`, `OFL-SofiaSansExtraCondensed.txt` | 4.393 (ikisi de) | `3e824d5099202de2` |

Kontrol: ikisi de değişken kalınlıkta (400–1000), Türkçe harfler ve eşit genişlikte rakamlar var. Testte ölçüldü: 800 kalınlık 400'den geniş, "1111" ile "8888" aynı genişlikte.

## Kavramlar

- **Widget ağacı:** Ekrandaki her şey (yazı, buton, boşluk) bir widget'tır ve iç içe dizilir. Veri değişince Flutter ağacın ilgili kısmını yeniden kurar, sadece değişen yeri çizer.
- **`ThemeExtension`:** Flutter'ın hazır renk listesine kendi renklerimizi (kâr, zarar, bant) ekleme yolu. Açık ve koyu tema aynı ada farklı değer verir, ekran kodu hangisi olduğunu bilmez.
- **Provider:** Spring'deki bean gibi: nesneyi bir yerde tanımlarsın, ihtiyacı olan `ref.watch` ile alır. Testte `overrideWithValue` ile yerine sahtesi konur.
- **Interceptor:** Spring'deki filtre gibi: her istekten önce ve her hatadan sonra çalışır. Token'ı başlığa ekler, 401 ve 403'ü bildirir.

## Açık sorular ve sorunlar

- İki yazı tipinde `₺` simgesi yok. Android bu simgeyi kendi yazı tipinden çizer; görünüşüne ilk `₺` yazan ekranda (P04, Kayıt) bakılır.
- Emülatör açıkken bilgisayarda 0,3 GB boş bellek kaldı. Emülatör ve Android Studio birlikte yavaş olursa kablolu telefon daha rahat olur.
