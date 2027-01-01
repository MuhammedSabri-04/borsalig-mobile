---
tags: [borsalig, mobil, pdd, modül, piyasa]
---

# Piyasa ve varlık

**Durum:** Bu dosya iki parçada yazılır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Piyasalar ve varlık detayı** | 4 Piyasalar, 5 Varlık detayı | [P05](../prompts/P05_market.md) | Yazıldı (30 Ara) |
| **Yönetim: varlıklar, piyasa olayı, simülatör, duyuru yazma** | 16 Piyasa ve varlık yönetimi | [P13](../prompts/P13_market-management.md) | Yazıldı (1 Oca, [rapor](../prompts/raporlar/P13_rapor.md)) |

Her bölümde önce ilk parça, sonra "Yönetim (P13)" alt başlığıyla ikinci parça durur. Alt başlığı olmayan metin ilk parçanındır.

## 1. Amaç ve kapsam

Kullanıcı varlıkları arar, piyasaya ve sektöre göre süzer, fiyatların değişimini izler ve bir varlığın fiyat grafiğine bakar. Alım satım bu ekranlardan başlar. Bu modül ilk tam veri ekranıdır: sayfalı liste, periyodik yenileme ve biçimlendirme kalıpları burada kurulur, sonraki ekranlar bunları kullanır.

**Karşılanan gereksinimler:** FR-MKT-01…05 · FR-SIM-01 · FR-MOB-10, 14, 15 · NFR-MOB-01, 02, 11.

**Yönetim (P13):** Yetkili kullanıcı varlık ekler, düzenler, pasifleştirir, siler; piyasaya veya sektöre fiyat olayı uygular; simülatörü durdurur ve başlatır; duyuru yazar, düzenler, siler. FR-MKT-10…13 · FR-SIM-08…11 · FR-ANN-02…05 · FR-MOB-08, 09, 13, 14.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| "Al" ve "Sat" butonları, varlıktaki pozisyon (FR-TRD-17) | [trading.md](trading.md), P06 |
| "Takip listesine ekle" ve "Alarm kur" | P08 |
| Üst banttaki takip ve alarm kısayolları, bildirim zili | P08, P09 |
| Duyuruları okuma (FR-ANN-01) | P10, [dashboard.md](dashboard.md) |
| Piyasa ve sektör ekleme, düzenleme, silme | Mobilde yok, web arayüzünde (M26). Backend'deki altı uç (`POST`, `PUT`, `DELETE` `/admin/markets` ve `/admin/sectors`) bu yüzden mobilde çağrılmaz (09 bölüm 7) |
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

**Yönetim (P13)** (09 bölüm 5.4, 5.5 ve 5.12):

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `InstrumentCreateRequest` | `DtoInstrumentCreateIU` | `marketId`, `sectorId`, `symbol`, `name`, `initialPrice` |
| `InstrumentUpdateRequest` | `DtoInstrumentUpdateIU` | `name`, `sectorId`, `active`. Üçü de zorunludur |
| `SimulatorStatus` | `DtoSimulator` | `running` → `isRunning`, `intervalSeconds` |
| `MarketEventRequest` | `DtoMarketEventIU` | `target` → `targetType`, `targetId`, `percent` |
| `MarketEventTarget` (enum) | `targetType` | `market` (`MARKET`, "Piyasa"), `sector` (`SECTOR`, "Sektör") |
| `AnnouncementRequest` | `DtoAnnouncementIU` | `title`, `body`. Ekleme ve düzenlemede aynıdır |

`InstrumentFilter` `includeInactive` alanı alır, varsayılanı yanlıştır. `Announcement` P10'da yazılır.

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `markets` | Kod, saatler, komisyon oranı, aktiflik. `open` tabloda yoktur, backend saate göre hesaplar |
| `sectors` | Sektör süzgeci ve varlığın sektörü |
| `instruments` | Sembol, ad, güncel fiyat, aktiflik |
| `price_history` | Grafik. Dakikada bir kayıt, ayrıca her piyasa olayında bir kayıt yazılır |

