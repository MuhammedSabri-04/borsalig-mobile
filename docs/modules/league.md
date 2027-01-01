---
tags: [borsalig, mobil, pdd, modül, lig]
---

# Lig

**Durum:** Bu dosya tek parçadır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Ligler** | 9 Ligler, Koduyla katıl, 10 Lig oluştur / düzenle, 11 Lig detayı | [P07](../prompts/P07_league.md) | Yazıldı (31 Ara) |

## 1. Amaç ve kapsam

Kullanıcılar aynı başlangıç bakiyesiyle yarışır. Yatırımcı lig kurar veya davet koduyla katılır, sıralamada yerini izler, lig bitince kazananı görür. Lig portföyüyle alım satım [trading.md](trading.md)'dedir; bu modül ligin kendisini, üyelerini ve sıralamasını gösterir.

**Karşılanan gereksinimler:** FR-LGE-01…14, 16, 20…25 · FR-MOB-08, 09, 10, 13, 14 · INV-03, 04, 05, 06, 07 (ekran 10 ve 11). FR-LGE-15, 17 ve 19'un mobilde karşılığı yoktur (02).

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Lig portföyüyle emir verme, izinsiz piyasada 422 | [trading.md](trading.md), P06 |
| Lig portföyünün değeri ve pozisyonları | [portfolio.md](portfolio.md), P06 |
| "Lig bitti" bildirimi | P09 |
| Ana sayfadaki lig sırası | P10 |
| Listeyle detayı yan yana gösteren tablet düzeni | Ertelendi (M40) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.8 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `LeagueSummary` | `DtoLeagueSummary` | `id`, `name`, `status` → `statusCode`, `startAt`, `endAt` (DateTime), `startingBalance` (double), `memberCount`, `leftAt` (null olabilir) |
| `League` | `DtoLeague` | Özetteki alanlar ve `inviteCode` (null olabilir), `ownerId`, `ownerName`, `markets`, `members`, `myRole` → `myRoleCode` (null olabilir) |
| `LeagueMarket` | `DtoLeagueMarket` | `code`, `name` |
| `LeagueMember` | `DtoLeagueMember` | `userId`, `displayName`, `role` → `roleCode`, `joinedAt` |
| `LeagueRank` | `DtoLeagueRank` | `rank`, `userId`, `displayName`, `totalValue`, `profitLoss` (double), `joinedAt` |
| `LeagueRequest` | `DtoLeagueCreateIU`, `DtoLeagueUpdateIU` | `name`, `startingBalance` (düzenlemede null, gönderilmez), `startAt`, `endAt`, `marketCodes` |

**API'den gelmeyen, bellekte duran sınıflar:**

| Sınıf | Ne tutar |
|---|---|
| `LeagueScope` (enum) | `mine`, `all`: listenin `scope` parametresi |
| `LeagueDetail` | `league`, `ranking` ve `resultsReady`. `winner`: `rank` değeri 1 olan satır |

**Hazır getter'lar.** Lig durumunu ve kullanıcının ligdeki yerini sadece modeller yorumlar, ekranlar bunları okur:

| Getter | Doğru olduğu durum |
|---|---|
| `status`, `statusLabel` | P06'daki `LeagueStatus`; bilinmeyen durumda `status` null, etiket kodun kendisi |
| `isPending`, `isActive`, `isFinished` | Durum koduna göre |
| `hasLeft` | `leftAt` dolu |
| `canManage` | `myRole` `OWNER` ve lig başlamamış: düzenle, sil, üye çıkar |
| `canLeave` | `myRole` `MEMBER`, `leftAt` boş, lig başlamamış veya sürüyor |
| `LeagueMember.isOwner`, `roleLabel` | "Kurucu" · "Üye" |

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `leagues` | Ad, durum, zamanlar, başlangıç bakiyesi, davet kodu, kurucu |
| `league_markets` | İzinli piyasalar |
| `league_members` | Üyeler, rolleri, ayrılma zamanı, biten ligde sabitlenen sıra ve değer |
| `portfolios` | Her üyenin lig portföyü |

`leagues.status` kolonuyla cevaptaki `status` farklı olabilir: cevabı backend saate göre hesaplar (FR-LGE-25). Mobil sadece cevaptakini bilir.

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 9 Ligler (`/leagues`)

Alt menünün dördüncü sekmesi, Portföy ile Menü arasında (`LEAGUE_READ`).

