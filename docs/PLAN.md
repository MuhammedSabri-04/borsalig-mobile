---
tags: [borsalig, mobil, pdd, plan]
---

# BorsaLig Mobil – Plan

> [!info] Bağlam
> Ödev metni: `Mobil.txt` · Kod ve çalışma kuralları: [[AGENTS]] · Projenin bütün kararları: [BorsaLig.md (web reposu)](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/BorsaLig.md) · Web planı: [web PLAN.md](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/docs/PLAN.md)
> Bu plan sadece **borsalig-mobile** (Flutter uygulaması + PDD dokümantasyonu). Backend ve web arayüzü `borsalig-web` reposunda.

**Şu an:** Faz 0

**İşaretler:** `- [ ]` yapılacak · `- [x]` bitti · #birlikte = birlikte, adım adım yapılır · 🔗 = web projesini etkiler

**Kural:** Bir faz bitmeden sonrakine geçilmez. Web ile mobil arasında sadece 🔗 G1 ve G2 noktalarında geçiş yapılır.

**PDD sırası (her modülde aynı):**

```
gereksinim (02) → modül dokümanı (modules/) → prompt dokümanı (prompts/) → kod → test → izlenebilirlik (08) → prompt kullanım kaydı
```

Kod, modül ve prompt dokümanı commit'lendikten sonra yazılır. Commit sırası: önce dokümanlar, sonra kod.

---

## Kararlar

| # | Konu | Durum | Not |
|---|---|---|---|
| M1 | Katman stili | ✅ | Repository katmanında `I` ön ekli arayüz + `impl/` altında implementasyon (`IOrderRepository` → `OrderRepositoryImpl`). `services/` (ApiClient, TokenStorage) somut sınıf. |
| M2 | Kod üretimi | ✅ Yok | freezed, json_serializable, riverpod_generator kullanılmaz. `fromJson` ve Notifier'lar elle yazılır. |
| M3 | Klasör yapısı | ✅ Katmana göre | Hocanın örneği: `core, models, services, repositories, providers, screens, widgets`. Ekranlar `screens/<modül>/`. |
| M4 | Ayarlar | ✅ Cihazda | `shared_preferences` (yeni paket): tema, fiyat yenileme aralığı (3/5 sn). |
| M5 | Oturum | ✅ | Access token 24 saat, refresh token yok. Açılışta token varsa `GET /users/me` ile otomatik giriş. 401 → token silinir, login'e gidilir. |
| M6 | Arayüz yetkisi | ✅ Yetki koduna göre | Menü ve butonlar backend'den gelen `permissions[]` ile gösterilir, rol adına göre değil. Asıl kontrol backend'de. |
| M7 | Kayıt rolü | ✅ Yatırımcı | Rolü sadece Admin değiştirir. |
| M8 | İzleyici ve ligler | ✅ Sadece görüntüler | İzleyici/Admin/Piyasa Yön. tüm ligleri listeler, katılamaz (`?scope=all`). |
| M9 | Duyuru yönetimi | ✅ | Piyasa ve varlık yönetimi ekranında "Duyurular" sekmesi, tam CRUD. |
| M10 | Raporlar | ✅ | 4 sayı kartı + en çok işlem gören 5 varlık (çubuk) + piyasaya göre hacim (pasta). |
| M11 | Backend reddini gösterme | ✅ | Ayarlar'da sadece debug derlemede "Geliştirici modu: gizli butonları göster". İzleyici "Al"a basar → 403 → `ApiError` mesajı. |
| M12 | Mobil test kapsamı | ✅ | Model/çözümleme, route guard, widget testleri (login validasyonu, Empty/Error, role göre menü) + `docs/test-plan.md`'de elle senaryolar. Test adında gereksinim numarası. |
| M13 | Mobile özel gereksinimler | ✅ | `FR-MOB-xx`, `NFR-MOB-xx`. Sadece mobil 02'de. Ortak olanlar web `requirements.md` numaralarıyla. |
| M14 | Backend prompt kayıtları | ✅ Web reposunda | Web `docs/prompts/` aynı şablonla. Mobil prompt dosyaları ve 08 bunlara atıf yapar. 🔗 |
| M15 | Prompt kayıt yoğunluğu | ✅ | Görevin ana prompt'u tam metin, düzeltmeler kullanım kaydında tek satır. |
| M16 | BorsaLig.md | ✅ Kopya yok | Mobil repoda kopya tutulmaz, web reposuna link verilir. `Mobil.txt` repoda durur. |
| M17 | 04 ve 06'nın rolü | ✅ | Kesin hâlleriyle G1'de yazılır, web Faz 3 (entity) ve Faz 4 (auth) prompt'larına referans olur. 🔗 |
| M18 | Ekran öncelikleri | ✅ | P1 (15) ve P2 (5), aşağıdaki "Ekranlar" bölümü. |
| M19 | Mobil demo günü | ⏳ | 4–8 Ocak arası. Gün belli olunca takvim güncellenir. |
| M20 | Canlı API adresi | ⏳ | Web K3 (barındırma) kararına bağlı. `--dart-define=API_BASE_URL` ile verilir. |

