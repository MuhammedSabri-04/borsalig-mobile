# 01 – Proje kurulumu (plan, kurallar, Flutter iskeleti)

> [!note] Şablon değişikliği (21 Ara)
> Bu dosya 17 Ara'da eski şablonla `project-setup.md` adıyla yazıldı. 21 Ara'da (P-2.2) web K9 şablonuna çekildi ve `01-project-setup.md` olarak yeniden adlandırıldı (M21). Prompt metinleri ve kullanım kaydı korundu, sadece başlıklar değişti. Eski "Prompt 1" ve "Prompt 2" artık `P-1.1` ve `P-1.2`.
>
> 25 Ara'dan beri kod prompt'ları ayrı dosyalardadır (M36). Bu dosya kayıt olarak bu biçimde kalır.

**Amaç:** Mobil projenin çalışma çerçevesini kurmak: ödev metnini (`Mobil.txt`) projenin kararlarıyla (`BorsaLig.md`) karşılaştırmak, eksik ve çelişkili yerleri kullanıcıya sormak, sonra planı (`docs/PLAN.md`) ve ajan kurallarını (`AGENTS.md`, `CLAUDE.md`) yazmak. Flutter iskeletinin (core, services, router) prompt'u Faz 3'te `P03_mobile-skeleton.md` olarak yazılır (M36).

**Bağlam:** İlk prompt kümesi. Öncesinde sadece `flutter create` ile elle açılmış iskelet var (`8236bf4`).

**Gereksinimler:** Bu küme gereksinim karşılamaz, çalışma çerçevesini kurar. Karşıladığı ödev şartları: `Mobil.txt` PDD bölümü (doküman yapısı, önce doküman sonra kod).

**Referans dokümanlar:**
- `Mobil.txt` (hocanın ödev metni)
- `c:\borsalig-web\BorsaLig.md` §1-2, §5-6, §8-11, §15, §18-20
- `c:\borsalig-web\docs\PLAN.md`, `c:\borsalig-web\AGENTS.md`, `c:\borsalig-web\CLAUDE.md` (format örneği)

## Promptlar

### P-1.1 – Okuma ve soru sorma (17 Ara 2026)

Kullanıcının yapıştırdığı metin (aynen):

````text
Bu klasör BorsaLig projesinin mobil tarafı (borsalig-mobile): Flutter uygulaması + PDD dokümantasyonu. Mobil dersinin ödevi. Proje iki dersin ortak projesi; backend ayrı bir repoda: c:\borsalig-web (Spring Boot, YDG dersi). Flutter uygulaması o backend'in canlı REST API'sine istek atacak.

ŞİMDİLİK KOD YAZMA, DOSYA OLUŞTURMA. Önce oku, anla, sonra bana soru sor.

## 1. Oku (bu sırayla)
1. Bu klasördeki Mobil.txt: hocanın ödev metni. Bu dersin asıl kaynağı bu. Tamamını dikkatle oku.
2. c:\borsalig-web\BorsaLig.md: projenin bütün kararları. Mobil için önemli bölümler: §1-2 (bağlam, ödev özeti), §5 (mimari), §6 (ortak proje kuralları), §8 (roller ve yetkiler), §9 (veri modeli), §10 (mobil ekranlar), §11 (API taslağı), §15 (mobil oturum yönetimi), §18 (mobil UX), §19 (PDD planı), §20 (şart listesi).
3. c:\borsalig-web\docs\PLAN.md ve c:\borsalig-web\AGENTS.md: web tarafının planı, sonradan verilen kararlar ve mobil ile bağlantı noktaları. İki dosya BorsaLig.md ile çelişirse PLAN.md geçerli.

c:\borsalig-web altındaki hiçbir dosyayı değiştirme, sadece oku.

## 2. Karşılaştır ve soru sor
Mobil.txt'deki her şartı BorsaLig.md'deki planla karşılaştır. Eksik kalan, çelişen veya belirsiz yerleri bul. Bana soruları toplu sor: her soruda kısa gerekçe ve senin önerin olsun. Cevaplarımı almadan dosya oluşturma.

Mutlaka sorman gerekenler:
- Mobil.txt'de olup BorsaLig.md'de karşılığı olmayan şartlar
- Flutter kod stili: Backend'de her controller ve service için I ön ekli bir arayüz ve impl altında implementasyonu kullanıyorum (IAccountService → AccountServiceImpl). Flutter'da repository/service katmanında aynısını isteyip istemediğimi sor.
- Takvim sıkı (aşağıda). Neyi erkene almanın kurallara uyup uymadığını sor.

