# P16 raporu

Tarih: 2 Oca 2027 · Prompt sürümü: v2 (adım 1–10 v1 ile) · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: doküman `7c54a0c` (adım 1) ve `753a290` (adım 5–10), simge `ff3c443`

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Doküman | geçti | Kontrol boş |
| 2 [İNSAN] Doküman commit'i | geçti | `7c54a0c` |
| 3 Simge | geçti | Beş boya ve yuvarlak kesime bakıldı, çubuklar tam |
| 4 Release APK | geçti | 59,6 MB, derleme 200,9 sn |
| 5 Canlı sözleşme | geçti | Fark yok, 09 değişmedi |
| 6 [İNSAN] Telefona kurulum | geçti | Gerçek telefon, Android 13, aşağıdaki tablo |
| 7 [İNSAN] Kalan denemeler | geçti | On satır geçti. Sadece isteğe bağlı 9.10 denenmedi |
| 8 [İNSAN] Ekran görüntüleri | geçti | `Pixel_8` emülatörü, release APK, canlı veri. Sekizine de tek tek bakıldı: e-posta, davet kodu, gerçek kişi adı yok |
| 9 README | geçti | |
| 10 Şart kontrolü | yapıldı | `Mobil.txt` baştan okundu. 39 şarttan 38'i işaretli, 1'i açık, aşağıda |
| 11 [İNSAN] Demo provası | bekliyor | |
| 12 [İNSAN] Teslim | geçti | 2 Oca'da main'e push edildi, `v1.0.0` release'ini kullanıcı yayınladı. Etiket `ff3c443`'ü gösterir |
| 13 Doğrulama | bekliyor | Ajanın denetimleri bir kez çalıştırıldı, teslimden önce yinelenir |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found! (ran in 50.3s)` | ✅ |
| K2 | `flutter test` | Başarısız 0, 1400 test | 1400 test geçti, başarısız 0: `+1065`, `+168` ve `+167: All tests passed!` | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | 10 bölüm 7 | İkisi de `fark yok` | `fark yok (160 satır, 99 test dosyası)`; `fark yok (22 yetki, 62 adres, 20 ekran, 33 ekran dosyası, 9 menü öğesi)` | ✅ |
| K5 | Simge boyları | 72, 48, 96, 144, 192 | `hdpi 72`, `mdpi 48`, `xhdpi 96`, `xxhdpi 144`, `xxxhdpi 192` | ✅ |
| K6 | Release APK ve gömülü adres | `Built …app-release.apk`; `1` | `Built build\app\outputs\flutter-apk\app-release.apk (59.6MB)`; `1` | ✅ |
| K7 | İmza, ad, sürüm, izin, simge | Prompt'taki gibi | `CN=Android Debug`; `versionName='1.0.0'`, `versionCode='1'`; `android.permission.INTERNET`; `BorsaLig`; beş PNG ve `anydpi-v26` | ✅ |
| K8 | 09 bölüm 9 | `fark yok (68 endpoint, 49 model)` | `fark yok (68 endpoint, 49 model)` | ✅ |
| K9 | README | `8`; sonraki ikisi boş | `8`; sonraki ikisi boş | ✅ |
| K10 | PLAN şartları | İşaretsiz şart yok | `1`, sebebi aşağıda | ⏳ |
| K11 | Doküman kod sırası | Her satır "önce doküman" | P03–P15, 14 satırın hepsi "önce doküman" | ✅ |
| K12 | [İNSAN] adım 6 | Dört madde | Kullanıcı: "hepsi çalıştı" | ✅ |
| K13 | `denenmedi` sayısı | `0` veya `1` | bekliyor | ⏳ |
| K14 | [İNSAN] adım 11 | On bir madde | bekliyor | ⏳ |
| K15 | [İNSAN] adım 12 | README GitHub'da açıldı | Repo herkese açık; README sekiz görüntüyle açılıyor (girişsiz tarayıcıda bakıldı) | ✅ |
| K16 | Release'teki APK'nın SHA-256'sı | Yereldeki APK ile aynı | İndirilen dosya aynı, 62.456.155 bayt: `0209330a955f674c98506d83bc545eb3453d54fa5425a84d61b3c9560521643f` | ✅ |

## 08 bölüm 8, yayın kontrol listesi

| # | Madde | Sonuç |
|---|---|---|
| 1 | `flutter analyze` | ✅ |
| 2 | `flutter test` | ✅ |
| 3 | Ortak denetim | ✅ |
| 4 | Sürüm bir önceki APK'dan büyük | ✅ `1.0.0+1`. İlk teslim APK'sı, karşılaştırılacak sürüm yok |
| 5 | Release APK | ✅ |
| 6 | `INTERNET` izni | ✅ |
| 7 | [İNSAN] APK telefonda, Wi-Fi ve mobil veriyle | ✅ |
| 8 | [İNSAN] Kapatıp açınca oturum sürer | ✅ |
| 9 | [İNSAN] Ayarlar: geliştirici modu yok, sunucu canlı adres | ✅ |
| 10 | [İNSAN] Uygulamanın adı ve simgesi | ✅ |

APK'da ayrıca bakıldı: yerel adres (`10.0.2.2`) yok, `allowBackup=false`, düz HTTP izni yok.

## Adım 6 ve 7'de görülenler

Kullanıcı 2 Oca 2027'de release APK'yı gerçek telefonunda (Android 13) canlı sunucuyla denedi ve dokuz maddenin tamamı için "hepsi çalıştı" dedi. Maddelere ayrı ayrı sonuç yazmadı. Hesap bilgisi yazılmaz.

Dört rolün izinlerini aynı gün Swagger'da denedi. Sonucu ("dördü de tamam") başka bir oturumda söyledi, bu oturuma oradan iletildi; yetki sayıları ve durum kodları tek tek yazılmadı. Adres verilmeden çalıştırmayı da aynı gün `Pixel_8` emülatöründe debug sürümle denedi, "API adresi verilmedi" sayfasını gördü; bu sonuç da başka bir oturumdan iletildi.

| Madde | Sonuç |
|---|---|
| 6.1 Wi-Fi ve mobil veriyle giriş, fiyatlar gelir | ✅ |
| 6.2 Kapatıp açınca oturum sürer | ✅ |
| 6.3 Ayarlar: geliştirici modu yok, sürüm `1.0.0`, canlı adres | ✅ |
| 6.4 Ad "BorsaLig", simge tam | ✅ |
| 7, P04 9.2 Uyuyan sunucu | ✅ |
| 7, P04 9.6 Pasifleşen hesap | ✅ |
| 7, P04 9.7 Klavye, Türkçe menü, koyu tema | ✅ |
| 7, P04 9.8 Dört rolle giriş | ✅ |
| 7, ekran okuyucu | ✅ |
| 7, P03 11.4 Adres verilmeden çalıştırma | ✅ |
| 7, 09 bölüm 10, dört rolün izinleri (4 satır) | ✅ |
| 7, P04 9.10 Yerel backend (isteğe bağlı) | denenmedi |

## Adım 10: açık kalan şartlar

| Şart | Neden açık | Ne zaman kapanır |
|---|---|---|
| Yetkilendirme backend'de de uygulanıyor, demoda gösteriliyor | Backend kısmı kanıtlı (P10 9.8, P13 8.8, P14 4.6'da 403 görüldü). Demoda gösterme denenmedi | Adım 11, D8 ve D9 |

Excel girişini ve repo linkini ajan göremez; kullanıcı 2 Oca'da yaptığını söyledi, şart buna dayanarak işaretlendi. İki repo da GitHub'da herkese açık (aynı gün bakıldı).

Ödev metninde olup listede olmayan iki şart eklendi: modüllerin aynı mimari ve standartla yazılması, her prompt'un kapsamını açıkça tanımlaması. iOS desteği metinde teşvik edilir, zorunlu değildir; kapsam dışıdır (AGENTS kesin kural 5).

## Simge betiği

Pillow 12.3.0 ile bir kez çalıştırıldı, projeye eklenmedi.

```python
"""P16 simgesi: bes mipmap PNG'si. Kullanim: python simge.py <res klasoru> <onizleme klasoru>"""
import sys
from PIL import Image, ImageDraw