**Yönetim (P13)** cihazda bir şey saklamaz. Backend'de `instruments` ve `announcements` satırlarını değiştirir; piyasa olayı `instruments.current_price`'ı günceller ve `price_history`'ye kayıt yazar. Simülatörün durumu tabloda değildir, sunucu yeniden başlayınca çalışır durumda olur.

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

### 16 Piyasa yönetimi (P13)

Geri oklu sayfa, Menü → Yönetim → "Piyasa yönetimi". Bantta başlığın altında sekmeler: "Varlıklar", "Piyasa olayı", "Duyurular". Kodu olmayan sekme çizilmez, tek sekme kaldıysa şerit de çizilmez. Sadece `MARKET_MANAGE` varsa sekme yoktur, sayfada "Piyasa ve sektör düzenleme web arayüzündedir" yazar.

**Varlıklar sekmesi**

| Öğe | Metin ve davranış |
|---|---|
| Süzgeçler | 4 Piyasalar'daki piyasa ve sektör süzgeci |
| Satır | Sembol, ad, altında piyasa kodu, fiyat, pasifse "Pasif". Sağda "⋮": "Düzenle", "Sil". İki koddan hiçbiri yoksa simge çizilmez |
| Altta | "Varlık ekle" |
| Boş | "Bu süzgece uyan varlık yok" · "Filtreleri temizle" |

Silme onayı: "AKBNK silinsin mi?" · "Varlık silinir. Bu işlem geri alınamaz." · "Varlığı sil". SnackBar "Varlık silindi". Backend 422 verirse ikinci diyalog açılır: başlık "Varlık silinemedi", metin backend'in mesajı, butonlar "Vazgeç" ve "Pasifleştir". Varlık zaten pasifse veya `INSTRUMENT_UPDATE` yoksa diyalogda sadece "Kapat" vardır.

**16 Varlık ekle** (zil yok)

| Öğe | Metin ve davranış |
|---|---|
| Alanlar | "Piyasa", "Sektör" (açılır liste, seçilene kadar "Seç") · "Sembol" (yardım: "Harf ve rakam, en fazla 20 karakter") · "Ad" · "Başlangıç fiyatı (₺)" (yardım: "Sonraki fiyatları simülatör belirler.") |
| Sembol | Yazarken büyük harfe döner, harf ve rakam dışı yazılmaz |
| Buton | "Varlığı ekle", istek sürerken "Varlık ekleniyor". Başarıda "Varlık eklendi" ve listeye dönülür |

**16 Varlık düzenle** (zil yok)

| Öğe | Metin ve davranış |
|---|---|
| Üstte | Sembol, ad ve güncel fiyat, salt okunur (`InstrumentSummary`) |
| Alanlar | "Ad", "Sektör", "Aktif" anahtarı (altında "Pasif varlığa emir verilemez.") |
| Buton | "Kaydet", istek sürerken "Kaydediliyor". Aktifken kapatıldıysa önce onay: "AKBNK pasifleştirilsin mi?" · "Bu varlığa emir verilemez. Sonra yeniden aktifleştirebilirsin." · "Pasifleştir" |

Başarıda "Varlık güncellendi" ve listeye dönülür.

**Piyasa olayı sekmesi**

| Öğe | Metin ve davranış |
|---|---|
| Simülatör | "Simülatör çalışıyor (5 sn'de bir)" ve "Durdur" · "Simülatör durduruldu" ve "Başlat". Onay yoktur, hemen geri alınabilir |
| Olay formu | "Piyasa olayı uygula" başlığı · "Piyasa" / "Sektör" seçimi · hedef listesi · "Artış" / "Düşüş" seçimi · "Yüzde değişim" (yardım: "En fazla 50. Virgülden sonra en fazla 2 hane.") |
| Buton | "Uygula", istek sürerken "Uygulanıyor" |
| Onay | "Olay uygulansın mı?" · "Bankacılık sektöründeki bütün varlıkların fiyatı %−5 değişecek." veya "Borsa İstanbul piyasasındaki …" · "Uygula" |
| Sonuç | "Piyasa olayı uygulandı, 2 varlığın fiyatı değişti" · 0 ise "Hedefte aktif varlık yok, fiyat değişmedi". Yüzde alanı boşalır, hedef kalır |

