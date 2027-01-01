---
tags: [borsalig, mobil, pdd, prompts]
---

# 02 – PDD temel dokümanları

**Amaç:** Mobil PDD'nin temel dokümanlarını (`docs/01…10-*.md`) web gereksinimleriyle tutarlı, yapay zekâya referans verilebilir biçimde yazmak.

**Bağlam:** Bu kümede kod yazılmaz, sadece doküman çıkar. Web Faz 2'de `c:\borsalig-web\docs\requirements.md` (145 FR, 31 NFR, 8 INV) yazıldı ve web K9, K10 kararları verildi. G1 sırasında mobilin B17 isteğiyle FR-PRT-02, FR-LGE-10 ve 23 genişledi, FR-LGE-25 eklendi (web `4954499`, 146 FR). G1'de (Faz 1) 01, 02, 03, 04, 06 ve 08'in iskeleti yazılır. 05 ve 07 G2'nin başında (Faz 2) bu dosyanın sonuna eklenecek prompt'larla yazılır. 04 ve 06, web Faz 3 (veri modeli) ve Faz 4 (kimlik doğrulama) prompt'larının referansıdır (M17, B16).

Doküman prompt'ları önceden yazılır, kullanıcı onaylar, sonra çalıştırılır (M22). Böylece aynı referans dokümanlarla aynı dokümanın yeniden üretilebilmesi sağlanır.

**Gereksinimler:** Bu küme gereksinimleri kendisi yazar (02). Karşıladığı ödev şartları: `Mobil.txt` PDD bölümü (genel bakış, gereksinimler, mimari, veritabanı, UI/UX, auth dokümanları; izlenebilirlik; önce doküman sonra kod).

**Referans dokümanlar:**

| Dosya | Bölüm | Neden |
|---|---|---|
| `AGENTS.md`, `CLAUDE.md`, `docs/PLAN.md` | Tamamı | Kurallar, kararlar (M1…), ekranlar, backend istekleri |
| `Mobil.txt` | Tamamı | Ödev şartları |
| `c:\borsalig-web\docs\requirements.md` | Tamamı | Ortak gereksinimlerin tek kaynağı |
| `c:\borsalig-web\docs\PLAN.md` | Kararlar (K3, K5, K9, K10), Mobil backend istekleri | Web kararları |
| `c:\borsalig-web\docs\prompts\README.md` | Tamamı | K9 şablonu, atıf biçimi |
| `c:\borsalig-web\BorsaLig.md` | §8, §9, §11, §12, §15, §19 | Roller, veri modeli, API taslağı, iş kuralları, mobil oturum, PDD planı |
| `docs/prompts/README.md` | Tamamı | Mobil prompt kuralları |

Öncelik: mobil `PLAN.md` kararları → `requirements.md` ve web `PLAN.md` → `BorsaLig.md`.

> [!note] Yollar 25 Ara'da değişti (P-2.9, M35)
> P-2.1…P-2.8'in metinleri verildikleri gibi durur, içlerindeki yollar o günkü yollardır. Yeniden çalıştırılırken: `docs/prompts/0N-<temel doküman>.md` → `docs/0N-<temel doküman>.md`, `08-traceability.md` → `docs/10-traceability.md`, `07-api-specification.md` → `docs/09-api-specification.md`.

## Promptlar

### P-2.1 – G1 geçişi: okuma, plan ve sorular (21 Ara 2026)

Web Faz 2 oturumunda hazırlanan geçiş metni. Kullanıcı yapıştırdı (aynen):

````text
# G1 geçişi: web Faz 2 bitti, mobil Faz 1 başlıyor

Bu klasör BorsaLig'in mobil tarafı (`c:\borsalig-mobil`): Flutter uygulaması ve PDD dokümantasyonu. Backend ayrı bir repoda: `c:\borsalig-web` (Spring Boot, YDG dersi). Bu mesaj, web reposunda 21 Aralık 2026'da yapılan Faz 2 oturumunun özeti ve mobilde yapılacak G1 işinin tarifi. O oturumu görmedin, gereken her şey burada ve aşağıdaki dosyalarda.

**Şimdilik dosya yazma.** Önce oku, sonra bu mesajın sonundaki "İlk adım" bölümüne göre bana plan ve sorularını sun.

`c:\borsalig-web` altındaki hiçbir dosyayı değiştirme, sadece oku. Web tarafında bir değişiklik gerekiyorsa "Backend istekleri" tablosuna yaz, o iş web oturumunda yapılır.

---

## 1. Oku (bu sırayla)

1. Bu repodaki `AGENTS.md`, `CLAUDE.md`, `docs/PLAN.md` (özellikle Kararlar M1–M20, Ekranlar, Backend istekleri B1–B16, Faz 1)
2. `c:\borsalig-web\docs\requirements.md`: **tamamını oku.** Ortak gereksinimlerin tek kaynağı bu dosya (145 FR, 31 NFR, 8 invariant).
3. `c:\borsalig-web\docs\prompts\README.md`: prompt dokümanlarının yeni şablonu (K9). Mobil prompt dosyaları da buna uyacak.
4. `c:\borsalig-web\docs\prompts\03-gereksinimler.md`: `requirements.md`'yi üreten prompt. Şablonun dolu bir örneği ve kullanım kaydı nasıl tutuluyor, buradan gör.
5. `c:\borsalig-web\docs\PLAN.md`: Kararlar tablosu (K5, K9, K10 yeni) ve "Mobil backend istekleri (B1–B16)" bölümü
6. `c:\borsalig-web\BorsaLig.md`: sadece §8 (roller), §9 (veri modeli, **güncellendi**), §11 (API taslağı, **güncellendi**), §12 (iş kuralları, **güncellendi**), §15 (mobil oturum), §19 (PDD planı). Dosyanın tamamını okuma.
7. Hocanın PDD örneği: `C:\Projects\MobilGelistirme\flutter_pdd\flutter_pdd\prompts\` (README.md ve 2-3 dosya yeter). Web şablonu buradan türetildi.

İki dosya çelişirse: `requirements.md` ve web `PLAN.md` kararları, `BorsaLig.md`'den önce gelir.

---

## 2. Web Faz 2'de ne oldu

### 2.1 PDD şablonu değişti (web K9)

Hoca mobil ders için bir PDD örneği verdi (`flutter_pdd/prompts`). Web reposunda backend prompt'ları bu örneğe göre kuruldu, `docs/prompts/README.md`'de kuralları var:

- Her prompt kümesi bir dosya: `NN-modul-adi.md`. İçindeki prompt'lar `P-x.y`, kabul kriterleri `AC-x.y`.
- Başlıklar: hocanın 6 başlığı (Amaç, Bağlam, Promptlar, Kabul kriterleri, Kapsam dışı, Çıktılar) + 4 ek (Gereksinimler, Referans dokümanlar, Doğrulama, Kullanım kaydı).
- Kod dosyasının ilk satırında hangi prompt'tan geldiği yazılır: `// P-7.3 – Emir servisi`.
- Test adında `AC` değil gereksinim numarası (`FR-...`) geçer, çünkü AI ajanı ve izlenebilirlik tablosu FR numarasına bakar.
- Commit'lenmiş dosya adı ve `P`/`AC` numaraları değişmez (mobil 08 bunlara atıf yapacak).
- Faz 0 ve 1 prompt dosyası olmadan yapılmıştı, `01-iskelet.md` ve `02-pipeline-ve-deploy.md` başlarında "sonradan yazıldı" notuyla geriye dönük eklendi.

**Mobile etkisi:** Mobil M14 ve B15 "mobil prompt şablonu kullanılır" diyor. Bu eski şablon (`BorsaLig.md` §19) artık geçersiz, yerine web K9 şablonu geçti. Mobil prompt dosyaları da K9 şablonuyla yazılacak.

### 2.2 Gereksinimler yazıldı

`c:\borsalig-web\docs\requirements.md` hazır:

| Modül | Önek | Sayı | | Modül | Önek | Sayı |
|---|---|---|---|---|---|---|
| Kayıt, giriş, kendi hesabı | AUTH | 15 | | Portföy | PRT | 8 |
| Kullanıcı yönetimi | USR | 8 | | Ligler | LGE | 24 |
| Rol ve yetki | ROLE | 6 | | İzleme listesi | WCH | 8 |
| Piyasa, sektör, varlık | MKT | 13 | | Fiyat alarmı | ALR | 9 |
| Simülatör, piyasa saatleri | SIM | 11 | | Bildirim | NTF | 6 |
| Emir | TRD | 28 | | Duyuru | ANN | 5 |
| | | | | Raporlar | RPT | 4 |