## 3. Bilinenler (tekrar sorma)
- Backend: Java 21, Spring Boot 4.2, PostgreSQL, JWT. Web arayüzü React ile yapılacak (Flutter web yok).
- Mobil: Flutter, Riverpod, go_router, dio, flutter_secure_storage, fl_chart. Android yeterli. Fiyatlar için 3-5 saniyede bir periyodik istek atılacak; WebSocket ve push bildirim yok.
- Roller: Admin, Piyasa Yöneticisi, Yatırımcı, İzleyici. Yetki kodları ve yetki matrisi BorsaLig.md §8'de. 20 tablo ve 20 ekran taslağı var.
- Gereksinim numaraları iki repoda aynı (FR-TRD-01 gibi). Kaynak c:\borsalig-web\docs\requirements.md (19 Aralık'ta yazılacak). Mobildeki 02-functional-requirements.md aynı numaraları kullanır ve ekran davranışıyla genişletir.
- API sözleşmesi: /api/v1 altındaki mevcut alanlar değişmez, sadece yeni alan eklenir. Cevap formatı RootEntity, hata formatı ApiError; 401/403 de aynı JSON formatında. Swagger web projesinde açılacak.
- Mobilin backend'den yeni bir şeye ihtiyacı olursa backend'i buradan değiştirme. Plan dosyasındaki "Backend istekleri" listesine yaz; o iş web repoda yapılır.

## 4. Takvim ve geçiş kuralı
İki projede bir bağlam bitmeden diğerine geçmiyoruz. Geçiş sadece şu noktalarda var:
- G1, 19 Aralık: Web gereksinimleri hazır olunca mobilde PDD temel dokümanları (01-06) yazılır. PDD "önce doküman, sonra kod" istiyor, backend modülleri 20 Aralık'tan sonra kodlanacak.
- 20-31 Aralık: Sadece web projesi.
- G2, 31 Aralık: Web bitince mobile geçilir. 1-5 Ocak arası Flutter ekranları, servisler, modül ve prompt dokümanları, izlenebilirlik yazılır.
- Demo Ocak'ın ilk haftasında (4-8 Ocak 2027).
Mobile kalan süre kısa (15+ ekran için yaklaşık 5 gün). Plan bunu gerçekçi göstersin, kayma olursa neyin sadeleşeceği yazsın.

## 5. Sorularımı cevapladıktan sonra oluşturacakların
Web projesindeki dosyaların formatını örnek al (c:\borsalig-web\docs\PLAN.md, AGENTS.md, CLAUDE.md).

1. docs/PLAN.md (Obsidian'da açacağım):
   - Frontmatter tag'leri ve "Şu an: Faz X" satırı
   - İşaretler: - [ ] yapılacak, #birlikte birlikte adım adım yapılır, 🔗 web projesini etkiler
   - Kararlar tablosu ve tarihli takvim
   - "Web ile bağlantı" bölümü: G1/G2, mobilin backend'den beklediği, "Backend istekleri" listesi
   - Fazlar: her biri görev kutuları ve "bitti sayılır" ölçütüyle. PDD dokümanları, Flutter iskeleti, auth, ekranlar, testler, izlenebilirlik, demo.
   - Sonda Mobil.txt'deki her şartın planda nerede karşılandığını gösteren bir kontrol listesi
   - Sade olsun, karmaşık olmasın.
2. AGENTS.md: Proje özeti, belgeler, teknoloji, klasör yapısı ve adlandırma, komutlar, PDD kuralları (önce doküman sonra kod, prompt kayıtları, izlenebilirlik), backend ile bağlantı kuralları, kesin kurallar, çalışma şekli.
3. CLAUDE.md: Başında @AGENTS.md ile içe aktarma, sonra sadece Claude'a özel oturum akışı. Windows ortamı, PowerShell.

## 6. Çalışma şekli
- Flutter ve Dart'ı bu dönem öğreniyorum. Kodun çoğunu sen yazacaksın; ben yöneteceğim, çalıştıracağım ve anlayacağım (demoda soru gelebilir). Önemli yerleri açıkla.
- PDD şartı gereği prompt'lar ve hangi aşamada verildikleri kayıt altına alınır. Bu prompt da ilk kayıt: plan oluşturulunca docs/prompts/project-setup.md'ye tam metniyle ve kullanım kaydıyla ekle.
- Commit ve push sadece ben isteyince. Commit sırası: önce dokümanlar, sonra kod.
- Bir kararı değiştirmen gerekiyorsa önce bana sor.
````

Aynı mesajda kullanıcının eki:

````text
pdd kısmı önemli o aklında bulunsun
````

**Ajanın soruları (özet).** Ajan 19 soru ve bir varsayım listesi sundu. Her soruda gerekçe ve öneri vardı:

| # | Soru | Sonuç |
|---|---|---|
| 1 | Profil ve Ayarlar içeriği, `/users/me` eksik | M4, B2 |
| 2 | Duyuru yazan ekran yok | M9, B6 |
| 3 | Rapor içeriği tanımsız | M10, B7 |
| 4 | İzleyici ile ligler arasında çelişki (§10 ve §8) | M8, B5 |
| 5 | Kayıt olan kullanıcının rolü | M7, B4 |
| 6 | Backend reddini mobilde gösterme | M11 |
| 7 | Mobil test kapsamı | M12 |
| 8 | Mobile özel gereksinim numaraları | M13 |
| 9 | Backend prompt'larının kaydı | M14, B15 |
| 10 | Prompt kayıt yoğunluğu | M15 |
| 11 | BorsaLig.md kopyası | M16 |
| 12 | 04 ve 06 web kodunun girdisi olsun mu | M17, B16 |
| 13 | `I` ön ekli arayüz + impl | M1 |
| 14 | Kod üretimi | M2 |
| 15 | #birlikte adımlar | Faz 3, Faz 4 (Piyasalar) |
| 16 | Erkene alınabilecekler | Faz 1'e 07 taslağı ve Backend istekleri, Faz 2'ye Swagger kontrolü |
| 17 | Demo günü, web dondurma riski | M19 (açık), B listesi en geç 26 Ara |
| 18 | Kayma olursa sadeleşme | M18, PLAN "Takvim" |
| 19 | Token süresi, yetkiye göre arayüz | M5, M6, B1, B3 |

Ayrıntılar `docs/PLAN.md` "Kararlar" ve "Backend istekleri" bölümlerinde.

### P-1.2 – Onay ve dosyaların yazılması (17 Ara 2026)

````text
itiraz etmiyorum yaz
````

(Bütün öneriler ve varsayımlar kabul edildi. Demo günü sorusu açık kaldı.)

## Kabul kriterleri

- **AC-1.1** Dosyalar oluşturulmadan önce sorular toplu sorulur, her birinde gerekçe ve öneri olur.
- **AC-1.2** `docs/PLAN.md`: frontmatter, "Şu an" satırı, işaretler, kararlar tablosu, tarihli takvim, Web ile bağlantı (G1/G2, beklenenler, Backend istekleri), görev kutulu ve "bitti sayılır" ölçütlü fazlar, sonda `Mobil.txt` kontrol listesi.
- **AC-1.3** `AGENTS.md`: proje, belgeler, teknoloji, klasör yapısı ve adlandırma, komutlar, PDD kuralları, backend bağlantı kuralları, kesin kurallar, çalışma şekli.
- **AC-1.4** `CLAUDE.md`: `@AGENTS.md` ile başlar, Claude'a özel oturum akışı, Windows + PowerShell.
- **AC-1.5** `c:\borsalig-web` altında hiçbir dosya değişmez. Commit yapılmaz.

## Kapsam dışı

- Kod yazmak (Flutter iskeleti: `P03_mobile-skeleton.md`, Faz 3).
- PDD temel dokümanları (01–10): `02-documentation.md`.

## Çıktılar

`docs/PLAN.md`, `AGENTS.md`, `CLAUDE.md`, bu dosya. `BorsaLig.md` kopyası kaldırıldı, `.gitignore`'a `.obsidian/` eklendi.

## Doğrulama

| Komut | Sonuç |
|---|---|
| `git show --stat f690c08` | ✅ `Mobil.txt`, `docs/PLAN.md`, `AGENTS.md`, `CLAUDE.md`, prompt dosyası tek doküman commit'inde (21 Ara kontrolü) |

## Kullanım kaydı

| Tarih | Prompt | Model / araç | Çıktı özeti | Elle yapılan düzeltmeler | Commit |
|---|---|---|---|---|---|
| 16 Ara | — | Elle (`flutter create`, paket ekleme). Yapay zekâ kullanılmadı (kullanıcı doğrular). | Flutter iskeleti; Riverpod, go_router, dio, flutter_secure_storage, fl_chart | — | `8236bf4` |
| 17 Ara | P-1.1 | Claude Code, Claude Opus 5.5 | 19 soru + varsayım listesi. Dosya oluşturulmadı. | — | — |
| 17 Ara | P-1.2 | Claude Code, Claude Opus 5.5 | `docs/PLAN.md`, `AGENTS.md`, `CLAUDE.md`, bu dosya. BorsaLig.md kopyası kaldırıldı, `.gitignore`'a `.obsidian/` eklendi. | (kullanıcı kontrol edip doldurur) | `f690c08` |
| 21 Ara | P-2.2 | Claude Code, Claude Opus 5.5 | Bu dosya K9 şablonuna çekildi, `project-setup.md` → `01-project-setup.md`. İçerik değişmedi; commit hash'i düzeltildi (önceki kayıtta `8165aad` yazıyordu, gerçek commit `f690c08`) | — | `7bc8b17` |

> İlk commit (`8236bf4`) sadece `flutter create` iskeletidir, yapay zekânın ürettiği kod içermez. Bu yüzden "önce doküman, sonra kod" sırası bozulmuş sayılmaz. Yapay zekâ ile yazılan ilk kod Faz 3'te, dokümanlar commit'lendikten sonra gelir.
