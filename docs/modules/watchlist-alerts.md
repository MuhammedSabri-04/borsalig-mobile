---
tags: [borsalig, mobil, pdd, modül, izleme, alarm]
---

# İzleme listesi ve fiyat alarmı

**Durum:** Bu dosya tek parçadır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **İzleme listeleri ve alarmlar** | 17 İzleme listesi, 18 Fiyat alarmları, Takip listesine ekle, Alarm kur | [P08](../prompts/P08_watchlist-alerts.md) | Yazıldı (31 Ara) |

## 1. Amaç ve kapsam

Kullanıcı ilgilendiği varlıkları listelerde toplar ve bir fiyata gelince haber almak için alarm kurar. İkisi de kişiseldir, portföyü ve ligi etkilemez. Ekran 17'nin arayüzdeki adı "Takip ettiklerim"dir (M32).

**Karşılanan gereksinimler:** FR-WCH-01…06, 08 · FR-ALR-01, 03…07, 09 · FR-MKT-04 (varlık detayındaki iki bağlantı) · FR-MOB-08, 09, 13, 14 · INV-07. FR-WCH-07, FR-ALR-02 ve FR-ALR-08'in mobilde karşılığı yoktur (02).

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Alarm tetiklenince gelen bildirim, zil | P09 |
| Ana sayfadaki "takip ettikleri" bölümü | P10 |
| Alarmı düzenleme veya yeniden etkinleştirme | Yok (M25). Silinip yenisi kurulur |
| Alarmın ne zaman tetikleneceğini hesaplama | Yok, backend denetler |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.9 ve 5.10 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Watchlist` | `DtoWatchlist` | `id`, `name`, `items` |
| `WatchlistItem` | `DtoWatchlistItem` | `instrumentId`, `symbol`, `name`, `currentPrice` (double), `active` |
| `PriceAlert` | `DtoAlert` | `id`, `instrumentId`, `symbol`, `name`, `condition` → `conditionCode`, `targetPrice` (double), `active`, `createdAt`, `triggeredAt` (null olabilir) |
| `AlertRequest` | `DtoAlertIU` | `instrumentId`, `condition`, `targetPrice` |
| `AlertCondition` (enum) | `AlertCondition` | `above` `ABOVE` "Fiyat üstüne çıkınca", `below` `BELOW` "Fiyat altına inince" |

| Getter | Değer |
|---|---|
| `Watchlist.contains(instrumentId)` | Varlık bu listede mi |
| `PriceAlert.conditionLabel` | Koşulun Türkçesi, bilinmeyen koşulda kodun kendisi |
| `PriceAlert.statusLabel` | `active` ise "Aktif", değilse "Tetiklendi" |

`WatchlistItem`'da piyasa ve sektör yoktur. Satırda bu yüzden piyasa kodu yazılmaz.

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Son seçilen liste de cihaza yazılmaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `watchlists` | Listenin adı, kullanıcıda benzersiz |
| `watchlist_items` | Listedeki varlıklar |
| `price_alerts` | Koşul, hedef, durum, kurulma ve tetiklenme zamanı |
| `instruments` | Sembol, ad, güncel fiyat, `active` |

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 17 Takip ettiklerim (`/watchlists`)

Menü → İşlemler → "Takip ettiklerim" ve Piyasalar'ın üst bandındaki kısayol. Alt menüsüz sayfa.

| Öğe | Metin ve davranış |
|---|---|
| Liste sekmeleri | Her liste bir sekme, oluşturulma sırasıyla. Sığmazsa yana kayar |
| Liste satırı | "4 varlık" ve "Listeyi düzenle" menüsü: "Yeniden adlandır", "Sil" |
| Varlık satırı | Sembol, ad, güncel fiyat; `active` false ise "Pasif" rozeti. Dokununca 5 Varlık detayı |
| Listeden çıkarma | Satırı sola kaydırınca veya "⋮" menüsünde "Listeden çıkar". Onay sorulmaz. Kaydırınca altta kırmızı zemin ve "Çıkar" görünür; cevap beklenirken satır çekili durur ve "Çıkarılıyor" yazar |
| Çıkarma mesajı | "THYAO, Favoriler listesinden çıkarıldı" ve "Geri al". Geri al varlığı aynı listeye yeniden ekler |
| Alt çubuk | Çerçeveli "Yeni liste", dolu "Varlık ekle" (4 Piyasalar'a gider) |

| Durum | Görünen |
|---|---|
| Hiç liste yok | "Henüz listen yok" · "Liste oluştur" butonu. Alt çubuk yoktur |
| Liste boş | "Bu listede varlık yok, Piyasalar'dan ekleyebilirsin" |
| Aşağı çekme | "Fiyatlar yenileniyor" |
| Yenileme hatası | Son liste kalır, üstte "Fiyatlar güncellenemiyor" |

**Ad penceresi** ("Yeni liste" ve "Yeniden adlandır"): tek alan, "Liste adı". Butonlar "Vazgeç" ve "Listeyi oluştur" / "Adı kaydet". Hata alanın altında çıkar, pencere açık kalır. Yeni liste oluşunca seçili olur. Bu ikisi bilerek ayrı sayfa değildir (02, FR-WCH-01).

**Silme onayı:** "Liste silinsin mi?" · "Liste ve içindeki varlıklar listeden kalkar, varlıklar etkilenmez." · "Listeyi sil". Ardından ilk liste seçilir.

Mesajlar: "Liste oluşturuldu", "Listenin adı değişti", "Liste silindi".

### 5 Varlık detayı: iki bağlantı

Sektör satırının altında "Takip listesine ekle" (`WATCHLIST_MANAGE`) ve "Alarm kur" (`ALERT_MANAGE`). Varlık pasifse "Alarm kur" çizilmez, "Takip listesine ekle" kalır (S15).

### Takip listesine ekle (`/instruments/:id/watchlist`)

Alt menüsüz form sayfası. Üstte varlık özeti: sembol, ad, güncel fiyat.

| Öğe | Metin ve davranış |
|---|---|
| Liste seçenekleri | Tek seçim. Varlığın zaten bulunduğu liste seçilemez ve yanında "Listede var" yazar. İlk uygun liste seçili gelir |
| "Yeni liste" | Aynı ad penceresi. Oluşan liste seçili olur. "Liste oluşturuldu" burada yazılmaz: mesaj, sıradaki adım olan butonun üstünü kapatırdı |
| Buton | "Favoriler listesine ekle" / "Ekleniyor". Uygun liste yoksa kapalı ve "Listeye ekle" yazar |

Başarıda "THYAO, Favoriler listesine eklendi" ve geldiği sayfa. Hiç liste yoksa 17'deki boş durum görünür.

### Alarm kur (`/instruments/:id/alert`)

Alt menüsüz form sayfası. Üstte aynı varlık özeti.

| Öğe | Metin ve davranış |
|---|---|
| Koşul | "Fiyat üstüne çıkınca", "Fiyat altına inince". İlki seçili gelir |
| "Hedef fiyat" | Ondalık alan, boş gelir |
| Not | "Alarm, fiyat bir sonraki değiştiğinde denetlenir." Piyasa kapalıysa ek olarak "Piyasa kapalı, alarm genelde açılışı bekler." |
| Buton | "Alarm kur" / "Alarm kuruluyor" |

Başarıda "Alarm kuruldu" ve geldiği sayfa.

### 18 Fiyat alarmları (`/alerts`)

Menü → İşlemler → "Fiyat alarmları" ve üst banttaki kısayol. Alt menüsüz sayfa.

| Öğe | Metin ve davranış |
|---|---|
| Satır | "BTC  Fiyat üstüne çıkınca", hedef fiyat, rozet: "Aktif" yeşil, "Tetiklendi" gri. Altında "Kuruldu 24.12.2026 13:48", tetiklendiyse "Tetiklendi 24.12.2026 14:12". Tetiklenen satır soluktur. Dokununca 5 |
| "⋮" menüsü | "Sil" → "Alarm silinsin mi?" · "BTC alarmı silinir." · "Alarmı sil". Ardından "Alarm silindi" |
| "Yeni alarm" | Altta dolu buton, 4 Piyasalar'a gider: alarm varlık detayından kurulur |

| Durum | Görünen |
|---|---|
| İlk yükleme | İskelet satırlar |
| Boş | "Henüz alarmın yok" · "Varlık detayından alarm kurabilirsin" |
| Aşağı çekme | "Alarmlar yenileniyor" |
| Yenileme hatası | Son liste kalır, üstte "Alarmlar güncellenemiyor" |

### Üst bant kısayolları

| Simge | `tooltip` | Nerede | Yetki |
|---|---|---|---|
| Takip | "Takip ettiklerim" | Piyasalar | `WATCHLIST_MANAGE` |
| Alarm | "Fiyat alarmları" | Ana sayfa, Piyasalar, Portföy, Takip ettiklerim | `ALERT_MANAGE` |

**Alçak ekran** (yatay telefon): 17 ve 18'in alt butonları sabit durmaz, listenin üstünde onunla birlikte kayar. Yoksa satırlara yer kalmazdı.

**Tuvalden ayrılan yerler:** Alarmda "Yeni alarm" butonu ve notlar 02'den gelir, tuvalde yoktur. Satır menüsü kaydırmanın yanında her zaman bulunur, çünkü ekran okuyucuyla kaydırma yapılamaz.

## 5. Kullanıcı işlemleri ve iş kuralları

| Kural | Ayrıntı |
|---|---|
| Seçili liste ekranındır | Ekran kapanınca unutulur. Seçili liste silinirse veya cevapta yoksa ilk liste gösterilir |
| Sıra backend'indir | Listeler oluşturulma, varlıklar sembol, alarmlar kurulma sırasıyla gelir. Mobil dizmez |
| Mobil koşula bakmaz | Hedefi fiyatla karşılaştırıp uyarmaz veya engellemez. Kurulurken koşul sağlansa da alarm sonraki fiyat değişiminde tetiklenir (FR-ALR-05) |
| Pasif varlık | Listede kalır ve eklenebilir. Alarm kurulamaz; varlık aktif ama piyasası pasifse de 422 döner (S15) |
| Çıkarma bekletilir | Satır backend cevabından sonra kalkar. Hata olursa yerine döner |
| "Geri al" yeni bir istektir | Satır sembol sırasındaki yerine gelir |
| Tetiklenen alarm silinebilir | Bildirimi kalır |

**Yenileme:** İki ekran da açılınca, aşağı çekince ve bu modülün yazma işlemlerinden sonra okunur. Alarmlar periyodik değildir. Listeler P10'dan beri ayrıca 60 saniyede bir okunur (03 bölüm 7): ana sayfa aynı veriyi gösterir ve bellekte kalır, yoksa orada bayatlardı.

## 6. API / backend iletişimi

Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Listeler | `GET /watchlists` | — | `Watchlist` listesi, sayfasız |
| Liste oluştur | `POST /watchlists` | `{"name": "…"}` | `Watchlist` |
| Adını değiştir | `PUT /watchlists/{id}` | `{"name": "…"}` | `Watchlist` |
| Liste sil | `DELETE /watchlists/{id}` | — | null |
| Varlık ekle | `POST /watchlists/{id}/items` | `{"instrumentId": 1}` | `Watchlist` |
| Varlık çıkar | `DELETE /watchlists/{id}/items/{instrumentId}` | — | null |
| Alarmlar | `GET /alerts` | `page`, `size` | `PriceAlert` sayfası, yeniden eskiye |
| Alarm kur | `POST /alerts` | `AlertRequest` | `PriceAlert` |
| Alarm sil | `DELETE /alerts/{id}` | — | null |

Varlık özeti ve piyasanın durumu yeni istek değildir: `instrumentProvider(id)` ve `marketsProvider` kullanılır.

## 7. Authentication ve authorization gereksinimleri

| Sayfa veya buton | Yetki kodu | Ek koşul |
|---|---|---|
| 17, Takip listesine ekle, takip kısayolu | `WATCHLIST_MANAGE` | — |
| 18, Alarm kur, alarm kısayolu | `ALERT_MANAGE` | — |
| Varlık detayında "Alarm kur" | `ALERT_MANAGE` | Varlık aktif |

- Başlangıç eşlemesinde iki kod da sadece Yatırımcı'dadır. Diğer roller menü öğelerini, kısayolları ve bağlantıları görmez.
- Listeler ve alarmlar kişiseldir. Başkasının id'siyle gelen isteği backend 403 ile reddeder; mobil sadece kendi listesinden gelen id'leri kullanır (INV-07).
- **Geliştirici modu:** gizli öğeler "geliştirici" işaretiyle görünür. Sayfa açılınca okuma isteği 403 alır, mesajı gösterilir.

## 8. Hata yönetimi ve validasyon kuralları

**Form (sadece kolaylık, kuralın sahibi backend):**

| Alan | Kural | Mesaj |
|---|---|---|
| Liste adı | Boşluksuz 1–50 karakter | "Liste adı boş olamaz" · "Liste adı en fazla 50 karakter olabilir" |
| Hedef fiyat | Sayı | "Hedef fiyat yaz" |
| Hedef fiyat | En az 0,0001 | "Hedef fiyat en az 0,0001 olabilir" |
| Hedef fiyat | En fazla 10 tam ve 4 ondalık hane | "Hedef fiyat en fazla 10 tam ve 4 ondalık haneli olabilir" |

**Backend'in cevabı:**

| Durum | Nerede görünür |
|---|---|
| 400 alan hatası (`name`, `targetPrice`, `condition`) | Alanın altında, aynen |
| 409 "Bu adla bir listeniz var" | Ad penceresinde, alanın altında |
| 409 "Bu varlık listede zaten var" | Butonun üstünde, `InfoBox`. Listeler yeniden okunur |
| 422 "Bu varlık pasif, alarm kurulamaz" | Butonun üstünde, `InfoBox` |
| Çıkarma, silme veya "Geri al" 404 ya da 409 | SnackBar, liste yeniden okunur |
| Liste veya alarmlar okunamadı | `ErrorView`, "Tekrar dene". Elle yenilemede son veri kalır |
| Yazma isteğine cevap gelmedi | "Sunucudan cevap gelmedi. İşlem yapılmış olabilir." Liste yeniden okunur, istek yinelenmez |
| 401, 403 | Oturum katmanı gösterir (user-management.md bölüm 8) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Piyasa ([market.md](market.md)) | Varlık detayındaki iki bağlantı, `InstrumentRow`, `PriceText`, `instrumentProvider`, `marketsProvider` |
| Bildirim (P09) | "Fiyat alarmı" bildirimi 18'i açar |
| Dashboard (P10) | `watchlistsProvider`. P10'da 60 saniyelik yenilemeye geçer, ana sayfadaki fiyatlar bayatlamasın |
| Bütün ekranlar | "Geri al" için mesaj altyapısına eylem eklenir (`AppMessage`) |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-WCH-01, 03 | Ad kuralları; 409 pencerede kalır; yeni liste seçili olur | Birim, widget |
| FR-WCH-02 | Sekmeler, varlık sayısı, "Pasif" rozeti, iki boş durum, aşağı çekme | Widget |
| FR-WCH-04 | Onay; vazgeçince istek yok; silinince ilk liste seçili | Widget |
| FR-WCH-05 | Bulunduğu liste seçilemez; mesaj; pasif varlık eklenir; 409 | Widget |
| FR-WCH-06 | Kaydırma ve menü; "Geri al" yeniden ekler; mesaj kendiliğinden kapanır; hata satırı geri getirir | Widget |
| FR-ALR-01 | Hedef kuralları; gövde; 422 mesajı; pasif varlıkta bağlantı yok | Birim, widget |
| FR-ALR-03, 04, 06 | "Tetiklendi" ve zamanı; düzenleme yok; sayfalı liste; boş durum | Widget |
| FR-ALR-05 | İki not; hedef zaten sağlanıyorken uyarı yok, istek gider | Widget |
| FR-ALR-07 | Onay ve silme, tetiklenmiş alarm da silinir | Widget |
| FR-WCH-08, FR-ALR-09, FR-MOB-08, 09 | Dört rol: menü, kısayol, bağlantı; dört yolun koruması | Router, widget |
| FR-MOB-13 | Geliştirici modunda öğeler işaretli, 403 mesajı | Widget |
| FR-MOB-14 | Alarmlar sayfalı | Widget |
| FR-MKT-04 | Varlık detayında iki bağlantı | Widget |
| NFR-API-03 | Bilinmeyen alarm koşulu | Birim |
| NFR-MOB-01, 02 | Dört sayfa üç ölçüde ve 1,3 kat yazıda; yükleniyor, hata, boş | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** liste oluşturma, ekleme, çıkarma, "Geri al"; fiyata yakın alarmın tetiklenmesi (P08 adım 8).

## 11. Kodlama standartları ve mimari kurallar

- Yollar [07](../07-coding-standards.md) bölüm 3'e göredir. İzleme ve alarm ayrı dosyalardır: `IWatchlistRepository`, `IAlertRepository`; `watchlist_providers.dart`, `alert_providers.dart`; ekranlar `lib/screens/watchlist/` ve `lib/screens/alerts/`.
- Yazma işlemleri `watchlistActionsProvider` ve `alertActionsProvider`'dan geçer (P06'daki `orderActionsProvider` kalıbı).
- Ondalık alan P07'nin `decimalInputFormatters` ve `parseDecimal`'ını kullanır.
- Her Dart dosyasının ilk satırı `// P08 – …`.