RES, ONIZLEME = sys.argv[1], sys.argv[2]
ZEMIN = "#0B4A58"
CUBUKLAR = [(33, 48, "#FFFFFF"), (49, 34.56, "#FFC36B"), (65, 21.12, "#FFFFFF")]
BOYLAR = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
K = 32  # 1 birim = 32 piksel, sonra kucultulur


def maske(ciz):
    m = Image.new("L", (72 * K, 72 * K), 0)
    ciz(ImageDraw.Draw(m))
    return m


tam = Image.new("RGB", (108 * K, 108 * K), ZEMIN)
d = ImageDraw.Draw(tam)
for y, w, renk in CUBUKLAR:
    d.rectangle([30 * K, y * K, round((30 + w) * K) - 1, (y + 10) * K - 1], fill=renk)
orta = tam.crop((18 * K, 18 * K, 90 * K, 90 * K))
son = 72 * K - 1

kose = orta.convert("RGBA")
kose.putalpha(maske(lambda m: m.rounded_rectangle([0, 0, son, son], 12 * K, fill=255)))
daire = orta.convert("RGBA")
daire.putalpha(maske(lambda m: m.ellipse([0, 0, son, son], fill=255)))

sayfa = Image.new("RGB", (800, 230), "#DDDDDD")
x = 10
for ad, boy in BOYLAR.items():
    png = kose.resize((boy, boy), Image.LANCZOS)
    png.save(f"{RES}/mipmap-{ad}/ic_launcher.png", optimize=True)
    sayfa.paste(png, (x, 10), png)
    x += boy + 10
