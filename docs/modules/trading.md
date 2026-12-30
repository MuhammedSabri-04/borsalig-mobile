---
tags: [borsalig, mobil, pdd, modül, emir]
---

# Emir

**Durum:** Bu modül tek parçadır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Emir verme ve Emirlerim** | 6 Emir ver, Emir sonucu, 7 Emirlerim ("Emirler" sekmesi), 5 Varlık detayındaki "Al" ve "Sat" | [P06](../prompts/P06_trading.md) | Yazıldı (30 Ara) |

Ekran 7'nin "İşlemler" sekmesi ve ekran 8 [portfolio.md](portfolio.md)'dedir.

## 1. Amaç ve kapsam

Yatırımcı bir varlık için alım veya satım emri verir, sonucunu görür, verdiği emirleri izler ve bekleyen emrini iptal eder. Emir kuralları (bakiye, komisyon, lig, piyasa saati) backend'dedir. Mobil emri gönderir ve backend'in kararını gösterir.

**Karşılanan gereksinimler:** FR-TRD-01…03, 05, 07…15, 17, 18, 22, 23, 25, 26, 29 · FR-MKT-07 · FR-LGE-18 · FR-MOB-08, 13, 14 · INV-02, 06, 07, 08.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Portföy değerleri, pozisyonlar, işlem geçmişi | [portfolio.md](portfolio.md), P06 |
| Emir gerçekleşti ve reddedildi bildirimleri | P09 |
| Geliştirici modunun anahtarı | P10. P06'da sadece testle denenir |
| Lig portföyünün izinli piyasalarını seçicide yazmak (FR-TRD-15 önerisi) | Yapılmaz. Lig detayı için ek istek ister, 422 mesajı zaten söyler |
| Limit emir | Kapsam dışı (FR-TRD-09) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.6 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Order` | `DtoOrder` | `id`, `portfolioId`, `instrumentId`, `symbol`, `side`, `quantity`, `status`, `createdAt` · null olabilen: `price`, `commission`, `executedAt`, `rejectReason`, `reservedAmount`, `reservedQuantity` |
| `OrderRequest` | `DtoOrderIU` | `portfolioId`, `instrumentId`, `side`, `quantity`. `type` her zaman `MARKET` yazılır |

| Enum | Değerler ve etiketleri |
|---|---|
| `OrderSide` | `BUY` "Alım" · `SELL` "Satım" |
| `OrderStatus` | `PENDING` "Bekliyor" (sarı) · `FILLED` "Gerçekleşti" (yeşil) · `REJECTED` "Reddedildi" (kırmızı) · `CANCELLED` "İptal edildi" (gri) |

Model ham kodu da saklar. Bilinmeyen değer gelirse etiket yerine kod, gri rozetle yazılır (07 bölüm 5.1).

**Hangi alan ne zaman dolu:**

| Durum | Dolu alanlar |
|---|---|
| `FILLED` | `price`, `commission`, `executedAt` |
| `PENDING` | Alımda `reservedAmount`, satışta `reservedQuantity` |
| `REJECTED` | `rejectReason` |
| `CANCELLED` | Hiçbiri |

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `orders` | Bütün emirler. Reddedilen emir de saklanır |
| `trades` | Gerçekleşen emrin işlemi. Bir emre en çok bir işlem |
| `portfolios`, `holdings` | Bakiye, adet ve blokaj. Emirle aynı transaction'da değişir |
| `instruments`, `markets` | Fiyat, komisyon oranı, saatler |

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 5 Varlık detayına eklenenler

- Altta sabit çubuk: çerçeveli "Sat", dolu "Al". Yetkisi olmayanda çubuk hiç çizilmez.
- Varlık pasifse çubuk yoktur. Piyasa kapalıyken vardır, emir kuyruğa girer.
- Elinde varsa bilgi satırlarının üstünde: "Kişisel portföyünde 80 adet" veya "Kampüs Ligi portföyünde 80 adet" (portfolio.md bölüm 5'teki seçili portföy).

### 6 Emir ver

Geri oklu ayrı sayfadır. Başlık "THYAO emri", altında "Son fiyat 318,40 ₺" ve "BIST açık".

| Öğe | Metin ve davranış |
|---|---|
| Yön | İki sekme: "Alım", "Satım". Açılışta basılan butonun yönü seçilidir |
| Kapalı piyasa | Sarı kutu: "Piyasa kapalı. Emrin bekleyen emir olarak kuyruğa alınır ve piyasa açılınca sırayla gerçekleşir. Şimdiki fiyattan değil, açılış fiyatından gerçekleşir. Bekleyen emir tutarı veya adedi bloke edilir." |
| Portföy | Seçici, sadece emir verilebilen portföyler (bölüm 5) |
| "Kaç adet?" | Ortada adet, iki yanda "−" ve "+" (`tooltip` "Bir azalt", "Bir artır"). Açılışta 1. "−" 1'in altına inmez |
| Alımda | "Kullanılabilir nakit: 16.194,67 ₺" |
| Satımda | "Satabileceğin: 80 adet" ve "Tümünü sat". Adet 0 ise "Tümünü sat" yoktur |
| Yaklaşık tutar | Soluk kutuda adet × son fiyat. Altında "Son fiyatla, komisyon hariç. BIST komisyonu binde 2." |
| Buton | "Emri gönder", piyasa kapalıyken "Emri kuyruğa gönder". İstek sürerken "Emir gönderiliyor", form kilitli |
| Hata | Butonun üstünde kırmızı kutu ve "Emirlerim'de gör" bağlantısı |

| Durum | Görünen |
|---|---|
| Varlık, piyasa veya portföyler yükleniyor | Gösterge ve "Yükleniyor" |
| Bunlardan biri okunamadı | `ErrorView`, "Tekrar dene" |
| Varlık pasif | "Emir verilemez" · "Bu varlık pasif." |
| Emir verilebilecek portföy yok | "Emir verilemez" · "Emir verebileceğin bir portföyün yok." |
| Portföyün nakdi veya adedi henüz okunuyor | Sayının yerinde "yükleniyor" |
| Portföyün nakdi veya adedi okunamadı | Sayının yerinde "okunamadı". Form çalışır, kararı backend verir |

### Emir sonucu

Formun yerine açılır: geri tuşu forma değil varlık detayına döner. Bantta "Emir sonucu" yazar.

| Durum | Başlık ve metin | Satırlar |
|---|---|---|
| `FILLED` | "Emir gerçekleşti" · "10 adet THYAO aldın." / "sattın." | Fiyat, Komisyon, Portföy, Gerçekleşme |
| `PENDING` | "Emrin kuyruğa alındı" · "Piyasa açılınca açılış fiyatından gerçekleşecek." | Emir ("Alım, 10 adet THYAO"), Bloke tutar veya Bloke adet, Portföy, Verilme |

Altta "Emirlerim" ve "Portföye git". Bütün değerler cevaptandır.

### 7 Emirlerim, "Emirler" sekmesi

Menü → İşlemler → "Emirlerim". Bantta iki sekme: "Emirler", "İşlemler". Altında portföy seçici ve durum süzgeci: Tümü, Bekleyen, Gerçekleşen, Reddedilen, İptal (M38). Sığmazsa yatay kayar.

| Satır | İçerik |
|---|---|
| Üst | Sembol, "Alım, 10 adet", durum rozeti |
| Gerçekleşen | "318,40 ₺, komisyon 6,37 ₺" |
| Bekleyen | "Bloke 1.847,85 ₺" veya "Bloke 10 adet", altında "İptal et" |
| Reddedilen | Ret nedeni, backend'in cümlesi |
| Zaman | Verilme zamanı. Gerçekleşende ayrıca "Gerçekleşme 24.12.2026 14:31" |

| Durum | Görünen |
|---|---|
| Boş | "Bu portföyde henüz emir yok" · "Piyasalar'dan bir varlık seçip emir verebilirsin." |
| Süzgeç seçiliyken boş | "Bu durumda emir yok" · "Tüm emirleri göster" |
| İptal onayı | "Emir iptal edilsin mi?" · "Emir iptal edilir, bloke tutar serbest kalır." · "Vazgeç", "Emri iptal et". Satışta "bloke adet serbest kalır" |
| İptal başarılı | Mesaj "İptal edildi", rozet değişir |

Yükleme, hata ve sonraki sayfa durumları market.md bölüm 4'teki gibidir. Bu ekranda elle yenileme şeridi "Emirler yenileniyor" yazar.

**Yatay telefon ve büyük yazı:** Emir formu kaydırılabilir. Yatayda alt çubuklar (Al, Sat, Emri gönder) içerikle birlikte kayar. Klavye açıkken adet alanı görünür kalır.

**Tuvalden ayrılan yerler:** Süzgeçte beş seçenek vardır (M38). Kapalı piyasa metni 02'dekidir. `PENDING` sonucunun sayfası tuvalde yoktur, gerçekleşen emrin sayfasından türetildi.

## 5. Kullanıcı işlemleri ve iş kuralları

| Kural | Ayrıntı |
|---|---|
| Emir verilebilen portföy | Kişisel portföy, ya da `leagueStatus` = `ACTIVE` ve `leftAt` boş |
| Açılıştaki portföy | Oturumda seçili olan emir verilebiliyorsa o, değilse kişisel portföy |
| Seçim kendiliğinden değişmez | Form açıkken seçili portföy listeden düşerse yerine başkası konmaz: "Portföy seç" yazar ve seçilmeden emir gitmez. Yoksa emir kullanıcının seçmediği portföyden giderdi |
| Alımda bakiye | Kontrol edilmez, buton engellenmez. Kararı backend verir (M24) |
| Satımda adet | Kullanılabilir adetten fazlası gönderilmez |
| Yaklaşık tutar | Mobilin yaptığı tek çarpım (M24). Komisyon eklenmez, sonuçta kullanılmaz |
| Sonuç | HTTP koduna değil `status`'a bakılır |
| İkinci dokunuş | Cevap gelene kadar buton kilitlidir, istek bir kez gider |
| Cevap gelmezse | Emir alınmış olabilir. Kendiliğinden yeniden gönderilmez, kullanıcı Emirlerim'e yönlendirilir |
| Yeni emir | Hata, form değişince kalkar. Form başarıdan sonra kapanır |

**Emirden sonra yenilenenler:** portföy listesi, portföy, emirler, işlemler. Başarıda da 422'de de yenilenir, çünkü reddedilen emir de kaydedilir. İptalden sonra da portföy yenilenir.

**İptal sonrası liste:** Dönen emir satırın yerine yazılır, kaydırma yeri bozulmaz. Süzgeç "Bekleyen" ise liste baştan yüklenir, çünkü emir artık o süzgece ait değildir. 422 veya 409'da mesaj gösterilir ve liste yenilenir.

Emirlerim periyodik yenilenmez: açılınca, geri dönünce ve aşağı çekince okunur (03 bölüm 7).

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.6'dadır. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Gönderilen | Dönen `data` |
|---|---|---|---|
| Emir ver | `POST /orders` | `OrderRequest` | `Order` (`FILLED` veya `PENDING`) |
| Emirler | `GET /orders` | `portfolioId`, isteğe bağlı `status`, `page`, `size` | `Order` sayfası, yeniden eskiye |
| İptal | `POST /orders/{id}/cancel` | — | `Order` (`CANCELLED`) |

- "Tümü"nde `status` gönderilmez.
- Emir formu ayrıca `GET /instruments/{id}`, `GET /markets` (market.md), `GET /portfolios` ve `GET /portfolios/{id}` (portfolio.md) verilerini kullanır. Fiyat, nakit ve adet form açıkken 3 veya 5 saniyede bir yenilenir. Yazılan adet değişmez.

## 7. Authentication ve authorization gereksinimleri

| Sayfa veya buton | Gereken kod | Ek koşul |
|---|---|---|
| 5'te "Al", "Sat" | `ORDER_CREATE` | Varlık aktif |
| 6 Emir ver, Emir sonucu | `ORDER_CREATE` | — |
| 7 Emirlerim, Menü öğesi | `PORTFOLIO_READ` | — |
| "İptal et" | `ORDER_CANCEL` | Emir `PENDING` |

- Kod yoksa sayfa yerine Dashboard açılır ve "Bu sayfaya erişim yetkin yok" görünür (06 bölüm 6).
- Dört rolden sadece Yatırımcı bu üç koda sahiptir.
- `PORTFOLIO_READ` olmayan kullanıcı için portföy isteği hiç atılmaz.

**Geliştirici modunda İzleyici (FR-TRD-17, INV-08):** İzleyici "Al"ı "geliştirici" işaretiyle görür ve emir ekranını açar. Portföylerini okuma yetkisi de olmadığı için portföy satırında "Portföy okunamıyor" yazar ve istek `portfolioId: 0` ile gider. Backend yetkiyi portföyden önce kontrol eder: cevap 403'tür, emir oluşmaz, mesaj SnackBar'da görünür. Bu yol sadece geliştirici modunda açıktır.

## 8. Hata yönetimi ve validasyon kuralları

**Form kuralları:**

| Alan | Kural | Mesaj |
|---|---|---|
| Adet | Sadece rakam, en fazla 9 hane. Boş veya 0 olamaz | "Adet en az 1 olmalı" |
| Adet (satım) | Kullanılabilir adetten fazla olamaz. Adet okunamadıysa bu kural atlanır | "En fazla 80 adet satabilirsin" · hiç yoksa "Bu portföyde satabileceğin THYAO yok" |
| Portföy | Seçili olmalı | "Portföy seç" |

**Backend hataları.** Mesaj değiştirilmeden gösterilir (M34).

| Durum | Anlamı | Ekran |
|---|---|---|
| 400 `quantity` | Adet kuralı | Adet alanının altında |
| 404 | Varlık veya portföy yok | Kırmızı kutu, portföy listesi yenilenir |
| 409 | Aynı anda başka işlem oldu | Kırmızı kutu. Kullanıcı yeniden basar |
| 422 | Ret nedeni. Emir `REJECTED` olarak kaydedildi | Kırmızı kutu ve "Emirlerim'de gör" |
| Cevap yok | Emir alınmış olabilir | Kırmızı kutu: "Sunucudan cevap gelmedi, emrin alınmış olabilir. Yeniden göndermeden önce Emirlerim'e bak." ve "Emirlerim'de gör" |
| 5xx | Emir oluşmadı | Kırmızı kutu, genel mesaj |
| 401, 403 | Oturum veya yetki | Mesajı oturum katmanı gösterir (user-management.md bölüm 8) |

**422 mesajları:** yetersiz bakiye, yetersiz adet, pasif varlık, pasif piyasa, bitmiş lig, başlamamış lig, ayrılınan lig, ligin izin vermediği piyasa, 0,01 TL'nin altındaki tutar. Mobil bunları ayırt etmez, hepsi aynı kutudadır. Kapalı piyasada da 422 dönebilir.

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Piyasa ([market.md](market.md)) | Emir varlık detayından başlar. Fiyat, açık/kapalı durumu ve komisyon oranı oradan |
| Portföy ([portfolio.md](portfolio.md)) | Portföy seçici ve seçili portföy ortaktır. Emir ve iptal portföyü yeniler. Pozisyondan da emir açılır |
| Lig (P07) | Lig portföyüyle emir. Lig bitince veya kullanıcı ayrılınca o portföy seçicide yoktur |
| Bildirim (P09) | Kuyruktaki emrin sonucu bildirimle gelir, bildirime dokununca Emirlerim açılır |
| Dashboard (P10) | Bekleyen emir bilgisi |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-TRD-01, 11, 13, 14, 15, 29, FR-MKT-07, FR-LGE-18 | 422'de backend mesajı ve "Emirlerim'de gör", form dolu kalır | Widget |
| FR-TRD-01 | Nakdi aşan alımda buton engellenmez, istek gider | Widget |
| FR-TRD-02, 03 | `FILLED` sonucu: fiyat, komisyon, portföy, zaman cevaptan. Portföy ve emirler yenilenir | Widget |
| FR-TRD-05, 07, 26, INV-02 | "Tümünü sat"; fazla adet istek göndermez; pozisyon yokken 0 | Widget |
| FR-TRD-08 | Boş ve 0; harf ve virgül yazılamaz; 400 alan altında | Widget |
| FR-TRD-09 | Gövdede `type: MARKET` | Birim |
| FR-TRD-10, INV-06 | Kapalı piyasa uyarısı; `PENDING` sonucu bloke tutar veya adetle | Widget |
| FR-TRD-12 | 404'te mesaj ve portföy listesi yenilenir | Widget |
| FR-TRD-13, 14 | Seçicide biten, başlamamış ve ayrılınan lig yok; seçili portföy düşünce yerine başkası geçmez | Birim, widget |
| FR-TRD-17, FR-MOB-08 | İzleyici "Al" ve "Sat"ı görmez, emir sayfası Dashboard'a döner | Widget |
| FR-MOB-13, INV-08 | Geliştirici modunda istek gider, 403 mesajı görünür, sonuç sayfası açılmaz | Widget |
| FR-TRD-18, FR-MOB-14 | Dört durumun satırı; süzgeç `status` gönderir, "Tümü" göndermez; sonraki sayfa | Widget |
| FR-TRD-22 | Onay, vazgeç; satır yerinde değişir; "Bekleyen" süzgecinde kalkar; yetki yoksa buton yok | Widget |
| FR-TRD-23 | Bekleyen olmayanda buton yok; 422'de mesaj ve liste yenilenir | Widget |
| FR-TRD-25 | Bloke tutar cevaptan | Widget |
| FR-TRD-02 | Cevap gelmeyince istek yinelenmez, belirsizlik mesajı görünür (M27). İki dokunuş tek istek | Widget |
| NFR-API-03 | Bilinmeyen durum ve yön kodu | Birim |

INV-07'nin mobil testi yoktur: mobil başkasının portföy veya emir id'sini istemez, kontrol backend'dedir (borsalig-web testleri).

**Emülatörde, canlı backend'le [İNSAN]:** alım, satım, yetersiz bakiye, kapalı piyasada emir ve iptal, İzleyici ile giriş. Adımları P06'dadır.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → provider → `IOrderRepository` → `ApiClient`.
- Emir gönderme ve iptal provider katmanındadır, hangi verinin yenileneceğini orası bilir. Ekran sadece sonucu gösterir.
- Formun geçici durumu (yön, adet, seçili portföy, hata) ekranın içindedir.
- Emir verilebilirlik tek yerde yazılır: `PortfolioSummary.canTrade`. Ekranlar lig durumunu kendileri yorumlamaz.
- Sonuç sayfasına emir nesnesi go_router'ın `extra` alanıyla verilir, yeniden istenmez.
- Mobil komisyonu, yeni bakiyeyi veya ortalama maliyeti hesaplamaz.
