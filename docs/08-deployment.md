---
tags: [borsalig, mobil, pdd, yayın, android]
---

# 08 – Derleme, kurulum ve yayın

Mobil uygulamanın derlenmesi, telefona kurulması ve canlı sunucuyla çalıştırılması. Backend'in yayını `borsalig-web` reposundadır (`docs/PLAN.md` K3, K4, K8); burada sadece mobilin bilmesi gerekenler yazılır. Şifre, bağlantı dizesi ve demo hesaplarının şifresi bu dosyada yer almaz.

Bölüm 6'daki **Denendi** sütunu 30 Ara 2026 sonucudur. Sonradan denenen satırda tarihi yazar.

## 1. Genel resim

```mermaid
flowchart LR
    A["Android telefon veya emülatör<br/>(APK)"] -->|HTTPS + Bearer token| R["Render<br/>borsalig.onrender.com<br/>Spring Boot + React"]
    W["Web tarayıcısı<br/>(React)"] -->|HTTPS| R
    R --> N["Neon<br/>PostgreSQL"]
```

Tek canlı backend vardır. Web arayüzü ve mobil uygulama aynı `/api/v1`'i ve aynı veritabanını kullanır: telefonda verilen emir web'de de görünür. Mobilin kendi sunucusu, kendi veritabanı ve mağaza yayını yoktur; teslim edilen şey APK dosyasıdır. APK, GitHub'da sürüm adıyla (`v1.0.0`) açılan release'in ekinde de durur (M45).

## 2. Canlı ortam

| Konu | Değer |
|---|---|
| API adresi | `https://borsalig.onrender.com/api/v1` |
| Sağlık adresi | `https://borsalig.onrender.com/actuator/health` → `"status":"UP"` (tokensız) |
| Swagger | `https://borsalig.onrender.com/swagger-ui/index.html` |
| Uyku | 15 dakika istek gelmezse sunucu uyur |
| Uyanma | Yaklaşık 2 dakika (M20). Bu sürede ilk istek bekler, uygulama "Sunucu uyanıyor" der (FR-MOB-03) |
| Kota | Neon'da ayda 100 CU-saat. Bu yüzden sunucuyu ayakta tutan sürekli ping kurulmaz (web K3, K4) |

## 3. Yapılandırma

Tek yapılandırma değeri `API_BASE_URL`'dir. Koda yazılmaz, derlerken `--dart-define` ile verilir ve `AppConfig`'te okunur (P03). Verilmezse uygulama açılışta açık bir hata gösterir. Release derlemede `https` olmayan adres de aynı hatayı alır: Dart'ın ağ kütüphanesi (`dart:io`, dio bunu kullanır) Android'in cleartext kuralına bakmaz, bu yüzden düz HTTP'yi tek başına manifest engellemez (30 Ara'da kaynağından okundu).

| | Debug (`flutter run`) | Release (APK) |
|---|---|---|
| `API_BASE_URL` | Canlı adres veya yerelde `http://10.0.2.2:8080/api/v1` | Sadece canlı `https://` adresi (NFR-MOB-05) |
| Düz HTTP (cleartext) izni | Sadece `android/app/src/debug/AndroidManifest.xml`'de | Yok |
| `INTERNET` izni | Var | `android/app/src/main/AndroidManifest.xml`'de olmalı (bölüm 4) |
| Geliştirici modu (M11) | Ayarlar'da görünür | Yoktur |
| Hız | Yavaş, hata ayıklama açık | Gerçek hız. Animasyonlar burada değerlendirilir |

## 4. Android ayarları

| Ayar | Şu an | Olması gereken | Ne zaman |
|---|---|---|---|
| Uygulama kimliği | `com.muhammedsabri.borsalig_mobile` | Aynı. Yayınlandıktan sonra değişmez | — |
| Görünen ad (`android:label`) | `BorsaLig` | `BorsaLig` | P03 ✅ |
| `INTERNET` izni | `main` manifest'inde de var | `main` manifest'inde de | P03 ✅ |
| Cleartext izni | Sadece debug manifest'inde | Sadece debug manifest'inde | P03 ✅ |
| Yedekleme (`android:allowBackup`) | `false` | `false`: şifreli token yedekten dönünce okunamaz (06 bölüm 3) | P03 ✅ |
| Uygulama simgesi | Flutter'ın varsayılanı | Petrol zeminde üç çubuk (M43, [05](05-ui-ux-guidelines.md) bölüm 2) | P16 adım 3 |
| Sürüm (`pubspec.yaml`) | `1.0.0+1` | `1.0.0+1`, ilk teslim APK'sı. Sonraki her APK'da `+` sonrası bir artar | ✅ |
| Release imzası | Debug anahtarı | Debug anahtarı (M42, bölüm 5) | ✅ |