**Duyurular sekmesi**

| Öğe | Metin ve davranış |
|---|---|
| Satır | 3 Duyurular'daki satır, altında "Düzenle" ve "Sil" yazılı butonlar |
| Altta | "Yeni duyuru" |
| Boş | "Henüz duyuru yok" |
| Silme onayı | "Duyuru silinsin mi?" · "Bu işlem geri alınamaz." · "Duyuruyu sil". SnackBar "Duyuru silindi" |

**16 Duyuru yaz / düzenle** (zil yok)

| Öğe | Metin ve davranış |
|---|---|
| Üst bant | "Yeni duyuru" veya "Duyuruyu düzenle" |
| Alanlar | "Başlık" (yardım: "3 ile 100 karakter arası"), tek satır · "Metin", çok satırlı, altında "1.912 karakter kaldı". Sınır aşılınca "12 karakter fazla" |
| Buton | "Duyuruyu yayınla" / "Duyuru yayınlanıyor" · "Kaydet" / "Kaydediliyor". Başarıda "Duyuru yayınlandı" veya "Duyuru güncellendi" ve geri dönülür |

Ana sayfadaki duyuru bölümünün altında, `ANNOUNCEMENT_CREATE` olana "Yeni duyuru" bağlantısı da bu sayfayı açar.

**Tuvalden ayrılan yerler (16):** Yüzdenin işareti elle yazılmaz, "Artış" / "Düşüş" ile seçilir: bazı telefonların sayı klavyesinde eksi yoktur. Backend'e yine işaretli yüzde gider. Etkilenecek varlıklar tek tek yazılmaz (05 bölüm 14). Silmeden sonraki "Pasifleştir" önerisi tuvalde yoktur, FR-MKT-12 ister.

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

**Yönetim (P13):**

| İşlem | Kural |
|---|---|
| Yönetim listesi | Pasif varlıklar da istenir (`includeInactive=true`). Backend bunları sadece `INSTRUMENT_UPDATE` veya `INSTRUMENT_DELETE` olana verir: sadece ekleme yetkisi olan kullanıcı pasifleri görmez |
| Liste yenileme | 4 Piyasalar'daki gibi periyodik. Formdan dönünce kendiliğinden bir kez okunur, silinen satır hemen çıkar |
| Ekleme | Sembol ve adın boşlukları atılır. Piyasa ve sektör ayrı listelerdir, birbirini süzmez |
| Düzenleme | Değişmeyen alan da gönderilir. Fiyat, sembol ve piyasa değiştirilemez; fiyatı simülatör ve piyasa olayı değiştirir |
| "Pasifleştir" önerisi | Varlığın bugünkü adı ve sektörüyle `active: false` gönderir. Aynı diyalog onaydır, ikinci kez sorulmaz. SnackBar "Varlık pasifleştirildi", liste hemen bir kez okunur |
| Piyasa olayı | Sadece aktif varlıkları etkiler, yeni fiyatı backend hesaplar. Fiyat alarmları da bu anda denetlenir |
| Simülatör | Sekme her açıldığında durumu okunur, işlemden sonra işlemin cevabı kullanılır |
| Duyuru düzenleme | Yazanı ve yayın zamanı değişmez, "düzenlendi" eklenir. Kodu olan herkes herkesin duyurusunu düzenler |
| Karakter sayısı | Kırpılmış metnin `length`'i. Flutter'ın `maxLength`'i kullanılmaz: emojiyi tek sayar, backend daha çok sayar |
| Duyuru değişince | Duyurular listesi ve ana sayfadaki son üç duyuru yeniden okunur |
| Cevap gelmezse | İstek yinelenmez. Piyasa olayında iki kez uygulamak fiyatı iki kez değiştirirdi: kullanıcı önce fiyata bakar |

