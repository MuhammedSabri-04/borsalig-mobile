---
tags: [borsalig, mobil, pdd, modül, rapor]
---

# Raporlar

**Durum:** Dokümanı ve kodu ([P14](../prompts/P14_reporting.md)) 1 Oca 2027'de yazıldı.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| Model, repository, provider; ana sayfadaki iki sayı | 3 Dashboard, "Bugün" | [P10](../prompts/P10_dashboard.md) | [dashboard.md](dashboard.md)'de |
| **Raporlar ekranı ve iki grafik** | 20 Raporlar | [P14](../prompts/P14_reporting.md) | Yazıldı (1 Oca, [rapor](../prompts/raporlar/P14_rapor.md)) |

## 1. Amaç ve kapsam

Yetkili kullanıcı uygulamanın o günkü durumunu tek sayfada görür: kaç aktif kullanıcı ve lig var, bugün kaç işlem yapıldı, hacim ne kadar, en çok hangi varlıklar işlem gördü, hacim piyasalara nasıl dağıldı.

**Karşılanan gereksinimler:** FR-RPT-01, 04 · FR-MOB-08, 09, 13 · NFR-MOB-01, 02, 06, 11.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Değerlerin nasıl hesaplandığı (FR-RPT-02, 03) | Backend. Mobil gelen değeri gösterir |
| Geçmiş günler, tarih seçimi, dışa aktarma | Yok. API sadece bugünü verir, gereksinimi de yoktur |
| Dört sayının yan yana durduğu tablet düzeni | Yapılmadı (M41) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.13 ile aynıdır. Sınıflar P10'da yazılır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Report` | `DtoReport` | `activeUserCount` (API'de `userCount`), `activeLeagueCount`, `todayTradeCount`, `todayVolume`, `topInstruments`, `volumeByMarket` |
| `TopInstrument` | `DtoInstrumentTradeCount` | `symbol`, `tradeCount` |
| `MarketVolume` | `DtoMarketVolume` | `marketCode`, `volume` |

`userCount` sadece aktif hesapları sayar, Dart'taki ad bunu söyler.

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `trades` | Bugünkü işlem sayısı, hacim ve iki liste |
| `users`, `leagues` | Aktif kullanıcı ve lig sayısı |
| `instruments`, `markets` | Sembol ve piyasa kodu |

Gün İstanbul saatine göredir ve backend belirler. Mobil bugünün tarihini yazmaz.

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 20 Raporlar

Geri oklu sayfa, Menü → Yönetim → "Raporlar". Ana sayfadaki kısayol ve "Bugün" bölümü de buraya açılır.

| Öğe | Metin ve davranış |
|---|---|
| Dört sayı | 2×2. Büyük sayı, altında adı: "Aktif kullanıcı", "Aktif lig", "Bugünkü işlem", "Bugünkü hacim". Hacim para biçimindedir |
| Çubuk grafik | "Bugün en çok işlem gören varlıklar". En fazla 5 yatay çubuk: solda sembol, sağda işlem sayısı. Backend'in sırasıyla, çoktan aza |
| Pasta grafik | "Bugünkü hacmin piyasalara dağılımı". Yanında her piyasa için renk, ad ve tutar. **Yüzde yazılmaz** (M38): API göndermez, mobil hesaplamaz |
| İşlem yoksa | İki grafiğin yerine tek satır: "Bugün henüz işlem yok". Dört sayı görünür kalır |

| Durum | Görünen |
|---|---|
| İlk yükleme | Gösterge ve "Yükleniyor" |
| Hata | `ErrorView` ve "Tekrar dene" |
| Aşağı çekince | Üstte 64 dp şerit, "Rapor yenileniyor" |
| Yenilemede hata | Son veri kalır, ince şerit "Rapor güncellenemiyor" |

- Piyasanın adı `GET /markets`'ten gelir. Liste okunamazsa veya kod listede yoksa (pasif piyasa) kodun kendisi yazılır, grafik beklemez.
- Renk piyasaya aittir, sıraya değil: NASDAQ her zaman aynı renktedir (`AppColors.marketColor`).
- Grafiklere dokununca bir şey açılmaz, bütün değerler yazılıdır.
- Ekran okuyucu: "En çok işlem gören varlıklar: THYAO 38, BTC 21" · "Hacim: Borsa İstanbul 412.680,00 lira, NASDAQ 98.000,00 lira".

**Yatay telefon ve büyük yazı:** Sayfa kaydırılabilir. Dört sayı 360 dp'de ve 1,3 kat yazıda da 2×2'dir; uzun hacim kesilmez, sığana kadar küçülür. Genişlik yetmezse pasta grafiğin açıklaması altına iner.

