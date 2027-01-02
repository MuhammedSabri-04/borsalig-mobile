# P16 – Yayın ve teslim

| Alan | Değer |
|---|---|
| ID | P16 |
| Modül | bütün modüller |
| Bağımlılık | P15 |
| Girdi dokümanları | docs/08-deployment.md, docs/05-ui-ux-guidelines.md bölüm 2, docs/09-api-specification.md bölüm 9, 10, docs/test-plan.md, docs/PLAN.md "Mobil.txt şart kontrolü", Mobil.txt |
| Hedef | Kendi simgesiyle release APK telefonda çalışır, README projeyi anlatır, ödevin her şartı kanıtıyla işaretlidir, demo bir kez baştan sona yapılmıştır |

## 1. Amaç ve kapsam

Uygulama simgesi, release APK, kök `README.md`, kalan elle denemeler, şart listesi ve demo provası. Karşılanan gereksinimler: FR-MOB-12 (sürüm ve adres bilgisi), FR-MOB-13 (release'te yok) · NFR-MOB-05, 07, 08.

**Bu prompt'ta yoktur:** mağazaya APK koyma · kendi imza anahtarı (M42) · açılış ekranını (splash) değiştirme · `ios/` klasörünü ve kullanılmayan `cupertino_icons` paketini silme (sorulmadı, zararı yok) · yeni ekran.

**Öncekinden gelir (P03–P15):** `android/app/src/main/AndroidManifest.xml` (`INTERNET`, `allowBackup`, ad), `AppConfig.version`, `AppColors.band`, `AppColors.accent`, `AppColors.onBand`, `RankBarsIndicator` (çubuk oranları), P15'in denetim betikleri (10 bölüm 7).
**Sonrakine kalır:** Son prompt'tur.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/08-deployment.md`: bölüm 4, 5, 6, 7, 8, 10.
2. `docs/05`: bölüm 2 (renkler). `docs/09`: bölüm 9 (şema denetimi), 10 (dört rol).
3. `docs/test-plan.md`: "denenmedi" yazan satırlar ve bölüm 16.
4. `docs/PLAN.md`: "Mobil.txt şart kontrolü". `Mobil.txt`: bölüm 2, 3 ve sondaki teslim notu.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

| Öğe | Değer |
|---|---|
| Sürüm | `1.0.0+1`, `pubspec.yaml` değişmez (ilk teslim APK'sı) |
| Uygulama kimliği | `com.muhammedsabri.borsalig_mobile`, değişmez |
| Adres | `https://borsalig.onrender.com/api/v1`, `--dart-define` ile |
| İmza | Debug anahtarı (M42) |
| Paket | Yeni paket yoktur. Simge resimleri bilgisayarda kurulu Pillow ile bir kez üretilir, projeye araç eklenmez |

### 3.2 Simge (M43)

`RankBarsIndicator`'ın durağan hâlidir: petrol zemin, üç çubuk. 108×108 birimlik alanda:

| Parça | x | y | Genişlik | Yükseklik | Renk |
|---|---|---|---|---|---|
| Zemin | 0 | 0 | 108 | 108 | `#0B4A58` |
| 1. çubuk | 30 | 33 | 48 | 10 | `#FFFFFF` |
| 2. çubuk | 30 | 49 | 34,56 | 10 | `#FFC36B` |
| 3. çubuk | 30 | 65 | 21,12 | 10 | `#FFFFFF` |

- **Android 8 ve üstü:** uyarlanabilir simge. Zemin renktir, çubuklar vektördür. Çubuklar ortadaki 66 birimlik daireye sığar, telefon simgeyi yuvarlak kesse de eksilmez.
- **Android 7:** beş PNG. Ortadaki 72×72 alınır (18 birim kırpılır), köşeler 12 birim yuvarlatılır. Boylar: mdpi 48, hdpi 72, xhdpi 96, xxhdpi 144, xxxhdpi 192 piksel.

### 3.3 README içeriği

Türkçe, kısa. Sırası: proje özeti · ekran görüntüleri · dört rol ve neler yapabildikleri (06 bölüm 6) · teknoloji ve mimari (iki cümle, 03'e bağlantı) · backend reposu, canlı API ve Swagger adresi, ücretsiz sunucunun ilk istekte yaklaşık 2 dakikada uyandığı notu · çalıştırma (ön koşul, `flutter pub get`, `flutter run`, test, APK) · PDD dokümanları (`docs/` haritası, zincirin bir örneği) · demo hesapları notu: "Dört rolün hesapları demoda verilir." Şifre ve e-posta yazılmaz.

Ekran görüntüleri: `docs/images/` altında sekiz PNG: `ana-sayfa`, `piyasalar`, `varlik-detayi`, `portfoy`, `lig-detayi`, `menu-admin`, `roller`, `raporlar`. Canlı veriyle, release APK'dan. Görüntüde e-posta, davet kodu ve gerçek kişi adı bulunmaz.

### 3.4 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `docs/08-deployment.md` | değişir | Bölüm 4 (simge, sürüm, imza satırları), 5 (karar A, M42), 6 ("denenmedi" notları: uygulama P07'de telefonda çalıştı), 10 (kapanan noktalar) |
| `docs/05-ui-ux-guidelines.md` | değişir | Bölüm 2'nin sonuna "Uygulama simgesi": bölüm 3.2'nin özeti |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | değişir | Beş boy |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | yeni | Uyarlanabilir simge |
| `android/app/src/main/res/drawable/ic_launcher_foreground.xml` | yeni | Üç çubuk, vektör |
| `android/app/src/main/res/values/colors.xml` | yeni | `ic_launcher_background` |
| `android/app/build.gradle.kts` | değişir | Sadece yorum: imzanın `TODO` satırı yerine "Teslim APK'sı debug anahtarıyla imzalanır (docs/08 bölüm 5)". Ayar aynı |
| `README.md`, `docs/images/*.png` | değişir, yeni | Bölüm 3.3 |
| `docs/test-plan.md`, `docs/09-api-specification.md` bölüm 10, `docs/PLAN.md`, `docs/10-traceability.md` | değişir | Sonuçlar ve kanıtlar |

### 3.5 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Telefonda aynı bilgisayardan kurulmuş debug sürüm var | İmza aynı, üstüne kurulur | [İNSAN] adım 6 |
| Telefonda başka bilgisayardan kurulmuş sürüm var | Kurulmaz; eskisi kaldırılır, yeniden giriş yapılır | 08 bölüm 9 |
| Telefon simgeyi yuvarlak keser | Çubuklar tam görünür | Ajan adım 3'te maskeyle bakar, [İNSAN] adım 6 |
| Sunucu uyuyor | Şema denetimi cevap alamaz: sağlık adresi `UP` olana kadar beklenir, yeniden çalıştırılır | Adım 5 |
| Backend şemaya alan eklemiş (dondurma yok, M44) | Fark kullanıcıya söylenir. Yeni alan hata değildir, 09 güncellenir; kaldırılan veya adı değişen alan PLAN "Backend istekleri"ne yazılır | Adım 5 |
| Elle denenen madde kalır | `test-plan.md`'ye "kaldı" yazılır, düzeltme kullanıcıya sorulur | Adım 7, 11 |

### 3.6 YAPMA listesi

1. `lib/`, `test/` ve `pubspec.yaml`'ı değiştirme.
2. Şifre, token, gerçek e-posta, davet kodu veya imza anahtarını dosyaya, rapora veya görüntüye koyma.
3. APK'yı repoya dosya olarak ekleme. Yükleneceği tek yer adım 12'deki GitHub Release'tir (M45).
4. Kanıtı olmayan şartı işaretleme.
5. Hesap açma ve giriş yapma; bunları kullanıcı yapar.
6. 09 bölüm 5.4'teki boşluk farkına dokunma.

## 4. Adımlar

1. **[AJAN] Doküman**: 08 ve 05 (bölüm 3.4'ün ilk iki satırı).
   Kontrol: `grep -nE "P16'dan önce kullanıcı|öneri\) \| P16|Öneri: B" docs/08-deployment.md` → boş
2. **[İNSAN] Doküman commit'i**: Kullanıcı değişikliği görür ve commit'i ister; kod ondan sonra başlar.
3. **[AJAN] Simge**: bölüm 3.2. Üretilen beş boya ve yuvarlak maskeli hâline bakılır, betik rapora eklenir.
   Kontrol: K5 → beş satır, doğru boylar
4. **[AJAN] Release APK**: imza yorumu, 08 bölüm 6'daki komutla derleme, APK'nın izni, adı, imzası, simgesi ve gömülü adresi.
   Kontrol: K6 ve K7 → beklenen çıktı
5. **[AJAN] Canlı sözleşme**: 09 bölüm 9'daki komut yeniden çalıştırılır.
   Kontrol: K8 → `fark yok`
6. **[İNSAN] Telefona kurulum** (08 bölüm 8, madde 7–10): `flutter install --release`.
   1. Wi-Fi ve mobil veriyle aç: giriş yapılır, fiyatlar gelir.
   2. Kapatıp aç: oturum sürer.
   3. Ayarlar: "Geliştirici modu" yok, sürüm `1.0.0`, sunucu canlı adres.
   4. Uygulama listesi: ad "BorsaLig", yeni simge tam görünür.
7. **[İNSAN] Kalan denemeler**: `docs/test-plan.md`'de "denenmedi" yazan satırlar (P03 11.4; P04 9.2, 9.6–9.9, isteğe bağlı 9.10; ekran okuyucu; bölüm 14'ün dört satırı). Kullanıcı sonuçları söyler, ajan yazar.
8. **[İNSAN] Ekran görüntüleri**: Kullanıcı emülatörde release APK'ya giriş yapar ve sekiz sayfayı sırayla açar. Ajan her birinde `adb exec-out screencap -p > docs/images/<ad>.png` çalıştırır ve görüntüde özel bilgi olmadığına bakar.
9. **[AJAN] README**: bölüm 3.3.
   Kontrol: K9 → bağlantılar var, e-posta yok
10. **[AJAN] Şart kontrolü**: PLAN'daki her kutu kanıtıyla işaretlenir: dosya, K kriteri veya test planı satırı. Ödev metni (`Mobil.txt`) baştan okunur, listede olmayan şart varsa eklenir. "Excel girişi" kutusunu kullanıcı söyler.
    Kontrol: K10 ve K11 → beklenen çıktı
11. **[İNSAN] Demo provası**: `docs/test-plan.md` bölüm 16, D1–D11, sırayla ve bir gün önceden.
12. **[İNSAN] Teslim**: Kullanıcı commit ve push'u ister. GitHub'da README'nin görüntüleri açılır, repoyu hoca görebilir (herkese açık veya erişim verilmiş). Push'tan sonra `v1.0.0` adıyla GitHub Release açılır, adım 4'ün APK'sı ekine konur (M45).
13. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. K7 PowerShell'de, diğerleri Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 3, 4 | `flutter analyze` | `No issues found!` |
| K2 | 3, 4 | `flutter test` | Başarısız 0, P15'teki sayıyla aynı |
| K3 | 13 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 13 | 10 bölüm 7'deki betikler | İkisi de `fark yok` |
| K5 | 3 | Aşağıda | `hdpi 72`, `mdpi 48`, `xhdpi 96`, `xxhdpi 144`, `xxxhdpi 192` |
| K6 | 4 | Aşağıda | `Built build\app\outputs\flutter-apk\app-release.apk`; gömülü adres `1` |
| K7 | 4 | Aşağıda | `CN=Android Debug`; `1.0.0`, `INTERNET`, `BorsaLig`; simgede beş PNG ve `anydpi-v26` |
| K8 | 5 | 09 bölüm 9'daki komut | `fark yok (68 endpoint, 49 model)` veya farkı 09'a işlenmiş |
| K9 | 9 | Aşağıda | `8`; sonraki ikisi boş |
| K10 | 10 | Aşağıda | İşaretsiz şart yok; kalan varsa sebebi raporda |
| K11 | 10 | Aşağıda | Her satır "önce doküman" |
| K12 | 6 | [İNSAN] adım 6 | Dört madde görüldü |
| K13 | 7, 11 | `grep -c "| denenmedi |" docs/test-plan.md` | `0`; isteğe bağlı 9.10 denenmediyse `1` |
| K14 | 11 | [İNSAN] adım 11 | On bir madde geçti |
| K15 | 12 | [İNSAN] adım 12 | README GitHub'da görüntüleriyle açıldı |
| K16 | 12 | GitHub'daki `v1.0.0` release'inin APK'sı indirilir, `sha256sum` | `build/app/outputs/flutter-apk/app-release.apk` ile aynı |

```bash
# K5
python -I - <<'SON'
import struct, glob
for f in sorted(glob.glob("android/app/src/main/res/mipmap-*/ic_launcher.png")):
    print(f.replace("\\", "/").split("/")[-2][7:], struct.unpack(">I", open(f, "rb").read()[16:20])[0])
SON
# K6
flutter build apk --release --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1 | tail -1
unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so | grep -ac "https://borsalig.onrender.com/api/v1"
# K9: görüntü sayısı, kırık yerel bağlantı, e-posta
grep -cE "docs/images/[a-z-]+\.png" README.md
grep -oE "\]\([^)#]+|src=\"[^\"]+" README.md | sed -E 's/^(\]\(|src=")//' | grep -v "^http" | while read f; do [ -e "$f" ] || echo "$f yok"; done
grep -nE "[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[a-z]{2,}" README.md docs/test-plan.md docs/prompts/raporlar/P1[56]_rapor.md
# K10
sed -n '/^## Mobil.txt şart kontrolü/,/^## /p' docs/PLAN.md | grep -c "^- \[ \]"
# K11: her prompt, ondan üretilen ilk koddan önce commit'lenmiş
python -I -X utf8 - <<'SON'
import re, subprocess
git = lambda *a: subprocess.run(["git", *a], capture_output=True, text=True, encoding="utf-8").stdout
sira = {c: i for i, c in enumerate(git("log", "--reverse", "--format=%H").split())}
ilk = {}
for c in sira:
    for satir in re.findall(r"^\+// (P\d\d[A-Z]? .*)$", git("show", "--format=", "--unified=0", c, "--", "lib"), re.M):
        for p in re.findall(r"P\d\d[A-Z]?", satir): ilk.setdefault(p, c)
for p, c in sorted(ilk.items()):
    d = git("log", "--reverse", "--diff-filter=A", "--format=%H", "--", f"docs/prompts/{p}_*.md").split()[0]
    print(p, d[:7], c[:7], "önce doküman" if sira[d] < sira[c] else "SIRA YANLIŞ")
SON
```

```powershell
# K7
$sdk = "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0"; $apk = "build\app\outputs\flutter-apk\app-release.apk"
& "$sdk\apksigner.bat" verify --print-certs $apk 2>$null | Select-String "certificate DN"
& "$sdk\aapt2.exe" dump badging $apk | Select-String "^package|^application-label:|permission.INTERNET"
& "$sdk\aapt2.exe" dump resources $apk | Select-String "mipmap/ic_launcher" -Context 0,6
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P16_rapor.md`. Ek olarak:

- 08 bölüm 8'in on maddesi için tek tek sonuç, APK'nın boyu, simge betiği.
- Adım 6, 7 ve 11'in her maddesi için görülen sonuç; aynı sonuçlar `docs/test-plan.md`'de ve özetindeki sayılarda. P03 raporunun K12'si ile P04 raporunun K10'u yeni sonuçla kapanır, 09 bölüm 10'daki dört ⏳ dolar.
- İlk kez geçen kavramlar ikişer cümleyle: uyarlanabilir simge, `--dart-define` değerinin APK'ya gömülmesi.
- `docs/10`'da NFR-MOB-05, 07 satırlarına P16; bölüm 6'ya README.
- `docs/PLAN.md` "Şu an", Faz 7 kutuları, README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. K5, K6'nın ikinci komutu, K7 ve K11 bugünkü kod ve 30 Ara'nın release APK'sıyla denendi, çalışıyor. Simgenin ölçüsü geçici klasörde beş boyda ve yuvarlak maskeyle çizildi, çubuklar kesilmiyor.
- v2 (2 Oca 2027): kullanıcının isteğiyle APK GitHub Release olarak yayınlanır (M45). Bölüm 1, YAPMA 3, adım 12 ve K16 buna göre değişti; diğer adımlar aynı.
