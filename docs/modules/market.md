---
tags: [borsalig, mobil, pdd, modül, piyasa]
---

# Piyasa ve varlık

**Durum:** Bu dosya iki parçada yazılır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Piyasalar ve varlık detayı** | 4 Piyasalar, 5 Varlık detayı | [P05](../prompts/P05_market.md) | Yazıldı (30 Ara) |
| Yönetim: varlıklar, piyasa olayı, simülatör, duyuru yazma | 16 Piyasa ve varlık yönetimi | P13 | Faz 6'da eklenecek |

Aşağıdaki 11 bölüm sadece ilk parçayı anlatır. Sonraki parça aynı başlıkların altına eklenir.

## 1. Amaç ve kapsam

Kullanıcı varlıkları arar, piyasaya ve sektöre göre süzer, fiyatların değişimini izler ve bir varlığın fiyat grafiğine bakar. Alım satım bu ekranlardan başlar. Bu modül ilk tam veri ekranıdır: sayfalı liste, periyodik yenileme ve biçimlendirme kalıpları burada kurulur, sonraki ekranlar bunları kullanır.

**Karşılanan gereksinimler:** FR-MKT-01…05 · FR-SIM-01 · FR-MOB-10, 14, 15 · NFR-MOB-01, 02, 11.

**Bu parçada yoktur:**