`INTERNET` izni eksik kalırsa debug sürüm çalışır, release APK hiçbir isteği gönderemez. Bu yüzden P03'te düzeltildi ve bölüm 8'de release APK'dan ayrıca okunur.

## 5. İmza

**Karar A (M42, 1 Oca, kullanıcı):** Teslim APK'sı debug anahtarıyla imzalanır. Ödevde imza veya mağaza şartı yoktur, APK kullanıcının telefonuna kurulur. `android/app/build.gradle.kts` bunu zaten yapıyor, ayar değişmez.

| Seçenek | Artı | Eksi |
|---|---|---|
| A. Debug anahtarı (seçilen) | Ek iş yok | Anahtar bilgisayara özeldir. Başka bilgisayarda derlenen APK eskisinin üstüne kurulmaz, önce eskisi silinir. Mağazaya konamaz |
| B. Kendi anahtarın | APK her bilgisayarda aynı imzayı taşır | Bir kez anahtar üretilir ve saklanır |

B yapılmadı. İleride gerekirse (ör. mağaza yayını) adımları:

1. **[İNSAN]** Anahtarı üretir, şifresini kendisi belirler ve saklar. Klasör reponun dışındadır:

```powershell
New-Item -ItemType Directory -Force C:\borsalig-anahtar
```

```powershell
keytool -genkeypair -v -keystore C:\borsalig-anahtar\borsalig.jks -alias borsalig -keyalg RSA -keysize 2048 -validity 10000
```

   `keytool` seçenekleri 30 Ara'da geçici bir anahtarla denendi ✅, o anahtar silindi.
2. **[İNSAN]** `android/key.properties` dosyasına yolu, takma adı ve şifreleri yazar.
3. **[AJAN]** `build.gradle.kts`'i bu dosyayı okuyacak şekilde değiştirir. Dosya yoksa derleme debug anahtarına döner.

`key.properties`, `*.jks` ve `*.keystore` `android/.gitignore`'dadır. Anahtar ve şifre repoya, prompt'a ve rapora yazılmaz.

## 6. Derleme ve kurulum

Komutlar PowerShell içindir, proje kökünde çalıştırılır.

### Bu bilgisayara özel ön koşul

Windows kullanıcı klasörünün adında "İ" harfi var. Dart araçları paket klasörünün yolunu küçük harfe çevirirken bu harfi bozuyor ve `flutter test` "PathNotFoundException … objective_c … hook\build.dart" hatasıyla başlamadan duruyor. Çözüm, paket klasörünü kısa yoluyla göstermektir. Bir kez çalıştırılır, sonra terminal ve editör yeniden açılır:

```powershell
[Environment]::SetEnvironmentVariable('PUB_CACHE', 'C:\Users\HUAWE~1\AppData\Local\Pub\Cache', 'User')
```

Ardından paketler yeni yolla bağlanır:

```powershell
flutter pub get
```

Geri almak için aynı komutta yolun yerine `$null` yazılır. Paketler yeniden indirilmez, klasör aynıdır.

### Komutlar

