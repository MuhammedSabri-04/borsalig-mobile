---
tags: [borsalig, mobil, pdd, modül, ana sayfa]
---

# Ana sayfa, duyurular ve ayarlar

**Durum:** Dokümanı ve kodu 1 Oca 2027'de yazıldı ([rapor](../prompts/raporlar/P10_rapor.md)). Kullanıcı aynı gün canlı sunucuyla denedi.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Ana sayfa ve giriş geçişi** | 3 Dashboard | [P10](../prompts/P10_dashboard.md) | Yazıldı (1 Oca) |
| **Duyuruları okuma** | 3 Duyurular, Duyuru detayı | P10 | Yazıldı (1 Oca) |
| **Ayarlar** | 19 Ayarlar | P10 | Yazıldı (1 Oca) |
| Duyuru yazma, düzenleme, silme | 16 → Duyurular | [P13](../prompts/P13_market-management.md) | Yazıldı (1 Oca), [market.md](market.md)'de |
| Raporlar ekranı | 20 Raporlar | [P14](../prompts/P14_reporting.md) | Yazıldı (1 Oca), [reporting.md](reporting.md)'de |

Aynı prompt'un yazdığı 13 Profil ve "Şifre değiştir" [user-management.md](user-management.md)'dedir.

## 1. Amaç ve kapsam

Kullanıcı giriş yapınca ligdeki sırasını, portföyünü ve takip ettiği varlıkları tek sayfada görür. Yönetici rolü aynı yerde günün işlem sayısını, hacmini ve yönetim kısayollarını görür. Sayfa tektir: her bölüm kendi yetki koduna bağlıdır, rol adına bakılmaz (M6).