yuvarlak = daire.resize((192, 192), Image.LANCZOS)
sayfa.paste(yuvarlak, (x, 10), yuvarlak)
sayfa.save(f"{ONIZLEME}/onizleme.png")
```

## Değişen ve oluşan dosyalar

- Oluşan (`android/app/src/main/res/`): `mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_foreground.xml`, `values/colors.xml`
- Değişen: beş `mipmap-*/ic_launcher.png`; `android/app/build.gradle.kts` (tek yorum satırı, ayar aynı)
- Oluşan: `docs/images/` altında sekiz PNG
- Değişen: `README.md` (Flutter'ın hazır metni yerine proje), `docs/PLAN.md` (şartlar), `docs/10-traceability.md` (NFR-MOB-05, 07 ve README satırı)
- `lib/`, `test/` ve `pubspec.yaml` değişmedi

## Prompt'tan sapmalar ve sebepleri

- **Tam testin çalıştırılması:** P15'teki gibi aynı anda üç parça. `layout_test.dart` projenin iki geçici kopyasında ikiye bölündü, kalan 98 dosya proje klasöründe çalıştı. K2'deki sayı üç parçanın toplamıdır. Kopyaların ilk çalıştırması teste başlamadan durdu: ajan `assets/` klasörünü kopyalamamıştı. Klasör eklenince geçti.
- **Adımların sırası:** README (9) ve şart kontrolü (10), kullanıcının isteğiyle [İNSAN] adımlarından (6–8) önce yapıldı. Release APK kullanıcının isteğiyle her şey bitince son kez derlenir; 2 Oca'nın APK'sı deneme içindir.
- **Görüntülerde sayfaları kim açtı:** Prompt sayfaları kullanıcının açmasını istiyordu. Girişleri kullanıcı yaptı, sayfaları onun isteğiyle ajan açtı; emir, yetki veya ayar değişmedi.
- **Lig görüntüsü:** Kullanıcının liginde gerçek kişi adı olabilecek bir ad vardı. Yerine üyeleri "Deneme A, B, C" olan bitmiş "Canlı Deneme Ligi" çekildi.
- **Raporlar görüntüsü:** İlk çekimde bugün işlem yoktu, grafikler boştu. Kullanıcı bir CRYPTO alımı yaptı, görüntü yeniden çekildi.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Kullanıcı APK'nın GitHub Release olarak da yayınlanmasını istedi; prompt v2 oldu (M45).
- Teslim kontrolünde çıkan dört doküman eksiği düzeltildi: prompt indeksinde P03, P04 ve P16'nın durumu, P15 raporunun commit'leri, 01'deki gereksinim sayıları, 10'daki NFR-CI-11.

## Kavramlar

- **Uyarlanabilir simge:** Android 8'den beri simge iki katmandır, zemin ve şekil. Telefon bunları kendi biçimiyle (daire, yuvarlak kare) keser, bu yüzden şekil ortadaki güvenli alanda durur.
- **`--dart-define` değerinin APK'ya gömülmesi:** Değer derlerken koda sabit olarak yazılır, telefonda sonradan değiştirilemez. Adres yanlışsa APK yeniden derlenir; K6 bu yüzden adresi APK'nın içinde arar.

## Açık sorular ve sorunlar

- `flutter install --release` önce telefondaki eski uygulamayı kaldırır (Flutter'ın kaynağından okundu), bu yüzden kurulumdan sonra yeniden giriş yapılır. Prompt 3.5'teki "üstüne kurulur" satırı bu komut için değil, APK dosyasını elle açmak için doğrudur.