**Varsayılanlar:** "Herkes" = giriş yapmış tüm roller; login ve register dışında her ekran giriş ister. Kod İngilizce, arayüz ve dokümanlar Türkçe, çoklu dil yok. Model adları sade (`Order`, `Instrument`). Sadece Android (Mac yok).

---

## Ekranlar

| # | Ekran | Öncelik | Erişim (yetki koduyla) | Faz |
|---|---|---|---|---|
| 1 | Login | P1 | Herkes (girişsiz) | 3 |
| 2 | Register | P1 | Herkes (girişsiz) | 3 |
| 3 | Dashboard (role göre içerik, son duyurular) | P1 | Herkes | 3 → 6 |
| 4 | Piyasalar (arama + piyasa/sektör filtresi) | P1 | Herkes | 4 |
| 5 | Varlık detayı (fiyat grafiği, periyodik yenileme) | P1 | Herkes | 4 |
| 6 | Emir ver | P1 | `ORDER_CREATE` | 4 |
| 7 | Emirlerim / işlem geçmişi | P1 | `PORTFOLIO_READ` | 4 |
| 8 | Portföy (lig seçimli) | P1 | `PORTFOLIO_READ` | 4 |
| 9 | Ligler (Yatırımcı: liglerim + koduyla katıl; diğerleri: tüm ligler) | P1 | `LEAGUE_READ` | 5 |
| 10 | Lig oluştur / düzenle (düzenleme sadece OWNER) | P1 | `LEAGUE_CREATE` | 5 |
| 11 | Lig detayı ve sıralama | P1 | `LEAGUE_READ` | 5 |
| 12 | Bildirimler | P1 | Herkes | 5 |
| 13 | Profil | P1 | Herkes | 6 |
| 14 | Kullanıcı yönetimi | P1 | `USER_READ` | 6 |
| 15 | Rol ve yetki yönetimi | P1 | `ROLE_MANAGE` | 6 |
| 16 | Piyasa ve varlık yönetimi (+ piyasa olayı, simülatör, duyurular) | P2 | `MARKET_MANAGE` | 6 |
| 17 | İzleme listesi | P2 | `WATCHLIST_MANAGE` | 5 |
| 18 | Fiyat alarmları | P2 | `ALERT_MANAGE` | 5 |
| 19 | Ayarlar | P2 | Herkes | 6 |
| 20 | İstatistikler ve raporlar | P2 | `REPORT_READ` | 6 |

> [!note] Piyasa Yöneticisi
> P1'de bu role özel ekran yok. Bu yüzden P2'de ilk yapılacak ekran 16 (Piyasa ve varlık yönetimi).

---

## Takvim (demo: 4–8 Ocak 2027)

