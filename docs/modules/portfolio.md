---
tags: [borsalig, mobil, pdd, modül, portföy]
---

# Portföy

**Durum:** Bu modül tek parçadır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Portföy ve işlem geçmişi** | 8 Portföy, 7 Emirlerim ("İşlemler" sekmesi) | [P06](../prompts/P06_trading.md) | Yazıldı (30 Ara) |

Ana sayfadaki portföy özeti P10'da eklenecek.

## 1. Amaç ve kapsam

Kullanıcı kişisel portföyünün ve lig portföylerinin değerini, nakit durumunu, pozisyonlarını ve gerçekleşen işlemlerini görür. Bütün değerleri backend hesaplar (B11).

**Karşılanan gereksinimler:** FR-PRT-01…05, 07, 08 · FR-TRD-04, 06, 25, 26 · FR-LGE-09, 16, 18, 21, 23, 25 (portföye etkisi) · FR-MOB-10, 14 · INV-01, 02, 03, 07.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Emir verme, emir listesi, iptal | [trading.md](trading.md), P06 |
| Lig kurma, katılma, ayrılma, sıralama | P07 |
| Ana sayfadaki portföy özeti | P10 |
| Üst banttaki alarm kısayolu ve zil | P08, P09 |
| Özetle listeyi yan yana gösteren tablet düzeni | Yapılmadı (M41) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.7 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `PortfolioSummary` | `DtoPortfolioSummary` | `id`, `leagueId`?, `leagueName`?, `leagueStatus`?, `leftAt`?, `totalValue` |
| `Portfolio` | `DtoPortfolio` | `id`, `cashBalance`, `reservedCash`, `availableCash`, `holdingsValue`, `totalValue`, `startingBalance`, `profitLoss`, `holdings` |
| `Holding` | `DtoHolding` | `instrumentId`, `symbol`, `name`, `marketCode`, `quantity`, `reservedQuantity`, `availableQuantity`, `avgCost`, `currentPrice`, `marketValue`, `profitLoss`, `profitLossPercent` |
| `Trade` | `DtoTrade` | `id`, `orderId`, `instrumentId`, `symbol`, `side`, `quantity`, `price`, `commission`, `executedAt` |

`LeagueStatus`: `PENDING` "Başlamadı" · `ACTIVE` "Devam ediyor" · `FINISHED` "Bitti". P07 aynı enum'u kullanır.

**`PortfolioSummary`'nin hazır cevapları:**

| Alan | Değer |
|---|---|
| `name` | "Kişisel portföy" (`leagueId` boşsa) veya lig adı |
| `statusLabel` | `leftAt` doluysa "Ayrıldın", değilse lig durumunun etiketi. Kişisel portföyde yoktur |
| `canTrade` | Kişisel portföy, ya da `ACTIVE` ve `leftAt` boş |
| `notice` | Bölüm 4'teki bilgi kutusunun metni, gerekmiyorsa null |

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `portfolios` | Nakit, bloke nakit, başlangıç bakiyesi. `league_id` boşsa kişisel portföydür |
| `holdings` | Pozisyon: adet, bloke adet, ortalama maliyet. Adet 0'a inince satır silinir |
| `trades` | İşlem geçmişi |
| `leagues`, `league_members` | Lig adı, durumu ve ayrılma zamanı |

Toplam varlık, hisse değeri ve kâr/zarar tabloda yoktur, backend her cevapta güncel fiyatla hesaplar.

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 8 Portföy

Alt menünün üçüncü sekmesi.

| Öğe | Metin ve davranış |
|---|---|
| Üst bant | "Portföy", altında portföy seçici, büyük toplam varlık ve kâr/zarar |
| Kâr/zarar | "Kâr +976,02 ₺" (kehribar), "Zarar −514,52 ₺" (beyaz), "Kâr/zarar 0,00 ₺". Yeşil ve kırmızı petrol zeminde okunmaz, anlamı kelime taşır. Yüzde yoktur, API göndermez |
| Özet kutusu | "Hisse değeri", "Nakit", "Bloke", "Kullanılabilir nakit" (kalın), "Başlangıç bakiyesi". Bloke 0 olsa da yazılır |
| "İşlem geçmişi" | Emirlerim'i "İşlemler" sekmesiyle açar |
| Pozisyon satırı | Sembol, "120 adet" (bloke varsa "120 adet, 10 bloke"), "Maliyet 151,20, şimdi 158,20". Sağda piyasa değeri ve "+840,00 ₺ (+%4,63)" |
| Satıra dokunma | 5 Varlık detayı |
| Satırdaki "⋮" | "THYAO seçenekleri": "Al", "Sat". Emir ekranı bu portföy seçili açılır |