| Konu | Nerede |
|---|---|
| "Al" ve "Sat" butonları, varlıktaki pozisyon (FR-TRD-17) | [trading.md](trading.md), P06 |
| "Takip listesine ekle" ve "Alarm kur" | P08 |
| Üst banttaki takip ve alarm kısayolları, bildirim zili | P08, P09 |
| Varlık ekleme, düzenleme, silme, piyasa olayı (FR-MKT-10…13, FR-SIM-08…11) | P13 |
| Piyasa ve sektör ekleme, düzenleme | Mobilde yok, web arayüzünde (M26) |
| Listeyle detayı yan yana gösteren tablet düzeni | Ertelendi (M40) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.4 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Market` | `DtoMarket` | `id`, `code`, `name`, `currency`, `openTime`, `closeTime` (String), `commissionRate` (double), `weekendOpen`, `active`, `open` → `isOpen` |
| `Sector` | `DtoSector` | `id`, `name` |
| `Instrument` | `DtoInstrument` | `id`, `symbol`, `name`, `marketCode`, `sectorId`, `sectorName`, `currentPrice` (double), `active` |
| `PricePoint` | `DtoPrice` | `price` (double), `recordedAt` (DateTime) |
| `PageResult<T>` | sayfa cevabı | `content`, `page`, `totalPages`, `hasMore` (07 bölüm 5.2) |

- Fiyat sadece göstermek için `double`'a çevrilir. Hesapta kullanılmaz (NFR-API-07).
- `Market.hoursLabel`: "10:00–18:00", iki saat eşitse "Gün boyu açık". `weekendOpen` yanlışsa sonuna ", hafta sonu kapalı" eklenir.

**API'den gelmeyen, bellekte duran sınıflar:**

| Sınıf | Ne tutar |
|---|---|
| `InstrumentFilter` | `marketCode`, `sectorId`, `query`. Üçü de boş olabilir. Değer eşitliği vardır (`==`), provider'ın parametresidir |
| `PriceDirection` (enum) | `up`, `down`, `none` |
| `PricedInstrument` | `instrument` ve son yenilemedeki `direction` |

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `markets` | Kod, saatler, komisyon oranı, aktiflik. `open` tabloda yoktur, backend saate göre hesaplar |
| `sectors` | Sektör süzgeci ve varlığın sektörü |
| `instruments` | Sembol, ad, güncel fiyat, aktiflik |
| `price_history` | Grafik. Dakikada bir kayıt, ayrıca her piyasa olayında bir kayıt yazılır |

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 4 Piyasalar

Alt menünün ikinci sekmesi. Yukarıdan aşağıya:

| Öğe | Metin ve davranış |
|---|---|
| Üst bant | "Piyasalar" |
| Arama | Bandın içinde, 48 dp. İpucu "Sembol veya ad ara". Doluyken sağda "Aramayı temizle" simgesi |
| Piyasa süzgeci | Eşit sütunlar, 60 dp: üstte kod, altta "Açık" (yeşil) veya "Kapalı" (gri). İlk sütun "Tümü". Pasif piyasada "Pasif" yazar. Sütun 72 dp'den dar kalacaksa şerit yatay kayar |
| İşlem saatleri | Sadece bir piyasa seçiliyken, süzgecin altında tek satır: "Borsa İstanbul: 10:00–18:00, hafta sonu kapalı" |
| Sektör | 48 dp satır, "Tüm sektörler" veya seçili sektör. Dokununca açılır liste |
| Varlık satırı | Sembol · ad ve altında piyasa kodu · fiyat. Dokununca 5 Varlık detayı |

| Durum | Görünen |
|---|---|
| İlk yükleme | Bant ve süzgeçler yerinde, altta iskelet satırlar |
| Hata | `ErrorView` ve "Tekrar dene". Arama ve süzgeçler kullanılabilir kalır |
| Boş | "Aramana uyan varlık yok" · "Başka bir ad veya sembol dene ya da filtreleri temizle." · "Filtreleri temizle" |
| Elle yenileme | Listenin üstünde 64 dp şerit, "Fiyatlar yenileniyor" |
| Periyodik yenileme hatası | Son fiyatlar kalır, ince şerit "Fiyatlar güncellenemiyor" |
| Listenin sonu | Sonraki sayfa gelirken gösterge, hata olursa mesaj ve "Tekrar dene" |

**Fiyatın yönü (FR-MOB-15):** Yenilemede fiyatı artan varlık yeşil ve yukarı oklu, düşen kırmızı ve aşağı oklu olur. Değişmeyen nötrdür. İlk yüklemede ok yoktur.

### 5 Varlık detayı

Geri oklu ayrı sayfadır, alt menü görünmez.

| Öğe | Metin ve davranış |
|---|---|
| Üst bant | Sembol. Altında varlığın adı, büyük fiyat ("318,40 ₺"), sağda "BIST açık" ve saatleri |
| Pasif varlık | Adın yanında gri "Pasif" rozeti |
| Aralık seçici | "Son 60 kayıt", "Son 240 kayıt", "Son 1.000 kayıt". Açılışta 60 |
| Grafik | Tek çizgi, eskiden yeniye. Altında ilk ve son kaydın zamanı ("24.12 13:30"). Dokunulan noktada fiyat ve zaman |
| Bilgi satırları | "Piyasa": "NASDAQ, USD" · "Sektör": "Teknoloji" |

| Durum | Görünen |
|---|---|
| İlk yükleme | Gösterge ve "Yükleniyor" |
| 404 | `ErrorView`: "Kayıt bulunamadı", "Varlık bulunamadı". Geri oku çalışır |
| Kayıt yok | Grafiğin yerinde "Henüz fiyat geçmişi yok" |
| Grafik okunamadı | Sadece grafiğin yerinde mesaj ve "Tekrar dene". Fiyat görünür kalır |

- Grafiğin yatay ekseni `recordedAt`'tir, kayıt sırası değildir: sunucu uyurken kayıt yazılmaz ve arada boşluk kalır.
- Piyasa kodu `GET /markets` listesinde yoksa (pasif piyasa) durum, saat ve para birimi yazılmaz.
- Ekran okuyucuya grafik tek cümledir: "THYAO fiyat grafiği, son 60 kayıt, en düşük 311,79, en yüksek 318,40".

**Yatay telefon ve büyük yazı:** Yükseklik 480 dp'den azsa piyasa ve sektör süzgeci listeyle birlikte kayar, boş ve hata durumunda da ulaşılır. Varlık detayının tamamı kaydırılabilir. Dar ekranda ad kısalır, sembol ve fiyat tam yazılır.

**Tuvalden ayrılan yerler:** "Tümü" sütununun altındaki varlık sayısı ("14 varlık") yazılmaz, çünkü başka piyasa seçiliyken ayrı istek gerekir. İşlem saatleri satırı tuvalde yoktur, FR-MKT-01 istediği için eklendi.

## 5. Kullanıcı işlemleri ve iş kuralları

| İşlem | Kural |
|---|---|
| Arama | Yazmayı bıraktıktan 400 ms sonra istek gider (öneri). Klavyede "ara"ya basınca beklenmez. Büyük-küçük harf ve ı/i eşitliği backend'dedir |
| Süzme | Arama, piyasa ve sektör birlikte uygulanır. Süzgeç değişince liste baştan yüklenir |
| Eski cevap | Ekranda her zaman son seçimin sonucu kalır (FR-MOB-14). Önceki aramanın geç gelen cevabı görünmez |
| Filtreleri temizle | Arama metni, piyasa ve sektör birlikte sıfırlanır |
| Sekme değişimi | Arama, süzgeç ve kaydırma yeri korunur. Çıkış yapınca sıfırlanır |

**Periyodik yenileme (FR-MOB-10):**

| Veri | Aralık | Neden |
|---|---|---|
| Listedeki fiyatlar, detaydaki fiyat | Ayardaki 3 veya 5 sn | Simülatör 5 saniyede bir çalışır |
| Grafik | 60 sn | Dakikada bir kayıt yazılır. 5 saniyede bir istemek 1.000 kaydı boşuna indirir |
| Piyasaların açık/kapalı durumu | 60 sn | Sadece açılış ve kapanışta değişir |

- Sadece ekran görünürken istek atılır. Başka sekmeye geçince, üstüne sayfa açılınca veya uygulama arkaya gidince durur, geri dönünce hemen bir kez yenilenir.
- Listenin yüklü satırları tek istekle yenilenir (en fazla ilk 100 satır, backend'in sayfa sınırı).
- İlk yükleme hata aldıysa kendiliğinden denenmez, "Tekrar dene" beklenir.
- 403 veya 404 alan yenileme durur, aynı hata her turda tekrarlanmaz.

Mobil piyasanın açık olup olmadığını, fiyat değişim yüzdesini veya günlük değişimi hesaplamaz.

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.4'tedir. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Piyasalar | `GET /markets` | — | `Market` listesi |
| Sektörler | `GET /sectors` | — | `Sector` listesi |
| Varlık listesi | `GET /instruments` | `market` (kod), `sector` (id), `q`, `page`, `size` | `Instrument` sayfası |
| Varlık | `GET /instruments/{id}` | — | `Instrument` |
| Fiyat geçmişi | `GET /instruments/{id}/prices` | `limit` 60, 240 veya 1000 | `PricePoint` listesi, eskiden yeniye |

- Boş süzgeç parametresi gönderilmez. `includeInactive` bu ekranlarda kullanılmaz (P13).
- Ekran 4 üç isteği, ekran 5 üç isteği aynı anda başlatır, birbirini beklemez.

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Kim açabilir | Değilse |
|---|---|---|
| 4 Piyasalar | Giriş yapmış herkes | Girişsizse Login |
| 5 Varlık detayı | Giriş yapmış herkes | Girişsizse Login |

- Dört rol de Piyasalar sekmesini görür. Bu parçada yetki koduna bağlı buton yoktur.
- Pasif piyasa listede sadece `MARKET_MANAGE` olana gelir, süzmeyi backend yapar. Mobil sadece `active` alanına bakıp "Pasif" yazar.

## 8. Hata yönetimi ve validasyon kuralları

Bu parçada form yoktur. Arama metni kısıtlanmaz, boşlukları backend atar.

| Durum | Nerede görünür |
|---|---|
| Liste veya varlık okunamadı (ilk yükleme) | `ErrorView`, "Tekrar dene" |
| Piyasalar veya sektörler okunamadı | Süzgecin yerinde "Süzgeç okunamadı" ve "Tekrar dene". Liste çalışmaya devam eder |
| Sonraki sayfa okunamadı | Listenin altında mesaj ve "Tekrar dene", yüklü satırlar kalır |
| Periyodik yenileme hatası | Son veri ve "Fiyatlar güncellenemiyor". İlk başarılı yenilemede kalkar |
| 404 (varlık silinmiş) | `ErrorView`, "Varlık bulunamadı". Ekran açıkken silinirse de eski fiyat yerine bu görünür |
| 401, 403 | Oturum katmanı işler (user-management.md bölüm 8) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Emir ([trading.md](trading.md)) | Varlık detayına "Al", "Sat" ve pozisyon satırını ekler. Emir ekranı `instrumentProvider` ve `marketsProvider`'ı kullanır |
| Portföy ([portfolio.md](portfolio.md)) | Pozisyona dokununca 5 Varlık detayı açılır. Yenileme kalıbı ortaktır |
| Lig (P07) | İzinli piyasa seçimi `marketsProvider`'dan |
| İzleme listesi ve alarm (P08) | Varlık detayına iki bağlantı, `InstrumentRow` ve `PriceText` |
| Dashboard (P10) | Piyasaların durumu, varlık satırları |
| Yönetim (P13) | Aynı repository'lere yazma metotları |
| Bütün sayfalı listeler | `PagedNotifier`, `PagedListView`, `PageResult` |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-MKT-01, FR-SIM-01 | Süzgeçte "Açık", "Kapalı", "Pasif"; saat etiketinin dört biçimi | Birim, widget |
| FR-MKT-02 | Sektör seçilince istek `sector` id'siyle gider | Widget |
| FR-MKT-03 | Arama 400 ms sonra tek istek; üç süzgeç birlikte; boş durumda "Filtreleri temizle" üçünü de sıfırlar | Widget |
| FR-MKT-04 | Detayda ad, fiyat, piyasa, sektör; pasif varlıkta rozet; 404; piyasa listede yoksa durum yazılmaz | Widget |
| FR-MKT-05 | Aralık seçilince `limit`; boş geçmiş; tek kayıt; grafik hatası fiyatı gizlemez | Widget |
| FR-MOB-10 | Aralıkla yenilenir; başka sekmede, üstte sayfa varken ve arkada istek yok; hata son veriyi silmez, şerit çıkar ve kalkar; 404'te durur | Provider, widget |
| FR-MOB-14 | Sonraki sayfa eklenir, son sayfadan sonra istek yok, hata listeyi silmez, tekrar eden satır yok, eski süzgecin cevabı görünmez | Provider, widget |
| FR-MOB-15 | Artan, düşen, değişmeyen fiyat; ilk yüklemede ok yok | Birim, widget |
| NFR-API-07 | Para, fiyat, kâr/zarar ve adet biçimleri | Birim |
| NFR-API-08 | Zaman dönüştürülmeden yazılır | Birim |
| NFR-API-03 | Bilinmeyen alan modeli bozmaz | Birim |
| NFR-MOB-01 | 360×640, 390×844, 844×390 ve 1,3 kat yazıda taşma yok | Widget |
| NFR-MOB-02 | Loading, Error, Empty | Widget |
| NFR-MOB-11 | Yüklemede ve aşağı çekmede Flutter'ın yuvarlak göstergesi yok | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** arama ve süzme, fiyatların okla değişmesi, grafik aralıkları ve dokunma, uçak modunda son verinin kalması, arkaya alıp öne getirme. Adımları P05'tedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → provider → `IMarketRepository` / `IInstrumentRepository` → `ApiClient`.
- Periyodik okunan her provider `PeriodicRefresh` mixin'ini kullanır (07 bölüm 5.8). Ekranda `Timer` ile istek atılmaz; ekrandaki tek `Timer` aramanın 400 ms beklemesidir.
- Süzgeç, provider'ın parametresidir (`family`). Süzgeç değişince eski provider kapanır, eski cevabı ayrıca elemek gerekmez.
- Yönü (`PriceDirection`) provider hesaplar, satır widget'ı sadece çizer. Satır yeniden çizilince ok kaybolmaz.
- Para, fiyat ve zaman metni sadece `core/utils/formatters.dart`'tan gelir. `toStringAsFixed` ekranda yazılmaz.
- `fl_chart` sadece `price_chart.dart` içinde kullanılır, ekran `PricePoint` listesi verir.