| İş | Komut | Denendi |
|---|---|---|
| Analiz | `flutter analyze` | ✅ "No issues found!" |
| Test | `flutter test` | ✅ `PUB_CACHE` ayarlıyken. Ayarsız başlamadan duruyor |
| Emülatörleri listele | `flutter emulators` | ✅ `Pixel_8` |
| Emülatörü aç | `flutter emulators --launch Pixel_8` | ✅ (30 Ara, P03) |
| Çalıştır, canlı | `flutter run --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1` | ✅ Android Studio'dan, emülatörde (30 Ara, P03). Bilgisayara bağlı gerçek telefonda (31 Ara, P07) |
| Çalıştır, yerel backend | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1` | Denenmedi. İsteğe bağlı (P04 9.10), teslim için gerekmez |
| Debug APK | `flutter build apk --debug --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1` | ✅ İlk derleme 341 sn sürdü, dosya 159 MB |
| Release APK | `flutter build apk --release --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1` | ✅ İlk derleme 195 sn, P03'te 85 sn sürdü, dosya 47,0 MB. `INTERNET` izni var, emülatörde açıldı |
| Bağlı cihaza kur | `flutter install --release` | ✅ Gerçek telefonda, Android 13 (2 Oca, P16). Önce eski uygulamayı kaldırır, yeniden giriş yapılır |
| Bağlı cihazlar | `flutter devices` | ✅ Komut çalışıyor. Denendiğinde bağlı Android cihaz yoktu |

Tablet emülatörü kurulmaz (M41).

### Android Studio'dan çalıştırma

Adres her çalıştırmada verilmelidir (bölüm 3). Android Studio'da bu bir kez ayarlanır.

**Bir kez yapılacaklar**

1. `File > Open` ile `C:\borsalig-mobil` klasörü açılır. Android Studio daha önceden açıksa kapatılıp açılır, yoksa `PUB_CACHE` ayarını görmez.
2. `lib/main.dart` açılır. Üstünde "Dart support is not enabled…" şeridi varsa `Enable Dart support`'a basılır. Bu yapılmadan cihaz listesi görünmez.
3. Üstte `main.dart` yazan kutu açılır, `Edit Configurations…` seçilir.
4. `Additional run args` alanına şu satır yapıştırılır, `OK` denir:

```text
--dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1
```

Bu alan boş kalırsa uygulama açılır ama "API adresi verilmedi" yazar.

**Emülatörde**

1. Emülatör kapalıysa `View > Tool Windows > Device Manager`'dan `Pixel 8` ▶ ile açılır.
2. Cihaz listesinden (`main.dart` kutusunun solunda) `sdk gphone64 x86 64 (mobile)` seçilir. Açık emülatör bu adla görünür. Listedeki `Windows`, `Chrome` ve `Edge` seçilmez: projede `windows/` ve `web/` klasörü yok, hedef Android'dir.
3. Yeşil ▶ (`Run`) düğmesine basılır.

**Telefonda, kabloyla** (Android 7 veya üstü)

1. Telefonda `Ayarlar > Telefon hakkında > Yapı numarası`na 7 kez dokunulur, geliştirici seçenekleri açılır. Menü adları telefona göre biraz değişir.
2. `Geliştirici seçenekleri`nde `USB hata ayıklama` açılır. Xiaomi telefonlarda `USB üzerinden yükle` de açılır.
3. Telefon, veri taşıyan bir kabloyla bağlanır. Telefonda çıkan "USB hata ayıklamaya izin verilsin mi?" sorusuna izin verilir.
4. Cihaz listesinde telefonun adı görünür, seçilir ve ▶'ye basılır.

Cihaz listesi hiç görünmüyorsa Dart desteği kapalıdır (yukarıdaki 2. adım). Telefon listede yoksa: kablo değiştirilir, telefonda USB bağlantısı "Dosya aktarımı" yapılır, `flutter devices` çalıştırılır. Yine yoksa üreticinin USB sürücüsü kurulur.

**Uygulama açıkken:** kod kaydedilince ⚡ (`Hot Reload`) değişikliği saniyeler içinde gösterir. `pubspec.yaml`, manifest veya `--dart-define` değişirse uygulama durdurulup yeniden ▶ ile başlatılır.

İki cihaz için de kabloyu veya emülatörü değiştirmek yeter, ayar aynıdır. Yerel backend adresi (`10.0.2.2`) sadece emülatörde çalışır, telefonda canlı adres kullanılır.

**APK'nın yeri:** `build/app/outputs/flutter-apk/app-release.apk`. `build/` git'e girmez.

**Telefona kurma:**

- **USB ile:** Telefonda Geliştirici seçenekleri → USB hata ayıklama açılır, kablo takılır, `flutter devices`'ta görünür, `flutter install --release` çalıştırılır.
- **Dosyayla:** APK telefona gönderilir ve açılır. Android "bilinmeyen kaynak" izni ister, sadece o uygulama için verilir.
- Farklı imzalı eski sürüm varsa önce kaldırılır (bölüm 5).

## 7. Demo öncesi

| Ne zaman | Yapılacak |
|---|---|
| Bir gün önce | Release APK telefona kurulur, dört rolle bir kez giriş yapılır. Demo hesaplarının şifreleri kullanıcıdadır, README'ye yazılmaz |
| Bir gün önce | Yedekler hazırlanır: APK dosyası bilgisayarda, emülatör açılıp denenmiş, ana akışların ekran kaydı alınmış |
| En az 10 dakika önce | Sağlık adresi tarayıcıda açılır, `"status":"UP"` görülene kadar beklenir (yaklaşık 2 dakika) |
| Hemen önce | Uygulama bir kez açılır, Piyasalar'da fiyatlar değişiyor mu bakılır |

- **Demo hafta içi piyasa saatindeyse** BIST açıktır (10:00–18:00) ve emir hemen gerçekleşir. Değilse CRYPTO varlığıyla alım gösterilir, o her zaman açıktır. Kapalı piyasada bekleyen emir ayrıca gösterilebilir.
- **Web demosunda canlıya yeni sürüm çıkarılırsa** sunucu yeniden başlar ve kısa süre cevap vermeyebilir. Mobil demo ondan önce veya sağlık adresi yeniden `UP` olunca yapılır.
- **İnternet yoksa** uygulama veri göstermez (mock veri yok). Yedek: telefonun mobil verisi, o da olmazsa ekran kaydı.

## 8. Yayın kontrol listesi

P16'da çalıştırılır, sonuç bitiş raporuna yazılır.

| # | Adım | Beklenen |
|---|---|---|
| 1 | `flutter analyze` | "No issues found!" |
| 2 | `flutter test` | "All tests passed!" |
| 3 | README bölüm 3.5'teki ortak denetim | Beklenen çıktılar |
| 4 | `pubspec.yaml` sürümü | Bir önceki APK'dan büyük |
| 5 | Release APK komutu (bölüm 6) | "Built build\app\outputs\flutter-apk\app-release.apk" |
| 6 | APK'nın izinleri (aşağıdaki komut) | Listede `android.permission.INTERNET` var |
| 7 | **[İNSAN]** APK telefona kurulur, Wi-Fi ve mobil veriyle açılır | Giriş yapılıyor, fiyatlar geliyor |
| 8 | **[İNSAN]** Uygulama kapatılıp açılır | Oturum sürüyor |
| 9 | **[İNSAN]** Ayarlar | Geliştirici modu yok, sunucu canlı adres |
| 10 | **[İNSAN]** Uygulamanın adı ve simgesi | "BorsaLig" |

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\aapt.exe" dump permissions build\app\outputs\flutter-apk\app-release.apk
```

