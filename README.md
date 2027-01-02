# BorsaLig Mobil

BorsaLig, sanal bakiyeyle borsa deneyimi kazandıran bir Android uygulamasıdır. Gerçek para riske atmadan hisse, kripto ve döviz alıp satar, portföyünü izler, arkadaşlarınla aynı bakiyeyle başlayan yatırım liglerinde yarışırsın.

Flutter ile yazıldı ve **PDD (Prompt Driven Development)** yaklaşımıyla geliştirildi: her modülün önce gereksinimi, dokümanı ve prompt'u yazıldı, kodu ve testi ondan sonra üretildi. Bütün veri canlı backend'den gelir, mock veya statik veri yoktur. Fiyatlar gerçek piyasadan değil, backend'deki simülatörden gelir.

## Ekran görüntüleri

<p>
  <img src="docs/images/ana-sayfa.png" alt="Ana sayfa" width="200">
  <img src="docs/images/piyasalar.png" alt="Piyasalar" width="200">
  <img src="docs/images/varlik-detayi.png" alt="Varlık detayı" width="200">
  <img src="docs/images/portfoy.png" alt="Portföy" width="200">
</p>
<p>
  <img src="docs/images/lig-detayi.png" alt="Lig detayı ve sıralama" width="200">
  <img src="docs/images/menu-admin.png" alt="Admin'in menüsü" width="200">
  <img src="docs/images/roller.png" alt="Roller ve yetkiler" width="200">
  <img src="docs/images/raporlar.png" alt="Raporlar" width="200">
</p>

## Roller

| Rol | Ne yapar | Alt menü | Menü sayfası |
|---|---|---|---|
| **Yatırımcı** | Emir verir, portföyünü izler, lig kurar ve katılır, takip listesi ve fiyat alarmı kullanır | Ana sayfa, Piyasalar, Portföy, Ligler, Menü | Emirlerim, Takip ettiklerim, Fiyat alarmları |
| **İzleyici** | Piyasaları, ligleri ve duyuruları görür, işlem yapamaz | Ana sayfa, Piyasalar, Ligler, Menü | — |
| **Piyasa Yöneticisi** | Varlıkları, piyasa olaylarını, simülatörü ve duyuruları yönetir, raporları görür | Ana sayfa, Piyasalar, Ligler, Menü | Piyasa yönetimi, Raporlar |
| **Admin** | Kullanıcıları ve rollerin yetkilerini yönetir; piyasa yönetimi ve raporlar da ona açıktır | Ana sayfa, Piyasalar, Ligler, Menü | Kullanıcılar, Roller ve yetkiler, Piyasa yönetimi, Raporlar |

Menüler ve butonlar rol adına değil yetki koduna göre gösterilir. Bu sadece görünüştür: her isteğin yetkisini backend ayrıca denetler ve yetkisiz isteğe 403 döner. Ayrıntı: [06 – Kimlik doğrulama ve yetki](docs/06-authentication-authorization.md).

Dört rolün hesapları demoda verilir. Kayıt olan herkes Yatırımcı olur.

## Teknoloji ve mimari

Flutter 3.47, Dart 3, Riverpod 3, go_router, dio, flutter_secure_storage, fl_chart ve shared_preferences kullanılır. Ekranlar Riverpod provider'larını, provider'lar repository arayüzlerini, repository'ler de tek bir `ApiClient`'ı kullanır; iş kuralları backend'dedir. Ayrıntı: [03 – Teknik mimari](docs/03-technical-architecture.md).

## Backend

| | |
|---|---|
| Kaynak kodu | [borsalig-web](https://github.com/MuhammedSabri-04/borsalig-web) (Spring Boot, PostgreSQL, 20 tablo) |
| Canlı API | `https://borsalig.onrender.com/api/v1` |
| Swagger | [swagger-ui](https://borsalig.onrender.com/swagger-ui/index.html) |

Ücretsiz sunucu 15 dakika istek gelmezse uyur. İlk istekte yaklaşık 2 dakikada uyanır, uygulama bu sırada "Sunucu uyanıyor…" der.

## Çalıştırma

Ön koşul: Flutter 3.47 (stable), Android SDK ve bir emülatör ya da Android 7 ve üstü telefon.

```powershell
flutter pub get
```

```powershell
flutter run --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1
```

Testler ve release APK:

```powershell
flutter test
```

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1
```

APK `build/app/outputs/flutter-apk/app-release.apk` yolunda oluşur. Telefona kurma ve sorun giderme: [08 – Yayın](docs/08-deployment.md).

## PDD dokümanları

| Doküman | İçerik |
|---|---|
| [PLAN](docs/PLAN.md) | Fazlar, kararlar, ödev şartlarının kontrol listesi |
| [01 – Genel bakış](docs/01-project-overview.md) | Proje, roller, kapsam |
| [02 – Gereksinimler](docs/02-functional-requirements.md) | Numaralı gereksinimler ve ekran davranışları |
| [03 – Mimari](docs/03-technical-architecture.md) · [04 – Veritabanı](docs/04-database-design.md) | Katmanlar, veri akışı, 20 tablo ve ilişkileri |
| [05 – UI/UX](docs/05-ui-ux-guidelines.md) · [06 – Yetki](docs/06-authentication-authorization.md) | Tasarım kuralları, oturum, roller ve yetkiler |
| [07 – Kodlama](docs/07-coding-standards.md) · [08 – Yayın](docs/08-deployment.md) · [09 – API](docs/09-api-specification.md) | Kod standartları, derleme, kullanılan endpoint'ler |
| [Modüller](docs/modules/) | On modül dokümanı, her birinde aynı 11 başlık |
| [Prompt'lar](docs/prompts/README.md) | Yazım standardı, prompt indeksi ve bitiş raporları |
| [10 – İzlenebilirlik](docs/10-traceability.md) | Gereksinim → modül → prompt → kod → test |
| [Test planı](docs/test-plan.md) | Elle yapılan denemeler ve sonuçları |

**Zincirin bir örneği, FR-TRD-01 "Yetersiz bakiyeyle alım reddedilir":**

1. Gereksinim: [02](docs/02-functional-requirements.md)
2. Modül: [trading.md](docs/modules/trading.md)
3. Prompt: [P06_trading.md](docs/prompts/P06_trading.md), adım 2 ve 5
4. Kod: [order_screen.dart](lib/screens/trading/order_screen.dart)
5. Test: [order_screen_test.dart](test/screens/trading/order_screen_test.dart)
6. Bitiş raporu: [P06_rapor.md](docs/prompts/raporlar/P06_rapor.md)
