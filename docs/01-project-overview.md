---
tags: [borsalig, mobil, pdd, genel-bakis]
---

# 01 – Proje genel bakışı

## 1. Proje

**BorsaLig**, sanal bakiyeyle borsa deneyimi kazandıran bir uygulamadır. Kullanıcı gerçek para riske atmadan hisse, kripto ve döviz alıp satar, portföyünün değerini ve kâr/zararını takip eder. Arkadaşlarıyla aynı başlangıç bakiyesiyle **yatırım ligleri** kurar ve lig süresince kimin daha iyi yatırım yaptığını sıralamada görür.

- **Kimler için:** Borsaya yeni başlayan ve yatırım yapmayı risksiz denemek isteyen öğrenciler ve arkadaş grupları.
- **Neden:** Gerçek borsada deneme yanılmanın bedeli paradır. BorsaLig gerçek borsanın temel kurallarını (piyasa saatleri, komisyon, emir kuyruğu, bloke tutar) simülasyonla uygular, lig rekabetiyle de öğrenmeyi oyuna çevirir.
- **Veri:** Fiyatlar gerçek piyasadan değil, backend'deki fiyat simülatöründen gelir. Uygulamadaki bütün veri canlı backend'den alınır, mock veya statik veri yoktur.

## 2. İki ders, iki repo

| Repo | Ders | İçerik |
|---|---|---|
| `borsalig-web` | Yazılım Doğrulama ve Geçerleme (YDG) | Spring Boot backend (`/api/v1` REST API), React web arayüzü, PostgreSQL şeması (Flyway), testler, CI/CD pipeline, AI test ajanı |
| `borsalig-mobil` | Mobil Programlama | Flutter Android uygulaması ve PDD dokümantasyonu (bu repo) |

- Mobil uygulama backend'in **canlı** API'sini kullanır: `https://borsalig.onrender.com/api/v1` (web K3, Render). Veritabanı Neon'daki PostgreSQL 16'dır (web K4). React arayüzü aynı Spring Boot uygulamasından sunulur (web K1).
- **Ortak gereksinim numaraları:** Bütün gereksinimler web `docs/requirements.md`'de numaralıdır (`FR-AUTH-01`, `FR-TRD-10` …). Mobil aynı numaraları kullanır, mobile özel olanlar `FR-MOB-xx` / `NFR-MOB-xx` alır (M13). Böylece bir gereksinim iki repoda da aynı adla izlenir (`10-traceability.md`).
- Mobil backend'i değiştirmez. İhtiyaçlar `PLAN.md` "Backend istekleri" (B1…) listesine yazılır ve web reposunda yapılır.

```mermaid
flowchart LR
    subgraph web["borsalig-web (YDG)"]
        BE["Spring Boot<br/>/api/v1 + JWT"]
        UI["React web arayüzü"]
        CI["GitHub Actions<br/>test + deploy"]
    end
    subgraph mobil["borsalig-mobil (Mobil)"]
        APP["Flutter uygulaması<br/>(Android)"]
        PDD["PDD dokümanları<br/>docs/"]
    end
    subgraph canli["Canlı ortam"]
        RENDER["Render<br/>borsalig.onrender.com"]
        DB[("Neon<br/>PostgreSQL 16")]
    end
    CI -- "jar + Docker imajı" --> RENDER
    BE -. "aynı uygulama" .- RENDER
    UI -. "aynı uygulamadan sunulur" .- RENDER
    RENDER --> DB
    APP -- "HTTPS + Bearer token" --> RENDER
    PDD -. "prompt → kod" .-> APP
```

## 3. Roller

Dört global rol vardır. Her kullanıcının tek bir rolü olur, kayıt olan kullanıcı Yatırımcı'dır (FR-AUTH-01, M7).