**Karşılanan gereksinimler:** FR-ANN-01 · FR-MOB-12, 13 (anahtar), 14 (duyurular), 16 · ana sayfadaki özetleriyle FR-PRT-02, 03, 08, FR-LGE-10, 12, FR-WCH-02, FR-MKT-01, FR-RPT-01 · INV-01, 03, 05 (değerler backend'den olduğu gibi) · FR-MOB-09 · NFR-MOB-01, 02, 06, 11.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Duyuru yazma, düzenleme, silme (FR-ANN-02…05) | P13, [market.md](market.md) |
| Raporların tamamı ve grafikler | P14, [reporting.md](reporting.md) |
| Ad, şifre, çıkış | [user-management.md](user-management.md) |
| Bekleyen emir sayısı | Yok. 02 ekran 3'te istenmedi, Emirlerim'dedir |
| Yönetim kısayollarının açtığı sayfalar | P11–P14. Kısayol, sayfası yazılınca kendiliğinden gelir |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.12 ve 5.13 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Announcement` | `DtoAnnouncement` | `id`, `title`, `body`, `authorName`, `publishedAt`, `updatedAt` (null olabilir). `isEdited`: `updatedAt` dolu mu |
| `Report` | `DtoReport` | `activeUserCount` (API'de `userCount`), `activeLeagueCount`, `todayTradeCount`, `todayVolume`, `topInstruments`, `volumeByMarket`. Ana sayfa sadece iki `today…` alanını kullanır, listeleri P14 çizer |
| `TopInstrument`, `MarketVolume` | `DtoReport` içindeki satırlar | `symbol`, `tradeCount` · `marketCode`, `volume` |

Ana sayfanın kullandığı diğer modeller hazırdır: `LeagueSummary`, `LeagueRank`, `PortfolioSummary`, `Portfolio`, `Watchlist`, `Market`, `AppSettings`.

**API'den gelmeyen, bellekte duran sınıf:**

| Sınıf | Ne tutar |
|---|---|
| `HomeLeagues` | `active`: devam eden ligler, en fazla 3 `HomeLeague` · `recent`: `LEAGUE_JOIN` yoksa son 3 lig |
| `HomeLeague` | `league`, sıralamadaki kendi satırı `me`, bir üstündeki `above` ve bir altındaki `below` (olmayan null) |

## 3. Tablolar

Mobilde veritabanı yoktur. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `announcements` | Başlık, metin, yazan, yayın ve düzenleme zamanı |
| `leagues`, `league_members`, `portfolios` | Sıra, kişisel portföyün özeti. Sırayı ve değerleri backend hesaplar |
| `watchlists`, `watchlist_items` | İlk listenin varlıkları |
| `trades` | Günün işlem sayısı ve hacmi (rapor) |

**Cihazda saklanan** (`shared_preferences`, M4): `theme_mode`, `refresh_seconds`, `developer_mode`. Üçü de P03'ten beri okunur, yazan ekran bu modülle gelir. Çıkışta silinmezler.

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 3 Dashboard (Ana sayfa)

Üst bant ve alt menü sabittir, içerik kayar (M31). Bölümler bu sırayla, sadece yetkisi olana çizilir:

| # | Bölüm | Koşul | İçerik |
|---|---|---|---|
| 1 | Bugün | `REPORT_READ` | Bandın devamında iki büyük sayı: bugünkü işlem ve hacim. Altlarında "işlem" ve "hacim". Üst bandın başlığı "Bugün" değilse (portföyü de olan rol) sayıların üstünde "Bugün" yazar. Sayıların altında "Raporlara git" ve sağda ok; bölümün tamamı dokunulabilir, 20 Raporlar'ı açar |
| 2 | Piyasalar (yönetici yeri) | Yönetici sayfası | 7. bölümün kendisi, burada durur |
| 3 | Yönetim kısayolları | Menü'nün Yönetim bölümünde görünen öğe varsa | 2 sütun, çerçeveli, simge ve ad: "Kullanıcılar", "Roller ve yetkiler", "Piyasa yönetimi", "Raporlar" |
| 4 | Lig sırası | `LEAGUE_READ`, `LEAGUE_JOIN` ve devam eden lig | Bandın devamında, listedeki ilk ligde bir üst komşu, kullanıcı, bir alt komşu |
| 5 | Kişisel portföy | `PORTFOLIO_READ` | Toplam varlık, kâr/zarar, "Kullanılabilir nakit". Bağlantı "Portföye git". Liste okunduysa ve içinde kişisel portföy yoksa bölüm de yoktur |
| 6 | Takip ettiklerim | `WATCHLIST_MANAGE` | İlk listenin en fazla 4 varlığı. Bağlantı "Listeyi aç" |
| 6b | Diğer ligler | 4 ile aynı kodlar | Kalan en fazla 2 devam eden lig. Bağlantı "Liglere git" |
| 6c | Son ligler | `LEAGUE_READ` var, `LEAGUE_JOIN` yok | En yeni 3 lig, `LeagueRow` ile. Bağlantı "Liglere git" |
| 7 | Piyasalar | Herkes | Her piyasa için kod, saat ("10:00–18:00", kapanmayan piyasada "Gün boyu") ve "Açık" (yeşil) veya "Kapalı" (gri). Bağlantı "Varlıkları gör" |
| 8 | Duyurular | Herkes | Son 3 duyuru. Bağlantı "Tümünü gör" |

**Yönetici sayfası:** `REPORT_READ` varsa veya görünen yönetim kısayolu varsa. Karar yetki kodlarıyla verilir. Tek etkisi Piyasalar'ın yeridir: yöneticide 2, diğerlerinde 7. sırada durur.

**Üst bandın başlığı** (05 bölüm 7):

| Durum | Başlık | Alt satır |
|---|---|---|
| Devam eden ligi var | İlk ligin adı | "Bitiş 15.01.2027, 8 üye" |
| Yönetici sayfası, `PORTFOLIO_READ` yok | "Bugün" | — |
| Diğer | "Ana sayfa" | — |

**Bölümlerin metinleri:**

| Bölüm | Ayrıntı |
|---|---|
| Lig sırası | Kullanıcının satırı kehribar, en az 76 dp, sıra numarası büyük; adın yerinde "Sen", altında "Sıralamayı aç". Dokununca 11 Lig detayı. Yer yetmezse (360 dp, büyük yazı) tutarlar alta iner, kelime ve sayı bölünmez. Komşular petrol bandın üstünde ince satırdır: sıra, ad, toplam varlık. Birincinin üstünde, sonuncunun altında komşu yoktur. Madalya çizilmez (05 bölüm 14) |
| Diğer ligler | Başlık tek ligde "Diğer ligin", iki ligde "Diğer liglerin". Satır: lig adı ve "6 kişide 5. sıradasın". Dokununca 11 |
| Devam eden lig yok | 6b'nin yerinde "Liglerin" başlığı, "Devam eden ligin yok." ve "Liglere git" |
| Takip ettiklerim | Satır: sembol, ad, fiyat, pasifse "Pasif" (`InstrumentRow`). Dokununca 5. Liste yoksa veya ilk liste boşsa "Takip listen boş." ve "Takip listesi oluştur" → 17 |
| Duyurular | Başlık, metnin ilk iki satırı, "Barış Güneş, 24.12.2026 09:40", düzenlendiyse sonuna ", düzenlendi". Dokununca Duyuru detayı. Boşsa "Henüz duyuru yok" |

| Durum | Görünen |
|---|---|
| Bir bölümün ilk yüklemesi | O bölümün yerinde iki iskelet satır. Diğerleri beklemez |
| Lig bölümlerinin ilk yüklemesi veya hatası | Hangi bölümlerin çıkacağı daha belli değildir: 4'ün yerinde "Liglerin" başlıklı tek bölüm durur |
| Bir bölüm okunamadı | Yerinde "Bu bölüm okunamadı" ve "Tekrar dene". Diğerleri çalışır |
| Yenilemede hata | Son veri kalır, sayfanın üstünde ince şerit "Bazı bilgiler güncellenemiyor" |
| Aşağı çekince | Üstte 64 dp şerit, "Ana sayfa yenileniyor". Görünen bütün bölümler yeniden okunur |

### Girişten ana sayfaya geçiş (FR-MOB-16)

Giriş veya kayıt başarılı olunca kehribar örtü 0,5 saniyede ekranı kaplar, yaklaşık 1,2 saniye "Hoş geldin, <görünen ad>" yazar, 0,6 saniyede ana sayfadaki yerine iner. Toplam 2,3 saniyedir, eğri ve süreler 05 bölüm 11'dedir.

| Soru | Cevap |
|---|---|
| Nereden başlar | Login'deki kullanıcı çubuğunun o anki yerinden. Çubuk çizilmemişse (2 Register, yatay telefonda küçük bant) ekranın üst kenarından |
| Nereye iner | Lig sırasındaki kendi satırına. O bölüm yoksa kişisel portföy bölümüne. İkisi de yoksa veya daha okunmadıysa üst banda. Yer, iniş başlarken bir kez okunur. Örtü son 0,2 saniyede soluklaşıp kalkar |
| Altında ne olur | Ana sayfa örtü kalkmadan açılır, istekleri hemen başlar |
| Ne zaman oynamaz | Otomatik girişte (Açılış), istek başarısızsa, cihazda animasyonlar kapalıysa |
| Dokunma | Örtü varken ekran dokunmaya kapalıdır. Ekran okuyucu karşılama cümlesini okur |

### 3 Duyurular

Geri oklu sayfa, üst bantta "Duyurular". Yeniden eskiye sayfalı liste; satır ana sayfadakiyle aynıdır. İlk yüklemede iskelet, hatada `ErrorView`, boşsa "Henüz duyuru yok".

### 3 Duyuru detayı

Geri oklu sayfa, üst bantta "Duyuru". Başlık, altında yazan ve zaman (düzenlendiyse ", düzenlendi"), altında metnin tamamı. Satır sonları korunur. Kayıt listeden gelir, ayrı istek atılmaz; sayfa kayıtsız açılırsa Duyurular'a döner.

### 19 Ayarlar

Geri oklu sayfa. Seçim anında uygulanır, "Kaydet" yoktur, istek atılmaz.

| Öğe | Metin ve davranış |
|---|---|
| Tema | "Tema", üç seçenek: "Açık", "Koyu", "Sistem" |
| Yenileme aralığı | "Fiyatlar ne sıklıkla yenilensin?", iki seçenek: "3 saniye", "5 saniye" |
| Geliştirici modu | Anahtar. "Geliştirici modu", altında "Gizli butonları göster. Sadece test sürümünde görünür." Yayın sürümünde satır yoktur |
| Bilgi satırları | "Sürüm": "1.0.0" · "Sunucu": adresin sunucu kısmı, ör. "borsalig.onrender.com" |

**Yatay telefon ve büyük yazı:** Sayfaların hepsi kaydırılabilir. Kısayollar 360 dp'de ve 1,3 kat yazıda sığmazsa tek sütuna iner. Her yönde sadece üst bandın başlık satırı sabittir; bandın devamındaki 1. ve 4. bölüm içerikle kayar.

**Tuvalden ayrılan yerler:** Başlığın alt satırı "15 Ocak'ta bitiyor, 8 üye" yerine "Bitiş 15.01.2027, 8 üye"dir: ay adına gelen ek için ayrı kural gerekirdi, uygulamanın her yerinde tarih sayıyla yazılır. Yöneticide 3. bölümün altında "Son ligler" de vardır, çünkü 02 `LEAGUE_READ` olan herkese lig bölümü ister. Tuvaldeki "Yeni duyuru" ve "raporları aç" bağlantılarını, sayfaları yazan P13 ve P14 ekler.

## 5. Kullanıcı işlemleri ve iş kuralları

| İşlem | Kural |
|---|---|
| Devam eden lig | `status` `ACTIVE` ve kullanıcı ayrılmamış. Listenin ilk sayfasından, backend'in sırasıyla (yeniden eskiye) ilk 3 |
| Kendi satırı | Sıralamada `userId` oturumdaki kullanıcınınkine eşit olan satır. Sıra ve değer hesaplanmaz (INV-05) |
| Kişisel portföy | `GET /portfolios` listesinde ligi olmayan portföy. Kâr/zarar ve nakit sadece portföy detayında gelir |
| "Portföye git" | Kişisel portföyü seçer, sonra Portföy sekmesini açar. Yoksa son bakılan lig portföyü açılırdı |
| İlk liste | `GET /watchlists` cevabının ilk elemanı |
| Yönetim kısayolları | Menü öğelerinin listesinden gelir, ayrı liste tutulmaz. Geliştirici modunda izinsiz kısayollar işaretiyle görünür |
| Geliştirici modunda bölümler | Bölüm bir buton değildir: kodu olmayan kullanıcıya geliştirici modunda da çizilmez. Çizilseydi ana sayfa her açılışta kendiliğinden 403 alırdı |
| Tema | Bütün uygulamaya hemen uygulanır |
| Yenileme aralığı | Fiyat okuyan provider'lar yeni aralıkla sürer |
| Geliştirici modu | Açılınca gizli butonlar "geliştirici" etiketiyle görünür, sayfa koruması yetki koduna bakmaz. Kapanınca gizli öğeler kaybolur, yetkisiz sayfaya gidiş yine Ana sayfa'ya döner (FR-MOB-13) |

**Yenileme:** Alt menüde sekme değişince Ana sayfa bellekte kalır. Bu yüzden ana sayfanın her verisi ekrana dönünce ve uygulama öne gelince bir kez okunur. Ekran açıkken kişisel portföy ayardaki aralıkla, diğerleri 60 saniyede bir okunur. 02 FR-MOB-10 ana sayfa için aralık istemez; 60 saniye, açık kalan sayfanın bayatlamaması içindir.

Mobil sıra, kâr/zarar, hacim veya yüzde hesaplamaz.

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.7–5.9, 5.12 ve 5.13'tedir. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| Bölüm | Endpoint | Ne zaman |
|---|---|---|
| Bugün | `GET /admin/reports` | `REPORT_READ` |
| Lig sırası, diğer ligler | `GET /leagues?scope=mine&page=0&size=20`, sonra devam eden en fazla 3 lig için `GET /leagues/{id}/ranking` | `LEAGUE_READ` ve `LEAGUE_JOIN` |
| Son ligler | `GET /leagues?scope=all&page=0&size=3` | `LEAGUE_READ`, `LEAGUE_JOIN` yok |
| Kişisel portföy | `GET /portfolios`, sonra `GET /portfolios/{id}` | `PORTFOLIO_READ` |
| Takip ettiklerim | `GET /watchlists` | `WATCHLIST_MANAGE` |
| Piyasalar | `GET /markets` | Herkes |
| Duyurular | `GET /announcements?page=0&size=3` | Herkes |
| 3 Duyurular | `GET /announcements?page=&size=20` | Herkes |

Birbirine bağlı olmayan istekler aynı anda başlar. Kodu olmayan bölümün isteği hiç atılmaz. Duyuruları değiştiren üç işlem (yayınla, düzenle, sil) P13'ün ekranındadır; raporda yazma işlemi yoktur.

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Kim açabilir | Değilse |
|---|---|---|
| 3 Dashboard, Duyurular, Duyuru detayı, 19 Ayarlar | Giriş yapmış herkes | Girişsizse Login |

Dört rolün başlangıçta gördüğü bölümler (06 bölüm 2'deki eşlemeyle):

| Rol | Bölümler |
|---|---|
| Yatırımcı | Lig sırası, kişisel portföy, takip ettiklerim, diğer ligler, piyasalar, duyurular |
| İzleyici | Son ligler, piyasalar, duyurular |
| Piyasa Yöneticisi | Bugün, piyasalar, kısayollar (Piyasa yönetimi, Raporlar), son ligler, duyurular |
| Admin | Bugün, piyasalar, kısayollar (dördü), son ligler, duyurular |

Admin bir kodu kaldırınca bölüm, `/users/me` yenilendiğinde aynı karede kaybolur (FR-MOB-06).

## 8. Hata yönetimi ve validasyon kuralları

Bu modülde form yoktur.

| Durum | Nerede görünür |
|---|---|
| Bölümün ilk okuması başarısız | Bölümün yerinde "Bu bölüm okunamadı" ve "Tekrar dene" |
| Sıralamalardan biri okunamadı | Lig bölümlerinin ikisi birden okunamamış sayılır |
| Sonraki okuma başarısız | Son veri kalır, üstte şerit |
| 403 (yetki yeni kalktı) | SnackBar'da backend mesajı, oturum katmanından. `/users/me` yenilenir, bölüm kaybolur |
| 401 | Oturum kapanır (user-management.md bölüm 8) |
| Duyurular'da sonraki sayfa | Listenin altında mesaj ve "Tekrar dene" |
| Kayıtlı ayar bozuk | Varsayılan kullanılır: Sistem, 5 saniye, kapalı |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Kullanıcı yönetimi | Geçişi `AuthNotifier` başlatır. Çıkış Profil'e taşınır |
| Lig | `ILeagueRepository.getLeagues`, `getRanking`, `RankRow`, `LeagueRow`, `Routes.league` |
| Portföy | `portfoliosProvider`, `portfolioProvider`, `selectedPortfolioIdProvider` |
| İzleme listesi | `watchlistsProvider`. Ana sayfada bayatlamasın diye 60 saniyelik yenilemeye geçer |
| Piyasa | `marketsProvider`. P13 duyuru yönetimi bu modülün `Announcement`, `announcementsProvider` ve `AnnouncementRow`'unu kullanır |
| Raporlar | `Report`, `reportProvider`. P14 aynısını bütün alanlarıyla çizer ve "Bugün" bölümünü bağlantı yapar |
| Menü | `menuItems` ve `visibleSections`: yönetim kısayolları buradan gelir |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-MOB-09 | Dört rolün bölümleri ve kısayolları bölüm 7'deki gibi; kodu olmayan bölümün isteği atılmaz | Widget |
| FR-LGE-12 | Kendi satırı ve iki komşu; birinci, sonuncu ve tek üye; 4 devam eden ligde 3 sıralama isteği | Widget |
| FR-LGE-10 | Ayrılınan, başlamamış ve biten lig sayılmaz; devam eden lig yoksa başlık "Ana sayfa" ve "Devam eden ligin yok." | Widget |
| FR-PRT-02, 03, FR-PRT-08 | Kişisel portföyün değerleri olduğu gibi; "Portföye git" kişisel portföyü açar; yetkisizde bölüm yok | Widget |
| FR-WCH-02 | İlk listenin ilk 4 varlığı; liste yok ve boş liste → "Takip listesi oluştur" | Widget |
| FR-MKT-01 | Piyasaların durumu; yöneticide bölüm üsttedir | Widget |
| FR-RPT-01 | Bugünkü işlem ve hacim; geliştirici modunda yetkisize istek yok | Widget |
| FR-ANN-01 | Son 3, iki satır, "düzenlendi"; detayda satır sonları; sayfalı liste; boş liste | Birim, widget |
| NFR-MOB-02 | Bir bölüm hata verince diğerleri görünür, "Tekrar dene" sadece onu okur; yenileme hatasında veri kalır | Widget |
| FR-MOB-10 | Başka sekmeden dönünce ve uygulama öne gelince bölümler okunur | Widget |
| FR-MOB-16 | Girişte ve kayıtta oynar, 2,5 saniyede biter, istekler sürerken başlar; otomatik girişte, hatalı girişte ve animasyon kapalıyken oynamaz; hedef yokken üst banda iner | Widget |
| FR-MOB-12 | Tema ve aralık seçilince uygulanır ve saklanır; sürüm `pubspec.yaml` ile aynı; sunucu adı | Birim, widget |
| FR-MOB-13 | Anahtar açılınca gizli öğe işaretiyle görünür, kapanınca kaybolur; saklanır | Widget |
| FR-MOB-14 | Duyurularda ikinci sayfa | Widget |
| NFR-MOB-01 | 360×640, 390×844, 844×390 ve 1,3 kat yazıda taşma yok | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** giriş geçişi, dört rolün ana sayfası, tema ve aralık, İzleyici'nin 403 denemesi. Adımları P10'dadır.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Her bölüm ayrı widget ve ayrı `AsyncValue`'dur. Ekranın tamamını bekleten ortak bir `when` yoktur.
- Lig bölümlerinin verisi tek provider'dan gelir (`homeLeaguesProvider`): başlık, sıra ve "Diğer ligler" aynı cevaptan çizilir, birbirinden farklı an göstermez.
- Ana sayfa `leagueDetailProvider`'ı izlemez. O provider lig başına iki istek atar ve 3–5 saniyede bir okur; üç ligde saniyede bir isteği geçerdi.
- Geçiş router'ın üstünde, `MaterialApp.router`'ın `builder`'ında çizilir. `welcomeProvider` sadece "kim için oynayacak" bilgisini taşır, ekran ölçüsü bilmez.
- Başlangıç ve bitiş yerinin `GlobalKey`'leri `static` değildir, `welcomeAnchorsProvider`'dan alınır. Böylece her `ProviderScope`'un anahtarları ayrıdır, testler birbirinin widget'ını okumaz.
- `kDebugMode` sadece `developerModeProvider`'da ve Ayarlar'daki satırda geçer.
- Sürüm metni koddaki sabittir. `package_info` benzeri bir paket eklenmez, sabitin `pubspec.yaml` ile aynı kaldığını test denetler.