**Bilgi kutuları** (özetin altında, portföye göre):

| Portföy | Kutu |
|---|---|
| Lig başlamadı | "Bu portföyle emir verilemez. Lig henüz başlamadı." |
| Ayrılınan lig | "Bu portföyle emir verilemez. Bu ligden ayrıldın." |
| Biten lig | "Bu lig bitti. Portföy değeri güncel fiyatla değişir, lig sonucun sıralamada sabittir." |

| Durum | Görünen |
|---|---|
| İlk yükleme | Gösterge ve "Yükleniyor" |
| Hata | `ErrorView`, "Tekrar dene" |
| Pozisyon yok | Özet görünür. Altında "Henüz pozisyonun yok" · "Piyasalar'dan alım yapabilirsin." Emir verilebilen portföyde "Piyasalara git" |
| Elle yenileme | Şerit, "Portföy yenileniyor" |
| Periyodik yenileme hatası | Son değerler kalır, "Fiyatlar güncellenemiyor" |

### 7 Emirlerim, "İşlemler" sekmesi

Aynı portföy seçici kullanılır, durum süzgeci yoktur.

- Satır: sembol, "Alım, 5 adet", zaman. Sağda fiyat ve "Komisyon 17,30 ₺".
- Boş: "Henüz gerçekleşen işlem yok" · "Gerçekleşen alım ve satımların burada listelenir."

### Portföy seçici

Ekran 6, 7 ve 8'de aynıdır. Kişisel portföy ilk sıradadır, ardından lig portföyleri API'nin sırasıyla ve durum etiketiyle gelir. Tek portföy varsa seçici yine görünür, açılır liste tek satırdır. Uzun lig adı kısalır, etiket tam yazılır.

**Yatay telefon ve büyük yazı:** Ekranın tamamı kaydırılır, bant sabit kalmaz. Pozisyon satırında yer yetmezse değer ve kâr/zarar alt satıra iner, tutar kısaltılmaz.

**Tuvalden ayrılan yerler:** "⋮" menüsü ve "İşlem geçmişi" tuvalde yoktur, 02 ekran 8 istediği için eklendi.

## 5. Kullanıcı işlemleri ve iş kuralları

| Kural | Ayrıntı |
|---|---|
| Seçili portföy | Oturum boyunca hatırlanır; ekran 5, 6, 7 ve 8'de ortaktır. Cihaza yazılmaz |
| Başlangıç seçimi | Kişisel portföy |
| Kullanıcı değişince | Seçim sıfırlanır (FR-MOB-07) |
| Seçili portföy kaybolursa | Kullanıcı ligden çıkarıldı veya lig silindi. Kişisel portföye dönülür. Emir formunda dönülmez (trading.md bölüm 5) |
| Seçili portföy 404 verirse | Portföy listesi yenilenir, sonra yukarıdaki kural işler |
| Hesap | Mobil hiçbir değeri toplamaz, düzeltmez veya gizlemez. Eksi nakit gelirse eksi yazılır (INV-01) |

**Periyodik yenileme (FR-MOB-10):** Seçili portföy ayardaki 3 veya 5 saniyede bir, portföy listesi 60 saniyede bir okunur (lig durumu için). İkisi de sadece ekran görünürken. İşlem geçmişi periyodik okunmaz.

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.7'dedir. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Portföyler | `GET /portfolios` | — | `PortfolioSummary` listesi, sayfasız |
| Portföy | `GET /portfolios/{id}` | — | `Portfolio` |
| İşlemler | `GET /portfolios/{id}/trades` | `page`, `size` | `Trade` sayfası, yeniden eskiye |

`leagueId` parametresi bu modülde kullanılmaz (P07).

## 7. Authentication ve authorization gereksinimleri

| Sayfa veya buton | Gereken kod | Ek koşul |
|---|---|---|
| 8 Portföy ve alt menü sekmesi | `PORTFOLIO_READ` | — |
| 7 "İşlemler" | `PORTFOLIO_READ` | — |
| "⋮" menüsü | `ORDER_CREATE` | `canTrade` |