| Rol | Uygulamada ne yapar |
|---|---|
| **Admin** | Kullanıcıları yönetir (ekleme, rol değiştirme, pasifleştirme, silme), rollerin yetki listesini düzenler. Ayrıca piyasa yönetimi, duyurular ve raporlar |
| **Piyasa Yöneticisi** | Varlık ekler, düzenler, siler; piyasa olayı tetikler, simülatörü durdurur ve başlatır; duyuru yayınlar; raporları görür |
| **Yatırımcı** | Emir verir ve bekleyen emrini iptal eder, portföyünü izler, lig kurar ve koduyla katılır, izleme listesi ve fiyat alarmı kullanır |
| **İzleyici** | Piyasaları, ligleri, sıralamaları ve duyuruları görür, işlem yapamaz |

- Uygulama rol adına değil **yetki koduna** bakar (22 kod, ör. `ORDER_CREATE`). Admin rol-yetki eşlemesini ekrandan değiştirebildiği için menü ve butonlar `permissions[]` listesine göre gösterilir (M6). Asıl kontrol backend'dedir (NFR-SEC-05, NFR-SEC-08). Ayrıntı: [06](06-authentication-authorization.md).
- **Lig içi roller:** `OWNER` (ligi kurar; lig başlamadan düzenler, üye çıkarır, ligi siler) ve `MEMBER`. Global rolden bağımsızdır.

## 4. Kapsam

**Modüller** (web `requirements.md` önekleri, 147 FR; ayrıca 32 NFR):

| Önek | Modül | FR |
|---|---|---|
| AUTH | Kayıt, giriş ve kendi hesabı | 15 |
| USR | Kullanıcı yönetimi | 8 |
| ROLE | Rol ve yetki yönetimi | 6 |
| MKT | Piyasa, sektör ve varlık | 13 |
| SIM | Fiyat simülatörü ve piyasa saatleri | 11 |
| TRD | Emir | 29 |
| PRT | Portföy ve işlem geçmişi | 8 |
| LGE | Ligler | 25 |
| WCH | İzleme listesi | 8 |
| ALR | Fiyat alarmı | 9 |
| NTF | Bildirim | 6 |
| ANN | Duyuru | 5 |
| RPT | Raporlar | 4 |

Bunlara 32 fonksiyonel olmayan gereksinim (NFR-SEC, API, TST, CI) ve 8 invariant (INV-01…08) eklenir. Mobile özel gereksinimler [02](02-functional-requirements.md)'de.

**Ekranlar** (20; `Mobil.txt` en az 15 ister). P1 ekranları kayma olsa da kesilmez, P2'ler sadeleşebilir (`PLAN.md` "Takvim").

| # | Ekran | Öncelik | # | Ekran | Öncelik |
|---|---|---|---|---|---|
| 1 | Login | P1 | 11 | Lig detayı ve sıralama | P1 |
| 2 | Register | P1 | 12 | Bildirimler | P1 |
| 3 | Dashboard | P1 | 13 | Profil | P1 |
| 4 | Piyasalar (arama, filtre) | P1 | 14 | Kullanıcı yönetimi | P1 |
| 5 | Varlık detayı (fiyat grafiği) | P1 | 15 | Rol ve yetki yönetimi | P1 |
| 6 | Emir ver | P1 | 16 | Piyasa ve varlık yönetimi | P2 |
| 7 | Emirlerim / işlem geçmişi | P1 | 17 | İzleme listesi | P2 |
| 8 | Portföy | P1 | 18 | Fiyat alarmları | P2 |
| 9 | Ligler | P1 | 19 | Ayarlar | P2 |
| 10 | Lig oluştur / düzenle | P1 | 20 | İstatistikler ve raporlar | P2 |

**Veri modeli:** 20 tablo (`Mobil.txt` en az 15 ister): kullanıcı, rol ve yetki (4), piyasa ve varlık (4), lig (3), portföy ve emir (4), izleme listesi ve alarm (3), bildirim ve duyuru (2). Ayrıntı: [04](04-database-design.md).

## 5. Temel kurallar

Kuralların kesin hâli ve kabul kriterleri web `requirements.md`'de, mobilde görünen davranışları [02](02-functional-requirements.md)'de.