| Tarih | İş |
|---|---|
| 17 Ara (Per) | Faz 0 – Plan ve kurallar |
| 19 Ara (Cmt) | 🔗 **G1** · Faz 1 – PDD temel dokümanları (web Faz 2'deki `requirements.md` bitince) |
| 20–31 Ara | Sadece web. Mobilde iş yok. |
| 31 Ara (Per) | 🔗 **G2** · Faz 2 – API kontrolü ve hazırlık (web Faz 11 bitince) |
| 1 Oca (Cum) | Faz 3 – İskelet + auth #birlikte |
| 2 Oca (Cmt) | Faz 4 – Piyasa, emir, portföy. **Akşam web `main` donar:** bundan sonra backend değişmez. |
| 3 Oca (Paz) | Faz 5 – Lig, izleme listesi, alarm, bildirim |
| 4 Oca (Pzt) | Faz 6 – Dashboard, profil, ayarlar, yönetim ekranları |
| 5 Oca (Sal) | Faz 7 – Test, izlenebilirlik, teslim |

> [!warning] Takvim sıkı
> 20 ekran için 4 gün var, yani günde yaklaşık 5 ekran. Bu ancak Faz 3–4'te ortak kalıp (ApiClient, repository, provider, Loading/Error/Empty) oturursa mümkün. Sonraki ekranlar bu kalıbın tekrarı olur. En riskli gün Faz 3 (Flutter öğrenme + auth).
>
> **Kayma olursa şu sırayla sadeleşir:**
> 1. Raporlar → sadece sayı kartları
> 2. Fiyat alarmları ekranı çıkar
> 3. Lig düzenleme çıkar, sadece oluşturma kalır
> 4. Ayarlar → tek seçenek (geliştirici modu + çıkış)
> 5. Tablet düzeni sadece 3 ana ekranda (Piyasalar, Varlık detayı, Portföy)
>
> P1'deki 15 ekran, Loading/Error/Empty durumları, yetki kontrolü ve PDD kayıtları kesilmez.
> **Demo 4 Ocak çıkarsa:** Faz 6'daki P1 ekranları (13–15) 3 Ocak'a çekilir, P2 ekranları kesilir.

---

## 🔗 Web ile bağlantı

Flutter uygulaması `borsalig-web`'in `/api/v1` API'sine canlı HTTPS adresinden `Authorization: Bearer <token>` ile istek atar. Kurallar [[AGENTS]] içinde ("Backend ile bağlantı").

**Geçiş noktaları:**
- **G1 – 19 Ara:** Web gereksinimleri (`docs/requirements.md`) hazır olunca mobilde Faz 1 yapılır. Sonra 20–31 Aralık sadece web.
- **G2 – 31 Ara:** Web Faz 11 bitince mobile geçilir, demoya kadar mobilde kalınır.

**Mobilin backend'den beklediği:** canlı HTTPS adres, Swagger, değişmeyen `RootEntity`/`ApiError` formatı (401/403 dahil), her rolden demo kullanıcısı, aynı gereksinim numaraları, test adlarında gereksinim numarası (08 için).

### Backend istekleri

G1'de kesinleşir, kullanıcı web oturumunda web `PLAN.md`'ye aktarır. **Hepsi en geç web Faz 8'de (26 Ara) bitmeli**, çünkü web `main` dalı 2 Ocak akşamı donuyor. Mobilden bu repoda backend değiştirilmez.

| # | İstek | Kullanan ekran | Durum |
|---|---|---|---|
| B1 | Login cevabı: `token`, `expiresAt`, `user{id, email, displayName, role, permissions[]}`. Token süresi 24 saat. | Login, otomatik giriş | ⏳ |
| B2 | `GET /users/me` (B1'deki user nesnesi), `PUT /users/me` (ad), `PUT /users/me/password` | Açılış, Profil | ⏳ |
| B3 | Yetkiler her istekte veritabanından okunur. Admin'in yaptığı yetki değişikliği oturum açıkken de etkili olur. | Rol-yetki demosu | ⏳ |
| B4 | Kayıtta rol her zaman Yatırımcı, istekteki rol alanı yok sayılır | Register | ⏳ |
| B5 | `GET /leagues?scope=all` (`LEAGUE_READ`), varsayılan `scope=mine` | Ligler | ⏳ |
| B6 | Duyurular için `POST/PUT/DELETE /announcements` (`ANNOUNCEMENT_*` yetki kodu) | Yönetim → Duyurular | ⏳ |
| B7 | `GET /admin/reports` alanları: `userCount`, `activeLeagueCount`, `todayTradeCount`, `todayVolume`, `topInstruments[{symbol, tradeCount}]`, `volumeByMarket[{marketCode, volume}]` | Raporlar | ⏳ |
| B8 | `PUT /notifications/{id}/read`, `PUT /notifications/read-all`, `GET /notifications/unread-count` | Bildirimler, alt menü rozeti | ⏳ |
| B9 | Liste endpoint'lerinde `page`/`size` ve sabit sayfa formatı (`content, page, size, totalElements, totalPages`) | Emirler, bildirimler, kullanıcılar | ⏳ |
| B10 | Validasyon hatalarında `ApiError` içinde alan bazlı liste (`field`, `message`) | Formlar | ⏳ |
| B11 | Portföy cevabında hesaplanmış alanlar: toplam değer, pozisyon başına güncel değer ve kâr/zarar. Mobil iş kuralı hesaplamaz. | Portföy, Dashboard | ⏳ |
| B12 | `GET /instruments/{id}/prices?limit=` (grafik için son N kayıt) | Varlık detayı | ⏳ |
| B13 | `GET /admin/simulator` (çalışıyor mu?) | Yönetim | ⏳ |
| B14 | Web'deki "kayma olursa raporlar → duyurular → izleme listesi kesilir" sırası mobil ekranlarını etkiliyor. Bu API'ler kesilmemeli, gerekiyorsa sadece arayüzleri sadeleşmeli. | Raporlar, İzleme listesi | ⏳ |
| B15 | Web reposunda `docs/prompts/` açılır, mobil prompt şablonu kullanılır. Web AGENTS.md'ye kural eklenir (M14). | PDD | ⏳ |
| B16 | Web Faz 3 ve Faz 4 prompt'larında mobil `04-database-design.md` ve `06-authentication-authorization.md` referans verilir (M17). | PDD | ⏳ |

---

## Faz 0 – Plan ve kurallar (17 Ara)

- [x] Mobil.txt ve BorsaLig.md karşılaştırması, sorular ve kararlar
- [x] `docs/PLAN.md`, `AGENTS.md`, `CLAUDE.md`
- [x] `docs/prompts/project-setup.md`: ilk prompt tam metni ve kullanım kaydı
- [x] BorsaLig.md kopyası kaldırıldı (M16), `.gitignore`'a `.obsidian/`
- [ ] Commit: `Mobil.txt` + plan dosyaları (kullanıcı ister)

**Bitti sayılır:** plan dosyaları commit'lendi.

---

## Faz 1 – PDD temel dokümanları 🔗 G1 (19 Ara)

Web `docs/requirements.md` commit'lendikten sonra. Kod yok, sadece doküman. Bu dokümanları yazmak için kullanılan prompt'lar `prompts/documentation.md`'ye kaydedilir.

- [ ] `01-project-overview.md`: amaç, kapsam, roller, iki repo ilişkisi, kapsam dışı
- [ ] `02-functional-requirements.md` #birlikte: web numaraları (`FR-TRD-01` …) + ekran davranışı, mobile özel `FR-MOB` / `NFR-MOB`, invariant'lar (`INV-01…08`)
- [ ] `03-technical-architecture.md`: Spring Boot + Flutter, katmanlar (M1, M3), veri akışı, oturum (M5), ortamlar
- [ ] `04-database-design.md` #birlikte: 20 tablo, alanlar ve tipler, kısıtlar, ilişkiler, Mermaid ER diyagramı. Kesin hâl (M17) 🔗
- [ ] `05-ui-ux-guidelines.md`: renk, tipografi, ortak widget'lar, Loading/Error/Empty, responsive kuralları, 20 ekran ve navigasyon akışı (Mermaid), role göre alt menü
- [ ] `06-authentication-authorization.md` #birlikte: kayıt/giriş/çıkış, token saklama, 401/403 davranışı, yetki kodları, yetki matrisi, ekran-yetki eşlemesi, sahiplik kuralları. Kesin hâl (M17) 🔗
- [ ] `07-api-specification.md` (taslak): BorsaLig.md §11 + B1–B13, her endpoint için istek/cevap örneği. G2'de Swagger'la kesinleşir.
- [ ] `08-traceability.md`: boş tablo ve doldurma kuralı
- [ ] `prompts/` şablonu `prompts/documentation.md`'de örneklenir
- [ ] Backend istekleri listesi kesinleşti, kullanıcı web `PLAN.md`'ye aktardı 🔗

**Bitti sayılır:** 01–08 commit'lendi (web Faz 3 başlamadan, 20 Ara'dan önce). Backend istekleri web planında.

---

## Faz 2 – API kontrolü ve hazırlık 🔗 G2 (31 Ara)

- [ ] Swagger üzerinden her ekranın endpoint'i var mı, alanlar 07 ile aynı mı (B1–B13 kontrolü). Eksik varsa hemen web'e bildirilir (2 Ocak akşamına kadar düzeltilebilir).
- [ ] Canlı adreste her rolden demo kullanıcısıyla giriş denendi (Swagger veya curl)
- [ ] `07-api-specification.md` son hâli
- [ ] Web'in değiştirdiği bir şey 01–06'yı etkiliyorsa dokümanlar güncellenir
- [ ] M20: canlı API adresi

**Bitti sayılır:** her P1 ekranın endpoint'i canlıda çalışıyor, 07 güncel.

---

## Faz 3 – İskelet + auth #birlikte (1 Oca)

Önce: `modules/user-management.md` (kayıt/giriş kısmı), `prompts/project-setup.md` (iskelet bölümü), `prompts/ui-components.md`, `prompts/authentication.md`.

- [ ] Paket: `shared_preferences`. Android emülatör (telefon + tablet) hazır.
- [ ] `core/`: `AppConfig` (`API_BASE_URL`), tema, sabitler (yetki kodları), `ApiException`
- [ ] `services/`: `ApiClient` (dio, token ekleyen interceptor, `RootEntity`/`ApiError` çözümleme, 401'de çıkış), `TokenStorage` (flutter_secure_storage), `SettingsStorage`
- [ ] `widgets/`: `LoadingView`, `ErrorView` (Tekrar dene), `EmptyState`, `PermissionGate`
- [ ] `core/router/`: go_router, girişsiz kullanıcıyı login'e yönlendirme, yetki koduna göre route koruması, role göre alt menü
- [ ] Ekranlar: Login, Register, Dashboard (basit hâli). Otomatik giriş, çıkış.
- [ ] Testler: login validasyonu (widget), route guard, `ApiError` çözümleme
- [ ] Prompt kullanım kayıtları, 08'e satırlar

**Bitti sayılır:** emülatörde canlı backend'e kayıt ve giriş oluyor, uygulama kapanıp açılınca oturum sürüyor, çıkışta token siliniyor, süresi dolmuş token login'e atıyor. `flutter analyze` temiz, testler yeşil.

---

## Faz 4 – Piyasa, emir, portföy (2 Oca)

Önce: `modules/market.md`, `modules/trading.md`, `modules/portfolio.md`, `prompts/market.md`, `prompts/trading.md`.

- [ ] Piyasalar #birlikte (ilk tam ekran, sonrakilerin kalıbı): arama, piyasa/sektör filtresi, Loading/Error/Empty
- [ ] Varlık detayı: fl_chart fiyat grafiği, ekran açıkken `Timer.periodic` ile yenileme (ekrandan çıkınca durur)
- [ ] Emir ver: adet validasyonu, backend hatasını (yetersiz bakiye, kapalı piyasa) gösterme
- [ ] Emirlerim / işlem geçmişi: sayfalama, emir iptali
- [ ] Portföy: lig seçimi, pozisyonlar, kâr/zarar (backend'den, B11)
- [ ] Testler: model `fromJson`, sahte repository ile Piyasalar Empty/Error, İzleyici'de "Al" butonu yok
- [ ] Prompt kullanım kayıtları, 08'e satırlar

**Bitti sayılır:** Yatırımcı canlıda hisse alıp satıyor, portföy ve bakiye güncelleniyor. İzleyici "Al"ı görmüyor.

---

## Faz 5 – Lig, izleme listesi, alarm, bildirim (3 Oca)

Önce: `modules/league.md`, `modules/watchlist-alerts.md`, `modules/notification.md` ve aynı adlı prompt dosyaları.

- [ ] Ligler: Yatırımcı için liglerim + davet koduyla katılma, diğer roller için tüm ligler (M8)
- [ ] Lig oluştur / düzenle (OWNER), izinli piyasa seçimi
- [ ] Lig detayı ve sıralama, OWNER için üye çıkarma
- [ ] Bildirimler: okundu işaretleme, alt menüde okunmamış rozeti (B8)
- [ ] İzleme listesi (P2): ekle, çıkar, yeniden adlandır
- [ ] Fiyat alarmları (P2): oluştur, düzenle, sil
- [ ] Testler: sıralama ekranında Empty, davet kodu validasyonu
- [ ] Prompt kullanım kayıtları, 08'e satırlar

**Bitti sayılır:** iki kullanıcı aynı lige katılıp sıralamada görünüyor, alarm tetiklenince bildirim geliyor.

---

## Faz 6 – Dashboard, profil, ayarlar, yönetim (4 Oca)

Önce: `modules/dashboard.md`, `modules/user-management.md` (yönetim kısmı), `modules/role-management.md`, `modules/reporting.md` ve prompt dosyaları.

- [ ] Dashboard: role göre içerik, son duyurular
- [ ] Profil: ad ve şifre değiştirme (B2)
- [ ] Kullanıcı yönetimi: listeleme, arama, rol değiştirme, pasifleştirme/silme
- [ ] Rol ve yetki yönetimi: rolün yetkilerini değiştirme (merkezi yönetim kanıtı)
- [ ] Piyasa ve varlık yönetimi (P2): varlık CRUD, piyasa olayı, simülatör durdur/başlat, Duyurular sekmesi (M9)
- [ ] Ayarlar (P2): tema, yenileme aralığı, geliştirici modu (M11), sunucu/sürüm bilgisi, çıkış
- [ ] Raporlar (P2): sayı kartları + iki grafik (M10)
- [ ] Testler: role göre menü (4 rol), geliştirici modu kapalıyken gizli buton yok
- [ ] Prompt kullanım kayıtları, 08'e satırlar

**Bitti sayılır:** 4 rolle giriş yapınca 4 farklı menü görünüyor. Admin yetkiyi kaldırınca kullanıcının bir sonraki isteği 403 alıyor.

---

## Faz 7 – Test, izlenebilirlik, teslim (5 Oca)

- [ ] `docs/test-plan.md`: modül dokümanlarındaki test senaryoları, emülatörde çalıştırma sonuçları (geçti/kaldı)
- [ ] `prompts/testing.md`: test yazdırma prompt'ları ve kayıtları
- [ ] Telefon ve tablet emülatöründe responsive kontrol (en az Piyasalar, Varlık detayı, Portföy)
- [ ] `08-traceability.md` eksiksiz: her gereksinim → modül → prompt → kod (mobil + web) → test
- [ ] Tutarlılık turu: dokümanlar ile kodun gerçek durumu aynı mı (ekran listesi, endpoint'ler, yetkiler)
- [ ] README: proje özeti, backend reposunun linki, canlı API adresi, çalıştırma, demo kullanıcıları, ekran görüntüleri
- [ ] Release APK (`--dart-define` ile canlı adres)
- [ ] Demo provası: 4 rolle giriş → farklı menüler, geliştirici moduyla 403, yetki değişikliği, alım → portföy → sıralama. Ücretsiz sunucuyu önceden uyandır.

**Bitti sayılır:** aşağıdaki kontrol listesi tamamen işaretli.

---

## Mobil.txt şart kontrolü

**Teknoloji ve platform**
- [ ] Flutter + Dart → Faz 3–6
- [ ] Android, emülatörde ve gerçek cihazda/APK ile çalışıyor → Faz 7
- [ ] Remote backend (Spring Boot, canlı HTTPS) → web repo, kontrol Faz 2
- [ ] Mock veya statik veri yok, tüm veri canlı API'den → [[AGENTS]] kesin kural 1

**Veri modeli**
- [ ] En az 15 tablo (20), alanlar, ilişkiler → `04-database-design.md` (Faz 1)
- [ ] Veri bütünlüğü (FK, unique, transaction, `@Version`) → 04 + web Faz 3
- [ ] Mobilden online CRUD: varlıklar, duyurular, alarmlar, izleme listesi, kullanıcılar, ligler → Faz 4–6
- [ ] Veri modeli PDD'de tanımlı → 04

**Ekranlar ve UX**
- [ ] En az 15 ekran (20; P1 15) → "Ekranlar" bölümü
- [ ] Anlamlı navigasyon akışı → 05 (Mermaid) + go_router (Faz 3)
- [ ] Backend entegrasyonu → her ekran
- [ ] Loading / Error / Empty → ortak widget'lar (Faz 3), her ekranda
- [ ] Responsive (telefon + tablet) → 05 + Faz 7
- [ ] UX ve görsel tasarım → `05-ui-ux-guidelines.md`

**Online çalışma**
- [ ] Merkezi veri kaynağı (PostgreSQL), kullanıcı işlemleri backend'le → web repo
- [ ] Güvenli iletişim: HTTPS + Bearer token, token güvenli depoda → 06, Faz 3

**Authentication**
- [ ] Kayıt, giriş, çıkış → Faz 3
- [ ] Oturum yönetimi (otomatik giriş, 401'de çıkış, süreli token) → M5, Faz 3
- [ ] Kimlik bilgilerinin güvenli yönetimi (flutter_secure_storage, şifre saklanmaz) → 06
- [ ] Korumalı alanlara girişsiz erişim engeli → router (Faz 3)

**Authorization ve çoklu rol**
- [ ] 4 rol, her role farklı yetki → 06, yetki matrisi
- [ ] Role göre farklı ekran ve menü → M6, Faz 3 + Faz 6
- [ ] Ekran ve modül bazında erişim kontrolü → route koruması (Faz 3)
- [ ] İşlem bazında yetki (CRUD) → `PermissionGate` + backend `@PreAuthorize`
- [ ] Yetkilendirme backend'de de uygulanıyor, demoda gösteriliyor → M11, B3, Faz 7
- [ ] Merkezi rol ve yetki yönetimi → Rol ve yetki yönetimi ekranı (Faz 6)

**PDD (en önemli şart)**
- [ ] Md dokümanlar: genel bakış, gereksinimler, mimari, veritabanı, UI/UX, auth → 01–06 (Faz 1)
- [ ] Modül dokümanları, her birinde 11 başlık → `modules/` (Faz 3–6)
- [ ] Prompt dokümanları: tam metin, referans dokümanlar, kabul kriterleri → `prompts/`
- [ ] Hangi aşamada hangi prompt'un verildiği kayıtlı → kullanım kayıtları + commit geçmişi
- [ ] Gereksinim → prompt → kod → test izlenebilirliği → `08-traceability.md`
- [ ] Aynı dokümanlarla benzer çıktı: prompt'lar tam metin ve referanslı → prompt şablonu
- [ ] Önce gereksinim, sonra kod: doküman commit'leri kod commit'lerinden önce → Git geçmişi
- [ ] Üretilen kod incelendi ve test edildi → testler + `test-plan.md` + "Elle yapılan düzeltmeler" sütunu
- [ ] Mimari değişiklikte dokümanlar güncellendi, dokümanlar kodla tutarlı → Faz 7 tutarlılık turu
- [ ] Backend tarafının prompt'ları da izlenebilir → M14, B15
- [ ] Excel girişi ve GitHub repo linki (10 Ara) → yapıldıysa işaretle