30 Ara'da denendi: debug APK'da `INTERNET` var, release APK'da **yok**. Bölüm 4'teki eksik böylece doğrulandı. P03'te giderildi, release APK'nın izin listesinde artık var. Release APK'nın imzası `CN=Android Debug`'dır (bölüm 5).

## 9. Sorun giderme

| Belirti | Sebep | Çözüm |
|---|---|---|
| `flutter test` "PathNotFoundException … objective_c" ile duruyor | Kullanıcı klasöründeki "İ" | Bölüm 6'daki `PUB_CACHE` ayarı, sonra `flutter pub get` |
| Debug çalışıyor, release APK "Sunucuya ulaşılamadı" diyor | `INTERNET` izni `main` manifest'inde yok | Bölüm 4 |
| İlk istek 1–2 dakika bekliyor | Sunucu uyuyordu | Beklenir. Demodan önce uyandırılır |
| Emülatörde yerel backend'e bağlanılamıyor | `localhost` emülatörün kendisidir | `10.0.2.2` kullanılır |
| Yerel `http://` adresi reddediliyor | Android düz HTTP'yi varsayılan olarak engeller | İzin sadece debug manifest'ine verilir |
| APK kurulmuyor, "uygulama yüklenmedi" | Farklı imzalı eski sürüm | Eski sürüm kaldırılır |
| Uygulama açılışta adres hatası veriyor | `--dart-define=API_BASE_URL` unutulmuş | Komut bölüm 6'daki hâliyle çalıştırılır |
| Her istek 401 | Token'ın süresi (24 saat) dolmuş | Beklenen davranış, yeniden giriş yapılır |

## 10. Açık noktalar

- İmza seçeneği (bölüm 5): kapandı (1 Oca). Debug anahtarı, M42.
- `flutter install --release`: kapandı (2 Oca), telefonda denendi.
- Yerel `http://` adresiyle çalıştırma: denenmedi. İsteğe bağlı (P04 9.10), teslim için gerekmez.
- Uygulama simgesi: kapandı (1 Oca). Üç çubuklu işaret, M43. Dosyaları P16 adım 3'te üretilir.