- **Tek sanal para birimi:** Bütün fiyatlar ve nakit sanal TL'dir, kur dönüşümü yoktur. Piyasanın para birimi sadece bilgi olarak gösterilir (S10). Kişisel portföy kayıtta 100.000 ile açılır (S12).
- **Piyasa saatleri:** Her piyasanın İstanbul saatiyle açılış ve kapanış saati vardır, hafta sonu sadece kripto açıktır (S11). Fiyatlar açık piyasada simülatörle değişir.
- **Sadece piyasa emri:** Piyasa açıksa emir o anki fiyattan hemen gerçekleşir, komisyon piyasanın oranıyla alınır. Piyasa kapalıysa emir **bekleyen emir** olarak kuyruğa girer, piyasa açılınca verilme sırasıyla gerçekleşir; bekleyen emir iptal edilebilir. İş kuralıyla reddedilen emir ret nedeniyle saklanır (web K10, S1, S4).
- **Blokaj:** Bekleyen alım emrinin tutarı nakitte, bekleyen satışın adedi pozisyonda bloke edilir. Yeni emir **kullanılabilir** nakit ve adede göre kontrol edilir (S5).
- **Ligler:** Herkes aynı başlangıç bakiyesiyle başlar. Lig başlamadan katılınır, OWNER ayarları düzenler veya ligi siler. Sıralama toplam varlığa göredir. Bitişte sıralama sabitlenir, kazanan bildirimle duyurulur. Süren ligden ayrılan üye sıralamadan çıkar (S13).
- **Mobil hesap yapmaz:** Bakiye, komisyon, kâr/zarar ve sıralama backend'de hesaplanır, mobil sonucu gösterir. Mobil sadece form validasyonu yapar (B11, M24).

## 6. Kapsam dışı

Web `requirements.md` "Kapsam dışı" ve AGENTS kesin kural 5:

- Limit emir ve diğer emir tipleri (sadece piyasa emri)
- Gerçek piyasa verisi
- WebSocket: fiyatlar ekran açıkken 3–5 saniyede bir periyodik istekle yenilenir
- Push bildirim (FCM): bildirimler uygulama içidir
- iOS ve Flutter web: hedef sadece Android
- Kod üretimi (freezed, json_serializable, riverpod_generator, build_runner) (M2)
- Refresh token, kullanıcıya özel lig daveti, günlük sıralama geçmişi
- Çoklu dil: arayüz sadece Türkçe
- Ayrı bir test veya staging ortamı

## 7. PDD yaklaşımı

Değerlendirmenin merkezi PDD'dir: gereksinimden prompt'a, prompt'tan koda ve teste giden yol dokümanlarda izlenebilir olmalıdır (`Mobil.txt`).

**Doküman yapısı:**

```
docs/
├── PLAN.md                 fazlar, kararlar (M1…), backend istekleri (B1…)
├── 01…10-*.md              temel dokümanlar (bu dosya dahil, M35)
├── modules/                modül dokümanları (11 başlık, Mobil.txt)
├── prompts/
│   ├── README.md           yazım standardı, şablonlar, indeks (M36)
│   ├── 01-, 02-*.md        plan ve doküman prompt'ları (P-x.y, kullanım kaydı)
│   ├── P03…P16_*.md        kod prompt'ları (adımlar, K kriterleri)
│   └── raporlar/           bitiş raporları (P<nn>_rapor.md)
└── test-plan.md            elle yapılan test senaryoları
```

**Sıra:** gereksinim (web `requirements.md`, mobil 02) → modül dokümanı (`modules/`) → prompt dokümanı (`prompts/P<nn>_*.md`) → kod (her Dart dosyasının ilk satırında `// P<nn>`) → test (adında gereksinim numarası) → bitiş raporu (`prompts/raporlar/`) → izlenebilirlik satırı (10).