- İzleyici, Piyasa Yöneticisi ve Admin sekmeyi görmez.
- Kullanıcı sadece kendi portföylerini listede görür. Mobil başka bir portföy id'si istemez (INV-07); bunun kontrolü backend'dedir (FR-PRT-06).
- Geliştirici modunda sekme görünür, istek 403 alır ve backend'in mesajı hata ekranında yazar.

## 8. Hata yönetimi ve validasyon kuralları

Bu modülde form yoktur.

| Durum | Nerede görünür |
|---|---|
| Portföy listesi veya portföy okunamadı (ilk yükleme) | `ErrorView`, "Tekrar dene" ikisini de yeniden okur |
| Periyodik yenileme hatası | Son değerler ve "Fiyatlar güncellenemiyor" |
| 404 "Portföy bulunamadı" | Liste yenilenir, kişisel portföy açılır, mesaj "Portföy bulunamadı" |
| Sonraki işlem sayfası okunamadı | Listenin altında mesaj ve "Tekrar dene" |
| 401, 403 | Oturum katmanı (user-management.md bölüm 8) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Emir ([trading.md](trading.md)) | Emir ve iptal portföyü yeniler. Seçici ve seçili portföy ortaktır |
| Piyasa ([market.md](market.md)) | Pozisyon varlık detayını açar. Yenileme ve sayfalama kalıpları oradan |
| Lig (P07) | Katılma, ayrılma ve silme portföy listesini yeniler. Lig detayı "Portföyüm" ile bu ekranı o portföy seçili açar |
| Dashboard (P10) | Kişisel portföy `portfoliosProvider`'dan, kâr/zarar ve nakit `portfolioProvider`'dan |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-PRT-01 | Yeni kullanıcı: 100.000,00 ₺, pozisyon yok, "Piyasalara git" | Widget |
| FR-PRT-02, FR-LGE-25 | Ad, etiket ve `canTrade`: kişisel, üç lig durumu, ayrılınan lig | Birim |
| FR-PRT-02 | Seçim ekran 7 ve 8'de ortak; kullanıcı değişince sıfırlanır | Provider, widget |
| FR-PRT-03, 05, INV-03 | Özetin bütün değerleri cevaptaki gibi; tutarsız cevap da olduğu gibi | Widget |
| FR-PRT-04 | Kâr, zarar ve sıfırın yazımı | Widget |
| FR-TRD-04, 06, 26, INV-02 | Ortalama maliyet, bloke adet; yenilemede pozisyon kalkar | Widget |
| FR-TRD-25, INV-01 | Bloke 0 da yazılır; eksi nakit eksi yazılır | Widget |
| FR-LGE-16, 18, 23 | Biten, başlamamış ve ayrılınan ligde bilgi kutusu, "⋮" yok | Widget |
| FR-LGE-09, 21 | Seçili portföy 404: liste yenilenir, kişisel portföy açılır | Widget |
| FR-PRT-07, FR-MOB-14 | İşlem satırları, boş durum, sonraki sayfa | Widget |
| FR-PRT-08, FR-MOB-08 | İzleyicide sekme ve menü öğesi yok, sayfa Dashboard'a döner | Widget |
| FR-MOB-10 | Aralıkla yenilenir, başka sekmede durur | Widget |
| NFR-MOB-01 | Dört ölçüde taşma yok; uzun lig adı, sekiz haneli tutar | Widget |

INV-07'nin mobil testi yoktur (trading.md bölüm 10).

**Emülatörde, canlı backend'le [İNSAN]:** alım ve satımdan sonra nakit, bloke ve pozisyonun değişmesi. Adımları P06'dadır.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → provider → `IPortfolioRepository` → `ApiClient`.
- Seçili portföyün id'sini tutan provider `autoDispose` değildir, çünkü ekranlar arasında yaşar. Kullanıcı id'sini izler ve kullanıcı değişince kendiliğinden sıfırlanır.
- Ekranlar seçili id'yi değil, listeyle eşleşmiş portföyü okur. Böylece kaybolan portföy için istek atılmaz.
- `profitLoss`'un işareti sadece renk ve kelime seçmek için okunur.