Ayrıca NFR-SEC (7), NFR-API (8), NFR-TST (8), NFR-CI (8) ve INV-01…08 (her biri için AI ajanının API'den nasıl denetleyeceği).

Önemli yapı bilgileri:
- Her modülde bir **"API:"** satırı (endpoint listesi) ve bir tablo: `No | Gereksinim | Yetki | Kabul kriteri | İlgili`.
- Gereksinimler rol adına değil **yetki koduna** bağlı (admin rol-yetki eşlemesini değiştirebiliyor). Başta "Roller ve varsayılan yetkiler" tablosu var: 22 yetki kodu × 4 rol.
- "Ortak kabul kuralları": 200 başarı, 400 validasyon, 401 kimlik yok, 403 yetki yok **veya kayıt başkasının**, 404 yok, 409 çakışma, 422 iş kuralı. Reddedilen istek hiçbir şeyi değiştirmez (tek istisna: 422 alan emir `REJECTED` olarak saklanır).
- "İlgili" sütununda mobil B numaraları geçiyor; B1–B13'ün hepsi en az bir gereksinimde karşılandı.
- Kabul kriterlerinde elle hesaplanmış sayısal örnekler var. Mobil 02'de bunlar tekrar yazılmaz, numarayla atıf yapılır.

### 2.3 Bu oturumda verilen kararlar

Kullanıcıyla tek tek konuşuldu. Mobil 02'yi ve ekran davranışlarını doğrudan etkiliyorlar.

| # | Karar | Nerede |
|---|---|---|
| **K10** | **Kapalı piyasada emir reddedilmez, kuyruğa alınır** (gerçek borsadaki gibi). Emir `PENDING` bekler, piyasa açılınca verilme sırasına göre o anki fiyattan gerçekleşir. Kurallar gerçekleşme anında yeniden denetlenir; para yetmezse `REJECTED` olur. | FR-TRD-10, 20, 21 |
| | **Emir durumları:** `PENDING`, `FILLED`, `REJECTED`, `CANCELLED`. Sadece `PENDING` emir iptal edilebilir. | FR-TRD-22, 23 |
| S4 | **Reddedilen emir saklanır** (Midas'taki gibi), ret nedeniyle birlikte emir geçmişinde görünür. | FR-TRD-01, 18 |
| S5 | **Blokaj** (bankalardaki gibi): bekleyen alım emri tutarı kadar nakdi, bekleyen satış emri adedi kadar pozisyonu bloke eder. `availableCash` = nakit − bloke, `availableQuantity` = adet − bloke. Yeni emirler kullanılabilir tutarla denetlenir. Bloke para toplam varlığa ve sıralamaya dahildir. | FR-TRD-25…27, FR-PRT-05 |
| S6 | Lig bitince o ligin bekleyen emirleri iptal edilir. | FR-TRD-24 |
| S2 | Para 2 hane, fiyat 4 hane, `HALF_UP`. | NFR-API-07 |
| S3 | Lig başlamadan emir verilemez. | FR-TRD-14 |
| S7 | Çıkışta sunucu token'ı geçersiz kılmaz, token cihazdan silinir (M5 ile aynı). Pasifleştirilen kullanıcının token'ı ise hemen geçersiz olur. | FR-AUTH-11, 15 |
| S8 | Geçmişi olmayan kullanıcı silinir, geçmişi olan silinemez (422), pasifleştirilir. | FR-USR-05, 07 |
| S9 | **Roller sabit (4 rol).** Admin rol oluşturmaz/silmez, sadece rollerin yetki listesini değiştirir. Mobil ekran 15 bu şekilde çalışır. | FR-ROLE-01…05 |
| S10 | Tek sanal para birimi (TL), kur dönüşümü yok. `currency` sadece bilgi. | — |
| S11 | Hafta sonu piyasalar kapalı (`weekendOpen`; CRYPTO açık). | FR-SIM-01 |
| S12 | Kişisel portföy kayıtta otomatik 100.000 ile açılır, sıfırlama yok. | FR-PRT-01 |
| S13 | OWNER başlamamış ligi silebilir. **Üye ligden kendisi ayrılabilir** (kullanıcının kararı): başlamamış ligde üyelik ve portföy silinir; süren ligde sıralamadan çıkar, portföyü okunur kalır, yeni emir veremez; biten ligden ve OWNER ayrılamaz. | FR-LGE-21…24 |
| S14 | LLM'e ulaşılamazsa deploy durmalı mı: Faz 10'a bırakıldı. | — |
| K5 | Şema yönetimi Flyway. | — |

Kullanıcının onayladığı diğer öneriler: şifre en az 8 karakter; e-posta büyük/küçük harf duyarsız; kayıt cevabı giriş cevabıyla aynı (token döner); şifre değiştirirken eski şifre yanlışsa **422** (401 değil, çünkü 401 mobilde oturumu kapatıyor); admin kendini pasifleştiremez; davet kodunu sadece üyeler görür; biten ligin sıralaması bitiş anındaki değerlerle sabitlenir; bekleyen emir gerçekleşince veya reddedilince bildirim gelir (`ORDER_FILLED`, `ORDER_REJECTED`); sayfalar 0'dan başlar, varsayılan 20, en fazla 100.

### 2.4 Veri modeli güncellendi (`BorsaLig.md` §9)

20 tablo korundu, alan eklendi:
- `markets.weekend_open`
- `portfolios.reserved_cash`, `portfolios.starting_balance`
- `holdings.reserved_quantity`
- `orders.status` (PENDING/FILLED/REJECTED/CANCELLED), `orders.reserved_amount`, `orders.reject_reason`, `orders.version`
- `leagues.winner_id`, `leagues.status` (PENDING/ACTIVE/FINISHED)
- `league_members.final_value`, `league_members.left_at`
- `price_alerts.created_at`, `announcements.updated_at`
- `notifications.type`: PRICE_ALERT, LEAGUE_FINISHED, ORDER_FILLED, ORDER_REJECTED
- Benzersizlik kuralları (e-posta, piyasa kodu, sembol, davet kodu, kullanıcı başına tek kişisel portföy …) §9'un sonunda.

### 2.5 API taslağı güncellendi (`BorsaLig.md` §11)

Yeni uçlar: `/users/me` (GET, PUT, şifre), `/sectors`, `/portfolios/{id}`, `/portfolios/{id}/trades`, lig düzenleme/silme/ayrılma, bildirim okundu/hepsini okundu/okunmamış sayısı, duyuru POST/PUT/DELETE, `/admin/roles/{id}/permissions`, `/admin/sectors`, `GET /admin/simulator`. Test uçlarına (sadece test/ci) `/api/test/clock` ve `/api/test/orders/process-pending` eklendi. Kesin liste `requirements.md`'deki her modülün "API:" satırında.

### 2.6 Mobil backend istekleri (B1–B16) eşlendi

Web `docs/PLAN.md` "Mobil backend istekleri" bölümünde her B isteği bir gereksinim numarasına ve bir web fazına bağlandı. Mobil `PLAN.md`'deki tabloda durumları güncellenecek (aşağıda).

### 2.7 Takvim

Web 2 gün geride (Faz 2 hedefi 19 Ara'ydı, 21 Ara'da bitti). Bu yüzden G1 bölündü:

- **G1'de (şimdi):** 01, 02, 03, **04, 06**, 08 (boş tablo ve kural). 04 ve 06 web Faz 3 (entity) ve Faz 4 (auth) prompt'larının referansı (M17, B16), bu yüzden kesin hâlleriyle yazılır.
- **G2'nin başında (31 Ara):** 05 (UI/UX) ve 07 (API). Mobil kod G2'de başladığı için "önce doküman, sonra kod" kuralı bozulmaz; 07 o zaman Swagger'la tek seferde doğru yazılır.

---

## 3. G1'de yapılacaklar

### 3.1 Dokümanlar

| Doküman | Nasıl | Not |
|---|---|---|
| `01-project-overview.md` | Hızlı | Amaç, kapsam, roller, iki repo ilişkisi, kapsam dışı (`requirements.md` "Kapsam dışı") |
| `02-functional-requirements.md` | **#birlikte** | Aşağıdaki 3.2 |
| `03-technical-architecture.md` | Hızlı | Spring Boot + Flutter, katmanlar (M1, M3), oturum (M5), ortamlar. Emir kuyruğu ve blokajın akışı (Mermaid) |
| `04-database-design.md` | **#birlikte**, kesin hâl | `BorsaLig.md` §9'un yeni hâli: 20 tablo, alanlar ve tipler (para `numeric(…,2)`, fiyat `numeric(…,4)`), kısıtlar, ilişkiler, Mermaid ER diyagramı. Web Faz 3 bunu referans alacak, web §9 ile birebir tutarlı olmalı |
| `06-authentication-authorization.md` | **#birlikte**, kesin hâl | Kayıt/giriş/çıkış, token saklama, 401/403 davranışı, 22 yetki kodu ve varsayılan rol-yetki tablosu (`requirements.md`'den), ekran-yetki eşlemesi, sahiplik kuralları (403), yetki değişikliğinin hemen etkili olması. Web Faz 4 bunu referans alacak |
| `08-traceability.md` | Sadece iskelet | Boş tablo ve doldurma kuralı. Web prompt'larına atıf biçimi: `borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)` |
| `05`, `07` | **G2'ye** | Şimdi yazılmaz |

### 3.2 `02-functional-requirements.md` nasıl yazılır

- Ortak gereksinimler **web numaralarıyla** (`FR-TRD-01` …). Web'deki kabul kriterleri kopyalanmaz, numarayla atıf yapılır; mobil 02 bunları **ekran davranışıyla** genişletir (hangi ekranda, hangi buton, yükleniyor/boş/hata durumu, hangi mesaj).
- Mobile özel olanlar `FR-MOB-xx`, `NFR-MOB-xx` (M13): token saklama, otomatik giriş, periyodik fiyat yenileme, ayarlar, geliştirici modu (M11) gibi.
- `INV-01…08` listelenir, mobilin bunları nasıl gösterdiği (ör. bakiye hiçbir yerde eksi görünmez) yazılır; mobil iş kuralı hesaplamaz (B11).
- Bu oturumun kararlarından ekranlara yansıyacak olanlar:
  - **Emir ver (ekran 6):** piyasa kapalıysa "emriniz piyasa açılınca gerçekleşecek" bilgisi; ön kontrol `availableCash` / `availableQuantity` ile.
  - **Emirlerim (ekran 7):** dört durum, `REJECTED` için ret nedeni, `PENDING` için "İptal" butonu ve bloke tutar.
  - **Portföy (ekran 8):** nakit, bloke nakit ve kullanılabilir nakit ayrı; pozisyonda bloke adet.
  - **Lig ekranları (9–11):** "Ligden ayrıl" (OWNER'da yok), OWNER için başlamamış ligde "Ligi sil"; davet kodu sadece üyeye; biten ligde sabit sıralama ve kazanan.
  - **Bildirimler (ekran 12):** dört bildirim türü; okunmamış sayısı rozeti.
  - **Rol ve yetki (ekran 15):** roller sabit, sadece yetki atanır.
  - **Profil (ekran 13):** şifre değiştirmede eski şifre yanlışsa 422 mesajı, oturum kapanmaz.

### 3.3 Mobil `PLAN.md` güncellemeleri

- **M14** ve **B15** metni: "mobil prompt şablonu" yerine "web K9 şablonu (`borsalig-web/docs/prompts/README.md`)".
- **B1–B16 durumu:** ⏳ → "eşlendi (web PLAN.md)". B15 web tarafında tamamlandı.
- **Faz 1 kutuları:** 05 ve 07, G2'nin başındaki faza taşınır; Faz 1 "Bitti sayılır" tanımı buna göre güncellenir.
- **Takvim ve "Şu an"** satırı: G1 21 Ara'da yapılıyor (19 Ara değil).
- Bu oturumdaki kararlar (K10 kuyruk, S5 blokaj, S9 sabit roller, S13 ligden ayrılma …) Kararlar tablosuna atıf olarak eklenebilir; tekrar tartışılmaz.

### 3.4 Prompt dosyaları

- `docs/prompts/documentation.md` (K9 şablonuyla): G1 dokümanlarını yazdıran prompt'lar. **Bu geçiş metni ilk kaydıdır**, "Promptlar" bölümüne aynen girer.
- `docs/prompts/project-setup.md` eski şablonla yazılmış. K9 şablonuna çekilmesini öner (içerik ve kullanım kaydı korunur, başlıklar değişir). Dosya adlandırmasının web gibi numaralı mı (`01-...`) yoksa `Mobil.txt`'deki gibi mi (`project-setup.md`) olacağını kullanıcıya sor.

---

## 4. Kurallar

- `c:\borsalig-web` altında hiçbir dosyayı değiştirme.
- Gereksinim numaralarını değiştirme, yeniden numaralama yapma. Web'de olmayan ortak bir gereksinim gerekiyorsa "Backend istekleri"ne yaz.
- Uydurma: bir şey belirsizse kullanıcıya sor. Mobilde yeni bir kural önerirsen "(öneri)" diye işaretle.
- 02, 04, 06 #birlikte: kod yok ama önce kısa plan, sonra küçük adımlar, kullanıcı onaylar.
- Dokümanlar Türkçe; tablolar ve Mermaid diyagramları Obsidian'da açılacak.
- Commit ve push sadece kullanıcı isteyince. Commit mesajı Türkçe ve kısa. Commit'e Co-Authored-By satırı ekleme.

## 5. Bitti sayılır

01, 02, 03, 04, 06, 08 (iskelet) yazıldı ve commit'lendi; mobil `PLAN.md` güncellendi; `prompts/documentation.md` kullanım kaydıyla var. Sonra web reposunda **Faz 3 (veri modeli)** yeni bir oturumla başlar ve mobil 04'ü referans alır.

## İlk adım

Okumayı bitirince bana şunları sun, dosya yazmadan:
1. G1 için 3-5 maddelik plan (hangi doküman hangi sırayla, hangisi #birlikte).
2. Okurken bulduğun çelişkiler veya eksikler (ör. mobil Ekranlar tablosu ile yeni kararlar arasında).
3. Sorular: her birinde kısa gerekçe ve önerin.
````

Aynı mesajda kullanıcının eki (aynen):

````text
bu doküman faz 2 de konuştuğumuz mobil tarafında senin hatırlaman için oluşturulan geçiş dosyası şimdi  gerekli dosya yollarını verecem C:\borsalig-web burada web ile ilgili istediğin şeyi görebilirsin , C:\Projects\MobilGelistirme\flutter_pdd\flutter_pdd\prompts bu dosya yolunda da hocanın geçen derste attığı örnek pdd dosyası ama bizimki bundan çok ama çok daha kapsamlı olacak örnek anlamında bu proje bizim gereksinimlerimize göre değiştirecez tabi ki de gerekli gereksinim dosyası web kısmında oluşturuldu mobil in faz 1 için görevlere başlayalım
````

**Ajanın cevabı (özet).** 5 adımlı plan (hazırlık → 04 → 06 → 01 + 03 → 02 + 08), 18 çelişki veya eksik, 7 soru. Kullanıcı bütün önerileri kabul etti (P-2.2).

| # | Soru veya bulgu | Sonuç |
|---|---|---|
| 1 | Prompt dosya adları numaralı mı? | Numaralı, `Mobil.txt` adları korunur (M21). `project-setup.md` → `01-project-setup.md` |
| 2 | Doküman prompt'ları önceden mi yazılsın? | Evet, bu dosyadaki P-2.3…P-2.8 (M22) |
| 3 | 02'nin kapsamı | Mobilde görünen FR'ler satır alır, diğerleri numarasıyla listelenir (M23) |
| 4 | Emir ekranında ön kontrol | Komisyon hesaplanmaz (M24) |
| 5 | Alarm düzenleme API'de yok; ayrılmış/biten lig portföyü ayırt edilemiyor | Düzenleme yok (M25); B17 |
| 6 | Ekran 16'nın erişimi tek koda bağlı; kullanıcı oluşturma ekranı yok | M26 |
| 7 | Commit planı | 3 doküman commit'i: (a) plan ve prompt dosyaları, (b) 04 + 06, (c) 01, 02, 03, 08 |
| — | Oturum ayrıntıları (login 401, ağ hatası, `/users/me` tazeleme, saat dilimi) | M27, 06'ya girer |
| — | Rol kodları, `leagues.status` kolonu, silinen portföyün `REJECTED` emirleri | P-2.3'te karar olarak sorulur |
| — | Commit hash'i yanlış (`8165aad` → `f690c08`), M20 canlı adres, Faz 4–6 görev metinleri, AGENTS örnek test adı | P-2.2'de düzeltildi |

### P-2.2 – Hazırlık: plan, kurallar ve prompt dosyaları (21 Ara 2026)

Kullanıcının mesajı (aynen):

````text
Öneriler kabul
````

Mesaj, P-2.1'in cevabındaki planı ve 7 sorunun önerilerini onaylar. Aşağıdaki metin plan adımı 1'in yeniden kullanılabilir hâlidir. Ajan bu metni aynı oturumda, işi yaparken yazdı.

```text
G1 hazırlığını yap. Kod yok, sadece doküman. c:\borsalig-web'e dokunma.

1. docs/prompts/README.md: web docs/prompts/README.md'deki K9 şablonunu mobile uyarla. Yöntem, dosya adı ve numaralar (NN-ad.md, P-x.y, AC-x.y; numaralar değişmez; başka repoya atıf repo adıyla), şablon tablosu ve boş şablon (Doğrulama: flutter analyze, flutter test), mobil prompt yazma kuralları (nereye, sözleşme, ekran davranışı, yetki kodu, iş kuralı sınırı, test, sınır, backend etkisi), kod prompt'ları için Flutter genel sistem bağlamı (AGENTS.md'nin özeti), koda ve teste atıf (Dart dosyasının ilk satırı // P-x.y), kalite kapısı, 14 prompt kümesinin tablosu (AGENTS.md'deki sırayla numaralı: 01-project-setup … 14-testing; her birinin fazı ve ekranları).
2. docs/prompts/project-setup.md'yi git mv ile 01-project-setup.md yap ve K9 başlıklarına çek. Prompt metinleri ve kullanım kaydı aynen kalır; eski "Prompt 1/2" P-1.1/P-1.2 olur. Başına şablon değişikliği notu koy. Commit hash'ini git log'la doğrula.
3. docs/prompts/02-documentation.md: K9 şablonuyla. P-2.1 = G1 geçiş metni ve kullanıcının eki, aynen. Ajanın cevabının özeti tablo olarak. P-2.2 = bu prompt. P-2.3…P-2.8 = sırayla 04, 06, 01, 03, 02, 08'i yazdıracak, aynen tekrar kullanılabilir prompt'lar. Her biri: referanslar, önce sorulacak kararlar (#birlikte olanlarda), dosyanın bölümleri, kurallar, bitince dur. Kabul kriterleri (AC-2.x), kapsam dışı (05 ve 07 G2'de P-2.9 ve sonrası olarak eklenecek), çıktılar, doğrulama komutları, kullanım kaydı.
4. docs/PLAN.md:
   - "Şu an" satırı, takvim (G1 21 Ara, web 2 gün geride), G1 açıklaması.
   - M14 metni web K9'a; M20 canlı adres (web K3); yeni kararlar M21–M27 (kabul edilen öneriler); web kararlarına (K9, K10, S2–S13) atıf notu.
   - Ekranlar tablosu: Dashboard yetki koduna göre bölümler; ekran 7 iptal ORDER_CANCEL; ekran 10 ve 11 OWNER işlemleri ve ligden ayrılma; ekran 14 kullanıcı ekleme; ekran 16 kodlardan herhangi biri; ekran 18 düzenleme yok.
   - Backend istekleri: B1–B16 durumu "eşlendi (web PLAN.md)", B15 ✅, M14/B15 metni; yeni B17 (portföy listesinde lig durumu ve ayrılma bilgisi).
   - Faz 1 görevleri ve "bitti sayılır" (05 ve 07 Faz 2'ye, üç commit), Faz 2'ye 05 ve 07; Faz 3–6'daki prompt dosya adları numaralı; Faz 4–6 görev metinleri K10, S5, S13, M24–M26'ya göre. Faz 0'daki commit hash'i f690c08.
5. AGENTS.md: Belgeler tablosuna prompts/README.md; PDD kuralı 3'ü K9'a (README'ye atıf, numaralı dosya listesi, Dart dosyasının ilk satırı); kural 4'teki örnek test adı (FR-AUTH-04); kural 5'teki izlenebilirlik örneği P numaralarıyla; kural 8 K9; komutlarda canlı adres; bilinen tuzaklarda sunucunun açılış süresi ve saat dilimi (M27).

Bitince değişiklikleri özetle ve dur. Commit kullanıcı isteyince.
```

### P-2.3 – 04-database-design.md (kesin hâl) #birlikte

```text
docs/prompts/04-database-design.md dosyasını yaz. Kesin hâldir: web Faz 3 (entity'ler ve Flyway migration'ları, borsalig-web: docs/prompts/04-veri-modeli.md) bu dosyayı referans alır (M17, B16). Önce kararları sor, onaydan sonra dosyayı yaz.

Referanslar: c:\borsalig-web\BorsaLig.md §9 (20 tablo, alanlar, benzersizlik kuralları), c:\borsalig-web\docs\requirements.md (alan adları ve kurallar: AUTH, USR, MKT, TRD, PRT, LGE, WCH, ALR, NTF, ANN; NFR-API-07, 08; INV-01…08), c:\borsalig-web\docs\PLAN.md K5 (Flyway), docs/PLAN.md kararları.

Kurallar:
- §9 ile birebir tutarlı ol: tablo ve alan eklenmez, çıkarılmaz, adı değişmez. §9'da olmayan her şey (tip, uzunluk, varsayılan, ON DELETE, CHECK, index) "(öneri)" olarak işaretlenir, kullanıcı onaylayınca işaret kalkar. §9'da bir eksik bulursan dosyaya ekleme, "Açık noktalar"a ve kullanıcıya yaz; o iş web oturumunda yapılır.
- Tablo sayısı 20'dir (Mobil.txt en az 15 ister).

Adım 1 – Kararları sor (dosya yazmadan). Her biri için gerekçe ve öneri:
1. Anahtarlar: id tipi ve üretimi.
2. Para alanları (cash_balance, reserved_cash, starting_balance, reserved_amount, commission, final_value) numeric(?,2); fiyat alanları (current_price, price, target_price) numeric(?,4); avg_cost para mı fiyat mı; commission_rate hassasiyeti.
3. Zaman: timestamp (saat dilimsiz, Europe/Istanbul, NFR-API-08); open_time, close_time için time.
4. Sabit değerler (side, type, status, condition, league_members.role, notifications.type): varchar + CHECK mi, PostgreSQL enum mu.
5. Metin uzunlukları: requirements.md'deki sınırlarla (FR-AUTH-04, FR-LGE-02, FR-WCH-01, FR-ANN-02).
6. Rol adları (roles.name) ve API'deki user.role değerleri; permissions.code'un 22 değeri ve açıklamaları (requirements.md "Roller ve varsayılan yetkiler").
7. leagues.status kolonunda ne saklanır: requirements.md'ye göre PENDING ve ACTIVE saatten hesaplanır, FINISHED zamanlanmış görevle yazılır.
8. Silme davranışı (ON DELETE): lig silinince, üye çıkarılınca veya ayrılınca silinen portföyün emirleri (başlamamış ligde REJECTED emir olabilir, FR-TRD-14; FR-LGE-09, 21, 22); izleme listesi silinince öğeleri (FR-WCH-04); kullanıcı, varlık, piyasa ve sektör sadece geçmişi yoksa silinir (FR-USR-07, FR-MKT-08, 09, 12).
9. Benzersizlik ve kısmi index'ler (§9 sonu; e-posta harf duyarsız), CHECK kısıtları (INV-01, INV-02: cash_balance ≥ 0, 0 ≤ reserved_cash ≤ cash_balance, quantity ≥ 1, 0 ≤ reserved_quantity ≤ quantity, fiyat > 0 …).
10. version alanları (portfolios, holdings, orders) ve neden gerektikleri (FR-TRD-19, iptal ile gerçekleşmenin çakışması).
11. Index'ler: sık sorgular (emir listesi, fiyat geçmişi, bildirimler, sıralama).
12. Başlangıç verisi: 4 rol, 22 yetki, role_permissions (requirements.md tablosu), 4 piyasa (kod, ad, para birimi, saatler, komisyon oranı, weekend_open), sektörler, örnek varlıklar.

Adım 2 – Onaydan sonra dosyayı şu bölümlerle yaz (Obsidian frontmatter, Türkçe):
1. Amaç ve kaynaklar: §9 ile ilişki, web Faz 3'ün bu dosyayı nasıl kullanacağı, mobilin tablolara doğrudan erişmediği.
2. Genel kurallar: adlandırma (snake_case, çoğul tablo adı), tipler, zaman, para ve fiyat yuvarlaması (NFR-API-07), sabit değerler.
3. ER diyagramı: Mermaid erDiagram, 20 tablo, ilişki kardinaliteleri, her tabloda anahtar alanlar.
4. Tablolar: her tablo "### <n>. <tablo_adı>" başlığıyla (n = §9'daki sıra), bir cümle amaç ve | Kolon | Tip | Null | Varsayılan | Kısıt | Açıklama (ilgili FR) | tablosu.
5. İlişkiler ve silme davranışı: | FK | Hedef | ON DELETE | Neden (FR) |.
6. Benzersizlik, CHECK kısıtları ve index'ler.
7. Saklanmayan, hesaplanan değerler: availableCash, availableQuantity, holdingsValue, totalValue, profitLoss, piyasanın open alanı, ligin ACTIVE durumu … Her biri için formül değil, requirements.md numarası (FR-PRT-04 gibi).
8. Başlangıç verisi (Flyway seed).
9. Veri bütünlüğü: transaction sınırları, optimistic locking, hangi invariant'ı hangi kısıt koruyor (INV → kısıt eşlemesi).
10. Mobil ile ilişki: hangi mobil ekran hangi tabloların verisini (API üzerinden) gösterir.
11. Açık noktalar ve web oturumuna gidecekler.

Bitince kararları ve açık noktaları özetle, sonra dur.
```

### P-2.4 – 06-authentication-authorization.md (kesin hâl) #birlikte

```text
docs/prompts/06-authentication-authorization.md dosyasını yaz. Kesin hâldir: web Faz 4 (borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md) bu dosyayı referans alır (M17, B16). Önce kısa bir plan ve kararları sun, onaydan sonra yaz.

Referanslar: c:\borsalig-web\docs\requirements.md (Roller ve varsayılan yetkiler, Ortak kabul kuralları, AUTH, USR, ROLE, her modülün "yetkisi olmayan" FR'si, NFR-SEC, NFR-API-02, INV-07, INV-08), c:\borsalig-web\BorsaLig.md §8 ve §15, docs/PLAN.md (M5, M6, M7, M8, M11, M26, M27, Ekranlar tablosu), AGENTS.md "Backend ile bağlantı".

Kurallar:
- Yetki kodları ve varsayılan eşleme requirements.md'deki tabloyla birebir aynıdır (22 kod × 4 rol). Kod eklenmez, adı değişmez.
- Ekran ve buton görünürlüğü yetki koduna bağlıdır, rol adına değil (M6). Görünürlük sadece arayüz içindir, asıl kontrol backend'dedir (NFR-SEC-05).
- Her kural ilgili FR / NFR / INV numarasıyla yazılır. Kaynaklarda olmayan bir kural "(öneri)" diye işaretlenir.

Önce sorulacaklar (gerekçe ve öneriyle): yetkisiz route'a gidilince ne olur (yönlendirme veya "yetkiniz yok" ekranı); alt menünün hangi kodlarla oluştuğu (en fazla 5 öğe, kalanı "Daha fazla"); geliştirici modunun (M11) hangi butonları gösterdiği; otomatik girişte sunucu uyanırken gösterilecek ekran.

Dosyanın bölümleri (Obsidian frontmatter, Türkçe):
1. Amaç ve kapsam: mobil ve backend tarafı, kaynaklar.
2. Kimlik doğrulama akışları: kayıt (FR-AUTH-01…04), giriş (05…07), otomatik giriş (M5, FR-AUTH-12), çıkış (FR-AUTH-15, S7), şifre değiştirme (FR-AUTH-14). Her biri için Mermaid sequenceDiagram (Ekran → Provider → ApiClient → Backend → TokenStorage).
3. Token yönetimi: flutter_secure_storage, 24 saat, refresh token yok, token ve şifre loglanmaz, expiresAt cihaz saatiyle karşılaştırılmaz (M27), interceptor her isteğe Bearer ekler.
4. HTTP durumlarına göre mobil davranış: | Durum | Ne zaman (requirements "Ortak kabul kuralları") | Mobil ne yapar |. 400 alan bazlı hatalar (NFR-API-05), 401 (token silinir, login'e; login ve register cevabındaki 401 hariç, M27), 403 (mesaj, oturum kalır, /users/me yenilenir, M27), 404, 409, 422 (mesaj; şifre değiştirmede eski şifre yanlış), ağ hatası ve zaman aşımı (token silinmez, Tekrar dene).
5. Roller ve yetki kodları: 4 global rol; 22 kod × 4 rol tablosu (requirements.md'den aynen); her kodun açıklaması; lig içi roller (OWNER, MEMBER).
6. Ekran erişimi: 20 ekranın her biri için | # | Ekran | Gereken kod (veya "Giriş yapmış herkes") | Kod yoksa | Faz |. Route koruması (go_router redirect) ve alt menü.
7. İşlem ve buton eşlemesi: | Ekran | Buton / işlem | Yetki kodu | Ek koşul (sahiplik, OWNER, lig durumu, emir durumu) | FR |. Bütün yazma işlemleri dahil.
8. Sahiplik ve lig içi roller: hangi kayıtlar sahiplik ister (requirements "Ortak kabul kuralları", INV-07), OWNER işlemleri ve durum koşulları (FR-LGE-07…09, 21…24), davet kodunun görünürlüğü (FR-LGE-11).
9. Yetki değişikliğinin etkisi: yetkiler her istekte veritabanından okunur (B3, FR-ROLE-04, FR-USR-04); pasifleştirilen kullanıcının token'ı hemen geçersiz olur (FR-AUTH-11); mobilde /users/me ne zaman yenilenir ve menü nasıl güncellenir (M27); Admin rolünden ROLE_MANAGE çıkarılamaz (FR-ROLE-05), admin kendini pasifleştiremez (FR-USR-06).
10. Backend tarafı (web Faz 4 için): JWT ve filtre (tokensız istek olduğu gibi geçer), getAuthorities (rol + yetki kodları), endpoint → @PreAuthorize yetki kodu tablosu (requirements.md'deki her modülün API satırından), açık adresler (NFR-SEC-03), 401/403'ün ApiError formatı (NFR-API-02).
11. Güvenlik notları ve riskler: çalınan token 24 saat geçerli (S7), cihazda saklama, HTTPS, test endpoint'leri canlıda yok (NFR-SEC-04).
12. Beklenen test senaryoları: mobil (route guard, PermissionGate, 401/403 davranışı) ve backend (requirements numaralarıyla), her biri FR numaralı.

Bitince özetle ve dur.
```

### P-2.5 – 01-project-overview.md

```text
docs/prompts/01-project-overview.md dosyasını yaz. Kısa ve okunur olsun (1-2 sayfa), ayrıntı için diğer dokümanlara atıf yap.

Referanslar: Mobil.txt, docs/PLAN.md, AGENTS.md, c:\borsalig-web\docs\requirements.md (Roller, Kapsam dışı), c:\borsalig-web\docs\PLAN.md (K1, K3, K4).

Bölümler (Obsidian frontmatter, Türkçe):
1. Proje: BorsaLig ne yapar (sanal bakiye, hisse alım-satımı, portföy, yatırım ligleri), kimler için, neden.
2. İki ders, iki repo: borsalig-web (Spring Boot backend, React web arayüzü, CI/CD; YDG) ve borsalig-mobil (Flutter, PDD; Mobil). Uygulama canlı /api/v1'i kullanır (https://borsalig.onrender.com, web K3). Ortak gereksinim numaraları. Mermaid diyagramı: iki repo, canlı backend, PostgreSQL (Neon), mobil ve web istemciler.
3. Roller: 4 global rol, her birinin uygulamada ne yaptığı, yetki koduna bağlılık (ayrıntı 06). Lig içi roller.
4. Kapsam: modüller (requirements.md modül önekleri), 20 ekranın listesi (PLAN.md "Ekranlar", P1/P2), 20 tablo (ayrıntı 04).
5. Temel kurallar: tek sanal para birimi (S10), piyasa saatleri ve emir kuyruğu (K10), blokaj (S5), ligler; ayrıntı 02 ve requirements.md.
6. Kapsam dışı: requirements.md "Kapsam dışı" + AGENTS.md kesin kural 5.
7. PDD yaklaşımı: doküman yapısı (01–08, modules/, prompts/), sıra (gereksinim → modül → prompt → kod → test → 08), Git geçmişinin kanıt olması.
8. Takvim ve teslim: fazlar ve demo (PLAN.md).
9. Dokümanlar haritası: her dokümanın tek cümlelik açıklaması ve linki.

Kurallar: requirements.md'deki kabul kriterlerini kopyalama. Uydurma; bilinmeyen bir şeyi yazma, kullanıcıya sor. Bitince dur.
```

### P-2.6 – 03-technical-architecture.md

```text
docs/prompts/03-technical-architecture.md dosyasını yaz. Mimariyi etkileyen her değişiklik ileride bu dosyaya işlenir (AGENTS.md PDD kuralı 6).

Referanslar: AGENTS.md (Teknoloji, Klasör yapısı, Ekran kuralları, Backend ile bağlantı, Bilinen tuzaklar), docs/PLAN.md (M1–M6, M11, M27), c:\borsalig-web\docs\PLAN.md (K1, K3, K4, K5, K8, K10), c:\borsalig-web\BorsaLig.md §5 ve §15, c:\borsalig-web\docs\requirements.md (TRD giriş metni, FR-TRD-10, 20…27, NFR-API-01…08), docs/prompts/04-database-design.md, docs/prompts/06-authentication-authorization.md.

Bölümler (Obsidian frontmatter, Türkçe):
1. Genel mimari: Mermaid diyagramı (Flutter uygulaması, React, Spring Boot, PostgreSQL, Render, Neon, GitHub Actions). Tek kaynak backend'dir, mobil hesap yapmaz (B11).
2. Backend özeti: katmanlar (controller → service → repository, I-arayüz + impl), RootEntity / ApiError, Clock, Flyway (K5), profiller, simülatör. Ayrıntı web reposunda; atıf yap.
3. Mobil mimari: katmanlar (screens → providers → repositories → services, M1, M3), klasör yapısı (AGENTS.md'den), Mermaid diyagramı, her katmanın sorumluluğu ve yasakları. Riverpod'un rolü kısaca (kullanıcı Flutter'ı yeni öğreniyor: provider, Notifier, AsyncValue ilk geçtiği yerde bir cümleyle açıklanır).
4. Veri akışı: bir ekranın veriyi alması (ekran → provider → repository → ApiClient → backend → RootEntity → model → AsyncValue), sequenceDiagram. Hata akışı (ApiError → ApiException → ErrorView / SnackBar).
5. Oturum: M5 ve M27, 06'ya atıf; uygulama açılışı akışı (flowchart).
6. Emir kuyruğu ve blokaj (K10, S5): emir durumları için Mermaid stateDiagram (PENDING, FILLED, REJECTED, CANCELLED ve geçiş nedenleri: piyasa açık/kapalı, açılışta işlenme, kural tutmaması, iptal, lig bitişi); blokajın nakit ve adede etkisi (flowchart veya tablo, requirements.md numaralarıyla, örnek sayı kopyalamadan); mobilin bu akışta neyi gösterdiği (ekran 6, 7, 8, 12).
7. Periyodik yenileme: hangi ekranlar, aralık (ayar, M4), ekran kapanınca durması, bildirim rozeti.
8. Ortamlar: yerel backend (10.0.2.2, cleartext sadece debug), canlı (Render, HTTPS, açılış ~2 dk), --dart-define ile API_BASE_URL, debug/release farkı (geliştirici modu M11).
9. Paketler ve neden seçildikleri; kod üretimi yok (M2).
10. Test mimarisi: sahte repository ile override, test türleri (M12), test adı FR numarası.
11. Mimari kararlar tablosu: M ve K numaralarıyla.

Kurallar: requirements.md'deki iş kuralı formüllerini kopyalama, numarayla atıf yap. Bitince dur.
```

### P-2.7 – 02-functional-requirements.md #birlikte

```text
docs/prompts/02-functional-requirements.md dosyasını yaz. Ortak gereksinimler web numaralarıyla girer, mobil bunları ekran davranışıyla genişletir. Mobile özel olanlar FR-MOB / NFR-MOB numarası alır (M13). Adım adım çalış: her adımın sonunda dur, kullanıcı onaylasın.

Referanslar: c:\borsalig-web\docs\requirements.md (tamamı), docs/PLAN.md (Ekranlar, M4–M13, M23–M27), docs/prompts/06-authentication-authorization.md (ekran ve buton eşlemesi), docs/prompts/04-database-design.md, AGENTS.md "Ekran kuralları".

Kurallar:
- Web numaraları değişmez, yeni ortak numara verilmez. Web'de olmayan ortak bir gereksinim gerekiyorsa PLAN.md "Backend istekleri"ne yazılır ve kullanıcıya söylenir.
- Web'in kabul kriterleri ve sayısal örnekleri kopyalanmaz; numarayla atıf yapılır. Mobil satır sadece mobilde görüneni yazar.
- Kapsam (M23): Mobilde görünen davranışı olan FR satır alır. Sadece backend'i ilgilendiren FR'ler (zamanlanmış görevler, simülatör iç kuralları, eşzamanlılık, test endpoint'leri …) modülün sonunda "Mobilde karşılığı yok" satırında listelenir. Bu listede her numara tam yazılır (FR-SIM-02, FR-SIM-03 …), aralık yazılmaz; doğrulama komutu buna dayanır. Böylece requirements.md'deki her FR dosyada bir kez geçer.
- Mobil iş kuralı hesaplamaz (B11), backend'in değerini gösterir; sadece form validasyonu yapar (M24).
- Kaynaklarda olmayan mobil kural "(öneri)" diye işaretlenir.
- Ekran numaraları mobil PLAN.md "Ekranlar" tablosundandır (BorsaLig.md §10'daki numaralar değil).

Dosyanın yapısı (Obsidian frontmatter, Türkçe):
1. Giriş: dosyanın amacı, web requirements.md ile ilişkisi, numaralama kuralları, (öneri) işareti.
2. Mobilde ortak kurallar: HTTP durumlarına göre ekran davranışı (06'ya atıf), Loading / Error / Empty, sayfalı listeler (NFR-API-04), validasyon hatalarının alan altında gösterimi (NFR-API-05), para ve fiyatın gösterimi (NFR-API-07: 2 ve 4 hane), zamanların gösterimi (NFR-API-08, M27), sabit değerlerin Türkçe etiketleri (BUY → Alım, PENDING → Bekliyor …).
3. Modül bölümleri, requirements.md'deki sırayla: "## <Modül adı> (<ÖNEK>)", bir cümle kapsam, ilgili ekranlar, tablo:
   | No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
   - Gereksinim: web'deki başlık, kısaltılmış.
   - Ekran: mobil ekran numarası ve adı.
   - Mobil davranış: hangi buton veya alan, form validasyonu, başarıda ne görünür, hangi hata kodunda hangi mesaj, boş durumda ne yazar.
   - Görünürlük: yetki kodu ve ek koşul (06 ile aynı).
   Sonra "Mobilde karşılığı yok: FR-XXX-NN, …" satırı.
4. Mobile özel gereksinimler: FR-MOB-01 … (token saklama, otomatik giriş, 401/403 davranışı, route koruması, yetki koduna göre menü, periyodik fiyat yenileme, okunmamış bildirim rozeti, ayarlar, geliştirici modu M11, sunucu uyanırken bekleme mesajı …) ve NFR-MOB-01 … (responsive telefon/tablet, zaman aşımları, token/şifre loglanmaz, Türkçe arayüz, Android, flutter analyze temiz, test adlarında numara …). Tablo: | No | Gereksinim | Ekran | Kabul kriteri (ölçülebilir) | İlgili (M, B, FR) |.
5. Invariant'lar: INV-01…08 için | INV | Mobilde nasıl görünür | Ekran |. Mobil değeri düzeltmez veya gizlemez, olduğu gibi gösterir; invariant'ları backend ve AI ajanı denetler.
6. Ekran → gereksinim özeti: 20 ekranın her biri için ilgili numaralar (08 bunu kullanır).
7. Açık noktalar.

Adımlar (her adımın sonunda dur ve özetle):
1. Giriş, mobilde ortak kurallar, AUTH, USR, ROLE.
2. MKT, SIM.
3. TRD, PRT (K10, S4, S5, M24: emir ekranında piyasa kapalıysa kuyruk bilgisi, kullanılabilir nakit ve adet, dört emir durumu, ret nedeni, iptal ve bloke tutar, portföyde nakit / bloke / kullanılabilir ayrımı).
4. LGE (S13: ligden ayrılma, OWNER'ın ligi silmesi, davet kodu sadece üyeye, biten ligde sabit sıralama ve kazanan).
5. WCH, ALR (M25: alarm düzenleme yok), NTF (dört tür, rozet), ANN, RPT.
6. FR-MOB, NFR-MOB.
7. Invariant'lar, ekran özeti, açık noktalar ve doğrulama komutları.
```

### P-2.8 – 08-traceability.md (iskelet)

```text
docs/prompts/08-traceability.md dosyasının iskeletini yaz. Satırlar ilgili modül bitince eklenir (AGENTS.md PDD kuralı 5), şimdi sadece yapı ve kural yazılır.

Referanslar: AGENTS.md (PDD kuralları 4, 5), docs/prompts/README.md (atıf biçimi), c:\borsalig-web\docs\prompts\README.md ("Mobil ile bağlantı", prompt kümeleri tablosu), docs/prompts/02-functional-requirements.md.

Bölümler (Obsidian frontmatter, Türkçe):
1. Amaç: gereksinim → modül → prompt → kod → test zinciri; hocanın "izlenebilirlik" şartı.
2. Doldurma kuralı: ne zaman satır eklenir (modül bitince, kullanım kaydıyla aynı anda), kim ekler (ajan), kim kontrol eder (kullanıcı); 02'deki her mobil satır ve her FR-MOB en sonunda bir satır alır; "Mobilde karşılığı yok" olanlar sadece backend sütunlarıyla, isteğe bağlı.
3. Atıf biçimi: mobil prompt "prompts/06-trading.md (P-6.2)", web prompt "borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)", kod "mobil: lib/screens/trading/order_screen.dart" ve "borsalig-web: OrderServiceImpl#buy", test "mobil: test/screens/order_screen_test.dart" ve "borsalig-web: OrderServiceTest". Test adlarında FR numarası geçtiği için arama komutu (grep) ile doğrulanır.
4. Boş tablo: | Gereksinim | Modül | Mobil prompt | Web prompt | Mobil kod | Web kod | Mobil test | Web test |, modül başlıklarıyla (requirements.md sırası) ve bir örnek satır (FR-TRD-01, "örnek" diye işaretli).
5. Doküman izlenebilirliği: 01–08'in hangi prompt'la yazıldığı (bu dosya, P-2.x) ve commit'i.
6. Doğrulama komutları: 02'deki her numaranın 08'de bir satırı var mı; test adlarında geçen numaralar.

Bitince dur.
```

### P-2.9 – Doküman yapısı ve prompt biçimi (25 Ara 2026)

Kullanıcının mesajı (aynen):

````text
https://github.com/Baki187/Yakit-Pusulasi/tree/main/docs arkadaşımın projesini incele docs içerisini senden istediğim bu şekilde 01-project-overview.md .... 08-deployment.md ye kadar mesela promptlar oluşturmuş ayrıca docs içinde /docs/prompts diye bir dosyası daha var onun içinde de bu yukarıdaki mdlere göre promptlar oluşturmuş onunkini çok iyi incele bizim sisteme entegre etmek istiyorum sadece dediğim bu iki kısımı
````

Ajan iki reponun dokümanlarını karşılaştırdı ve üç soru sordu. Kullanıcının seçimleri:

| Soru | Seçim |
|---|---|
| Kod prompt'larının biçimi | Arkadaşınınkiyle aynı (`P<nn>_<ad>.md`, altı bölüm, `K` kriterleri, bitiş raporu) → M36 |
| Şimdi ne kadarı yazılsın | Sadece yapı: taşıma, yeniden numaralama, bağlantılar, README ve boş indeks. Yeni doküman ve prompt içeriği Faz 2 ve sonrasında → M35 |
| Commit'lenmemiş tasarım değişiklikleri | Önce ayrı commit (`80d0a03`) |

### P-2.10 – Prompt şablonuna eklemeler (30 Ara 2026)

Kullanıcının ilk mesajı (aynen):

````text
peki şimdi senden bir şey isteyecem iki repoyu iyi incele prompt mantığını iyi anla ondan sonra bizim sistemi de ona benzer bir şekilde kurgularız sana repo linklerini veriyorum  https://github.com/eneshasanbese/SahaBul/tree/main/docs ve https://github.com/Baki187/Yakit-Pusulasi/tree/main/docs bunları iyice incele biz de yavaştan promptları oluşturmaya başlayalım sadece şimdilik incele bu arada web kısmı da bitti artık mobil kısmı geliştirecez
````

Ajan iki reponun dokümanlarını ve prompt'larını karşılaştırdı, bizde eksik olanları listeledi. Kullanıcının ikinci mesajı (aynen):

````text
bizim projeye uygun olacak şekilde eklemeye çalış ikisinden de ama nihayetinde bizim proje yapılış biçimine sadık kalsın tek backend vs  bulursun sen render 2 dk sonra uyanıyor sıkıntı yok faz 11 ile ilgili çok önemli bir şey yok bence onların çoğu çalışıyor zaten teslimden önce tek tek denerim vakit kaybetmeden mobil kısmına geçelim yeni karaları verdikten sonra
````

Sonuç: karar M37.

### P-2.11 – 05-ui-ux-guidelines.md

Çalıştırmadan önce M34 (hitap dili) kararlaştırılmış olmalı.

```text
docs/05-ui-ux-guidelines.md dosyasını yaz. Modül dokümanları ve kod prompt'ları ekranı buradan okuyacak: renk, yazı boyu, ölçü ve widget adları kesin değer olsun, "uygun bir renk" gibi ifade kalmasın.

Referanslar:
- Tasarım tuvali (M29): https://claude.ai/artifact/ReQpQggME1qpWu5WB4ydyu. Sadece "A Puan Durumu" sayfasının 48 ekranı geçerli; "B Hesap Defteri" ve "C Düz Cümle" seçilmeyen yönler, kullanılmaz. Tuval sadece okunur, değiştirilmez. Okunan sürüm numarasını kullanım kaydına yaz.
- docs/02-functional-requirements.md ("Mobilde ortak kurallar", "Ekranlar ve gereksinimler", FR-MOB-03, 09…12, 14…16, NFR-MOB-01, 02, 06, 11), docs/06-authentication-authorization.md (bölüm 4, 6, 7), docs/03-technical-architecture.md (bölüm 7), docs/PLAN.md (Ekranlar, Alt ekranlar, M6, M10, M24, M26, M29–M34).
- borsalig-web: docs/prompts/11-react-arayuzu.md "Tasarım dili (mobil ile ortak)" (web K11). Aynı renk iki kaynakta farklıysa değiştirme, söyle.

Bölümler (Obsidian frontmatter, Türkçe):
1. Tasarım ilkeleri: "Puan Durumu" yönü, kehribarın tek anlamı ("sen buradasın" ve bildirim rozeti), yeşil ve kırmızı sadece kâr/zarar, fiyat yönü ve durum için, gölge ve kart ızgarası yok.
2. Renkler: açık tema tablosu (ad, değer, nerede, Dart'taki adı). ColorScheme'e giren ve ThemeExtension'a giren renkler ayrı. Koyu tema (FR-MOB-12): tuvalde koyu ekran yok, değerler "(öneri)" olarak türetilir. Metin/zemin çiftlerinin kontrast oranı iki tema için hesaplanır ve yazılır (gövde metni en az 4,5).
3. Yazı: Sofia Sans ve Sofia Sans Extra Condensed, boy ve kalınlık tablosu, tabular rakam. google_fonts paketi yok; dosyalar assets/fonts altına girer, indirilmesi P03'te kullanıcı onayıyla yapılır.
4. Ölçüler: kenar boşluğu, satır yüksekliği, köşe, çizgi, dokunma alanı (en az 48 dp).
5. Ortak widget'lar: her biri için ad, dosya (lib/widgets/), aldığı bilgiler, kullanıldığı ekranlar. En az: LoadingView, üç çubuklu gösterge, iskelet satır, ErrorView, EmptyState, PermissionGate, durum rozeti, fiyat ve kâr/zarar metni, lig sırası satırı, onay diyaloğu, uygulama üst çubuğu.
6. Ekran durumları: yükleniyor, yenileniyor, boş, hata, yazma sürüyor; her birinin görünüşü ve metin kalıbı.
7. Gezinme: Mermaid akışı (açılış → giriş → alt menü → ekranlar), üst çubuk, geri davranışı. Hangi öğenin hangi kodla göründüğü 06 bölüm 6'dadır, kopyalama.
8. Ekranlar: 20 ekran ve alt ekranlar tablosu (tuvaldeki dosya, düzen, kullanılan ortak widget'lar, birincil eylem).
9. Responsive: kırılım 600 dp; yan menü, liste–detay (4 → 5, 9 → 11, 14), yatay telefon, 360 dp.
10. Metin: hitap dili (M34), buton ve boş durum metinlerinin kalıbı, backend mesajının değiştirilmeden gösterilmesi. Biçimler ve etiketler için 02'ye atıf.
11. Hareket: üç çubuk, fiyat yönü (FR-MOB-15), girişten ana sayfaya geçiş (FR-MOB-16), animasyonu kapalı cihaz.
12. Erişilebilirlik: simge butonlarının etiketi, rengin tek bilgi olmaması (ok ve işaret), büyük yazıda taşma olmaması.
13. Test beklentileri: hangi kuralın widget testiyle, hangisinin emülatörde deneneceği.
14. Açık noktalar.

Tuvalde olmayan her değer "(öneri)" diye işaretlenir. Tuvalde olup 02 veya 06 ile çelişen her şey düzeltilmeden listelenir. M34 kararına göre 02'deki mobil metinler de düzeltilir (backend'den gelen mesajlar hariç). Bitince dur.
```

### P-2.12 – 07-coding-standards.md

```text
docs/07-coding-standards.md dosyasını yaz. Kod prompt'larının ortak girdisi olacak: ajan bu dosyayı okuyunca projenin tarzında Dart yazabilmeli.

Referanslar: AGENTS.md (klasör yapısı, ekran kuralları, kesin kurallar, bilinen tuzaklar), docs/03-technical-architecture.md (bölüm 3, 4, 9, 10), docs/prompts/README.md (3.3, 3.5, 6, 7), docs/PLAN.md (M1–M4, M12), pubspec.yaml ve pubspec.lock, analysis_options.yaml, Pub Cache'teki paket kaynakları.

Bölümler (Obsidian frontmatter, Türkçe):
1. Amaç ve öncelik: çelişirse AGENTS.md geçerlidir; bu dosya ayrıntıyı ve örneği verir.
2. Dil ve sürümler: Dart, Flutter ve paketlerin pubspec.lock'taki kesin sürümü.
3. Klasör ve adlandırma: dosya, sınıf, provider, route ve test adları; her satırda bir örnek.
4. Katman kuralları: hangi katman neyi import edebilir (03 bölüm 3'e atıf).
5. Kod kalıpları, kısa Dart örnekleriyle: model (fromJson, null alan, para, zaman, bilinmeyen enum), sayfa sonucu, repository arayüzü ve impl, provider, AsyncNotifier, veri ekranı (AsyncValue.when), form ve ApiException alan hataları, periyodik yenileme, ref.invalidate.
6. Hata yönetimi: ApiException'dan ekrana; okuma ve yazma hatası farkı (06 bölüm 4'e atıf).
7. Arayüz kodu: renk ve yazı sadece temadan, ortak widget'lar, const, context.mounted, Türkçe metinlerin yeri.
8. Güvenlik: token, şifre, log, adres.
9. Test: dosya yeri, test adı, sahte repository, widget testi kalıbı, neyin test edilmediği (M12).
10. Yorumlar: ilk satırdaki prompt numarası; yorum ne zaman yazılır.
11. Denetim komutları: README 3.5'e atıf, burada tekrar edilmez.

Örnekler IOrderRepository gibi projenin kendi adlarıyla yazılır. Yazılan her Dart örneği scratchpad'de geçici bir projede flutter analyze ile denenir, sonuç kayda yazılır. AGENTS.md'deki kural değiştirilmez; eksik veya çelişkili bulunan söylenir. Bitince dur.
```

### P-2.13 – 08-deployment.md

```text
docs/08-deployment.md dosyasını yaz. Kapsam mobil uygulamanın derlenmesi, kurulması ve canlı sunucuyla çalıştırılmasıdır. Backend'in yayını web reposunda yapılır, buraya sadece mobilin bilmesi gerekenler yazılır.

Referanslar: docs/03-technical-architecture.md (bölüm 8), docs/PLAN.md (M11, M20, Faz 7), docs/02-functional-requirements.md (FR-MOB-03, 13, NFR-MOB-03, 05, 07), android/app/build.gradle.kts, android/app/src/*/AndroidManifest.xml, android/.gitignore, pubspec.yaml, borsalig-web: docs/PLAN.md (K3, K4, K8).

Bölümler (Obsidian frontmatter, Türkçe):
1. Genel resim: APK → HTTPS → Render → Neon; tek canlı backend, web ve mobil aynı API'yi kullanır.
2. Canlı ortam: adres, sağlık ucu (/actuator/health), uyku ve uyanma süresi, kota.
3. Yapılandırma: API_BASE_URL (--dart-define), debug ve release farkı tablosu (adres, cleartext, geliştirici modu, INTERNET izni).
4. Android ayarları: uygulama kimliği, görünen ad, izinler, sürüm numarası (pubspec version). Şu anki hâl ve olması gereken ayrı yazılır.
5. İmza: şu an release derleme debug anahtarıyla imzalanıyor. Seçenekler ve öneri; anahtar ve şifre repoya girmez, anahtarı kullanıcı üretir.
6. Derleme ve kurulum: komutlar (PowerShell), APK'nın yolu, emülatöre ve telefona kurma.
7. Demo öncesi: sunucuyu uyandırma, demo kullanıcılarının hazır olması, yedek plan.
8. Yayın kontrol listesi: her satır komut veya elle adım ve beklenen sonuç.
9. Sorun giderme: belirti, sebep, çözüm (ağa çıkamayan release APK, uyuyan sunucu, 10.0.2.2, cleartext).
10. Açık noktalar.

Şifre, bağlantı dizesi veya demo hesabının şifresi yazılmaz. Canlı sunucuya sadece okuma isteği atılır. Bitince dur.
```

### P-2.14 – 09-api-specification.md

```text
docs/09-api-specification.md dosyasını yaz. Kaynak canlı sunucunun OpenAPI çıktısıdır; ezberden veya 02'den alan adı yazma.

Referanslar: https://borsalig.onrender.com/v3/api-docs (30 Ara: 66 endpoint), c:\borsalig-web\src\main\java\com\muhammedsabri altındaki controller, dto, handler ve exception paketleri (sadece okunur), docs/06-authentication-authorization.md (bölüm 4 ve 10), docs/02-functional-requirements.md, docs/PLAN.md (Backend istekleri, M26).

Bölümler (Obsidian frontmatter, Türkçe):
1. Genel: taban adres, Bearer, tarih ve para biçimi, sözleşme kuralı (alan eklenir, değişmez).
2. Zarflar: RootEntity, sayfa cevabı, ApiError; her biri için gerçek JSON şekli.
3. Hata kodları: MessageType'taki bütün kodlar, HTTP durumu, mobil davranış için 06 bölüm 4'e atıf; validasyon mesajının şekli.
4. Ekran → endpoint tablosu: 20 ekran ve alt ekranlar, sırayla çağrılan endpoint'ler.
5. Endpoint'ler, modül başlıklarıyla. Her biri için: metot ve yol, yetki kodu, parametreler (varsayılan ve sınır), istek alanları (tür, zorunlu mu, kısıt), cevap alanları (tür, null olabilir mi), örnek istek ve cevap, dönebilecek hata kodları, FR numarası.
6. Sabit değerler: enum'lar (etiketleri 02'de).
7. Mobilin kullanmadığı endpoint'ler ve nedeni (piyasa ve sektör CRUD'u, M26).
8. Kontrol sonucu: B1–B13 ve B17'nin her biri şemada karşılanıyor mu; 02'deki alan adlarından farklı olanlar.
9. Doğrulama komutu: şemadaki yollar ile bu dosyadaki yolların farkı (boş olmalı).

Örnek değerler uydurma ama türü doğru olur ve "örnek" diye işaretlenir; gerçek kullanıcı, token veya e-posta yazılmaz. Null olabilme bilgisi OpenAPI'de yoksa DTO ve servis kodundan okunur, bulunamazsa "belirsiz" yazılır. Fark çıkarsa 02 güncellenir; backend eksikse PLAN "Backend istekleri"ne eklenir ve kullanıcıya söylenir (web 2 Ocak akşamı donar). Canlıda girişle denenecekler [İNSAN] listesi olarak kullanıcıya verilir. Bitince dur.
```

### P-2.15 – Faz 3 dokümanları: user-management, P03 ve P04 (30 Ara 2026)

Faz 2'yi yürüten oturumun hazırladığı görev metni (aynen). Kullanıcı önce sunulan 5 maddelik planı onayladı, dosyalar ondan sonra yazıldı.

```text
Faz 3'ün (iskelet + auth) dokümanlarını yaz. Bu oturumda uygulama kodu yazılmaz, `lib/` ve `android/` değişmez.

Yazılacak dosyalar:
1. `docs/modules/user-management.md`: `AGENTS.md`'deki 11 başlıklı modül şablonuyla, sadece kayıt, giriş, oturum ve çıkış kısmı (profil P10'da, kullanıcı yönetimi P11'de eklenecek; bunu dosyada belirt).
2. `docs/prompts/P03_mobile-skeleton.md`: iskelet ve ortak widget'lar.
3. `docs/prompts/P04_authentication.md`: açılış, Login, Register, Dashboard'un basit hâli, router koruması, alt menü.

Önce oku: `docs/PLAN.md` ("Şu an" satırı, Faz 3 bölümü, M kararları), `docs/prompts/README.md` (prompt şablonu, 3.3 kurallar, 3.4 uç durumlar, 3.5 ortak denetim, bölünen işler tablosu), `docs/02-functional-requirements.md` (FR-AUTH, FR-MOB, NFR-MOB ve ekran 1, 2, 3), `docs/03-technical-architecture.md`, `docs/05-ui-ux-guidelines.md`, `docs/06-authentication-authorization.md`, `docs/07-coding-standards.md`, `docs/08-deployment.md` (bölüm 3, 4, 6), `docs/09-api-specification.md` (auth ve `/users/me`).

Sıra: Faz 3 `#birlikte` işaretli, bu yüzden önce kullanıcıya 3–5 maddelik kısa bir plan sun ve onay al. Sonra modül dokümanını, ardından P03 ve P04'ü yaz.

P03'te mutlaka olması gerekenler: `INTERNET` izninin `android/app/src/main/AndroidManifest.xml`'e eklenmesi, cleartext izninin sadece debug manifest'inde olması, görünen adın "BorsaLig" yapılması, `shared_preferences` paketi, `AppConfig`, tema, `ApiException`, `ApiClient`, `TokenStorage`, `SettingsStorage`, `LoadingView`, `ErrorView`, `EmptyState`, `PermissionGate`, `ProviderScope`'ta yeniden denemenin kapatılması.

Bitti sayılır: üç dosya şablondaki bütün başlıkları içeriyor; her `K` kriterinin komutu ve beklenen çıktısı var; geçen her FR/NFR numarası 02'de tanımlı; endpoint ve alan adları 09 ile aynı; `docs/prompts/README.md` indeksinde P03 ve P04'ün durumu güncel; kullanıcı dosyaları gördü. Commit sadece kullanıcı isteyince atılır, önce doküman commit'i, kod ondan sonra.
```

Onaylanan plan:

```text
1. docs/modules/user-management.md: kayıt, giriş, oturum, çıkış.
2. docs/prompts/P03_mobile-skeleton.md: sonunda uygulama emülatörde "BorsaLig" adıyla açılır, giriş yoktur. İki yazı tipi dosyası kod oturumunda, kullanıcıya sorularak indirilir.
3. docs/prompts/P04_authentication.md: alt menüde sadece "Ana sayfa" ve "Menü"; ana sayfada ad, rol ve "Çıkış yap".
4. Yazmadan önce 401/403 davranışı, sayfa yönlendirmesi ve oturum durumu git'e girmeyen geçici bir projede denenir. lib/ ve android/ değişmez.
5. Üç düzeltme: 06'ya token şifreleme ayarı, 08 ve P03'e allowBackup="false", 07'de 401/403 mesajını tek yerin göstermesi. Kayıtlar: bu dosya, README indeksi, PLAN.md, 10.
```

### P-2.16 – Faz 4 dokümanları: market, trading, portfolio, P05 ve P06 (30 Ara 2026)

Kullanıcının mesajı (aynen). Mesaj bütün Faz 4'ü anlatır; bu kayıt sadece birinci aşamasıdır (dokümanlar). Kod aşamaları P05 ve P06 ile yürür.

```text
Faz 4'e başlıyoruz: Piyasalar, varlık detayı, emir verme, emirlerim ve portföy.

DURUM
- Faz 3 bitti ve GitHub'da (main, 0e25f21). P03 iskeleti ve P04 giriş, kayıt, sayfa koruması, alt menü hazır. 180 test geçiyor. Canlı sunucuda kayıt ve girişi emülatörde denedim, çalıştı.
- docs/prompts/raporlar/P04_rapor.md'de commit numaralarını yazan tek satır commit'siz duruyor. İlk doküman commit'ine kat.

ÖNCE OKU
- CLAUDE.md, AGENTS.md
- docs/PLAN.md: "Şu an" satırı, kararlar, Backend istekleri, Faz 4 bölümü
- docs/prompts/README.md: şablonlar, bölüm 3 ve 5
- docs/09-api-specification.md
- Örnek olarak: docs/modules/user-management.md, docs/prompts/P04_authentication.md, docs/prompts/raporlar/P04_rapor.md
- docs/02, 03, 05, 06, 07'den sadece ilgili bölümler

SIRA (her aşamanın sonunda dur, bana göster, onayımı bekle)
1. Dokümanlar:
   - docs/modules/market.md, trading.md, portfolio.md (11 başlık)
   - docs/prompts/P05_market.md (ekran 4 ve 5), P06_trading.md (ekran 6, 7 ve 8)
   Başlamadan önce 3–5 maddelik kısa plan sun.
   Bitince README 3.1'deki hızlı denetimi çalıştır, indeksi ve PLAN'ı güncelle, 02-documentation.md kullanım kaydına satır ekle. Bu mesajın tam metnini ana prompt olarak oraya yaz.
2. Doküman commit'i (ben isteyince).
3. P05'in kodu ve testleri, rapor, izlenebilirlik satırları. Piyasalar ilk tam ekran, sonraki ekranların kalıbı olacak: #birlikte, önce plan.
4. P06'nın kodu ve testleri, rapor, izlenebilirlik satırları.
Bir prompt'un emülatör denemesi bitmeden sonrakinin koduna geçme.

DİKKAT
- Sınıf, dosya ve provider adlarını tahmin etme, lib/ ve test/ altındaki gerçek koddan al. Hazır olanları kullan, kopyasını yazma: ApiClient, AppShell ve shellTabs, menuItems, appRoutes, RouteMeta.anyOf, AppTopBar, PermissionGate, LoadingView, ErrorView, EmptyState, SubmitButton, AppTextField, InfoBox, showConfirmDialog, messageProvider, appActiveProvider. Testte: pumpSession, pumpApp, FakeAuthRepository.
- Endpoint ve alanları docs/09 ile c:\borsalig-web kaynağından doğrula. O depo sadece okunur. Eksik bulursan PLAN "Backend istekleri"ne yaz ve bana söyle.
- Fiyatlar sadece ekran açıkken yenilenir. ref.onDispose yetmez, ref.onCancel ve ref.onResume da gerekir (07 bölüm 5.8).
- Bakiye, komisyon, kâr/zarar mobilde hesaplanmaz, backend'in değeri gösterilir (B11). Emir ekranındaki tahmini tutar için M24'e bak.
- Backend zamanları ofsetsiz İstanbul saatidir, dönüştürmeden göster (M27).
- "Al", "Sat" ve "Emri iptal et" yetki koduna göre görünür. İzleyici "Al"ı görmemeli.
- fl_chart zaten kurulu. Başka paket gerekirse önce sor.
- Yazı tiplerinde "₺" yok, Android kendi yazı tipiyle çiziyor. Testte kutu görünmesi hata değil.
- Ekranları commit'ten önce açık ve koyu temada, dikey ve yatayda görüntüsüne bakarak da kontrol et.

KURALLAR
- Kod hocanın klasör yapısında. Şimdilik sadece telefon, tablet yok (M40). Kod üretimi yok (M2).
- Önce doküman commit'i, sonra kod commit'i. Commit ve push sadece ben isteyince. Mesajlar kısa ve Türkçe, Co-Authored-By satırı yok.
- Şifre, token veya e-posta hiçbir dosyaya yazılmaz. Canlıda hesap açma ve giriş benim işim.
- Java ve Spring Boot biliyorum, Flutter'ı yeni öğreniyorum. Türkçe, kısa ve sade anlat; yeni Flutter kavramlarını bir iki cümleyle açıkla.

BİTTİ SAYILIR
Yatırımcı canlıda hisse alıp satıyor, portföy ve bakiye güncelleniyor. İzleyici "Al"ı görmüyor. flutter analyze temiz, bütün testler geçiyor.

 başlayalım önce promptsşarı oluştur sonra implementasyona geçecez
```

Sunulan plan:

```text
1. Üç modül dokümanı: market.md, trading.md, portfolio.md.
2. P05: Piyasalar ve varlık detayı. Sonraki ekranların da kullanacağı kalıplar burada kurulur: periyodik yenileme, sayfalı liste, biçimlendirme.
3. P06: emir verme, Emirlerim, portföy.
4. Yenileme ve sayfalama kalıbı dokümana girmeden önce geçici bir testle denenir.
5. Kayıtlar ve denetim: indeks, PLAN, kullanım kaydı, izlenebilirlik, README 3.1 denetimi. Kod yazılmaz.
```

### P-2.17 – Faz 5 dokümanları: league, watchlist-alerts, notification, P07, P08 ve P09 (31 Ara 2026)

Görev metni (aynen). Metni, Faz 4'ü bitiren oturum yazdı ve bu oturumu onunla başlattı. Ayrı bir plan sunulmadı, kapsamı bu metin belirledi.

```text
Background (from the session that started this one):
BorsaLig Mobil, Mobil dersi için Flutter uygulamasıdır; değerlendirmenin merkezi PDD'dir (gereksinim → modül dokümanı → prompt → kod → test → rapor → izlenebilirlik). Faz 4 31 Ara 2026'da bitti: Piyasalar, varlık detayı, emir verme, Emirlerim ve Portföy canlı sunucuda denendi, 428 test geçiyor, hepsi `main`'de (`e540b7d` doküman, `ad6c8c7` kod). Kurala göre her faz yeni oturumda açılır ve önce dokümanlar yazılıp commit'lenir. Kararlar: sadece telefon (M40), kod üretimi yok (M2), yeni paket için önce sorulur, mobil hesap yapmaz ve backend'in değerini gösterir (B11), zamanlar dönüştürülmeden gösterilir (M27), arayüz "sen" dili (M34). Commit mesajları kısa ve Türkçe, Co-Authored-By satırı yok. Şifre, token veya e-posta hiçbir dosyaya yazılmaz; canlıda hesap açma ve giriş kullanıcının işidir. Kullanıcı Java ve Spring Boot biliyor, Flutter'ı yeni öğreniyor; Türkçe, kısa ve sade anlatım ister.

Task:
BorsaLig Mobil'in (`C:\borsalig-mobil`) Faz 5 dokümanlarını yaz. Bu oturumda kod yazılmaz.

Yazılacaklar:
- `docs/modules/league.md`, `docs/modules/watchlist-alerts.md`, `docs/modules/notification.md` (AGENTS.md'deki 11 başlık)
- `docs/prompts/P07_league.md`, `docs/prompts/P08_watchlist-alerts.md`, `docs/prompts/P09_notification.md` (`docs/prompts/README.md`'deki şablon: altı bölüm, [AJAN]/[İNSAN] adımları, komutlu K kriterleri, ortak denetim)

Önce oku: `CLAUDE.md`, `AGENTS.md`, `docs/PLAN.md` ("Şu an" ve "Faz 5"), `docs/prompts/README.md`, `docs/02-functional-requirements.md` (LGE, WCH, ALR, NTF, FR-MOB-11), `docs/05`, `docs/06` bölüm 6–7, `docs/07` bölüm 5.8–5.9, `docs/09`. Biçim örneği olarak `docs/modules/trading.md`, `docs/prompts/P06_trading.md` ve `docs/prompts/raporlar/P06_rapor.md`.

Kurallar:
- Sınıf, dosya ve provider adlarını tahmin etme, `lib/` ve `test/` altındaki gerçek koddan al. Hazır olanları kullandır, kopyasını yazdırma: `PeriodicRefresh`, `PagedNotifier`, `PagedListView`, `SelectMenu`, `PortfolioPicker`, `AppTabs`, `ActionBar`, `SplitRow`, `SymbolLine`, `ProfitLossText`, `InstrumentRow`, `PermissionGate`, `showConfirmDialog`. Testte `pumpSession`, `FakeBackend`, `FakeAuthRepository`.
- Endpoint ve alanları `docs/09` ile `c:\borsalig-web` kaynağından doğrula. O depo sadece okunur. Eksik bulursan `docs/PLAN.md` "Backend istekleri"ne yaz ve kullanıcıya söyle; web `main` 2 Ocak 2027 akşamı donuyor.
- `docs/10-traceability.md`'de "⏳ … P07 / P08 / P09" yazan hücreler bu prompt'lara kalan işlerdir, kapsama al.
- Doküman prompt'unun kaydını `docs/prompts/02-documentation.md`'ye ekle, README indeksini ve `docs/PLAN.md`'yi güncelle. P05 ve P06 raporlarının ve 02 kullanım kaydının boş commit hücrelerini doldur: doküman `e540b7d`, kod `ad6c8c7`.

Bitti sayılır: altı dosya yazıldı, README'deki hızlı denetim her prompt için 7 veriyor, dokümanlar kullanıcıya kısaca gösterildi ve onayı bekleniyor. Commit ve push yalnız kullanıcı isteyince; doküman commit'i koddan önce ve ayrı.
```

### P-2.18 – Bildirim silme dokümanları ve P09B (31 Ara 2026)

İş üç mesajla geldi. İlki P09'un denemesinden sonra yazıldı, B21 bu mesajla açıldı:

```text
hepsi çalıştı ama bildirim silme gibi bir şey yok diğer sayfalar içinde kontrol et
```

İkincisiyle web oturumu için prompt istendi:

```text
durumu anlatan bir prompt ver ben web kısmına atayım iki tarafı da güncellemeyi unutmayalım
```

Web işi bitince kullanıcı oradaki oturumun özetini yapıştırdı (aynen). Mobil dokümanlar bu metne ve web kaynağına göre yazıldı:

```text
B21 – Bildirim silme (borsalig-web, 31 Aralık 2026)
DURUM: CANLIDA. https://borsalig.onrender.com, commit 0d3e96e, pipeline yeşil.
Canlıda iki adresin açık olduğu ve girişsiz 401 döndüğü denendi. Hesapla gerçek silme canlıda denenmedi, testlerle doğrulandı.

ADRESLER (Authorization: Bearer <token>, yetki kodu yok, istek gövdesi yok)
1) DELETE /api/v1/notifications/{id}   tek bildirim, okunmuş ya da okunmamış
2) DELETE /api/v1/notifications/read   kendi okunmuşlarının hepsi, okunmamışlar kalır
Başarı (ikisi de): 200 { "result": true, "data": null }
2. adres silinecek bildirim yokken de 200 döner.

HATALAR (ApiError: status, exception.code, exception.message)
- 401 / 1005 "Kimlik doğrulaması gerekli": token yok (ikisi)
- 403 / 1006 "Bu işlem için yetkiniz yok": başkasının bildirimi (1)
- 404 / 1001 "Bildirim bulunamadı": yok ya da zaten silinmiş (1)
- 400 / 1002 message = [{ "field": "id", "message": "Geçersiz değer" }]: id sayı değil (1)

DAVRANIŞ
- Okunmamış bildirim silinince unread-count 1 azalır.
- Silme geri alınamaz.
- Son sayfanın son kaydı silinirse o sayfa boş döner (content boş, totalPages > 0). Web son dolu sayfaya geçiyor.
- 404'te web mesajı gösterip listeyi yeniliyor (başka cihazda silinmiş olabilir).

NUMARALAR
- Gereksinim: FR-NTF-07 (tek silme), FR-NTF-08 (okunmuşları silme). İlgili: FR-NTF-04, INV-07
- Backend: P-9.7, AC-9.15…9.18 (docs/prompts/09-izleme-alarm-bildirim.md)
- Web: P-11.13, AC-11.17…11.19 (docs/prompts/11-react-arayuzu.md)

İZLENEBİLİRLİK
- borsalig-web: NotificationServiceImpl#delete (FR-NTF-07), NotificationServiceImpl#deleteRead (FR-NTF-08)
- Controller: NotificationControllerImpl#delete, #deleteRead
- Testler: NotificationServiceImplTest (sadece FR-NTF-07), NotificationControllerTest,
  WatchlistAlertAuthorizationTest, SecurityConfigTest
- AI ajanı: EndpointTable (iki yeni satır), OwnershipScenario (başkasının bildirimini silme → 403)

COMMIT'LER (hepsi main'de)
- aa29db5 gereksinim ve prompt'lar
- d2db78a backend, testler, ajan
- 6676a78 web sayfası
- 0d3e96e doğrulama kayıtları

İSTENENDEN FARK: yok. Eski adresler, JSON alanları ve notifications tablosu değişmedi, migration yok.
```

### P-2.19 – Faz 6 dokümanları: dashboard, role-management, reporting, user-management ve market'in yönetim kısmı, P10–P14 (1 Oca 2027)

Görev metni (aynen). Arka planı ve görevi Faz 5'i bitiren oturum yazdı, son cümleyi kullanıcı ekledi. Ayrı bir plan sunulmadı, kapsamı bu metin belirledi.

```text
Background (from the session that started this one):
BorsaLig Mobil (`C:\borsalig-mobil`), Mobil dersi için Flutter uygulamasıdır; değerlendirmenin merkezi PDD'dir (gereksinim → modül dokümanı → prompt → kod → test → rapor → izlenebilirlik). Faz 5 bitti: ligler (P07), izleme listesi ve alarmlar (P08), bildirimler (P09) ve bildirim silme (P09B) canlı sunucuda denendi, 847 test geçiyor. Kurala göre her faz yeni oturumda açılır ve önce dokümanları yazılır. Teslim planında Faz 6'nın hedefi 4 Oca, Faz 7'nin 5 Oca 2027'dir. P09B'nin kodu ve kapanış dokümanları bu kart açıldığında henüz commit'lenmemiş olabilir: başlamadan `git status`'a bak, o değişikliklere dokunma, onları commit'leme, geri alma.

Task:
BorsaLig Mobil'in (`C:\borsalig-mobil`) Faz 6 dokümanlarını yaz. Bu oturumda kod yazılmaz.

Yazılacaklar:
- Modül dokümanları (AGENTS.md'deki 11 başlık): `docs/modules/dashboard.md`, `docs/modules/role-management.md`, `docs/modules/reporting.md` (yeni); `docs/modules/user-management.md` (profil ve yönetim kısmı) ve `docs/modules/market.md` (ekran 16 yönetim kısmı) genişletilir.
- Kod prompt'ları (`docs/prompts/README.md` şablonu: altı bölüm, [AJAN]/[İNSAN] adımları, komutlu K kriterleri, ortak denetim): `docs/prompts/P10_dashboard.md` (3 Dashboard, duyurular, 13 Profil, 19 Ayarlar), `P11_user-management.md` (14), `P12_role-management.md` (15), `P13_market-management.md` (16), `P14_reporting.md` (20).

Önce oku: `CLAUDE.md`, `AGENTS.md`, `docs/PLAN.md` ("Şu an", "Faz 6", kararlar M5–M11, M25, M26, M31, M40), `docs/prompts/README.md` (bölüm 5'teki "Birden çok prompt'a bölünen işler" tablosu dahil), `docs/02-functional-requirements.md` (AUTH, USR, ROLE, MKT, SIM, ANN, RPT, FR-MOB), `docs/05`, `docs/06`, `docs/07` bölüm 5.8–5.9, `docs/09`. Biçim örneği: `docs/modules/notification.md`, `docs/prompts/P09_notification.md`, `docs/prompts/P09B_notification-delete.md` ve raporları.

Kurallar:
- Sınıf, dosya ve provider adlarını tahmin etme, `lib/` ve `test/` altındaki gerçek koddan al. Hazır olanları kullandır, kopyasını yazdırma: `PagedNotifier` (silmede `removeItem`), `PagedListView`, `PeriodicRefresh`, `RowMenu`, `AppTabs`, `PermissionGate`, `showConfirmDialog`, `StatusBadge`; testte `pumpSession`, `FakeBackend` ve sahte repository'ler.
- Endpoint, alan ve hata mesajlarını `docs/09` ile `c:\borsalig-web` kaynağından doğrula. O depo sadece okunur. Eksik bulursan `docs/PLAN.md` "Backend istekleri"ne yaz ve kullanıcıya söyle; backend'de olan her yazma işleminin ekranda karşılığı olduğunu veya neden olmadığını yaz.
- Sadece telefon (M40), kod üretimi yok (M2), yeni paket için önce sorulur (fl_chart zaten var), mobil hesap yapmaz (B11), zamanlar dönüştürülmez (M27), arayüz "sen" dili (M34). Şifre, token, e-posta veya davet kodu hiçbir dosyaya yazılmaz.
- `docs/10-traceability.md`'de P10–P14 için "⏳" yazan hücreler bu prompt'lara kalan işlerdir, kapsama al.
- Doküman prompt'unun kaydını (P-2.19) `docs/prompts/02-documentation.md`'ye ekle; README indeksini, 10 bölüm 6'yı ve `docs/PLAN.md`'yi güncelle.

Bitti sayılır: modül dokümanları ve beş prompt yazıldı, README 3.1'deki hızlı denetim her prompt için 7 veriyor, dokümanlar kullanıcıya kısaca gösterildi ve onayı bekleniyor. Commit ve push yalnız kullanıcı isteyince; doküman commit'i koddan önce ve ayrı, mesajlar kısa ve Türkçe, Co-Authored-By satırı yok. bunun için detaylı promptlar oluşturalım ve sonra başlayalım
```

### P-2.20 – Faz 7 dokümanları: test planı, P15 ve P16 (1 Oca 2027)

Görev metni (aynen). Metni kullanıcı verdi. Adım 1'in soruları cevaplandıktan sonra adım 2 yapıldı; kararlar `docs/PLAN.md` M41–M44'tedir. Metindeki "main dalı 2 Ocak akşamı donuyor" cümlesi artık geçerli değildir (M44).

```text
BorsaLig Mobil (C:\borsalig-mobil), Faz 7: test, izlenebilirlik, teslim. Bu aşamada sadece dokümanları ve prompt'ları yaz. lib/, test/, android/ ve pubspec.yaml değişmez.

DURUM
- Faz 6 bitti: P03–P14 yazıldı, P10–P14 canlı sunucuda denendi, 1306 test geçiyor.
- Demo 4–8 Ocak 2027'de. Web reposunun main dalı 2 Ocak akşamı donuyor: backend'i ilgilendiren eksik varsa onu en önce bul ve bana söyle.
- Başlamadan git status'a bak. P14'ün değişiklikleri commit'lenmemişse dur ve bana söyle. docs/09-api-specification.md'de sadece boşlukları değişmiş bir tablo olabilir, ona dokunma.

ÖNCE OKU
- CLAUDE.md, AGENTS.md
- docs/PLAN.md: "Şu an", Faz 7, "Mobil.txt şart kontrolü", takvim, M15, M22, M36, M37, M40
- docs/prompts/README.md (şablon, 3.5 ortak denetim, indeks, bölünen işler tablosu)
- docs/02-functional-requirements.md (NFR-MOB ve INV), docs/08-deployment.md (bölüm 4, 5, 7, 8, 10), docs/10-traceability.md, Mobil.txt
- docs/modules/*.md, sadece bölüm 10 (beklenen test senaryoları)
- docs/prompts/raporlar/ altındaki raporların deneme tabloları ve "Açık sorular" bölümleri
- Biçim örneği: docs/prompts/P14_reporting.md ve P14 raporu; doküman prompt'u örneği: 02-documentation.md, P-2.19 ve AC-2.19

ADIM 1: DURUM TESPİTİ VE SORULAR (dosya değiştirmeden)
Şunları karşılaştır, bulduklarını kısa bir listeyle göster:
- 10'daki satırlar ile 02'deki numaralar: eksik satır, boş hücre, adı değişmiş veya olmayan dosya
- Modül dokümanlarındaki test senaryoları ile gerçek testler: testi olmayan senaryolar
- Dokümanlar ile kod: ekran listesi, adresler, endpoint'ler, yetki kodları

Sonra şunları bana sor, her birinde önerini de yaz:
1. Tablet düzeni yapılacak mı, yoksa sadece telefon mu kalacak (M40)?
2. APK imzası: debug anahtarı mı, kendi anahtarım mı (08 bölüm 5)?
3. Uygulama simgesi yapılacak mı? Yeni paket gerekiyorsa ayrıca sor.
4. P13 raporundaki InstrumentRow taşması P15'te düzeltilsin mi?
5. README'de demo kullanıcıları nasıl yazılsın? PLAN istiyor, ama şifre ve gerçek e-posta hiçbir dosyaya yazılmaz.
6. Tespitte çıkan, doküman ile kodun uyuşmadığı her yer: hangisi doğru?
Cevaplarım gelmeden hiçbir dosyayı değiştirme.

ADIM 2: YAZILACAKLAR (cevaplardan sonra)
1. docs/prompts/02-documentation.md'ye P-2.20 ve AC-2.20: bu metin aynen, kullanım kaydıyla.
2. docs/test-plan.md: modül modül elle deneme senaryoları; sütunlar: senaryo, gereksinim, rol, adımlar, beklenen, sonuç, tarih, kaynak.
   - Sonuç sadece raporlarda gerçekten denendiği yazan maddelere girilir ve rapora bağlantı verilir. Kalanlar "denenmedi" kalır, tahminle "geçti" yazılmaz.
   - Kalan denemeler de girer: P03 adım 11.4, P04 adım 9.2 ve 9.6–9.9 (dört rolle giriş dahil).
   - Demo provası ayrı bölümdür: dört rolle giriş ve menüler, geliştirici moduyla 403, yetki değişikliği, alım → portföy → lig sıralaması, sunucuyu önceden uyandırma.
3. docs/prompts/P15_testing.md: eksik testleri tamamlayan prompt. Kapsamı: tespitte çıkan testsiz senaryolar, invariant'ların mobilde görünen kısmı, dört rolün menüsü birlikte, telefon ölçüleri (en az Piyasalar, Varlık detayı, Portföy), 10'un eksiksizliği, doküman ve kod tutarlılığı. Her biri komutla ölçülen bir K kriterine bağlanır.
4. docs/prompts/P16_release.md: release APK (08 bölüm 8'deki on madde), imza ve simge kararları, kök README.md (şu an Flutter'ın hazır metni: proje özeti, backend reposu, canlı API adresi, çalıştırma, ekran görüntüleri), PLAN'daki "Mobil.txt şart kontrolü" listesinin kanıtıyla işaretlenmesi, demo provası [İNSAN] adımı.
5. docs/prompts/README.md indeksi (P15, P16 → Taslak), 10 bölüm 6, PLAN.md "Şu an" ve Faz 7.

KURALLAR
- Bu metnin veya bir prompt'un dışına çıkma. Yanlış, eksik veya belirsiz bir şey görürsen değiştirmeden önce bana sor. Küçük ve faydalı görünen ekler de buna dahil.
- Sınıf, dosya, provider ve test adlarını tahmin etme, gerçek koddan al.
- c:\borsalig-web sadece okunur. Backend'de eksik varsa PLAN "Backend istekleri"ne yaz ve bana söyle.
- Yeni paket önce sorulur, kod üretimi yok. Şifre, token, gerçek e-posta ve imza anahtarı hiçbir dosyaya yazılmaz.
- Aynı klasörde aynı anda tek flutter test çalışır. Tam test yaklaşık 7 dakika sürüyor, arka planda çalıştır.
- Commit ve push sadece ben isteyince. Doküman commit'i koddan önce ve ayrı, mesaj kısa ve Türkçe, Co-Authored-By satırı yok.
- Bana kısa ve sade Türkçe yaz.

BİTTİ SAYILIR
- README 3.1'deki hızlı denetim P15 ve P16 için 7 veriyor.
- Her K satırının komutu veya [İNSAN] adımı ve beklenen sonucu var.
- 10'daki her ⏳ ve tespitte çıkan her eksik, P15'in veya P16'nın kapsamında ya da neden yapılmayacağı yazılı.
- Dokümanları bana kısaca göster, onayımı bekle ve dur. Ben "P15'e geç" deyince kod başlar, P16 ondan sonra gelir.
```

## Kabul kriterleri

- **AC-2.1** (P-2.1) Plan, çelişkiler ve sorular dosya yazılmadan sunuldu; her soruda gerekçe ve öneri var.
- **AC-2.2** (P-2.2) `PLAN.md`: M14 ve B15 web K9'a atıf yapıyor; B1–B16'nın durumu güncel; 05 ve 07 Faz 2'de; takvim ve "Şu an" 21 Ara; M20–M27 ve B17 var. `AGENTS.md` prompt kuralları K9'a uygun. `prompts/README.md`, `01-project-setup.md`, bu dosya var. `c:\borsalig-web` değişmedi.
- **AC-2.3** (P-2.3) 04'te 20 tablo var; §9'daki her alan var, §9'da olmayan alan yok; her kolonun tipi, null ve kısıtı yazılı; her FK'nın ON DELETE davranışı ve nedeni var; Mermaid ER diyagramı Obsidian'da açılıyor; §9'da olmayan her şey "(öneri)" ya da kullanıcı onaylı.
- **AC-2.4** (P-2.4) 06'daki yetki tablosu `requirements.md` ile aynı (22 kod × 4 rol); 20 ekranın her birinin erişim kuralı ve her yazma işleminin yetki kodu var; 400, 401, 403, 404, 409, 422 ve ağ hatası için mobil davranış yazılı; login 401 istisnası var; kurallar FR numaralı.
- **AC-2.5** (P-2.5) 01 roller, iki repo ilişkisi, kapsam ve kapsam dışıyla; kabul kriteri kopyalamıyor.
- **AC-2.6** (P-2.6) 03'te emir durum diyagramı dört durumu ve geçiş nedenlerini, mobil katman diyagramı M1 ve M3'ü gösteriyor.
- **AC-2.7** (P-2.7) 02'deki her ortak numara `requirements.md`'de var; `requirements.md`'deki her FR 02'de ya satırda ya "Mobilde karşılığı yok" listesinde geçiyor; FR-MOB ve NFR-MOB numaraları benzersiz; web kabul kriterleri kopyalanmamış; 8 invariant listeli.
- **AC-2.8** (P-2.8) 08'de tablo başlıkları, doldurma kuralı ve atıf biçimi var.
- **AC-2.9** (P-2.9) Temel dokümanlar `docs/` altında ve git geçmişleri korunmuş (`git mv`); `docs/prompts/` altında sadece README ve prompt dosyaları var; dokümanlar arası kırık bağlantı yok; README'de altı bölümlü şablon, rapor şablonu ve indeks var; P-2.1…P-2.8'in metni değişmemiş; `c:\borsalig-web` değişmemiş.
- **AC-2.10** (P-2.10) README'deki şablon hâlâ altı bölüm ve sürüm notları; bağlantı, dosya tablosu, uç durumlar, adım kontrolü ve ortak denetim var; ortak denetim komutları çalıştırılıp denendi; bölünen işler tablosundaki her prompt indekste var; M37 `PLAN.md` ve `AGENTS.md`'de.
- **AC-2.11** (P-2.11) 05'te 20 ekranın ve her alt ekranın satırı var; web ile ortak renklerin değeri aynı; tuvalde olmayan her değer "(öneri)" işaretli; iki temada gövde metni kontrastı en az 4,5; NFR-MOB-01, 02 ve 11'in kuralları var; 06'daki menü tablosu kopyalanmamış.
- **AC-2.12** (P-2.12) 07'deki paket sürümleri `pubspec.lock` ile aynı; bölüm 5'teki örnekler `flutter analyze`'dan hatasız geçti; AGENTS ile çelişen kural yok.
- **AC-2.13** (P-2.13) 08'deki her komut denendi veya "denenmedi" yazıyor; `INTERNET` izni, uygulama adı ve imzanın şu anki hâli doğru; şifre veya bağlantı dizesi yok.
- **AC-2.14** (P-2.14) Şemadaki her endpoint 09'da ya bölüm 5'te ya bölüm 7'de; alan adları şemayla aynı; her ekranın endpoint'i yazılı; `MessageType`'taki 9 kodun hepsi var; B1–B13 ve B17'nin sonucu yazılı.
- **AC-2.15** (P-2.15) Modül dokümanında 11 başlık, P03 ve P04'te altı bölüm ve sürüm notları var; her `K` satırının komutu veya [İNSAN] adımı ve beklenen sonucu var; üç dosyadaki her FR, NFR ve INV numarası 02'de geçiyor; endpoint ve alan adları 09 bölüm 5.1 ile aynı; `lib/`, `android/`, `pubspec.yaml` ve `c:\borsalig-web` değişmedi.
- **AC-2.16** (P-2.16) Üç modül dokümanında 11 başlık, P05 ve P06'da altı bölüm ve sürüm notları var; her `K` satırının komutu veya [İNSAN] adımı ve beklenen sonucu var; beş dosyadaki her FR, NFR ve INV numarası 02'de geçiyor; endpoint ve alan adları 09 bölüm 5.4, 5.6 ve 5.7 ile aynı; 07 bölüm 5'in değişen örnekleri `flutter analyze`'dan hatasız geçti; `lib/`, `test/`, `android/`, `pubspec.yaml` ve `c:\borsalig-web` değişmedi.
- **AC-2.17** (P-2.17) Üç modül dokümanında 11 başlık, P07, P08 ve P09'da altı bölüm ve sürüm notları var; her `K` satırının komutu veya [İNSAN] adımı ve beklenen sonucu var; altı dosyadaki her FR, NFR ve INV numarası 02'de geçiyor; endpoint ve alan adları 09 bölüm 5.8–5.11 ile aynı; "Öncekinden gelir" listelerindeki P04–P06 adları kodda var; 10'da "⏳ … P07 / P08 / P09" yazan her iş ilgili prompt'un kapsamında; `lib/`, `test/`, `android/`, `pubspec.yaml` ve `c:\borsalig-web` değişmedi.

## Kapsam dışı

- Kod yazmak.
- `05-ui-ux-guidelines.md`, `07-coding-standards.md`, `08-deployment.md` ve `09-api-specification.md`: Faz 1'in kapsamında değildi, Faz 2'de P-2.11–P-2.14 ile yazılır.
- Modül dokümanları (`docs/modules/`): Faz 3–6'da, ilgili kodun önünde.
- Web reposundaki değişiklikler (B17, 04'teki öneriler): web oturumunda yapılır.
- **AC-2.18** (P-2.18) FR-NTF-07 ve 08 mobil 02'de web numarasıyla var; 06 ve 09'da iki adres, yetkisi ve hatası yazılı, 09'un şema denetimi 68 endpoint'te fark bulmuyor; `modules/notification.md` 11 başlık, P09B altı bölüm ve sürüm notları; her `K` satırının komutu veya [İNSAN] adımı var; P09'un kodu değişmedi.
- **AC-2.19** (P-2.19) Beş modül dokümanında 11 başlık (`user-management.md` ve `market.md` bütün parçalarıyla), P10–P14'te altı bölüm ve sürüm notları var; her `K` satırının komutu veya [İNSAN] adımı ve beklenen sonucu var; on dosyadaki her FR, NFR ve INV numarası 02'de geçiyor; endpoint, alan ve mesajlar 09 bölüm 5.1–5.5, 5.12 ve 5.13 ile web kaynağına uyuyor; backend'deki her yazma işleminin ekranı veya olmama sebebi yazılı; "Öncekinden gelir" listelerindeki P03–P09B adları kodda var; 10'da P10–P14 için "⏳" yazan her iş ilgili prompt'un kapsamında; `lib/`, `test/`, `android/`, `pubspec.yaml` ve `c:\borsalig-web` bu oturumda değişmedi.
- **AC-2.20** (P-2.20) Tespit ve sorular dosya değişmeden sunuldu, cevaplar PLAN'a karar olarak yazıldı. P15 ve P16'da altı bölüm ve sürüm notları var; her `K` satırının komutu veya [İNSAN] adımı ve beklenen sonucu var; `docs/test-plan.md`'de "geçti" yazan her satır raporda denendiği yazan bir maddeye bağlı, kalanlar "denenmedi"; P03 11.4, P04 9.2 ve 9.6–9.9 ile demo provası planda; 10'daki her ⏳ ve tespitte çıkan her eksik P15 veya P16'nın kapsamında ya da yapılmama sebebi yazılı; `lib/`, `test/`, `android/`, `pubspec.yaml` ve `c:\borsalig-web` bu oturumda değişmedi.

## Çıktılar

- P-2.2: `docs/PLAN.md`, `AGENTS.md`, `docs/prompts/README.md` (yeni), `docs/prompts/01-project-setup.md` (yeniden adlandırma), bu dosya (yeni)
- P-2.3…P-2.8: `docs/04-database-design.md`, `docs/06-authentication-authorization.md`, `docs/01-project-overview.md`, `docs/03-technical-architecture.md`, `docs/02-functional-requirements.md`, `docs/10-traceability.md` (25 Ara'ya kadar `docs/prompts/` altında)
- P-2.9: taşınan altı doküman, `docs/prompts/README.md`, `docs/PLAN.md` (M35, M36, B20), `AGENTS.md`, `CLAUDE.md`, `docs/prompts/01-project-setup.md`, bu dosya
- P-2.10: `docs/prompts/README.md`, `docs/PLAN.md` (M37), `AGENTS.md`, `docs/03-technical-architecture.md` (bölüm 9), `docs/10-traceability.md` (bölüm 6), bu dosya
- P-2.11…P-2.14: `docs/05-ui-ux-guidelines.md`, `docs/07-coding-standards.md`, `docs/08-deployment.md`, `docs/09-api-specification.md`
- P-2.15: `docs/modules/user-management.md`, `docs/prompts/P03_mobile-skeleton.md`, `docs/prompts/P04_authentication.md`
- P-2.16: `docs/modules/market.md`, `docs/modules/trading.md`, `docs/modules/portfolio.md`, `docs/prompts/P05_market.md`, `docs/prompts/P06_trading.md`
- P-2.17: `docs/modules/league.md`, `docs/modules/watchlist-alerts.md`, `docs/modules/notification.md`, `docs/prompts/P07_league.md`, `docs/prompts/P08_watchlist-alerts.md`, `docs/prompts/P09_notification.md`
- P-2.18: `docs/prompts/P09B_notification-delete.md` (yeni), `docs/modules/notification.md`, `docs/02-functional-requirements.md`, `docs/04-database-design.md`, `docs/05-ui-ux-guidelines.md`, `docs/06-authentication-authorization.md`, `docs/07-coding-standards.md` (bölüm 5.9), `docs/09-api-specification.md`
- P-2.19: `docs/modules/dashboard.md`, `docs/modules/role-management.md`, `docs/modules/reporting.md` (yeni), `docs/modules/user-management.md`, `docs/modules/market.md`, `docs/prompts/P10_dashboard.md`, `P11_user-management.md`, `P12_role-management.md`, `P13_market-management.md`, `P14_reporting.md` (yeni)
- P-2.20: `docs/test-plan.md`, `docs/prompts/P15_testing.md`, `docs/prompts/P16_release.md` (yeni), `docs/prompts/README.md` (indeks), `docs/10-traceability.md` (bölüm 6), `docs/PLAN.md` (M41–M44, Faz 7)

## Doğrulama

Bash aracında, proje kökünden. 2, 3 ve 4 numaralı kontroller dosyalar yazılınca çalıştırılır.

```bash
w=/c/borsalig-web/docs/requirements.md; m=docs/02-functional-requirements.md
git -C /c/borsalig-web status --short                                                     # 1 web reposunda bizden değişiklik yok
grep -oE "N?FR-[A-Z]+-[0-9]{2}|INV-0[1-8]" $m | grep -v MOB | sort -u | while read n; do grep -q "$n" $w || echo "$n web'de yok"; done   # 2
grep -oE "^\| FR-[A-Z]+-[0-9]{2}" $w | cut -c3- | while read n; do grep -q "$n" $m || echo "$n 02'de yok"; done                         # 3
grep -oE "^\| N?FR-MOB-[0-9]{2}" $m | sort | uniq -d                                       # 4 tekrarlanan mobil numara
grep -cE "^### [0-9]+\. " docs/04-database-design.md                                       # 5 tablo sayısı
```

| #   | Kontrol                                   | Beklenen                                                                                    | Sonuç                                                                                                                                                                      |
| --- | ----------------------------------------- | ------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Web reposu değişmedi                      | Sadece kullanıcının kendi değişikliği (`M docs/PLAN.md`, 21 Ara'da oturum başında da vardı) | ✅ (21 Ara, P-2.2)                                                                                                                                                          |
| 2   | 02'deki ortak numaralar web'de var        | Boş çıktı                                                                                   | ✅ boş (21 Ara, P-2.7 adım 7)                                                                                                                                               |
| 3   | Web'deki bütün FR'ler (21 Ara: 146) 02'de | Boş çıktı                                                                                   | ✅ boş (21 Ara). Ek: 146 FR'nin her biri tam bir kez (satırda veya "karşılığı yok" listesinde); satırı olan her FR ekran özetinde geçiyor                                   |
| 4   | Mobil numaralar benzersiz                 | Boş çıktı                                                                                   | ✅ boş (21 Ara): FR-MOB-01…14, NFR-MOB-01…10, atıf yapılan her FR-MOB tanımlı                                                                                               |
| 5   | 04'te 20 tablo                            | `20`                                                                                        | ✅ 20 (21 Ara). Ayrıca §9'daki her alanın 04'te olduğu ve §9'da olmayan alan eklenmediği Python ile kontrol edildi: tutarlı                                                 |
| 6   | 06 web ile tutarlı (AC-2.4)               | 22 kod × 4 rol aynı, web'deki her endpoint 06'da, 20 ekran, 06'daki her numara web'de       | ✅ (21 Ara, Python): 22 kod aynı, 60 endpoint'in hepsi var, 20 ekran, 93 numaranın hepsi web'de, 12 bölüm. B18 sonrası tekrar: 94 numara (NFR-SEC-08 eklendi), hepsi web'de |

## Kullanım kaydı

| Tarih  | Prompt           | Model / araç                            | Çıktı özeti                                                                                                                                                                                                                                                                                                                                                                                                                                | Elle yapılan düzeltmeler                                                                                                                    | Commit    |
| ------ | ---------------- | --------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- | --------- |
| 21 Ara | P-2.1            | Claude Code (masaüstü), Claude Opus 5.5 | Okuma; 5 adımlı plan, 18 çelişki veya eksik, 7 soru. Dosya yazılmadı                                                                                                                                                                                                                                                                                                                                                                       | —                                                                                                                                           | —         |
| 21 Ara | P-2.2            | Claude Code (masaüstü), Claude Opus 5.5 | `PLAN.md` (M20–M27, B17, ekranlar, fazlar), `AGENTS.md` (K9), `prompts/README.md`, `01-project-setup.md` (yeniden adlandırma ve K9), bu dosya                                                                                                                                                                                                                                                                                              | (kullanıcı kontrol eder)                                                                                                                    | `7bc8b17` |
| 21 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | Kullanıcı B17'yi web'de işledi (web `4954499`): `PLAN.md`'de B17 eşlendi olarak işaretlendi, FR sayısı 146'ya göre düzeltildi                                                                                                                                                                                                                                                                                                              | B17 kullanıcıdan (web oturumu)                                                                                                              | `7bc8b17` |
| 21 Ara | P-2.3 (adım 1)   | Claude Code (masaüstü), Claude Opus 5.5 | 12 karar gerekçe ve öneriyle sunuldu; seçim gerektiren dört karar ayrıca vurgulandı: `avg_cost` 4 hane, `leagues.status`'a sadece PENDING/FINISHED yazılır, `orders` CASCADE + `trades` RESTRICT, NASDAQ 17:30–23:59. Dosya yazılmadı                                                                                                                                                                                                      | Kullanıcı 12 kararı olduğu gibi onayladı                                                                                                    | —         |
| 21 Ara | P-2.3 (adım 2)   | Claude Code (masaüstü), Claude Opus 5.5 | `docs/prompts/04-database-design.md`: 11 bölüm, Mermaid ER diyagramı, 20 tablo, 26 FK'nın silme davranışı, benzersizlik ve index tabloları, hesaplanan değerler, seed (4 rol, 22 yetki, 4 piyasa, 7 sektör, 14 varlık), INV → kısıt eşlemesi, mobil ekran → tablo eşlemesi. Kararlardan sonra 5 öneri çıktı (bölüm 11)                                                                                                                     | (kullanıcı kontrol eder)                                                                                                                    | `1f0a763` |
| 21 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | Bölüm 11'deki 2–5 numaralı öneriler kabul edildi, "(öneri)" işaretleri kaldırıldı. 1 (web Faz 6) ve 6 (web oturumu) açık                                                                                                                                                                                                                                                                                                                   | Kararlar kullanıcıdan ("Kabul, 06'ya geç")                                                                                                  | `1f0a763` |
| 21 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | 04 `docs/`'tan `docs/prompts/`'a taşındı; bütün temel dokümanlar orada olacak (M28). `AGENTS.md`, `CLAUDE.md`, `PLAN.md`, `prompts/README.md` ve bu dosyadaki P-2.3…P-2.8 yolları güncellendi (P-2.1'in aynen metni değişmedi)                                                                                                                                                                                                             | Kullanıcının isteği ("04-database-design.md prompts altında değil onu da düzelt"); numara çakışması sorulup kabul edildi                    | `1f0a763` |
| 21 Ara | P-2.4 (adım 1)   | Claude Code (masaüstü), Claude Opus 5.5 | 06 planı ve 7 karar sunuldu: yetkisiz route → Dashboard + SnackBar, alt menü (5 sekme, bildirim zili AppBar'da), geliştirici modu (debug, buton ve router), sunucu uyanma mesajı ve zaman aşımları (150 s / 30 s), çıkış ve provider temizliği, cihazda sadece token, 401 mesajı. Dosya yazılmadı                                                                                                                                          | Kullanıcı 7 kararı onayladı                                                                                                                 | —         |
| 21 Ara | P-2.4 (adım 2)   | Claude Code (masaüstü), Claude Opus 5.5 | `docs/prompts/06-authentication-authorization.md`: 12 bölüm, 5 Mermaid sıra diyagramı, token kuralları, HTTP durum tablosu, 22 kod × 4 rol, 20 ekran erişimi ve route koruması, alt menü ve 4 rolün görünümü, 41 satırlık buton eşlemesi, geliştirici modu, sahiplik ve lig içi roller, endpoint → yetki kodu tablosu, riskler, mobil ve backend test senaryoları. §15 taslağıyla iki çelişki bulundu → `PLAN.md` B18                      | (kullanıcı kontrol eder)                                                                                                                    | `1f0a763` |
| 21 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | Kullanıcı B18'i web'e işledi (yeni NFR-SEC-08; NFR-SEC-03, FR-AUTH-11, 15 güncellendi). 06 bölüm 9, 10, 11, 12 buna göre güncellendi, `PLAN.md` B18 eşlendi. Kontrol 6 yeniden çalıştırıldı                                                                                                                                                                                                                                                | B18 kullanıcıdan (web oturumu)                                                                                                              | `1f0a763` |
| 21 Ara | P-2.5            | Claude Code (masaüstü), Claude Opus 5.5 | `docs/prompts/01-project-overview.md`: 9 bölüm; iki repo Mermaid diyagramı, 4 rol, 13 modül ve FR sayıları (146), 20 ekran, 20 tablonun gruplaması, temel kurallar (S1, S4, S5, S10–S13, K10), kapsam dışı, PDD yapısı, takvim, doküman haritası. Kabul kriteri kopyalanmadı                                                                                                                                                               | (kullanıcı kontrol eder)                                                                                                                    | `b4eeefd` |
| 21 Ara | P-2.6            | Claude Code (masaüstü), Claude Opus 5.5 | `docs/prompts/03-technical-architecture.md`: 11 bölüm; genel mimari, mobil katmanlar ve veri akışı diyagramları, açılış flowchart'ı, emir durumları stateDiagram'ı ve blokaj tablosu (örnek sayı yok), periyodik yenileme, ortamlar, paketler, test mimarisi, karar tablosu. Riverpod 3 `ProviderScope(retry:)` paketin kaynağından doğrulandı (`riverpod-3.5.0`). Yeni öneriler: retry kapalı, rozet 30 sn, yenileme hatası veriyi silmez | (kullanıcı kontrol eder)                                                                                                                    | `b4eeefd` |
| 21 Ara | P-2.7 (plan)     | Claude Code (masaüstü), Claude Opus 5.5 | 7 adımlı plan ve 6 karar: satır alma kuralı (token kuralları FR-AUTH-08…10 listeye), Türkçe etiketler, para/fiyat/zaman biçimi (kendi biçimlendirici, `intl` yok), sonsuz kaydırma (20), FR-MOB/NFR-MOB taslağı, boş durum metinleri 02'de. Dosya yazılmadı                                                                                                                                                                                | Kullanıcı 6 kararı onayladı                                                                                                                 | —         |
| 21 Ara | P-2.7 (adım 1)   | Claude Code (masaüstü), Claude Opus 5.5 | `02-functional-requirements.md`: giriş, mobilde ortak kurallar, AUTH (12 satır + 3 karşılığı yok), USR (8), ROLE (6). FR-MOB numaraları geçici sırayla kullanıldı (01 token … 14 sayfalı liste), 6. adımda kesinleşir. Kontrol: 29 FR'nin her biri bir kez, numaraların hepsi web'de                                                                                                                                                       | (kullanıcı kontrol eder)                                                                                                                    | `b4eeefd` |
| 21 Ara | P-2.7 (adım 2)   | Claude Code (masaüstü), Claude Opus 5.5 | MKT (10 satır, FR-MKT-06, 08, 09 karşılığı yok: M26) ve SIM (5 satır, 6 karşılığı yok). Açık nokta: yönetim ekranında pasif varlıkların listelenmesi. Kontrol: 53 FR'nin her biri bir kez                                                                                                                                                                                                                                                  | Kullanıcı 1. adımı onayladı                                                                                                                 | `b4eeefd` |
| 21 Ara | P-2.7 (adım 3)   | Claude Code (masaüstü), Claude Opus 5.5 | TRD (21 satır, 7 karşılığı yok) ve PRT (7 satır, FR-PRT-06 karşılığı yok); emir ekranı tarifi (M24, K10 uyarısı), portföy seçici süzmesi (FR-PRT-02, B17), Emirlerim'de 4 durum, ret nedeni, bloke ve iptal. Kontrol: 89 FR'nin her biri bir kez                                                                                                                                                                                           | Kullanıcı 2. adımı onayladı                                                                                                                 | `b4eeefd` |
| 21 Ara | P-2.7 (adım 4)   | Claude Code (masaüstü), Claude Opus 5.5 | LGE (22 satır, FR-LGE-15, 17, 19 karşılığı yok): oluşturma formu (başlangıç zamanı cihaz saatiyle denetlenmez, M27), koduyla katılma, Liglerim / Tüm ligler, OWNER düzenleme, üye çıkarma ve silme, ayrılma (S13), davet kodu sadece doluysa, sıralama durumlara göre, kazanan kartı. Kontrol: 114 FR'nin her biri bir kez                                                                                                                 | Kullanıcı 3. adımı onayladı                                                                                                                 | `b4eeefd` |
| 21 Ara | P-2.7 (adım 5)   | Claude Code (masaüstü), Claude Opus 5.5 | WCH (7 satır, FR-WCH-07 karşılığı yok), ALR (6 satır, 3 karşılığı yok; düzenleme ve yeniden etkinleştirme yok, M25), NTF (6 satır; türe göre simge ve hedef ekran), ANN (5 satır; Dashboard'da son 3), RPT (2 satır, FR-RPT-02, 03 karşılığı yok; M10 kartlar ve grafikler). Kontrol: web'deki 146 FR'nin her biri bir kez                                                                                                                 | Kullanıcı 4. adımı onayladı                                                                                                                 | `b4eeefd` |
| 21 Ara | P-2.7 (adım 6)   | Claude Code (masaüstü), Claude Opus 5.5 | FR-MOB-01…14 ve NFR-MOB-01…10, ölçülebilir kabul kriterleriyle. 1–5. adımdaki geçici FR-MOB numaraları değişmeden kesinleşti; atıf yapılan her FR-MOB tanımlı, tekrar yok. Taslağa göre ek: NFR-MOB-10 (Dart dosyasının ilk satırı)                                                                                                                                                                                                        | Kullanıcı 5. adımı onayladı                                                                                                                 | `b4eeefd` |
| 21 Ara | P-2.7 (adım 7)   | Claude Code (masaüstü), Claude Opus 5.5 | Invariant tablosu (INV-01…08 mobilde nasıl görünür), 20 ekran + açılış ekranının ayrıntılı özeti (amaç, kim görür, görünen, işlemler, validasyon, API, yenileme, boş/hata, tablet, gereksinimler), açık noktalar (6), doğrulama komutları. B19 `PLAN.md`'ye eklendi (pasif varlıklar, `includeInactive`). Doğrulama 2, 3, 4 boş çıktı                                                                                                      | Düzeltme: "20 ekran özeti kapsamlı olsun, dosyayı kopyalayan benzer bir proje kurabilsin; B19 backend isteğine yazılsın" (kullanıcı)        | `b4eeefd` |
| 21 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | B19 web'e işlendi (FR-MKT-03: `active` her varlıkta, `includeInactive=true` yetkisizde yok sayılır). 02'de MKT notu, FR-MKT-03 satırı, ekran 16 ve açık nokta 1 güncellendi; PLAN B19 "Eşlendi"                                                                                                                                                                                                                                            | Kullanıcı web cevabını yapıştırdı: "Mobil tablodaki B19'u eşlendi yap; 'B19 işlenene kadar' notu kaldırılabilir"                            | `b4eeefd` |
| 21 Ara | P-2.8            | Claude Code (masaüstü), Claude Opus 5.5 | `08-traceability.md` iskeleti: amaç ve zincir diyagramı, doldurma kuralı, atıf biçimi, modül → doküman / prompt / web kümesi eşlemesi, 13 modül + mobile özel + INV için boş tablolar (FR-TRD-01 örnek satırı), doküman izlenebilirliği, 5 doğrulama komutu. Kontrol 5: `lib/main.dart` ve `test/widget_test.dart` (flutter create iskeleti) ilk satırda prompt numarası yok, Faz 3'te yeniden yazılır                                     | —                                                                                                                                           | `b4eeefd` |
| 21 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | 04 §11 #6 "Kapandı": web `BorsaLig.md` §9'a mobil 04 notu eklendi (web oturumu)                                                                                                                                                                                                                                                                                                                                                            | Kullanıcı web cevabını iletti: "o satırı mobil oturumda Kapandı yapman gerekiyor"                                                           | `9af681f` |
| 22 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | Web Faz 4 kararları 06'ya: §2 şifre 72 bayt sınırı (kayıt, yeni şifre; login ve eski şifrede yok), 401 kodları `1007` / `1008` ve pasif + yanlış şifre → `1008`, istek alan adları; §4 401 satırına üç kod (mobil ayırt etmez); §10 filtre cevap yazmaz, açık adreste geçersiz token yok sayılır, giriş kuralı serviste (`DaoAuthenticationProvider` yok); §12 FR-AUTH-04 testi 72 bayt                                                    | Kaynak: web oturumu, 22 Ara (`borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md`)                                                  | `7072097` |
| 22 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.5 | FR-AUTH-04, FR-AUTH-14 ve FR-USR-03 satırlarına şifre üst sınırı (UTF-8 72 bayt, `utf8.encode`)                                                                                                                                                                                                                                                                                                                                            | Kaynak: web oturumu, 22 Ara. FR-USR-03'ü kullanıcı ekletti (web FR-USR-03 → FR-AUTH-04)                                                     | `7072097` |
| 22 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md` backend istekleri: B1, B2, B4, B10, B18 canlıda (web `b39ed68`); B3 mekanizma canlıda, yönetim endpoint'leri web Faz 8; B16 yapıldı                                                                                                                                                                                                                                                                                              | Kaynak: web oturumu, 22 Ara                                                                                                                 | `289fb9f` |
| 22 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: §4 200 satırı (`data` null dönen iki endpoint), 400 satırı (`message` liste veya düz metin); §10 `/admin/users`, `/admin/roles`, `/admin/permissions` web Faz 8'de; §12 backend tablosunda web fazları                                                                                                                                                                                                                                 | Kaynak: web oturumu, 22 Ara                                                                                                                 | `289fb9f` |
| 22 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: `ApiError` satırında 400'de `message`'ın iki tipi                                                                                                                                                                                                                                                                                                                                                                                      | Kaynak: web oturumu, 22 Ara                                                                                                                 | `289fb9f` |
| 22 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-AUTH-04 (e-posta en fazla 254 karakter, trim) ve FR-AUTH-05 (trim); şifre trim edilmez                                                                                                                                                                                                                                                                                                                                              | Kaynak: web oturumu, 22 Ara                                                                                                                 | `289fb9f` |
| 22 Ara | P-2.8 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08 bölüm 4: ROLE satırının web prompt kümesi 05 (mekanizma) / 10                                                                                                                                                                                                                                                                                                                                                                           | Kaynak: web oturumu, 22 Ara                                                                                                                 | `289fb9f` |
| 22 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: karar 7 değişti; korunan istekte 401 SnackBar'ı `1005`'te mobilin kendi metni, `1007`'de backend mesajı (§4 401 satırı, §9, §11, §12 FR-AUTH-10 testi). Oturum kapatma aynı                                                                                                                                                                                                                                                            | Web oturumunun önerisi (22 Ara), kullanıcı onayladı                                                                                         | `289fb9f` |
| 22 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-MOB-04, FR-AUTH-11 ve "HTTP durumları" özeti aynı kurala göre                                                                                                                                                                                                                                                                                                                                                                       | Web oturumunun önerisi (22 Ara), kullanıcı onayladı                                                                                         | `289fb9f` |
| 22 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06 §4 giriş cümlesi: 400'de `message` liste veya düz metin                                                                                                                                                                                                                                                                                                                                                                                 | Ajan tutarsızlığı bildirdi, kullanıcı düzelttirdi                                                                                           | `289fb9f` |
| 22 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: "Validasyon hataları" paragrafında 400'ün iki tipi; FR-USR-03'e e-posta 254 karakter ve trim. Bu tabloda 12 satırın fazla sütunu ve iki satırın sırası düzeltildi                                                                                                                                                                                                                                                                      | Ajan tutarsızlığı bildirdi, kullanıcı düzelttirdi                                                                                           | `289fb9f` |
| 22 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: B9, B12, B13, B19 yapıldı (web `b62fd52`)                                                                                                                                                                                                                                                                                                                                                                                       | Kaynak: web oturumu, 22 Ara (web Faz 5 sözleşmesi)                                                                                          | `5cfea3b` |
| 22 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06 §10: piyasa okuma satırına pasif piyasa ve `includeInactive` kuralı                                                                                                                                                                                                                                                                                                                                                                     | Kaynak: web oturumu, 22 Ara (web Faz 5 sözleşmesi)                                                                                          | `5cfea3b` |
| 22 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: sayfa sınırları (`page` 0'dan, `size` en fazla 100), sayfasız iki liste                                                                                                                                                                                                                                                                                                                                                                | Kaynak: web oturumu, 22 Ara (web Faz 5 sözleşmesi)                                                                                          | `5cfea3b` |
| 22 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: MKT ve SIM satırları, ekran 4, 5, 6, 16 API satırları; istek alan adları, form sınırları, grafikte zaman ekseni `recordedAt`, simülatör ve piyasa olayı cevapları                                                                                                                                                                                                                                                                      | Kaynak: web oturumu, 22 Ara (web Faz 5 sözleşmesi)                                                                                          | `5cfea3b` |
| 23 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md` M23: web'deki FR sayısı 147                                                                                                                                                                                                                                                                                                                                                                                                      | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 04: §11 madde 1 kapandı, `reserved_amount` satırı                                                                                                                                                                                                                                                                                                                                                                                          | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: §4 409 satırı (emir kendiliğinden yeniden gönderilmez), §10 emir ve portföy satırları                                                                                                                                                                                                                                                                                                                                                  | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.5 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 01: 147 FR, 32 NFR, TRD 29                                                                                                                                                                                                                                                                                                                                                                                                                 | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03 bölüm 6: FR-TRD-29, açılış fiyatı, pasif piyasanın emirleri, `status`'a bakma                                                                                                                                                                                                                                                                                                                                                           | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: yeni FR-TRD-29, FR-MKT-07, emir isteği ve cevabı, kapalı piyasa uyarısı, ekran 3, 6, 7, 8; "karşılığı yok" notu                                                                                                                                                                                                                                                                                                                        | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.8 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08: TRD ve PRT için web metotları                                                                                                                                                                                                                                                                                                                                                                                                          | Kaynak: web oturumu, 23 Ara (web Faz 6)                                                                                                     | `5cfea3b` |
| 23 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: B11 yapıldı, B17'nin portföy kısmı yapıldı                                                                                                                                                                                                                                                                                                                                                                                      | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `a0221f5` |
| 23 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-TRD-12 ve ekran 6'da 404 metni backend'in mesajı                                                                                                                                                                                                                                                                                                                                                                                    | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `a0221f5` |
| 23 Ara | P-2.8 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08: örnek satırda web testi `OrderServiceImplTest`                                                                                                                                                                                                                                                                                                                                                                                         | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `a0221f5` |
| 23 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: B5 ve B17'nin lig kısmı yapıldı. `AGENTS.md`: gönderilen zamanda `Z` tuzağı                                                                                                                                                                                                                                                                                                                                                     | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 04: `start_at`, `end_at`, `invite_code` açıklamaları, üye sayısı, §9'da davet kodunun yenilenmesi                                                                                                                                                                                                                                                                                                                                          | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: §7 lig butonları `myRole`, `leftAt` ve `status` ile; §8 ve §10'da davet kodu                                                                                                                                                                                                                                                                                                                                                           | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: §6 süresi dolan ligin emri, §7 ekran 11'in yenilenmesi ve bitişteki ikinci okuma                                                                                                                                                                                                                                                                                                                                                       | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-LGE-01, 02, 03, 07, 09…13, 16, 18, 23, FR-NTF-05, FR-MOB-10, TRD notu, ekran 3, 8, 10, 11                                                                                                                                                                                                                                                                                                                                           | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.8 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08: LGE ve TRD için web atıfları (kod, test, prompt numarası)                                                                                                                                                                                                                                                                                                                                                                              | Kaynak: web oturumu, 23 Ara (web Faz 7). Değişiklik listesini kullanıcı önerilerle onayladı                                                 | `d81595b` |
| 23 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 04: §9'da lig silme, üye çıkarma ve ayrılma ayrı maddelerde ("tek `DELETE`" yanlıştı)                                                                                                                                                                                                                                                                                                                                                      | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `d81595b` |
| 23 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: test tablosuna ligden ayrılmış üye durumu (FR-LGE-23)                                                                                                                                                                                                                                                                                                                                                                                  | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `d81595b` |
| 23 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: §2 sayfasız listelere `GET /portfolios` ve `GET /leagues/{id}/ranking`                                                                                                                                                                                                                                                                                                                                                                 | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `d81595b` |
| 24 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: B3, B6, B7, B8 yapıldı; S15, S16, S17 eklendi                                                                                                                                                                                                                                                                                                                                                                                   | Kaynak: web oturumu, 24 Ara (web Faz 8). Değişiklik listesini kullanıcı onayladı. Canlı deneme bilgisini kullanıcı düzeltti                 | `6f693c2` |
| 24 Ara | P-2.3 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 04: §5'e not, reddedilmiş emri olan kullanıcıyı silmeyi sadece servis engeller                                                                                                                                                                                                                                                                                                                                                             | Ajan web koduyla karşılaştırırken buldu, kullanıcı onayladı                                                                                 | `6f693c2` |
| 24 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: §4 `data` null dönen işlemler, §7, §9 ve §10'da son aktif Admin, §12'de Faz 8 testleri                                                                                                                                                                                                                                                                                                                                                 | Kaynak: web oturumu, 24 Ara (web Faz 8). Değişiklik listesini kullanıcı onayladı. §4'te önceki fazlardan eksik kalan dört adresi ajan buldu | `6f693c2` |
| 24 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: §2 sayfasız listelere izleme listeleri, roller, yetkiler ve fiyat geçmişi                                                                                                                                                                                                                                                                                                                                                              | Kaynak: web oturumu, 24 Ara (web Faz 8). Değişiklik listesini kullanıcı onayladı. Fiyat geçmişini ajan buldu                                | `6f693c2` |
| 24 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-USR-01, 03, 04, 06, 07, FR-ROLE-03, FR-WCH-02, 05, FR-ALR-01, 05, 07, FR-NTF-02, 05, 06, FR-ANN-01, 02, FR-RPT-01, ekran 5, 14, 15, 17, 20. FR-ALR-05 "karşılığı yok" satırından tabloya taşındı                                                                                                                                                                                                                                    | Kaynak: web oturumu, 24 Ara (web Faz 8). Değişiklik listesini kullanıcı onayladı. Ekran 5 ve 17'deki eksik adresleri ajan buldu             | `6f693c2` |
| 24 Ara | P-2.8 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08: USR, ROLE, WCH, ALR, NTF, ANN, RPT için web atıfları (kod, test, prompt numarası)                                                                                                                                                                                                                                                                                                                                                      | Kaynak: web oturumu, 24 Ara (web Faz 8). Değişiklik listesini kullanıcı onayladı                                                            | `6f693c2` |
| 24 Ara | P-2.2 (düzeltme) | Claude (uygulama), Claude Opus 5.6      | `PLAN.md`: M29–M34, "Alt ekranlar" tablosu, "Şu an" satırı, Faz 2'de 05 maddesi                                                                                                                                                                                                                                                                                                                                                            | Tasarım yönünü (üç seçenekten), 20 ekran sınırının kalkmasını, kaydırmalı ana sayfayı ve giriş animasyonunu kullanıcı istedi                | `80d0a03` |
| 24 Ara | P-2.4 (düzeltme) | Claude (uygulama), Claude Opus 5.6      | 06 §6: alt ekranların yetki kodları, üst çubukta alarm ve takip kısayolları, menüde "Takip ettiklerim"                                                                                                                                                                                                                                                                                                                                     | Kaynak: tasarım oturumu, 24 Ara                                                                                                             | `80d0a03` |
| 24 Ara | P-2.7 (düzeltme) | Claude (uygulama), Claude Opus 5.6      | 02: yeni FR-MOB-15, FR-MOB-16, NFR-MOB-11; FR-LGE-01, 03…06, 23, FR-WCH-05, FR-ALR-01, FR-ANN-01, FR-NTF-03; açılış ve ekran 1, 3, 4, 5, 6, 9, 12, 13, 14; ana sayfaya `GET /watchlists`                                                                                                                                                                                                                                                   | Kaynak: tasarım oturumu, 24 Ara                                                                                                             | `80d0a03` |
| 25 Ara | P-2.9            | Claude Code (masaüstü), Claude Opus 5.6 | Temel dokümanlar `docs/` altına taşındı (`git mv`), 08 → `10-traceability.md`; `prompts/README.md` yeni yazım standardı, rapor şablonu ve indeksle yeniden yazıldı (P03–P16); `PLAN.md` M35, M36, B20, Faz 2–7 dosya adları; `AGENTS.md`, `CLAUDE.md`. Örnekten farklar: raporda model, commit ve düzeltme alanları; 09 ve 10 ek dokümanları; Flutter sistem bağlamı README'de kaldı                                                       | (kullanıcı kontrol eder)                                                                                                                    | `9ba5621` |
| 26 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: §10'da `GET /orders` satırına `status`                                                                                                                                                                                                                                                                                                                                                                                                 | Kaynak: web oturumu, 26 Ara (web Faz 9, `1deab9f`)                                                                                          | `f97fe1e` |
| 26 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-TRD-18 ve ekran 7'de durum filtresi `status` parametresiyle                                                                                                                                                                                                                                                                                                                                                                         | Kaynak: web oturumu, 26 Ara (web Faz 9, `1deab9f`)                                                                                          | `f97fe1e` |
| 30 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: web Faz 10'da eklenen veya değişen dokuz NFR'nin kısa tablosu (başlık ve mobile etkisi) | Kaynak: web oturumu, 28 Ara (web Faz 10). Tam metin yerine kısa tabloyu kullanıcı seçti | `6fdffc3` |
| 30 Ara | P-2.10 | Claude Code (masaüstü), Claude Opus 5.6 | `prompts/README.md`: şablona önceki/sonraki bağlantısı, dosya tablosu, uç durumlar ve adım kontrolü; 3.3'e kural 10 ve 11; yeni 3.4 (12 uç durum) ve 3.5 (7 maddelik ortak denetim); bölünen işler tablosu. `PLAN.md` M37 ve Faz 2–3, `AGENTS.md`, 03 (paket fazı), 10 bölüm 6. P-2.11–P-2.14'ün metni yazıldı, çalıştırılmadı | (kullanıcı kontrol eder) | `6fdffc3` |
| 30 Ara | P-2.14 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/09-api-specification.md`: 66 endpoint (60 mobilde, 6 kullanılmıyor), 49 model, ekran–endpoint tablosu, `ApiError` kodları, B1–B13 ve B17 sonucu, doğrulama komutu, dört rolle deneme adımları | Kaynak: canlı şema (30 Ara). Yeni backend isteği çıkmadı. Dört rolle giriş kullanıcıyı bekliyor | `6fdffc3` |
| 30 Ara | P-2.11 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/05-ui-ux-guidelines.md`: renkler ve koyu tema, kontrast tablosu, 22 ortak widget, 48 tuval ekranı, gezinme (Mermaid), responsive kurallar | Kaynak: tasarım tuvali (sürüm `1798639154-e077`). Tuval ile dokümanların farkları ve öneriler son bölümde, kullanıcı karar verecek | `6fdffc3` |
| 30 Ara | P-2.12 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/07-coding-standards.md`: sürümler, adlandırma, katmanlar, 11 örnek dosya, test ve güvenlik kuralları | Örnekler geçici projede `flutter analyze` ve 7 testten geçti. Deneme iki yanlışı buldu: `onResume` içinde `ref` kullanımı, `ProviderException` iddiası; ikisi düzeltildi | `6fdffc3` |
| 30 Ara | P-2.12 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `AGENTS.md`: tuzaklara `onCancel`/`onResume` ve `PUB_CACHE`; belge tablosu. 03 §7: görünmeyen sekmede yenilemenin durması | P-2.12 denemesinde bulundu. Mevcut kural değişmedi, ekleme yapıldı | `6fdffc3` |
| 30 Ara | P-2.13 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/08-deployment.md`: canlı ortam, debug ve release farkı, Android ayarları, imza seçenekleri, komutlar, demo öncesi, yayın kontrolü, sorun giderme | Denenen ve denenmeyen komutlar 08 bölüm 6'da. İmza kararı P16'dan önce kullanıcıda | `6fdffc3` |
| 30 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06: mobil metinler "sen" dilinde (M34) | Karar: kullanıcı, 30 Ara | `6fdffc3` |
| 30 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03: mobil metinler "sen" dilinde (M34) | Karar: kullanıcı, 30 Ara | `6fdffc3` |
| 30 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: mobil metinler "sen" dilinde (M34); NFR-MOB-01'de 600 ve 720 dp kırılımı; açık nokta 5 ve 6 kapandı | Karar: kullanıcı, 30 Ara. Backend mesajları "siz" kalır. 720 dp öneridir | `6fdffc3` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: M34, Faz 2'nin sıralı planı ve kutuları; 01, `prompts/README.md` ve 10 §6'da 05, 07, 08, 09'un durumu | Kullanıcının isteği, 30 Ara | `6fdffc3` |
| 30 Ara | P-2.11 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05: §14'teki 8 fark karara bağlandı; madalya renkleri, `LeagueMembersSection`, ekran 10 ve 11 | Karar: kullanıcı, 30 Ara (M38) | `c38405c` |
| 30 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: FR-TRD-18, FR-LGE-07, 09, 12, FR-RPT-01, ekran 10 ve 11 | Karar: kullanıcı, 30 Ara (M38) | `c38405c` |
| 30 Ara | P-2.14 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 09: ekran 10'a üye çıkarma isteği | Karar: kullanıcı, 30 Ara (M38) | `c38405c` |
| 30 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06 §7: ekran 10'da üye çıkarma ve davet kodu | Karar: kullanıcı, 30 Ara (M38) | `c38405c` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: M38, "Şu an" satırı | Karar: kullanıcı, 30 Ara (M38) | `c38405c` |
| 30 Ara | P-2.15 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/modules/user-management.md` (11 başlık), `docs/prompts/P03_mobile-skeleton.md` (12 adım, 12 kriter), `docs/prompts/P04_authentication.md` (10 adım, 10 kriter) | Kalıplar geçici projede 36 testle denendi, proje silindi. Deneme, `push` ile açılan sayfanın yetki kalkınca kapanmadığını gösterdi; çözümü P04 3.2'de. Görev metnini başlatan oturum yazdı, planı kullanıcı onayladı | `a2c339d` |
| 30 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06 §3: şifreleme ayarı ve yedekleme. §6: üstteki sayfanın denetimi | Şifreleme `flutter_secure_storage` 11.2.0 kaynağından okundu. İlk ikisi onaylanan plandan, üçüncüsü denemeden | `a2c339d` |
| 30 Ara | P-2.12 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 07 §5.3, 5.6, 5.7, 6: `handledBySession`, 401/403 mesajını tek yer gösterir | Örnek kod aynı mesajı iki kez gösterecekti (FR-MOB-04 tek istiyor) | `a2c339d` |
| 30 Ara | P-2.13 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08 §3, 4, 6, 10: `allowBackup`, release'te `https` kontrolü, kalan komutların denenme yeri | `dart:io` Android'in cleartext kuralına bakmıyor, kontrol `AppConfig`'e alındı | `a2c339d` |
| 30 Ara | P-2.11 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05 §5: `RankBarsHeader`, `WakeUpHint`, `InfoBox`'ın form hatasında kullanımı | P04'ün ortak widget'ları listeye eklendi | `a2c339d` |
| 30 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: açık nokta 4 kapandı | 06 §3'e yazıldı | `a2c339d` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: "Şu an" ve Faz 3 doküman satırı; README indeksinde P03 ve P04 taslak; 10 §6 | — | `a2c339d` |
| 30 Ara | P-2.15 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P03'e `flutter_localizations` ve Türkçe dil ayarı, P04'e bir elle kontrol | Karar: kullanıcı, 30 Ara (M39). Geçici projede denendi: ayarla "Kes / Kopyala", ayarsız "Cut / Copy" | `a2c339d` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: M39; paket listeleri 03 §9, 07 §2 ve README §7'de | Aynı karar | `a2c339d` |
| 30 Ara | P-2.15 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P03 v2 ve P04 v2: tablet denemesi çıkarıldı | Karar: kullanıcı, 30 Ara (M40) | `5caf059` |
| 30 Ara | P-2.13 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 08 §6: Android Studio'dan emülatör ve kablolu telefonla çalıştırma; §4 ve komut tablosu P03'ten sonraki hâle göre | Kullanıcı isteği. Alan adları kurulu Flutter eklentisinden okundu, telefonla denenmedi | `5caf059` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: M40, Faz 3 kutuları. README 3.5 denetim 1: desen `AppColors.` ile de eşleşiyordu, düzeltildi | Hata P03 çalıştırılırken görüldü | `5caf059` |
| 30 Ara | P-2.15 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P04 v3 ve `modules/user-management.md`: 800×1280 tablet ölçüsü çıkarıldı | M40'tan kalan yer, P04'e başlamadan görüldü | `bf8d54f` |
| 30 Ara | P-2.16 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/modules/market.md`, `trading.md`, `portfolio.md` (11'er başlık), `docs/prompts/P05_market.md` (10 adım, 11 kriter), `docs/prompts/P06_trading.md` (10 adım, 10 kriter) | Canlı API şeması 09 ile karşılaştırıldı, fark ve yeni backend isteği yok. Kalıplar `build/` altında 10 testle denendi. Deneme, sayfa numarasının satır sayısından hesaplanamayacağını gösterdi. Plan metni `market.md` yazıldıktan sonra sunuldu, onay beklenmedi; kullanıcı dosyaları commit'ten önce görecek | `9934477` |
| 30 Ara | P-2.12 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 07 §5.8: `PeriodicRefresh`, yeni §5.9: `PagedNotifier`; §5.6: mesaj `messageProvider` ile; §9: örnek test `pumpApp` ile; §10: ilk satır kuralı README ile aynı | İlk satır çelişkisi P04 raporunda yazılıydı. §5.6 ve §9 örnekleri P04'ten sonraki koda uymuyordu; düzeltilen örnekler derlendi, üç örnek test geçti | `9934477` |
| 30 Ara | P-2.7 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 02: "Aramanıza uyan" → "Aramana uyan" (4 yer), ekran 5'in yenileme aralığı | Hitap "sen" (M34) | `9934477` |
| 30 Ara | P-2.6 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03 §7: ekran 5 ve 6'nın fiyatı, grafik ve piyasa durumu 60 sn, portföy listesi 60 sn | Fiyat geçmişi dakikada bir yazılır, 5 saniyede bir istemek boşuna veri indirir | `9934477` |
| 30 Ara | P-2.11 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05 §5: `StaleBar`, `SelectMenu`, `AppTabs`'ın 5'teki kullanımı | P05'in ortak widget'ları listeye eklendi | `9934477` |
| 30 Ara | P-2.4 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 06 §7: İzleyici'nin geliştirici modunda gönderdiği emrin portföyü | İzleyici'de `PORTFOLIO_READ` olmadığı backend kaynağından görüldü | `9934477` |
| 30 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: "Şu an" ve Faz 4 doküman satırı; README indeksinde P05 ve P06 taslak; 10 §6; P04 raporuna commit numaraları | — | `9934477` |
| 31 Ara | P-2.11 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05 §5: yeni `EqualColumns`, `AppTopBar`'ın `bottom` alanı, `InstrumentRow` ve `AppTabs`'ın koddaki alanları | P05'in kodundan sonra gerçek adlarla karşılaştırıldı | `e540b7d` |
| 31 Ara | P-2.12 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 07 §5.8: `_hiddenAfter`, 1 saniyeden kısa kesinti ekranın gizlenmesi sayılmaz | P06'nın testi sonsuz istek döngüsünü gösterdi: provider'ı izleyen provider her yenilemede yeni istek attırıyordu | `e540b7d` |
| 31 Ara | P-2.16 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `modules/trading.md` bölüm 4: sonuç sayfasının bant başlığı, okunurken yazan "yükleniyor" | P06'nın kodundan sonra karşılaştırıldı | `e540b7d` |
| 31 Ara | P-2.11 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05 §5: `ActionBar`, `SymbolLine`, `SplitRow`; `SelectMenu`, `PortfolioPicker`, `EmptyState`, `ProfitLossText`'in koddaki alanları | P06'nın kodundan sonra gerçek adlarla karşılaştırıldı | `e540b7d` |
| 31 Ara | P-2.17 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/modules/league.md`, `watchlist-alerts.md`, `notification.md` (11'er başlık), `docs/prompts/P07_league.md` (10 adım, 11 kriter), `P08_watchlist-alerts.md` (9 adım, 10 kriter), `P09_notification.md` (7 adım, 10 kriter) | Alanlar ve mesajlar web kaynağından okundu, 09 ile fark ve yeni backend isteği yok. Geri tuşu sırası, SnackBar ve tarih seçici `build/` altında dört testle denendi. Deneme, eylemi olan SnackBar'ın kendiliğinden kapanmadığını gösterdi. Kullanıcı dosyaları commit'ten önce görecek | `d10f81b` |
| 31 Ara | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: "Şu an" ve Faz 5 doküman satırı; README indeksinde P07, P08 ve P09 taslak, bölünen işler tablosu; 10 §6; P05 ve P06 raporlarına commit numaraları | — | `d10f81b` |
| 31 Ara | P-2.18 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/prompts/P09B_notification-delete.md` (7 adım, 10 kriter); `modules/notification.md`, 02, 04, 05, 06, 07 §5.9 ve 09'da bildirim silme; README indeksi, `PLAN.md` B21 ve Faz 5, 10 §6 | Yapıştırılan özet web kaynağıyla ve canlı şemayla karşılaştırıldı, fark yok. Satır silme kalıbı `build/` altında geçici bir kopyada denendi: ilk hâli yenileme sürerken yapılan silmede bir bildirim atlıyordu, düzeltildi. Kullanıcı dosyaları commit'ten önce görecek | `17e0590` |
| 31 Ara | P-2.12 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 07 §5.9: `reload`, beklenen veya hata almış sonraki sayfayı yeniden ister; `_append` sadeleşti. `modules/notification.md` bölüm 4: "Hepsini okudun" koşulu | P09B'nin testi, listenin sonunda "Yükleniyor" satırının takılı kaldığını gösterdi (P05'ten beri) | `b1d4365` |
| 1 Oca | P-2.19 | Claude Code (masaüstü), Claude Opus 5.6 | `docs/modules/dashboard.md`, `role-management.md`, `reporting.md` (11'er başlık), `user-management.md` (profil, yönetim) ve `market.md` (yönetim) genişletildi; `docs/prompts/P10_dashboard.md` (10 adım, 11 kriter), `P11_user-management.md` (8 adım, 10 kriter), `P12_role-management.md` (6 adım, 10 kriter), `P13_market-management.md` (9 adım, 10 kriter), `P14_reporting.md` (5 adım, 10 kriter) | Alanlar ve mesajlar web kaynağından okundu, 09 ile fark ve yeni backend isteği yok. Backend'deki piyasa ve sektör yazma uçlarının mobilde neden olmadığı yazıldı (M26). Kod denemesi yapılmadı; `fl_chart`'ın yatay çubuğu paket kaynağından doğrulandı. Kullanıcı dosyaları commit'ten önce görecek | `eb16652` |
| 1 Oca | P-2.2 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `PLAN.md`: "Şu an" ve Faz 6; README indeksinde P10–P14 taslak, bölünen işler tablosu; 10 §6 | — | `eb16652` |
| 1 Oca | P-2.4, P-2.6, P-2.7, P-2.11, P-2.14 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 03 §7: ana sayfanın yenileme aralıkları; 02 FR-AUTH-13, FR-MOB-06, 06 §9 ve 09 §4: ad değişince ikinci istek yok; 05 §8: ekran 15 onay kutusu | 05 "anahtar", 02 "onay kutusu" diyordu. `PUT /users/me` zaten güncel kullanıcıyı dönüyor | `eb16652` |
| 1 Oca | P-2.16, P-2.17 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `trading.md`, `portfolio.md`, `league.md`, `watchlist-alerts.md` bölüm 9: ana sayfa satırları | `trading.md` ana sayfada bekleyen emir bölümü varsayıyordu, 02'de yok | `eb16652` |
| 1 Oca | P-2.4, P-2.11, P-2.12, P-2.17, P-2.19 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 07 §5.8: eskiyen okumanın cevabı atılır; 05 §5: P10'un ortak widget'ları ve yeni parametreler; 06 şifre değiştirme diyagramında `AuthNotifier`; `watchlist-alerts.md` yenileme; `dashboard.md` bölüm 2, 4, 11 | P10'un kodu yazılırken çıkan farklar, [rapor](raporlar/P10_rapor.md) sapma 1–8 | `356409c` |
| 1 Oca | P-2.11, P-2.19 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | 05 §5 ve §8: `SearchField`, `InfoRow.tone`, `SubmitButton.outlined` ve kilitli hâli, ekran 14'ün parçaları; `user-management.md` bölüm 4 ve 5: bekleme metinleri, şeritler, geç gelen okuma | P11'in kodu yazılırken çıkan farklar, [rapor](raporlar/P11_rapor.md) sapma 1–6 | `414467d` |
| 1 Oca | P-2.11, P-2.19 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P12 v2 ve `role-management.md` bölüm 2, 4, 10: "Kaydediliyor" iken geri sormadan çıkar, `PermissionInfo`'da `id` yok; 05 §5: `AppTabs`'ın `counts` ve `semanticLabels`'ı, `SubmitButton`'ın kilitli hâli | P12 kodlanmadan önce iki nokta kullanıcıya soruldu, [rapor](raporlar/P12_rapor.md) | `38f288d` |
| 1 Oca | P-2.11, P-2.19 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P13 v2, v3 ve `market.md` bölüm 5, 7, 8, 10: "Pasifleştir"den sonra liste hemen okunur, geliştirici modunda izinsiz sekmenin adı "(geliştirici)" ile biter; 05 §5: `AppTextField`'ın `minLines` ve `maxLines`'ı, `AnnouncementRow`'un `actions`'ı; v3: hatalı alana kaydırma ve testleri | P13 kodlanmadan önce dört nokta kullanıcıya soruldu. v3 koddan sonra yazıldı, [rapor](raporlar/P13_rapor.md) sapma 1 | `4819cec` |
| 1 Oca | P-2.11, P-2.19 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | P14 v2, `reporting.md` bölüm 4, 5, 10 ve `dashboard.md` bölüm 4: "Raporlara git" sayıların altında ayrı satır, ana sayfadan açılışta ek istek yok, tuvalden ayrılan üç yer; 05 §8: ekran 20'de `InfoRow` yok | P14 kodlanmadan önce üç nokta kullanıcıya soruldu, [rapor](raporlar/P14_rapor.md) | `351a662` |
| 1 Oca | P-2.20 | Claude Code (masaüstü), Claude Opus 5.6 | Durum tespiti, altı soru, `test-plan.md`, P15, P16 | Kullanıcı altı öneriyi de kabul etti. Sonra iki repoda da kod dondurma olmayacağını söyledi, "API 2 Ocak'tan sonra değişmez" önerisi bırakıldı | `9644230` |
| 1 Oca | P-2.2, P-2.5 (düzeltme) | Claude Code (masaüstü), Claude Opus 5.6 | `AGENTS.md`, `PLAN.md` ve `01`: kod dondurma cümleleri kalktı | Kullanıcı kararı (M44) | `9644230` |