Backend'deki yazma işlemlerinden varlığın üçü, olay, simülatörün ikisi ve duyurunun üçü bu ekrandadır. Piyasa ve sektörün altı işlemi bilerek yoktur (M26).

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.4'tedir. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Piyasalar | `GET /markets` | — | `Market` listesi |
| Sektörler | `GET /sectors` | — | `Sector` listesi |
| Varlık listesi | `GET /instruments` | `market` (kod), `sector` (id), `q`, `page`, `size` | `Instrument` sayfası |
| Varlık | `GET /instruments/{id}` | — | `Instrument` |
| Fiyat geçmişi | `GET /instruments/{id}/prices` | `limit` 60, 240 veya 1000 | `PricePoint` listesi, eskiden yeniye |

- Boş süzgeç parametresi gönderilmez. `includeInactive` ekran 4'te gönderilmez.
- Ekran 4 üç isteği, ekran 5 üç isteği aynı anda başlatır, birbirini beklemez.

**Yönetim (P13)** (örnekler 09 bölüm 5.4, 5.5 ve 5.12):

| İşlem | Endpoint | Gönderilen | Dönen `data` |
|---|---|---|---|
| Liste | `GET /instruments` | ilk tablodaki parametreler ve `includeInactive=true` | `Instrument` sayfası |
| Varlık ekle | `POST /admin/instruments` | `InstrumentCreateRequest` | `Instrument` |
| Varlık düzenle | `PUT /admin/instruments/{id}` | `InstrumentUpdateRequest` | `Instrument` |
| Varlık sil | `DELETE /admin/instruments/{id}` | — | null |
| Simülatörün durumu | `GET /admin/simulator` | — | `SimulatorStatus` |
| Durdur, başlat | `POST /admin/simulator/pause`, `/resume` | gövde yok | `SimulatorStatus` |
| Piyasa olayı | `POST /admin/market-events` | `MarketEventRequest` | `affectedInstruments` |
| Duyuru yayınla | `POST /announcements` | `AnnouncementRequest` | `Announcement` |
| Duyuru düzenle | `PUT /announcements/{id}` | `AnnouncementRequest` | `Announcement` |
| Duyuru sil | `DELETE /announcements/{id}` | — | null |

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Kim açabilir | Değilse |
|---|---|---|
| 4 Piyasalar | Giriş yapmış herkes | Girişsizse Login |
| 5 Varlık detayı | Giriş yapmış herkes | Girişsizse Login |

- Dört rol de Piyasalar sekmesini görür. Bu parçada yetki koduna bağlı buton yoktur.
- Pasif piyasa listede sadece `MARKET_MANAGE` olana gelir, süzmeyi backend yapar. Mobil sadece `active` alanına bakıp "Pasif" yazar.

**Yönetim (P13):**

| Sayfa, sekme veya buton | Yetki kodu |
|---|---|
| 16 Piyasa yönetimi (menü öğesi ve sayfa) | Şu sekizinden biri: `INSTRUMENT_CREATE`, `INSTRUMENT_UPDATE`, `INSTRUMENT_DELETE`, `MARKET_EVENT_TRIGGER`, `ANNOUNCEMENT_CREATE`, `ANNOUNCEMENT_UPDATE`, `ANNOUNCEMENT_DELETE`, `MARKET_MANAGE` |
| "Varlıklar" sekmesi | `INSTRUMENT_*` kodlarından biri |
| "Piyasa olayı" sekmesi | `MARKET_EVENT_TRIGGER` |
| "Duyurular" sekmesi | `ANNOUNCEMENT_*` kodlarından biri |
| Varlık ekle · düzenle · sil | `INSTRUMENT_CREATE` · `INSTRUMENT_UPDATE` · `INSTRUMENT_DELETE` |
| Duyuru yaz · düzenle · sil | `ANNOUNCEMENT_CREATE` · `ANNOUNCEMENT_UPDATE` · `ANNOUNCEMENT_DELETE` |

Başlangıçta hepsi Admin'de ve Piyasa Yöneticisi'ndedir. Geliştirici modunda bütün sekmeler ve butonlar görünür. İzinsiz buton "geliştirici" etiketi taşır; izinsiz sekmenin ve menü seçeneğinin adı "(geliştirici)" ile biter. İstek 403 alır. Simülatörün durumunu okumak da `MARKET_EVENT_TRIGGER` ister: kodu olmayan, durum yerine hata görür, olay formu açıktır.