**Git geçmişi kanıttır:** Bir modülün doküman ve prompt'u kodundan önce, ayrı bir commit'le girer. Her prompt'un bitiş raporunda (plan ve doküman prompt'larında kullanım kaydında) hangi araçla çalıştırıldığı, çıktısı, elle yapılan düzeltmeler ve commit hash'i durur. Kurallar: `AGENTS.md` "PDD kuralları", `prompts/README.md`.

## 8. Takvim ve teslim

Demo 4–8 Ocak 2027 arasında. Ayrıntı ve kayma planı `PLAN.md` "Takvim"de.

| Tarih | Faz |
|---|---|
| 17 Ara | Faz 0 – Plan ve kurallar |
| 21 Ara | Faz 1 – PDD temel dokümanları (G1: 01–04, 06, izlenebilirlik iskeleti) |
| 22–30 Ara | Sadece web |
| 31 Ara | Faz 2 – 05, 07, 08, 09 ve API kontrolü (G2) |
| 1 Oca | Faz 3 – İskelet ve auth |
| 2 Oca | Faz 4 – Piyasa, emir, portföy. Akşam web `main` donar |
| 3 Oca | Faz 5 – Lig, izleme listesi, alarm, bildirim |
| 4 Oca | Faz 6 – Dashboard, profil, ayarlar, yönetim ekranları |
| 5 Oca | Faz 7 – Test, izlenebilirlik, teslim |

## 9. Dokümanlar haritası

| Doküman | Ne anlatır |
|---|---|
| [01 – Genel bakış](01-project-overview.md) | Bu dosya: proje, roller, kapsam, PDD, takvim |
| [02 – Fonksiyonel gereksinimler](02-functional-requirements.md) | Web gereksinimlerinin mobilde nasıl göründüğü ve mobile özel gereksinimler (`FR-MOB`) |
| [03 – Teknik mimari](03-technical-architecture.md) | Flutter katmanları, Riverpod, router, ApiClient, klasör yapısı |
| [04 – Veritabanı tasarımı](04-database-design.md) | 20 tablo, kolonlar, kısıtlar, ilişkiler, silme davranışı, başlangıç verisi |
| 05 – UI/UX kuralları (`05-ui-ux-guidelines.md`) | Tema, ekran düzenleri, responsive kurallar, Loading/Error/Empty (Faz 2'de yazılacak) |
| [06 – Kimlik doğrulama ve yetki](06-authentication-authorization.md) | Akışlar, token, HTTP durumları, yetki kodları, ekran ve buton eşlemesi |
| 07 – Kodlama standartları (`07-coding-standards.md`) | Adlandırma, kod kalıpları, test ve güvenlik kuralları (Faz 2'de yazılacak) |
| 08 – Yayın ve işletim (`08-deployment.md`) | Canlı ortam, release APK, yayın kontrolü (Faz 2'de yazılacak) |
| 09 – API şartnamesi (`09-api-specification.md`) | Mobilin kullandığı endpoint'ler, istek ve cevap alanları (Faz 2'de yazılacak) |
| [10 – İzlenebilirlik](10-traceability.md) | Gereksinim → modül → prompt → kod → test tablosu |
| [Prompt kuralları](prompts/README.md) | Prompt yazım standardı, şablonlar, numaralama, Flutter sistem bağlamı, prompt indeksi |
| [PLAN](PLAN.md) | Fazlar, görevler, mobil kararları (M1…), backend istekleri (B1…) |
| `modules/` | Her modülün 11 başlıklı dokümanı (kodundan önce yazılır) |
| `test-plan.md` | Elle yapılan test senaryoları ve sonuçları (Faz 7) |
| [AGENTS](../AGENTS.md), [CLAUDE](../CLAUDE.md) | Yapay zekâ ajanlarının uyduğu kurallar |
| `Mobil.txt` | Hocanın ödev metni, şartların asıl kaynağı |
| Web: `docs/requirements.md` | Numaralı ortak gereksinimler, invariant'lar |
| Web: `BorsaLig.md` | Projenin ilk kararları (uzun, sadece ilgili bölüm okunur) |