| Öğe | Metin ve davranış |
|---|---|
| Sekmeler | "Liglerim", "Tüm ligler". `LEAGUE_JOIN` yoksa sekme çizilmez, sadece bütün ligler listelenir (M8) |
| Satır | Lig adı, durum rozeti ("Başlamadı" sarı, "Devam ediyor" yeşil, "Bitti" gri), `leftAt` doluysa ayrıca gri "Ayrıldın". Altında "04.01.2027 – 29.01.2027" ve "Başlangıç 100.000,00 ₺, 8 üye". Dokununca 11 |
| Alt çubuk | Çerçeveli "Koduyla katıl" (`LEAGUE_JOIN`), dolu "Lig oluştur" (`LEAGUE_CREATE`). Biri görünmüyorsa diğeri tam genişliktedir, ikisi de yoksa çubuk yoktur. Alçak ekranda (yatay telefon) butonlar listenin başında durur ve onunla kayar |

| Durum | Görünen |
|---|---|
| İlk yükleme | İskelet satırlar |
| Boş, Liglerim | "Henüz bir lige üye değilsin" · "Lig kur veya davet koduyla katıl" |
| Boş, Tüm ligler | "Henüz lig yok" |
| Aşağı çekme | "Ligler yenileniyor" |
| Yenileme hatası | Eldeki liste kalır, "Ligler güncellenemiyor" |

### Koduyla katıl (`/leagues/join`)

Alt menüsüz form sayfası. Açıklama: "Ligi kuran kişiden aldığın 8 karakterlik kodu yaz." Alan "Davet kodu", buton "Lige katıl" / "Lige katılınıyor". Alana uzunluk sınırı konmaz, baştaki ve sondaki boşluk gönderirken atılır, büyük harfe backend çevirir. Hata alanın altındadır. Başarıda "Lige katıldın" ve 11 açılır.

### 10 Lig oluştur / düzenle (`/leagues/new`, `/leagues/:id/edit`)

Alt menüsüz form sayfası. Başlık "Lig oluştur" veya "Ligi düzenle".