## 8. Hata yönetimi ve validasyon kuralları

İlk parçada form yoktur. Arama metni kısıtlanmaz, boşlukları backend atar.

| Durum | Nerede görünür |
|---|---|
| Liste veya varlık okunamadı (ilk yükleme) | `ErrorView`, "Tekrar dene" |
| Piyasalar veya sektörler okunamadı | Süzgecin yerinde "Süzgeç okunamadı" ve "Tekrar dene". Liste çalışmaya devam eder |
| Sonraki sayfa okunamadı | Listenin altında mesaj ve "Tekrar dene", yüklü satırlar kalır |
| Periyodik yenileme hatası | Son veri ve "Fiyatlar güncellenemiyor". İlk başarılı yenilemede kalkar |
| 404 (varlık silinmiş) | `ErrorView`, "Varlık bulunamadı". Ekran açıkken silinirse de eski fiyat yerine bu görünür |
| 401, 403 | Oturum katmanı işler (user-management.md bölüm 8) |

**Yönetim (P13), form kuralları.** Gönderince denetlenir, mesaj alanın altında görünür:

| Alan | Kural | Mesaj |
|---|---|---|
| Piyasa, Sektör | Seçilmiş | "Piyasa seç" · "Sektör seç" |
| Sembol | 1–20, A–Z ve rakam | "Sembol 1-20 karakter olmalı, sadece harf (A-Z) ve rakam içerebilir" |
| Ad | 1–100 karakter | "Varlık adı boş olamaz" · "Varlık adı en fazla 100 karakter olabilir" |
| Başlangıç fiyatı | En az 0,0001, en fazla 10 tam ve 4 ondalık hane | "Başlangıç fiyatı yaz" · "Başlangıç fiyatı en az 0,0001 olabilir" · "Başlangıç fiyatı en fazla 10 tam ve 4 ondalık haneli olabilir" |
| Hedef | Seçilmiş | "Piyasa seç" · "Sektör seç" |
| Yüzde | 0'dan büyük, en fazla 50, en fazla 2 ondalık | "Yüzde yaz" · "Yüzde 0 olamaz" · "Yüzde en fazla 50 olabilir" · "Yüzde en fazla 2 ondalık haneli olabilir" |
| Başlık | Kırpılmış 3–100 | "Başlık 3-100 karakter olmalı" |
| Metin | Kırpılmış 1–2.000 | "Metin boş olamaz" · "Metin en fazla 2000 karakter olabilir" |

Hata çıkınca ekran kayar, hatalı alan alttaki butonun arkasında kalmasın diye: varlık formlarında ilk hatalı alana, Piyasa olayı'nda hedefe veya yüzdeye, duyuru formunda formun başına. Varlık ve duyuru formlarında backend'in alan hatasında da kayar.

**Yönetim (P13), backend cevapları:**

| Durum | Nerede görünür |
|---|---|
| 409 "Bu sembol kayıtlı" | Sembol alanının altında |
| 400 alan listesi | İlgili alanın altında |
| 422 (silinemeyen varlık) | "Varlık silinemedi" diyaloğunda, mesaj aynen |
| 404 "Varlık bulunamadı", "Duyuru bulunamadı" (silme) | SnackBar'da mesaj, satır listeden kalkar |
| 404 (formda) | Butonun üstündeki kutuda |
| Simülatörün durumu okunamadı | Satırın yerinde mesaj ve "Tekrar dene". Olay formu çalışır |
| Ağ hatası | Formda kutuda, listede SnackBar'da. Alanlar dolu kalır |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Emir ([trading.md](trading.md)) | Varlık detayına "Al", "Sat" ve pozisyon satırını ekler. Emir ekranı `instrumentProvider` ve `marketsProvider`'ı kullanır |
| Portföy ([portfolio.md](portfolio.md)) | Pozisyona dokununca 5 Varlık detayı açılır. Yenileme kalıbı ortaktır |
| Lig (P07) | İzinli piyasa seçimi `marketsProvider`'dan |
| İzleme listesi ve alarm (P08) | Varlık detayına iki bağlantı, `InstrumentRow` ve `PriceText` |
| Dashboard (P10) | Piyasaların durumu, varlık satırları |
| Yönetim (P13) | `IInstrumentRepository` yazma metotları alır. Simülatör ve olay ayrı bir repository'dir (`ISimulatorRepository`) |
| Duyurular ([dashboard.md](dashboard.md)) | `Announcement`, `IAnnouncementRepository`, `announcementsProvider`, `AnnouncementRow` P10'da yazılır, P13 yazma metotlarını ekler |
| Alarm ([watchlist-alerts.md](watchlist-alerts.md)) | Piyasa olayı hedefe ulaşan alarmları tetikler, bildirim backend'den gelir |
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