**Tuvalden ayrılan yerler:** Pastadaki "%53" yazılmaz (M38). Dört sayı 26 değil 32 puntodur (`displaySmall`, 05 bölüm 3). Pastanın açıklamasında piyasanın kodu değil adı yazar. İşlem sayısı çubuğun ucunda değil, sağ kenarda alt alta durur.

## 5. Kullanıcı işlemleri ve iş kuralları

| İşlem | Kural |
|---|---|
| Açma | Rapor okunur. Ana sayfadan gelindiyse eldeki rapor hemen görünür ve 60 saniyelik sırası gelince yenilenir, açılışta ayrıca istek atılmaz. Menü'den gelindiyse eldeki rapor görünürken hemen okunur |
| Yenileme | Aşağı çekince. Sayfa açıkken 60 saniyede bir kendiliğinden de okunur (ana sayfayla ortak provider) |
| Pastanın dilimi | `volume` değeri grafiğe olduğu gibi verilir, oranı çizim sırasında `fl_chart` bulur. Ekranda gösterilen bir hesap yoktur (B11) |
| Çubuğun boyu | İşlem sayısıyla orantılı, en uzun çubuk ilk varlıktır |
| "İşlem yok" kararı | İki liste de boşsa. Sayıya bakılmaz |

Raporda yazma işlemi yoktur, backend'de de yoktur.

## 6. API / backend iletişimi

İstek ve cevap örneği 09 bölüm 5.13'tedir. İstekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Rapor | `GET /admin/reports` | — | `Report` |
| Piyasa adları | `GET /markets` | — | `Market` listesi |

İki istek aynı anda başlar, birbirini beklemez.

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Yetki kodu | Kod yoksa |
|---|---|---|
| 20 Raporlar | `REPORT_READ` | Menü öğesi, kısayol ve ana sayfadaki "Bugün" bölümü yok. Sayfaya gidilirse Dashboard ve mesaj |

Başlangıçta Admin ve Piyasa Yöneticisi'ndedir. Geliştirici modunda sayfa yetkisiz de açılır, istek 403 alır: backend'in mesajı SnackBar'da, sayfada `ErrorView` (FR-MOB-13).

## 8. Hata yönetimi ve validasyon kuralları

Bu modülde form yoktur.

| Durum | Nerede görünür |
|---|---|
| Rapor okunamadı (ilk) | `ErrorView`, "Tekrar dene" |
| Rapor okunamadı (sonra) | Son veri ve ince şerit |
| Piyasa adları okunamadı | Ad yerine kod. Hata gösterilmez |
| 401, 403 | Oturum katmanı işler (user-management.md bölüm 8) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Ana sayfa ([dashboard.md](dashboard.md)) | `Report`, `IReportRepository` ve `reportProvider` oradan gelir. P14 "Bugün" bölümünü bu sayfaya bağlar |
| Piyasa ([market.md](market.md)) | Piyasa adları `marketsProvider`'dan, renkler `AppColors.marketColor`'dan |
| Menü | "Raporlar" öğesi |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-RPT-01 | Dört sayı ve biçimleri; 5 çubuk, tek çubuk; pastada iki piyasa, tek piyasa; açıklamada ad ve tutar, "%" yok; işlem yokken metin ve sayılar; aşağı çekince yeni istek | Widget |
| FR-RPT-01 | Piyasa adı gelmezse kod yazılır | Widget |
| FR-RPT-04, FR-MOB-13 | Kodu olmayana menü öğesi, kısayol ve sayfa yok; geliştirici modunda 403 mesajı | Birim, widget |
| NFR-MOB-02 | Loading, Error, "işlem yok"; ana sayfadan gelince Loading görünmez, ikinci istek atılmaz | Widget |
| NFR-MOB-01 | 360×640, 390×844, 844×390 ve 1,3 kat yazıda taşma yok; uzun hacim ve 20 karakterlik sembol | Widget |
| NFR-MOB-11 | Aşağı çekmede Flutter'ın yuvarlak göstergesi yok | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** rapor web arayüzündekiyle karşılaştırılır, bir işlemden sonra sayıların değiştiği görülür. Adımları P14'tedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → `reportProvider` → `IReportRepository` → `ApiClient`.
- `fl_chart` iki dosyada kullanılır: `price_chart.dart` (P05) ve `report_charts.dart` (P14). Ekran grafiğe model listesi verir, `fl_chart` sınıfı görmez.
- Yatay çubuk için `BarChartData.rotationQuarterTurns` kullanılır, ayrı paket eklenmez. Eksen yazıları `SideTitleWidget` ile düz kalır.
- Grafiklerde `Semantics` cümlesi ve `ExcludeSemantics` vardır, `price_chart.dart`'taki gibi.
- Her iki grafik sadece listesi doluyken çizilir: `fl_chart`'a boş liste verilmez.