| Öğe | Metin ve davranış |
|---|---|
| "Lig adı" | 3–50 karakter |
| "Başlangıç bakiyesi" | Sayı alanı, ondalık ayırıcı virgül. Düzenlemede kilitli, yanında "Değiştirilemez" |
| "Başlangıç", "Bitiş" | Dokununca önce tarih, sonra saat seçici (Flutter'ın hazır pencereleri, Türkçe ve 24 saatlik). Seçilen "04.01.2027 10:00" yazar, seçilmemişse "Tarih ve saat seç". Alttaki not: "Saatler İstanbul saatidir" |
| "İzinli piyasalar" | Çoklu seçim: kod ve ad. Ligde olup pasifleşen piyasanın yanında "Pasif" rozeti |
| Buton | "Lig oluştur" / "Lig oluşturuluyor", düzenlemede "Kaydet" / "Kaydediliyor" |
| Davet kodu ve üyeler | Sadece düzenlemede, "Kaydet"in altında (M38). İçeriği 11'dekiyle aynıdır |

Başarıda "Lig oluşturuldu" ve yeni ligin 11'i, düzenlemede "Lig güncellendi" ve geldiği 11.

### 11 Lig detayı (`/leagues/:id`)

Alt menü görünür (05 bölüm 7). Bantta lig adı, altında durum ve varsa "Ayrıldın". Sekmeler: "Sıralama", "Bilgi". Başlamamış ligde ilk açılan "Bilgi", diğerlerinde "Sıralama"dır.

**Sıralama:** sıra, ad, toplam varlık, kâr/zarar. İlk üç sıranın numarası madalyanın içindedir (M38). Kendi satırın kehribar zeminlidir. Ekran okuyucu satırı tek cümle okur, kendi adının yerine "sen" der: "3. sıra, sen, 104.285,40 lira, kâr 4.285,40 lira". Satıra dokunulmaz.

| Lig | Sıralamanın üstünde |
|---|---|
| Başlamamış | "Lig henüz başlamadı, sıralama katılım sırasına göre" |
| Süren | — |
| Ekran açıkken yeni bitti | "Lig bitti. Sonuçlar hesaplanıyor" |
| Biten | Kazanan kartı: "Kazanan", adı, toplam varlığı. Kazanan kullanıcıysa "Tebrikler, ligi kazandın!". Altında "Sıralama bitiş anındaki değerlerle sabitlendi." |

**Bilgi:**

| Öğe | Metin ve davranış |
|---|---|
| Davet kodu | Kod ve "Kopyala" → "Kod kopyalandı". `inviteCode` null ise bölüm yoktur. Başlamamış ligde en üsttedir |
| Bilgi satırları | "Başlangıç", "Bitiş", "Başlangıç bakiyesi", "İzinli piyasalar", "Kurucu" |
| "Portföyüm" | Kullanıcının bu ligde portföyü varsa (ayrılmış olsa da). 8 Portföy bu portföy seçili açılır |
| Üyeler | "Üyeler (8)": ad ve kurucuda "Kurucu". `canManage` ise diğer üyelerde "Çıkar" |
| "Ligden ayrıl" | `canLeave` ise, en altta, kırmızı çerçeveli |
| Kurucuya not | Başlamamış ligde "Ligden ayrılmak için ligi silmelisin" |

Alt çubuk sadece `canManage` ise: kırmızı çerçeveli "Ligi sil", dolu "Düzenle". Alçak ekranda çubuk içeriğin sonuna iner. Aşağı çekince "Lig yenileniyor" yazar.

**Onay diyalogları:**

| İşlem | Başlık | Metin | Buton |
|---|---|---|---|
| Üye çıkar | "<Ad> çıkarılsın mı?" | "<Ad> ligden çıkarılır, portföyü silinir. Davet kodu yenilenir." | "Üyeyi çıkar" |
| Lig sil | "Lig silinsin mi?" | "Lig, bütün üyelikler ve lig portföyleri silinir. Bu işlem geri alınamaz." | "Ligi sil" |
| Ayrıl, başlamamış | "Ligden ayrılmak istiyor musun?" | "Üyeliğin ve bu ligdeki portföyün silinir." | "Ligden ayrıl" |
| Ayrıl, süren | "Ligden ayrılmak istiyor musun?" | "Sıralamadan çıkarsın, bekleyen emirlerin iptal edilir ve tekrar katılamazsın. Portföyün silinmez, okuyabilirsin." | "Ligden ayrıl" |

Başarı mesajları: "Üye çıkarıldı", "Lig silindi", "Ligden ayrıldın".

**Tuvalden ayrılan yerler:** `LigBaslamadi`'nın boş gövdesi ve `LigOlustur`'un altındaki üyeler M38'e göre çizilir. Sıralamadaki madalya, "Portföyüm" ve "Saatler İstanbul saatidir" notu tuvalde yoktur (öneri).

## 5. Kullanıcı işlemleri ve iş kuralları

| Kural | Ayrıntı |
|---|---|
| Sıralama backend'indir | Satırlar geldiği sırayla çizilir, yeniden dizilmez; sıra, toplam ve kâr/zarar hesaplanmaz (INV-03, INV-05, B11) |
| Durum backend'indir | Etiket ve butonlar cevaptaki `status`'e bakar. Cihaz saati karşılaştırılmaz: başlangıcı geçmişteki lig yine gönderilir, 400 alanın altında görünür (M27) |
| Form sadece iki alanı karşılaştırır | Bitiş başlangıçtan sonra ve en fazla bir yıl sonra |
| Zaman ofsetsiz gider | `DateTime(yıl, ay, gün, saat, dakika).toIso8601String()`. UTC `DateTime` kullanılmaz, çıktısı `Z` ile biter ve 400 alır (NFR-API-08) |
| Piyasa seçenekleri | `marketsProvider`'daki aktif piyasalar ile ligde zaten olanların birleşimi. Ligde olmayan pasif piyasa sunulmaz (FR-LGE-07) |
| Düzenlemede bütün alanlar gider | `startingBalance` hariç. Değişmeyen alan da gönderilir |
| Üye çıkarınca kod değişir | Bu yüzden sadece üye satırı silinmez, lig detayı yeniden okunur. Formda yazılmış alanlar kalır (M38) |
| Yazma işlemi tekrarlanmaz | Cevap gelmezse form açık kalır, istek kendiliğinden yinelenmez (M27) |

**Periyodik yenileme (FR-MOB-10):** Lig ve sıralaması birlikte okunur, çünkü sıralama cevabında durum yoktur.

| Lig | Yenileme |
|---|---|
| Süren | Ayardaki aralıkla (3 veya 5 sn), ekran görünürken |
| Başlamamış | Periyodik değil. Ekrana dönünce, aşağı çekince ve işlemlerden sonra |
| Biten | Bitiş görüldükten en az 10 saniye sonra bir kez daha okunur, sonra durur. Backend'in bitiş görevi durumdan birkaç saniye sonra çalışabilir ve cevap bunu söylemez |

**Neyi yeniler:**

| İşlem | Yeniden okunan |
|---|---|
| Kurma, katılma | Lig listeleri, portföy listesi |
| Düzenleme | Lig listeleri, lig detayı, portföy listesi (lig adı) |
| Üye çıkarma | Lig listeleri, lig detayı |
| Silme, başlamadan ayrılma | Lig listeleri, portföy listesi. Ligler'e dönülür |
| Süren ligden ayrılma | Lig listeleri, lig detayı, portföy listesi, portföy, emirler |
| Hata (403, 422, cevap gelmedi) | Lig listeleri ve lig detayı |

## 6. API / backend iletişimi

Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Listele | `GET /leagues` | `scope` (`mine`, `all`), `page`, `size` | `LeagueSummary` sayfası, yeniden eskiye |
| Kur | `POST /leagues` | `LeagueRequest` | `League` |
| Detay | `GET /leagues/{id}` | — | `League` |
| Düzenle | `PUT /leagues/{id}` | `LeagueRequest`, `startingBalance` olmadan | `League` |
| Sil | `DELETE /leagues/{id}` | — | null |
| Katıl | `POST /leagues/join` | `{"inviteCode": "…"}` | `League` |
| Ayrıl | `POST /leagues/{id}/leave` | — | null |
| Üye çıkar | `DELETE /leagues/{id}/members/{userId}` | — | null |
| Sıralama | `GET /leagues/{id}/ranking` | — | `LeagueRank` listesi, sayfasız |

- `scope` her zaman yazılır, varsayılana güvenilmez.
- `mine`, süren ligden ayrılınanları da içerir (`leftAt` dolu).

## 7. Authentication ve authorization gereksinimleri

| Sayfa veya buton | Yetki kodu | Ek koşul |
|---|---|---|
| 9 Ligler, 11 Lig detayı | `LEAGUE_READ` | — |
| "Liglerim" sekmesi | `LEAGUE_JOIN` | — |
| Koduyla katıl | `LEAGUE_JOIN` | — |
| Lig oluştur | `LEAGUE_CREATE` | — |
| "Düzenle", "Ligi sil", "Çıkar" | `LEAGUE_CREATE` | `canManage` |
| "Ligden ayrıl" | `LEAGUE_JOIN` | `canLeave` |
| "Portföyüm" | `PORTFOLIO_READ` | Portföy listesinde bu ligin portföyü var |

- Dört rolde de `LEAGUE_READ` vardır, sekmeyi herkes görür. İzleyici, Admin ve Piyasa Yöneticisi sadece bakar (M8).
- Lig içi rol (kurucu, üye) uygulama rolünden ayrıdır: `myRole` cevaptan okunur (06 bölüm 8).
- **Geliştirici modu:** kodu eksik butonlar "geliştirici" işaretiyle görünür, istek 403 alır ve mesajı gösterilir. Ek koşullar uygulanmaya devam eder. "Liglerim" sekmesi buton değildir, moda bakmaz.
- Portföy id'si sıralamada gelmez, başka üyenin portföyü açılamaz (INV-07).

## 8. Hata yönetimi ve validasyon kuralları

**Form (sadece kolaylık, kuralın sahibi backend):**

| Alan | Kural | Mesaj |
|---|---|---|
| Ad | Boşluksuz 3–50 karakter | "Lig adı 3-50 karakter olmalı" |
| Bakiye | Sayı, 1.000–10.000.000 | "Başlangıç bakiyesi 1.000 ile 10.000.000 arasında olmalı" |
| Bakiye | En fazla 2 ondalık | "Başlangıç bakiyesi en fazla 2 ondalık haneli olabilir" |
| Başlangıç, bitiş | Seçilmiş | "Başlangıç zamanı seç" · "Bitiş zamanı seç" |
| Bitiş | Başlangıçtan sonra | "Bitiş zamanı başlangıçtan sonra olmalı" |
| Bitiş | En fazla bir yıl sonra | "Lig en fazla bir yıl sürebilir" |
| Piyasalar | En az bir | "En az bir piyasa seç" |
| Davet kodu | Boş değil | "Davet kodu boş olamaz" |

**Backend'in cevabı:**

| Durum | Nerede görünür |
|---|---|
| 400 alan hatası (`name`, `startingBalance`, `startAt`, `endAt`, `marketCodes`, `inviteCode`) | Alanın altında, aynen |
| Katılmada 404, 409, 422 | Kod alanının altında |
| Kurma ve düzenlemede 404, 422 | Butonun üstünde, `InfoBox` |
| Düzenle, sil, çıkar, ayrıl: 404, 422 | SnackBar (formda `InfoBox`), detay yeniden okunur. Lig bu arada başlamış olabilir |
| 11'de 404 | "Lig bulunamadı" ve Ligler'e dönülür |
| Periyodik yenileme hatası | Son veri kalır, "Sıralama güncellenemiyor" |
| Kurma veya katılma isteğine cevap gelmedi | "Sunucudan cevap gelmedi. İşlem yapılmış olabilir, Liglerim'e bak." |
| 401, 403 | Oturum katmanı gösterir (user-management.md bölüm 8), ekran tekrar göstermez. 403'te detay yeniden okunur |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Piyasa ([market.md](market.md)) | İzinli piyasa seçenekleri `marketsProvider`'dan |
| Portföy ([portfolio.md](portfolio.md)) | Katılma, ayrılma ve silme portföy listesini yeniler. "Portföyüm" `selectedPortfolioIdProvider`'a yazar |
| Emir ([trading.md](trading.md)) | Süren ligden ayrılınca bekleyen emirler iptal olur, `ordersProvider` yenilenir |
| Bildirim (P09) | "Lig bitti" bildirimi 9 Ligler'i açar |
| Dashboard (P10) | `ILeagueRepository.getLeagues` ve `getRanking`, `RankRow`, `LeagueRow`. `leagueDetailProvider` izlenmez: lig başına iki istek atar |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-LGE-01 | Kurunca tek istek, "Lig oluşturuldu", yeni ligin 11'i, kod görünür | Widget |
| FR-LGE-02 | Her form kuralı ve mesajı; gövdede zaman `Z`'siz; `startAt` 400'ü alanın altında | Birim, widget |
| FR-LGE-03…06 | Boş kod istek göndermez; boşluk atılır; 404, 409 ve 422 alanın altında; başarıda portföy listesi yenilenir | Widget |
| FR-LGE-07, INV-04 | Form dolu açılır, bakiye kilitli ve istekte yok; ligdeki pasif piyasa seçili, ligde olmayan pasif piyasa yok | Birim, widget |
| FR-LGE-08, 21, 24 | "Düzenle", "Ligi sil", "Ligden ayrıl": rol × durum tablosunun bütün satırları; başlamış ligde 422 mesajı ve detay yenilenir | Birim, widget |
| FR-LGE-09 | Üye çıkarılınca kod yenilenir; formda yazılmış ad kalır; kendi satırında "Çıkar" yok | Widget |
| FR-LGE-10, 20 | İki sekme ve `scope`; `LEAGUE_JOIN` yokken tek liste ve buton yok; "Ayrıldın"; iki boş metin | Widget |
| FR-LGE-11 | Bilgi satırları; `inviteCode` null ise bölüm yok; "Kopyala"; 404'te Ligler | Widget |
| FR-LGE-12, INV-05 | Backend'in sırası (dizilmemiş veriyle); madalya sadece ilk üçte; kendi satırı `userId` ile; satıra dokununca sayfa açılmaz; ekran okuyucu cümlesi | Widget |
| FR-LGE-13, 14, 16, INV-06 | Süren ligde aralıkla iki istek; başlamamışta istek yok; bitince 10 sn sonra bir okuma ve durma; "Sonuçlar hesaplanıyor" → kazanan; açılışta bitmiş ligde kazanan hemen | Provider, widget |
| FR-LGE-22, 23 | İki farklı onay metni; başlamamışta Ligler'e dönüş; süren ligde portföy ve emirler yenilenir | Widget |
| FR-LGE-25 | Durum etiketi cevaptan; bilinmeyen durum kod olarak | Birim, widget |
| INV-03 | Toplamla uyuşmayan sahte değerler olduğu gibi yazılır | Widget |
| FR-MOB-08, 09, 13 | Beş yolun yetkisi; "Ligler" sekmesi; geliştirici modunda 403 mesajı | Router, widget |
| FR-MOB-14 | Liste sayfalıdır | Widget |
| NFR-MOB-01, 02 | Dört sayfa 360×640, 390×844, 844×390 ve 1,3 kat yazıda; yükleniyor, hata, boş | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** iki hesapla kurma, katılma, üye çıkarma, başlama, sıralamanın değişmesi, ayrılma, bitiş ve kazanan (P07 adım 9).

## 11. Kodlama standartları ve mimari kurallar

- Yollar [07](../07-coding-standards.md) bölüm 3'e göredir: `ILeagueRepository` ve `LeagueRepositoryImpl`, `lib/providers/league_providers.dart`, `lib/screens/leagues/`.
- Ekranlar `leftAt`, `myRole` ve durum koduna bakmaz, bölüm 2'deki getter'ları okur.
- Yazma işlemleri `leagueActionsProvider`'dan geçer (P06'daki `orderActionsProvider` kalıbı). Neyi yenilediği bölüm 5'teki tablodur.
- Formun geçici durumu ekranın içindedir (07 bölüm 5.7).
- Her Dart dosyasının ilk satırı `// P07 – …`.