**Yönetim (P13):**

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-MKT-10 | Form kuralları ve sınır değerler; küçük harf büyük olur; gövde; 409 alanın altında; başarıda liste yeniden okunur | Birim, widget |
| FR-MKT-11 | Üç alan birlikte gider; pasifleştirmede onay, aktifleştirmede yok; listede "Pasif" | Widget |
| FR-MKT-12 | Onay; satır kalkar; 422'de mesaj aynen ve "Pasifleştir"; pasif varlıkta veya kodu olmayanda öneri yok | Widget |
| FR-MKT-13, FR-SIM-11, FR-ANN-05 | Sekizin her biriyle görünen sekme ve butonlar; sadece `MARKET_MANAGE`'de metin; kodu olmayana menü öğesi yok; geliştirici modunda 403 | Birim, widget |
| FR-SIM-08 | Düşüşte eksi yüzde gider; sınırlar; onay cümlesi; sonuç 2 ve 0; onayda vazgeçince istek yok | Birim, widget |
| FR-SIM-09, 10 | Durum metni; "Durdur" ve "Başlat" cevaba göre değişir; iki dokunuşta tek istek | Widget |
| FR-ANN-02, 03 | Sayaç kırpılmış uzunlukla ve emojiyle; satır sonu korunur; düzenlemede form dolu; listeler yeniden okunur | Birim, widget |
| FR-ANN-04 | Onay; satır kalkar; 404'te mesaj ve satır kalkar | Widget |
| NFR-MOB-01 | Üç sekme ve dört form üç ölçüde ve 1,3 kat yazıda taşmaz; alçak ekranda hatalı alan görünür: varlık ve duyuru formunda, Piyasa olayı'nda | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** arama ve süzme, fiyatların okla değişmesi, grafik aralıkları ve dokunma, uçak modunda son verinin kalması, arkaya alıp öne getirme. Adımları P05'tedir. Varlık ekleme ve silme, piyasa olayının fiyatı ve alarmı etkilemesi, simülatörü durdurma, duyuru yazma P13'tedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → provider → `IMarketRepository` / `IInstrumentRepository` → `ApiClient`.
- Periyodik okunan her provider `PeriodicRefresh` mixin'ini kullanır (07 bölüm 5.8). Ekranda `Timer` ile istek atılmaz; ekrandaki tek `Timer` aramanın 400 ms beklemesidir.
- Süzgeç, provider'ın parametresidir (`family`). Süzgeç değişince eski provider kapanır, eski cevabı ayrıca elemek gerekmez.
- Yönü (`PriceDirection`) provider hesaplar, satır widget'ı sadece çizer. Satır yeniden çizilince ok kaybolmaz.
- Para, fiyat ve zaman metni sadece `core/utils/formatters.dart`'tan gelir. `toStringAsFixed` ekranda yazılmaz.
- `fl_chart` bu modülde sadece `price_chart.dart` içinde kullanılır, ekran `PricePoint` listesi verir.
- Yönetim (P13): Üç sekme üç ayrı widget'tır, açılmayan sekmenin isteği gitmez. Hangi sekmenin hangi kodla göründüğü tek listede durur, menü öğesi ve route aynı sekiz kodluk kümeyi kullanır.
- Yönetim (P13): Düzenleme sayfaları kaydı listeden alır (`extra`). Kayıtsız açılırsa Piyasa yönetimi'ne döner.
