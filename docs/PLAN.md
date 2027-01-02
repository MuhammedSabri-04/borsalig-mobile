---
tags: [borsalig, mobil, pdd, plan]
---

# BorsaLig Mobil – Plan

> [!info] Bağlam
> Ödev metni: `Mobil.txt` · Kod ve çalışma kuralları: [[AGENTS]] · Projenin bütün kararları: [BorsaLig.md (web reposu)](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/BorsaLig.md) · Web planı: [web PLAN.md](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/docs/PLAN.md)
> Bu plan sadece **borsalig-mobile** (Flutter uygulaması + PDD dokümantasyonu). Backend ve web arayüzü `borsalig-web` reposunda.

**Şu an:** Faz 7 sürüyor: P15 bitti. P16'da simge, canlı şema denetimi, README, ekran görüntüleri, şart kontrolü ve telefonda release APK denemesi yapıldı (2 Oca). Aynı gün push edildi ve `v1.0.0` release'i yayınlandı. Kalan: demo provası; düzeltme çıkarsa yeni sürüm. Faz 1'de (G1, 21 Ara) 01, 02, 03, 04, 06 ve 08 iskeleti yazıldı ve commit'lendi (`1f0a763`, `b4eeefd`). Faz 1 doküman işleri bitti. Ekran tasarımı 24 Ara'da yapıldı (M29–M34). 25 Ara'da temel dokümanlar `docs/` altına taşındı, 08 → 10 oldu ve kod prompt'larının biçimi değişti (M35, M36). Web tarafı 28 Ara'da bitti (web Faz 10), 30 Ara'da mobile geçildi ve prompt şablonu genişletildi (M37). Aynı gün Faz 2'de 05, 07, 08 ve 09 yazıldı (P-2.11–P-2.14), API'de eksik çıkmadı; Faz 3'ün dokümanları da yazıldı (P-2.15). P03'ün kodu da aynı gün yazıldı; uygulama emülatörde açıldı, kablolu telefon denemesi kaldı. P04'ün kodu da yazıldı (giriş, kayıt, otomatik giriş, çıkış, sayfa koruması, alt menü). Kullanıcı canlı sunucuda kayıt, giriş, oturumun sürmesi ve çıkışı emülatörde doğruladı, Faz 3 bitti (30 Ara). Faz 4'ün dokümanları yazıldı (P-2.16): üç modül dokümanı, P05 ve P06; API'de eksik çıkmadı. Dokümanlar commit'lendi (`9934477`). P05'in kodu 31 Ara'da yazıldı: Piyasalar ve varlık detayı. Kullanıcı ikisini emülatörde canlı sunucuyla denedi, sekiz madde de çalıştı. P06'nın kodu da 31 Ara'da yazıldı: emir verme, Emirlerim, işlem geçmişi, portföy (428 test geçiyor). Kullanıcı on maddeyi canlı sunucuyla denedi, hepsi çalıştı; Faz 4 bitti (31 Ara). Faz 5'in dokümanları aynı gün yazıldı (P-2.17): lig, izleme listesi ve alarm, bildirim modülleri ile P07, P08 ve P09; API'de eksik çıkmadı, dokümanlar commit'lendi (`d10f81b`). P07'nin kodu da 31 Ara'da yazıldı: ligler, koduyla katılma, lig formu, lig detayı ve sıralama (614 test geçiyor). Kullanıcı iki hesapla, gerçek telefonda ve canlı sunucuyla denedi, on madde de çalıştı. P08'in kodu da 31 Ara'da yazıldı: Takip ettiklerim, Takip listesine ekle, Fiyat alarmları, Alarm kur (742 test geçiyor). Kullanıcı canlı sunucuyla, telefonda denedi, dokuz madde de çalıştı. P09'un kodu da 31 Ara'da yazıldı: Bildirimler ekranı, zil ve okunmamış rozeti (806 test geçiyor). Kullanıcı canlı sunucuyla denedi, sekiz madde de çalıştı; Faz 5 bitti (31 Ara). Denemede bildirimin silinemediği görüldü, backend'de adresi yoktu (B21). Web'de aynı gün yazıldı ve canlıya çıktı; mobil dokümanları (P-2.18) ve P09B'nin kodu da yazıldı (847 test geçiyor). Kullanıcı 1 Oca'da canlı sunucuyla denedi, yedi madde de çalıştı. Faz 6'nın dokümanları 1 Oca'da yazıldı (P-2.19): beş modül dokümanı ve P10–P14; yeni backend isteği çıkmadı, dokümanlar commit'lendi (`eb16652`). P10'un kodu da 1 Oca'da yazıldı: ana sayfa, duyurular, profil, şifre değiştirme, ayarlar ve giriş geçişi (995 test geçiyor). Kullanıcı aynı gün denedi, on madde de çalıştı. P11'in kodu da 1 Oca'da yazıldı: kullanıcı listesi, arama, ekleme, rol değiştirme, pasifleştirme ve silme (1091 test geçiyor). Kullanıcı aynı gün denedi, sekiz madde de çalıştı. P12'nin kodu da 1 Oca'da yazıldı: Roller ve yetkiler ekranı (1139 test geçiyor). Kullanıcı aynı gün denedi, yedi madde de çalıştı. P13'ün kodu da 1 Oca'da yazıldı: Piyasa yönetimi, varlık ve duyuru formları, piyasa olayı, simülatör (1274 test geçiyor). Kullanıcı aynı gün denedi, sekiz madde de çalıştı. P14'ün kodu da 1 Oca'da yazıldı: Raporlar ekranı, iki grafik ve ana sayfadan bağlantısı (1306 test geçiyor). Kullanıcı aynı gün denedi, altı madde de çalıştı; Faz 6 bitti. Faz 7'nin dokümanları da 1 Oca'da yazıldı (P-2.20): önce dokümanlar, kod ve testler karşılaştırıldı, backend'de eksik çıkmadı; kararlar M41–M44. P15'in kodu 2 Oca'da yazıldı: eksik testler, `InstrumentRow` taşması, doküman düzeltmeleri (1400 test geçiyor). Kullanıcı aynı gün telefon ölçülerini denedi, üç madde de çalıştı. Sıradaki: P16. Kalan **[İNSAN]** denemeleri kodu engellemez: P04 9.2 ve 9.6–9.9 (Faz 2'den kalan dört rolle giriş 9.8'dir), P03 11.4. Hepsi `docs/test-plan.md`'de, P16'da yapılır

**İşaretler:** `- [ ]` yapılacak · `- [x]` bitti · #birlikte = birlikte, adım adım yapılır · 🔗 = web projesini etkiler

**Kural:** Bir faz bitmeden sonrakine geçilmez. Web ile mobil arasında sadece 🔗 G1 ve G2 noktalarında geçiş yapılır.

**PDD sırası (her modülde aynı):**

```
gereksinim (02) → modül dokümanı (modules/) → prompt dokümanı (prompts/) → kod → test → bitiş raporu (prompts/raporlar/) → izlenebilirlik (10)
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
| M14 | Backend prompt kayıtları | ✅ Web reposunda | Web `docs/prompts/`, web K9 şablonuyla (`borsalig-web/docs/prompts/README.md`). Mobil kod prompt'larının biçimi ayrıdır (M36). Mobil prompt dosyaları ve 10 web prompt'larına `borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)` biçiminde atıf yapar. 🔗 |
| M15 | Prompt kayıt yoğunluğu | ✅ | Görevin ana prompt'u tam metin, düzeltmeler tek satır. Yeri: `01` ve `02` prompt dosyalarında kullanım kaydı, kod prompt'larında (M36) bitiş raporu. |
| M16 | BorsaLig.md | ✅ Kopya yok | Mobil repoda kopya tutulmaz, web reposuna link verilir. `Mobil.txt` repoda durur. |
| M17 | 04 ve 06'nın rolü | ✅ | Kesin hâlleriyle G1'de yazılır, web Faz 3 (entity) ve Faz 4 (auth) prompt'larına referans olur. 🔗 |
| M18 | Ekran öncelikleri | ✅ | P1 (15) ve P2 (5), aşağıdaki "Ekranlar" bölümü. |
| M19 | Mobil demo günü | ⏳ | 4–8 Ocak arası. Gün belli olunca takvim güncellenir. |
| M20 | Canlı API adresi | ✅ Render | `https://borsalig.onrender.com/api/v1` (web K3), `--dart-define=API_BASE_URL` ile verilir. Ücretsiz sunucu 15 dk istek gelmezse uyur, açılışı yaklaşık 2 dk sürer: dio zaman aşımı ve ilk açılış mesajı buna göre. Demodan önce adres açılır. |
| M21 | Prompt dosyaları | Değişti → M36 | 25 Ara'dan beri sadece `01-project-setup.md` ve `02-documentation.md` için geçerli. Eski karar (web K9 şablonu), 21 Ara: Numaralı ad (`01-project-setup.md` … `14-testing.md`, `Mobil.txt` adları korunur), `P-x.y` / `AC-x.y`, her Dart dosyasının ilk satırında `// P-x.y`. Kurallar `docs/prompts/README.md`. 🔗 |
| M22 | Doküman prompt'ları | ✅ Önceden yazılır | 21 Ara. Temel dokümanları (01–10) yazdıran prompt'lar (`prompts/02-documentation.md`, P-2.x) önce yazılır, kullanıcı onaylar, sonra çalıştırılır. Aynı referanslarla aynı dokümanın yeniden üretilebilmesi için. |
| M23 | 02'nin kapsamı | ✅ | 21 Ara. Mobilde görünen davranışı olan FR satır alır (ekran, mobil davranış, görünürlük). Sadece backend'i ilgilendirenler modül sonunda numarasıyla listelenir. Web'deki her FR (23 Ara: 147) 02'de bir kez geçer. |
| M24 | Emir ekranında ön kontrol | ✅ Komisyon hesaplanmaz | 21 Ara. Ekranda kullanılabilir nakit veya adet ile "≈ adet × son fiyat (komisyon hariç)" görünür. Satışta adet kullanılabilir adetten büyükse form hatası. Alımda buton engellenmez, kararı backend verir (422). |
| M25 | Alarm düzenleme | ✅ Yok | 21 Ara. API'de düzenleme yok, tetiklenen alarm yeniden açılmaz (FR-ALR-04). Alarm silinip yenisi kurulur. |
| M26 | Yönetim ekranları | ✅ | 21 Ara. Ekran 16, `MARKET_MANAGE`, `INSTRUMENT_*`, `MARKET_EVENT_TRIGGER`, `ANNOUNCEMENT_*` kodlarından herhangi biri varsa açılır, her sekme kendi koduyla görünür. Piyasa ve sektör CRUD'u mobilde yok (web arayüzü ve Swagger). Ekran 14'te "Kullanıcı ekle" (`USER_CREATE`, FR-USR-03). |
| M27 | Oturum ayrıntıları | ✅ | 21 Ara, 06'ya girer. Login ve register cevabındaki 401 oturum kapatmaz, form hatası olarak görünür. Ağ hatası veya zaman aşımında token silinmez, "Tekrar dene" gösterilir. `/users/me` uygulama öne gelince ve her 403'te yenilenir, menü buna göre güncellenir (B3). Zamanlar İstanbul saatiyle ve ofsetsiz gelir (NFR-API-08), dönüştürülmeden gösterilir. `expiresAt` cihaz saatiyle karşılaştırılmaz, 401'e güvenilir. |
| M28 | Temel dokümanların yeri | Değişti → M35 | Eski karar (`docs/prompts/`), 21 Ara, kullanıcı kararı: `01…08` temel dokümanları (`01-project-overview` … `08-traceability`) prompt dosyalarıyla aynı klasörde durur. Aynı numaralı iki dosya yan yana olur (ör. `04-database-design.md` ve `04-authentication.md`), bilerek böyle. Ad soneki ayırır: temel doküman konuyu, prompt dosyası modülü anlatır. `P-x.y` numarası sadece prompt dosyalarından gelir. |
| M29 | Tasarım yönü | ✅ "Puan Durumu" | 24 Ara, kullanıcı kararı (üç yön arasından). Uygulama lig tablosu gibi açılır, kullanıcının sırası öne çıkar. Bütün ekranlar: [tasarım tuvali](https://claude.ai/artifact/ReQpQggME1qpWu5WB4ydyu). Renk, yazı ve boşluk kuralları `05-ui-ux-guidelines.md`'ye yazılır (Faz 2). |
| M30 | Alt ekranlar | ✅ | 24 Ara. Numaralı 20 ekran ve numaraları değişmez. Sadece API'si hazır olan alt ekranlar eklenir ve bağlı oldukları ekranın numarasıyla anılır ("Alt ekranlar" tablosu). Form ve liste olanlar diyalog yerine ayrı sayfadır; onay diyalogları kalır. |
| M31 | Ana sayfa düzeni | ✅ Kaydırmalı | 24 Ara. Üst çubuk ve alt menü sabit, içerik kayar. Yatırımcı'da sıra: lig sırası, kişisel portföy, takip ettikleri, diğer ligleri, piyasalar, duyurular. Takip bölümü için `GET /watchlists` çağrılır (`WATCHLIST_MANAGE`). |
| M32 | "Takip ettiklerim" | ✅ | 24 Ara. Ekran 17'nin arayüzdeki adı "Takip ettiklerim"dir. Dokümanlarda, kodda ve gereksinimlerde adı "İzleme listesi" (WCH) kalır. |
| M33 | Yükleme göstergesi ve giriş geçişi | ✅ | 24 Ara. Tek gösterge: sırası değişen üç çubuk (NFR-MOB-11). Giriş başarılı olunca kullanıcının çubuğu ekranı kaplar ve ana sayfadaki satırına oturur (FR-MOB-16). Flutter'ın kendi animasyonlarıyla yapılır, yeni paket yok. |
| M34 | Hitap dili | ✅ "sen" | 30 Ara, kullanıcı kararı. Mobilin kendi metinleri "sen" dilindedir (tasarım ve web arayüzü gibi). Backend'den gelen mesajlar değiştirilmeden gösterilir ve "siz" kalır ("Emriniz gerçekleşti", "Hesabınız pasif"). 02, 03 ve 06'daki mobil metinler düzeltildi. |
| M35 | Temel dokümanların yeri ve numarası | ✅ `docs/` | 25 Ara, kullanıcı kararı. Örnek: [Yakıt Pusulası](https://github.com/Baki187/Yakit-Pusulasi/tree/main/docs) doküman yapısı. Temel dokümanlar `docs/01…10-*.md`, prompt'lar `docs/prompts/` altında. 01–06 aynı kalır, `07-coding-standards.md` ve `08-deployment.md` eklenir (Faz 2), API şartnamesi 09, izlenebilirlik 10 olur. 25 Ara'dan önceki kayıtlarda "07" API şartnamesi, "08" izlenebilirliktir. 🔗 B20 |
| M36 | Kod prompt'larının biçimi | ✅ `P<nn>_<ad>.md` | 25 Ara, kullanıcı kararı. Örnek M35'teki repo. Her dosyada tek prompt: özet tablo, altı bölüm (amaç, girdi dokümanları, kısıtlar ve YAPMA listesi, **[AJAN]** / **[İNSAN]** adımları, komutlu `K1…` kriterleri, bitiş raporu) ve sürüm notları. Rapor `prompts/raporlar/P<nn>_rapor.md`. Dart dosyasının ilk satırı `// P05 – …`. Numaralar P03'ten başlar; 01 ve 02 eski biçimde kayıt olarak kalır, doküman prompt'ları (P-2.x) orada sürer. Kurallar ve indeks `docs/prompts/README.md`. |
| M37 | Prompt şablonuna eklemeler | ✅ | 30 Ara, kullanıcı isteği: [SahaBul](https://github.com/eneshasanbese/SahaBul/tree/main/docs) ve Yakıt Pusulası'ndan bize uyanlar. M36'nın altı bölümü değişmez, içine girer: önceki/sonraki prompt'la bağlantı, dosya tablosu, uç durumlar, adım sonu kontrolü, `grep`'li ortak denetim. İndekse bölünen işler tablosu eklendi. Alınmayanlar: bütün prompt'ları baştan yazmak (biz faz faz yazarız), backend prompt'ları (backend ayrı repoda ve tek), prompt'u koda göre sonradan değiştirmek (biz `v2` notu ve rapor tutarız). |
| M38 | Tasarım tuvalinden ayrılan 8 yer | ✅ | 30 Ara, kullanıcı kararı. Emir süzgecine "İptal" eklenir; sıralamada ilk üçe madalya konur; pasta grafikte tutar yazar, yüzde yazmaz; piyasa olayında genel cümle kullanılır; dokunma alanı 48 dp; davet kodu ve üyeler hem lig detayında hem düzenleme formunda; buton "Lig oluştur"; geliştirici modu metni aynı kalır. Ayrıntı 05 bölüm 14. |
| M39 | Flutter'ın kendi metinleri | ✅ Türkçe | 30 Ara, kullanıcı kararı. `flutter_localizations` (Flutter SDK'sıyla gelir) P03'te eklenir. Eklenmezse "Kopyala / Yapıştır" menüsü ve tarih seçici İngilizce kalır (NFR-MOB-06). Uygulama tek dillidir, çeviri dosyası yok. |
| M40 | Şimdilik sadece telefon | ✅ | 30 Ara, kullanıcı kararı. Geliştirme ve deneme telefon ölçülerinde yapılır (`Pixel_8` ve kendi telefonu), tablet emülatörü kurulmaz. Tablete özel düzenler (liste ve detay yan yana) ertelenir. Farklı telefon boyutları, yatay ekran ve büyük yazı denetlenmeye devam eder. Ödev metni "farklı ekran boyutlarına uygun responsive tasarım" istediği için tablet kararı Faz 7'de yeniden konuşulur. |
| M41 | Tablet düzeni | ✅ Sadece telefon | 1 Oca, kullanıcı kararı, M40'ı kesinleştirir. 600 dp'deki yan menü kalır. 720 dp'de liste ve detayı yan yana gösteren düzen yapılmaz, 02 ve 05'e böyle yazılır (P15). 800×1280'de taşma olmadığı testle gösterilir. |
| M42 | Release imzası | ✅ Debug anahtarı | 1 Oca, kullanıcı kararı (08 bölüm 5, seçenek A). Ödevde imza veya mağaza şartı yok, APK kullanıcının telefonuna kurulur. |
| M43 | Uygulama simgesi | ✅ Üç çubuk | 1 Oca, kullanıcı kararı. Yükleme göstergesindeki üç çubuk, petrol zemin. Yeni paket yok, ölçüsü P16 bölüm 3.2'de. |
| M44 | Kod dondurma | ✅ Yok | 1 Oca, kullanıcı kararı, iki repo için. Backend demo haftasında da yayınlanabilir; `/api/v1`'de mevcut alan değişmez, sadece yeni alan eklenir. P16 teslimden önce canlı şemayı 09 ile yeniden karşılaştırır. |
| M45 | GitHub Release | ✅ Var | 2 Oca, kullanıcı kararı. Release APK, GitHub'da `v1.0.0` release'inin ekinde yayınlanır. Repoya dosya olarak eklenmez, mağazaya konmaz (P16 v2). |

**Web'den gelen kararlar (G1, 21 Ara):** Mobil ekranlar şu web kararlarına göre yazılır, burada tekrar tartışılmaz: K9 (web prompt şablonu; mobilde M36), K10 (kapalı piyasada emir kuyruğa girer, dört emir durumu), S2 (para 2, fiyat 4 hane), S3 (lig başlamadan emir yok), S4 (reddedilen emir saklanır), S5 (blokaj, kullanılabilir nakit ve adet), S6 (lig bitince bekleyen emirler iptal), S7 (çıkışta token sadece cihazdan silinir), S8 (geçmişi olan kullanıcı silinmez, pasifleşir), S9 (roller sabit, sadece yetki listesi değişir), S10 (tek sanal para birimi), S11 (hafta sonu kapalı, CRYPTO açık), S12 (kişisel portföy 100.000), S13 (ligden ayrılma, OWNER başlamamış ligi siler). 24 Ara'da eklenenler (web Faz 8): S15 (pasif varlığa alarm kurulamaz, izleme listesine eklenebilir), S16 (son aktif Admin pasifleştirilemez, silinemez, rolü değiştirilemez), S17 (canlıda ilk Admin veritabanında sorguyla yapılır, diğer rollerin hesaplarını Admin `POST /admin/users` ile açar). Ayrıntı: web `docs/requirements.md` "Açık sorular" ve web `PLAN.md`.

**Varsayılanlar:** "Herkes" = giriş yapmış tüm roller; login ve register dışında her ekran giriş ister. Kod İngilizce, arayüz ve dokümanlar Türkçe, çoklu dil yok. Model adları sade (`Order`, `Instrument`). Sadece Android (Mac yok).

---

## Ekranlar

| # | Ekran | Öncelik | Erişim (yetki koduyla) | Faz |
|---|---|---|---|---|
| 1 | Login | P1 | Herkes (girişsiz) | 3 |
| 2 | Register | P1 | Herkes (girişsiz) | 3 |
| 3 | Dashboard (yetki koduna göre bölümler, son duyurular) | P1 | Herkes | 3 → 6 |
| 4 | Piyasalar (arama + piyasa/sektör filtresi) | P1 | Herkes | 4 |
| 5 | Varlık detayı (fiyat grafiği, periyodik yenileme) | P1 | Herkes | 4 |
| 6 | Emir ver (piyasa kapalıysa kuyruk bilgisi, kullanılabilir nakit/adet, M24) | P1 | `ORDER_CREATE` | 4 |
| 7 | Emirlerim / işlem geçmişi (4 durum, ret nedeni, bloke tutar) | P1 | `PORTFOLIO_READ` (iptal: `ORDER_CANCEL`, sadece `PENDING`) | 4 |
| 8 | Portföy (lig seçimli; nakit, bloke, kullanılabilir) | P1 | `PORTFOLIO_READ` | 4 |
| 9 | Ligler (`LEAGUE_JOIN` varsa: liglerim + koduyla katıl; yoksa: tüm ligler) | P1 | `LEAGUE_READ` | 5 |
| 10 | Lig oluştur / düzenle (düzenleme sadece OWNER, başlamamış ligde) | P1 | `LEAGUE_CREATE` | 5 |
| 11 | Lig detayı ve sıralama (OWNER: üye çıkar, ligi sil; üye: ligden ayrıl; davet kodu sadece üyeye) | P1 | `LEAGUE_READ` | 5 |
| 12 | Bildirimler (4 tür, okunmamış rozeti) | P1 | Herkes | 5 |
| 13 | Profil (ad, şifre) | P1 | Herkes | 6 |
| 14 | Kullanıcı yönetimi (listele, ekle, rol, pasifleştir, sil) | P1 | `USER_READ` (ekle: `USER_CREATE`, değiştir: `USER_UPDATE`, sil: `USER_DELETE`) | 6 |
| 15 | Rol ve yetki yönetimi (roller sabit, sadece yetki listesi) | P1 | `ROLE_MANAGE` | 6 |
| 16 | Piyasa ve varlık yönetimi (varlık CRUD, piyasa olayı, simülatör, duyurular; M26) | P2 | Kodlardan biri: `MARKET_MANAGE`, `INSTRUMENT_*`, `MARKET_EVENT_TRIGGER`, `ANNOUNCEMENT_*` | 6 |
| 17 | İzleme listesi | P2 | `WATCHLIST_MANAGE` | 5 |
| 18 | Fiyat alarmları (listele, kur, sil; M25) | P2 | `ALERT_MANAGE` | 5 |
| 19 | Ayarlar | P2 | Herkes | 6 |
| 20 | İstatistikler ve raporlar | P2 | `REPORT_READ` | 6 |

> [!note] Piyasa Yöneticisi
> P1'de bu role özel ekran yok. Bu yüzden P2'de ilk yapılacak ekran 16 (Piyasa ve varlık yönetimi).

### Alt ekranlar (M30)

Yeni API gerektirmezler. Öncelikleri ve fazları bağlı oldukları ekranınkiyle aynıdır.

| Bağlı ekran | Alt ekran | Erişim (yetki koduyla) |
|---|---|---|
| — | Açılış | Girişsiz |
| 3 | Duyurular, duyuru detayı | Herkes |
| 5 | Takip listesine ekle | `WATCHLIST_MANAGE` |
| 5, 18 | Alarm kur | `ALERT_MANAGE` |
| 6 | Emir sonucu | `ORDER_CREATE` |
| 7 | İşlem geçmişi (sekme) | `PORTFOLIO_READ` |
| 9 | Koduyla katıl | `LEAGUE_JOIN` |
| 11 | Başlamamış lig, biten lig (ekran 11'in durumları) | `LEAGUE_READ` |
| 13 | Şifre değiştir | Herkes |
| 14 | Kullanıcı detayı | `USER_READ` |
| 14 | Kullanıcı ekle | `USER_CREATE` |
| 16 | Varlık ekle / düzenle | `INSTRUMENT_CREATE` / `INSTRUMENT_UPDATE` |
| 16 | Duyuru yaz / düzenle | `ANNOUNCEMENT_CREATE` / `ANNOUNCEMENT_UPDATE` |

Yükleniyor, boş ve hata durumları ayrı ekran değildir, ortak widget'lardır (NFR-MOB-02).

---

## Takvim (demo: 4–8 Ocak 2027)

| Tarih        | İş                                                                                              |
| ------------ | ----------------------------------------------------------------------------------------------- |
| 17 Ara (Per) | Faz 0 – Plan ve kurallar                                                                        |
| 21 Ara (Pzt) | 🔗 **G1** · Faz 1 – PDD temel dokümanları 01–04, 06, izlenebilirlik (web Faz 2 21 Ara'da bitti) |
| 22–30 Ara    | Sadece web. Mobilde iş yok.                                                                     |
| 31 Ara (Per) | 🔗 **G2** · Faz 2 – 05, 07, 08, 09, API kontrolü ve hazırlık (web Faz 11 bitince)               |
| 1 Oca (Cum)  | Faz 3 – İskelet + auth #birlikte                                                                |
| 2 Oca (Cmt)  | Faz 4 – Piyasa, emir, portföy                                                                   |
| 3 Oca (Paz)  | Faz 5 – Lig, izleme listesi, alarm, bildirim                                                    |
| 4 Oca (Pzt)  | Faz 6 – Dashboard, profil, ayarlar, yönetim ekranları                                           |
| 5 Oca (Sal)  | Faz 7 – Test, izlenebilirlik, teslim                                                            |

> [!warning] Takvim sıkı
> G1 planlanandan 2 gün geç yapıldı (19 Ara yerine 21 Ara), çünkü web 2 gün geride. Web bu farkı kapatamazsa G2 de kayar; o durumda Faz 2 kısalır, mobil fazların tarihleri değişmez.
>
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
- **G1 – 21 Ara:** Web gereksinimleri (`docs/requirements.md`) hazır, mobilde Faz 1 yapılır: 01, 02, 03, 04, 06 ve 08'in iskeleti. 04 ve 06 web Faz 3 ve 4'ün referansı olduğu için önce gelir. 05 ve 07 G2'nin başına kalır (web `PLAN.md`, 21 Ara kararı). Buradaki 07 ve 08 eski numaralardır, şimdi 09 ve 10 (M35). Mobil kod G2'de başladığı için "önce doküman, sonra kod" kuralı bozulmaz. Sonra 22–30 Aralık sadece web.
- **G2 – 31 Ara:** Web Faz 11 bitince mobile geçilir, demoya kadar mobilde kalınır.

**Mobilin backend'den beklediği:** canlı HTTPS adres, Swagger, değişmeyen `RootEntity`/`ApiError` formatı (401/403 dahil), her rolden demo kullanıcısı, aynı gereksinim numaraları, test adlarında gereksinim numarası (10 için).

### Backend istekleri

B1–B16, 21 Ara'da web `PLAN.md` "Mobil backend istekleri" bölümünde gereksinim numaralarına ve web fazlarına eşlendi. Yeni istekler bu tabloya eklenir, kullanıcı web oturumunda web `PLAN.md`'ye aktarır. Hepsi yapıldı. İki repoda da kod dondurma yoktur (M44), yeni istek çıkarsa demo haftasında da işlenebilir. Mobilden bu repoda backend değiştirilmez.

| # | İstek | Kullanan ekran | Durum |
|---|---|---|---|
| B1 | Login cevabı: `token`, `expiresAt`, `user{id, email, displayName, role, permissions[]}`. Token süresi 24 saat. | Login, otomatik giriş | Eşlendi: FR-AUTH-01, 05 · web Faz 4, canlıda (22 Ara, web `b39ed68`) |
| B2 | `GET /users/me` (B1'deki user nesnesi), `PUT /users/me` (ad), `PUT /users/me/password` | Açılış, Profil | Eşlendi: FR-AUTH-12, 13, 14 · web Faz 4, canlıda (22 Ara, web `b39ed68`) |
| B3 | Yetkiler her istekte veritabanından okunur. Admin'in yaptığı yetki değişikliği oturum açıkken de etkili olur. | Rol-yetki demosu | Eşlendi: FR-AUTH-11, 12 · FR-USR-04 · FR-ROLE-04 · web Faz 4: mekanizma · web Faz 8, tamamlandı (24 Ara, web `40510e8`, `f56603a`). Rolün yetki değişikliği canlıda denendi, kullanıcının rolünü değiştirme integration testiyle doğrulandı |
| B4 | Kayıtta rol her zaman Yatırımcı, istekteki rol alanı yok sayılır | Register | Eşlendi: FR-AUTH-02 · web Faz 4, canlıda (22 Ara, web `b39ed68`) |
| B5 | `GET /leagues?scope=all` (`LEAGUE_READ`), varsayılan `scope=mine` | Ligler | Eşlendi: FR-LGE-10 · web Faz 7, yapıldı (23 Ara, web `468aadd`) |
| B6 | Duyurular için `POST/PUT/DELETE /announcements` (`ANNOUNCEMENT_*` yetki kodu) | Yönetim → Duyurular | Eşlendi: FR-ANN-02, 03, 04 · web Faz 8, yapıldı, yayınlama canlıda denendi (24 Ara, web `0175deb`) |
| B7 | `GET /admin/reports` alanları: `userCount`, `activeLeagueCount`, `todayTradeCount`, `todayVolume`, `topInstruments[{symbol, tradeCount}]`, `volumeByMarket[{marketCode, volume}]` | Raporlar | Eşlendi: FR-RPT-01, 02 · web Faz 8, yapıldı, canlıda denendi (24 Ara, web `4478e4e`) |
| B8 | `PUT /notifications/{id}/read`, `PUT /notifications/read-all`, `GET /notifications/unread-count` | Bildirimler, AppBar zil rozeti | Eşlendi: FR-NTF-01…04 · web Faz 8, yapıldı, canlıda denendi (24 Ara, web `9a34bcf`) |
| B9 | Liste endpoint'lerinde `page`/`size` ve sabit sayfa formatı (`content, page, size, totalElements, totalPages`) | Emirler, bildirimler, kullanıcılar | Eşlendi: NFR-API-04 · web Faz 5, yapıldı (22 Ara, web `b62fd52`) |
| B10 | Validasyon hatalarında `ApiError` içinde alan bazlı liste (`field`, `message`) | Formlar | Eşlendi: NFR-API-05 · FR-AUTH-04 · web Faz 4, canlıda (22 Ara, web `b39ed68`) |
| B11 | Portföy cevabında hesaplanmış alanlar: toplam değer, pozisyon başına güncel değer ve kâr/zarar. Mobil iş kuralı hesaplamaz. | Portföy, Dashboard | Eşlendi: FR-PRT-03, 04, 05 · web Faz 6, yapıldı (23 Ara, web `3a15354`) |
| B12 | `GET /instruments/{id}/prices?limit=` (grafik için son N kayıt) | Varlık detayı | Eşlendi: FR-MKT-05 · FR-SIM-06 · web Faz 5, yapıldı (22 Ara, web `b62fd52`) |
| B13 | `GET /admin/simulator` (çalışıyor mu?) | Yönetim | Eşlendi: FR-SIM-10 · web Faz 5, yapıldı (22 Ara, web `b62fd52`) |
| B14 | Web'deki "kayma olursa raporlar → duyurular → izleme listesi kesilir" sırası mobil ekranlarını etkiliyor. Bu API'ler kesilmemeli, gerekiyorsa sadece arayüzleri sadeleşmeli. | Raporlar, İzleme listesi | Eşlendi: web `PLAN.md` "Takvim sıkı" notu |
| B15 | Web reposunda `docs/prompts/` açılır, web K9 şablonu (`borsalig-web/docs/prompts/README.md`) kullanılır. Web AGENTS.md'ye kural eklenir (M14). | PDD | ✅ web Faz 2 |
| B16 | Web Faz 3 ve Faz 4 prompt'larında mobil `04-database-design.md` ve `06-authentication-authorization.md` referans verilir (M17). | PDD | Eşlendi: web `docs/prompts/README.md` "Mobil ile bağlantı" · web Faz 3 ve 4'te yapıldı |
| B17 | `GET /portfolios` listesinde her portföy için emir verilebilir olup olmadığını gösteren bilgi: ligin durumu (`leagueStatus`) ve kullanıcının ligden ayrılıp ayrılmadığı (`leftAt` veya benzeri). Ayrıca FR-PRT-02 ve FR-LGE-10'da süren ligden ayrılan üyenin portföyünün ve liginin listede kalıp kalmadığı netleşmeli (FR-LGE-23 "okuyabilir" diyor). Yeni alan ekler, mevcut sözleşmeyi bozmaz. | Emir ver (portföy seçimi), Portföy, Ligler | Eşlendi (21 Ara, web `4954499`): FR-PRT-02 (`leagueStatus`, `leftAt`) · FR-LGE-10, 23 · yeni FR-LGE-25 (API'deki lig durumu saate göre) · portföy kısmı web Faz 6'da yapıldı (23 Ara, web `3a15354`), lig kısmı web Faz 7'de yapıldı (23 Ara, web `468aadd`, `ecc359f`) |
| B18 | Güvenlik zincirinde: (1) `/api/v1/admin/**` için rol adıyla URL kuralı olmasın (`BorsaLig.md` §15 taslağındaki `hasAnyRole`), sadece `@PreAuthorize(hasAuthority)`; yoksa Admin'in bir `/admin/**` yetkisini başka role vermesi (FR-ROLE-04) çalışmaz. (2) Sadece `register` ve `login` açık olsun, `/auth/**` değil; `logout` tokenlı (NFR-SEC-03, FR-AUTH-15). (3) Pasifleştirilen kullanıcının token'ıyla gelen 401'de "hesap pasif" mesajı (FR-AUTH-11). Ayrıntı: `06-authentication-authorization.md` bölüm 10 | Rol-yetki demosu, oturum düşmesi | Eşlendi (21 Ara, web `c540522`): NFR-SEC-03, yeni NFR-SEC-08 · FR-AUTH-11, 15 · web Faz 4, canlıda (22 Ara, web `b39ed68`) |
| B19 | Varlık yönetimi ekranında pasif varlıkların görünmesi: FR-MKT-03 pasif varlıkları listelemiyor. Yönetim yetkisi (`INSTRUMENT_UPDATE` veya `INSTRUMENT_DELETE`) olan kullanıcı pasif varlıkları da görebilmeli ki yeniden aktifleştirebilsin veya silebilsin (FR-MKT-11, 12). Öneri: `GET /instruments`'a `includeInactive=true` parametresi, sadece bu yetkilerden biri olana etkili (yoksa yok sayılır); cevapta `active` alanı. Yeni parametre ve alan ekler, mevcut sözleşmeyi bozmaz | Piyasa ve varlık yönetimi (16) | Eşlendi (21 Ara, web `2573752`): FR-MKT-03 (`active` her varlıkta, `includeInactive=true` yetkisizde yok sayılır) · web Faz 5, yapıldı (22 Ara, web `b62fd52`) |
| B20 | Mobil temel dokümanlar `docs/prompts/` altından `docs/` altına taşındı, `08-traceability.md` → `10-traceability.md` (M35). Web'deki atıfların yolu güncellenmeli: `docs/prompts/README.md`, `docs/prompts/03…11`, `docs/requirements.md`, `BorsaLig.md`, `SeedDataTest.java` içindeki yorum. `V1__schema.sql` ve `V2__seed.sql` yorumlarındaki eski yol bilerek kalır: uygulanmış migration'da yorum bile değişse Flyway checksum'ı tutmaz ve canlı uygulama açılmaz. API veya davranış değişmez | PDD | Eşlendi ve yapıldı (25 Ara, web `7334277`) |
| B21 | Bildirim silme: `DELETE /notifications/{id}` (sadece kendi bildirimi; yoksa 404, başkasınınsa 403, INV-07) ve okunmuşların hepsini silme, öneri: `DELETE /notifications/read`. O gün liste sadece büyüyordu. Yeni adres ekler, mevcut sözleşmeyi ve tabloyu değiştirmez. Öneri: FR-NTF-07 tek bildirim, FR-NTF-08 okunmuşların hepsi. Mobil tarafı Faz 5'teki "Bildirim silme" kutusunda | Bildirimler (12) | ✅ Web'de bitti, canlıda (31 Ara, `d2db78a`; web P-9.7 ve P-11.13). Mobil tarafı P09B'de yazıldı (31 Ara) ve canlıda denendi (1 Oca) |

---

## Faz 0 – Plan ve kurallar (17 Ara)

- [x] Mobil.txt ve BorsaLig.md karşılaştırması, sorular ve kararlar
- [x] `docs/PLAN.md`, `AGENTS.md`, `CLAUDE.md`
- [x] `docs/prompts/project-setup.md` (21 Ara'dan beri `01-project-setup.md`): ilk prompt tam metni ve kullanım kaydı
- [x] BorsaLig.md kopyası kaldırıldı (M16), `.gitignore`'a `.obsidian/`
- [x] Commit: `Mobil.txt` + plan dosyaları (`f690c08`)

**Bitti sayılır:** plan dosyaları commit'lendi.

---

## Faz 1 – PDD temel dokümanları 🔗 G1 (21 Ara)

Web `docs/requirements.md` commit'lendi (21 Ara). Kod yok, sadece doküman. Dokümanları yazdıran prompt'lar önceden `prompts/02-documentation.md`'de yazılır (M22), kullanım kayıtları da orada. Bu bölümdeki 07 ve 08 o günkü numaralardır (şimdi 09 ve 10, M35).

- [x] Hazırlık (P-2.2): `prompts/README.md` (K9, M21), `project-setup.md` → `01-project-setup.md`, `prompts/02-documentation.md`, bu plan ve `AGENTS.md` güncellendi
- [x] Backend istekleri B1–B16 web `PLAN.md`'ye eşlendi 🔗
- [x] Commit (a): plan, kurallar ve prompt dosyaları (`7bc8b17`)
- [x] `04-database-design.md` #birlikte (P-2.3): 20 tablo, alanlar ve tipler, kısıtlar, ilişkiler, silme davranışı, Mermaid ER diyagramı. Kesin hâl (M17) 🔗
- [x] `06-authentication-authorization.md` #birlikte (P-2.4): kayıt/giriş/çıkış, token saklama, 401/403 davranışı (M27), yetki kodları ve matris, ekran ve buton eşlemesi, sahiplik kuralları. Kesin hâl (M17) 🔗
- [x] Commit (b): 04 + 06 (web Faz 3 bunu bekliyor) → `1f0a763`
- [x] `01-project-overview.md` (P-2.5): amaç, kapsam, roller, iki repo ilişkisi, kapsam dışı
- [x] `03-technical-architecture.md` (P-2.6): Spring Boot + Flutter, katmanlar (M1, M3), veri akışı, oturum (M5, M27), emir kuyruğu ve blokaj (Mermaid), ortamlar
- [x] `02-functional-requirements.md` #birlikte (P-2.7): web numaraları + ekran davranışı (M23), mobile özel `FR-MOB` / `NFR-MOB`, invariant'lar (`INV-01…08`)
- [x] `08-traceability.md` (P-2.8): boş tablo, doldurma kuralı, atıf biçimi
- [x] Commit (c): 01, 02, 03, 08 → `b4eeefd`
- [x] B17 web oturumunda web `PLAN.md`'ye ve `requirements.md`'ye aktarıldı (web `4954499`) 🔗

**Bitti sayılır:** 01, 02, 03, 04, 06 ve 08 (iskelet) commit'lendi, `prompts/02-documentation.md` kullanım kaydıyla var, B17 web planında. Sonra web Faz 3 (veri modeli) mobil 04'ü referans alarak başlar.

---

## Faz 2 – API kontrolü ve hazırlık 🔗 G2 (30–31 Ara)

Faz 1'den buraya taşınanlar: 05 ve 09 (web `PLAN.md`, 21 Ara kararı; 09'un o günkü numarası 07). 07 ve 08, M35 ile eklendi. Prompt'ları `prompts/02-documentation.md`'dedir: 05 → P-2.11, 07 → P-2.12, 08 → P-2.13, 09 → P-2.14.

Sıra önemlidir: önce API (eksik çıkarsa web'in 2 Ocak akşamına kadar düzeltmesi gerekir), sonra ekran kuralları, sonra kod ve yayın kuralları.

**Hazırlık**
- [x] Doküman yapısı (25 Ara, P-2.9): temel dokümanlar `docs/` altında, 08 → `10-traceability.md` (M35); `prompts/README.md` yeni yazım standardı ve indeks (M36); bu plan, `AGENTS.md`, `CLAUDE.md` ve bağlantılar güncellendi
- [x] Prompt şablonuna eklemeler ve bölünen işler tablosu (30 Ara, P-2.10, M37)
- [x] Hitap dili "sen" (M34): 02, 03 ve 06'daki mobil metinler düzeltildi (30 Ara)

**API**
- [x] 1. `09-api-specification.md`: canlı şemadan; her ekranın endpoint'i, istek ve cevap örnekleri, `ApiError` kodları
- [x] 2. Her ekranın endpoint'i şemada var mı, alanlar 02 ile aynı mı (B1–B13, B17). Eksik varsa "Backend istekleri"ne yazılır ve hemen web'e bildirilir 🔗
- [x] 3. **[İNSAN]** Canlı adreste dört rolle giriş (Swagger). Adımlar 09'un son bölümünde (2 Oca, P16 adım 7)

**Ekran, kod ve yayın kuralları**
- [x] 4. `05-ui-ux-guidelines.md`: tasarım tuvalinden (M29) renk, tipografi, ortak widget'lar, Loading/Error/Empty, responsive kuralları, 20 ekran ve navigasyon akışı (Mermaid)
- [x] 5. `07-coding-standards.md` (M35): dil, sürümler, adlandırma, kod kalıpları, test ve güvenlik kuralları
- [x] 6. `08-deployment.md` (M35): canlı ortam, `API_BASE_URL`, release APK ve imza, sunucunun uyanması, yayın kontrolü

**Kapanış**
- [x] 7. Web'in değiştirdiği veya 09'da farklı çıkan bir şey 01–04 ve 06'yı etkiliyorsa dokümanlar güncellenir
- [x] 8. Commit: 05, 07, 08, 09 ve güncellenen dokümanlar

**Bitti sayılır:** 05, 07, 08 ve 09 commit'lendi, her P1 ekranın endpoint'i canlıda çalışıyor.

---

## Faz 3 – İskelet + auth #birlikte (1 Oca)

Önce: `modules/user-management.md` (kayıt/giriş kısmı), `prompts/P03_mobile-skeleton.md` (iskelet ve ortak widget'lar), `prompts/P04_authentication.md`.

- [x] Dokümanlar yazıldı (30 Ara, P-2.15). Kod, doküman commit'inden sonra başlar
- [x] **[İNSAN]** `PUB_CACHE` ayarı (08 bölüm 6, 30 Ara). Yapılmazsa `flutter test` bu bilgisayarda başlamıyor
- [x] Paketler: `shared_preferences`, `flutter_localizations` (M39). Android emülatör `Pixel_8` hazır (tablet yok, M40)
- [x] Android: `INTERNET` izni `android/app/src/main/AndroidManifest.xml`'de, uygulama adı "BorsaLig" (P03)
- [x] `core/`: `AppConfig` (`API_BASE_URL`), tema, sabitler (yetki kodları), `ApiException`
- [x] `services/`: `ApiClient` (dio, token ekleyen interceptor, `RootEntity`/`ApiError` çözümleme, 401'i bildirme; çıkış P04'te), `TokenStorage` (flutter_secure_storage), `SettingsStorage`
- [x] `widgets/`: `LoadingView`, `ErrorView` (Tekrar dene), `EmptyState`, `PermissionGate`
- [x] Yazı tipleri (P03 adım 3): Sofia Sans ve Sofia Sans Extra Condensed, `assets/fonts/`
- [x] **[İNSAN]** P03 emülatör denemesi (P03 adım 11, Android Studio anlatımı 08 bölüm 6). Emülatörde açıldı (30 Ara), kablolu telefonda çalıştı (31 Ara, P07 denemesi), adressiz çalıştırmada hata sayfası görüldü (2 Oca)
- [x] `core/router/`: go_router, girişsiz kullanıcıyı login'e yönlendirme, yetki koduna göre route koruması ve alt menü (M6)
- [x] Ekranlar: Login, Register, Dashboard (basit hâli), Menü. Otomatik giriş, çıkış (P04, 30 Ara)
- [x] **[İNSAN]** P04 emülatör denemesi, canlı sunucuyla (P04 adım 9). Kayıt, giriş, kapatıp açma, çıkış ve hata mesajları görüldü (30 Ara); uyuyan sunucu, pasifleştirme, klavye ve koyu tema, dört rol, release APK telefonda görüldü (2 Oca)
- [x] Testler: login validasyonu (widget), route guard, `ApiError` çözümleme
- [x] Bitiş raporları (P03, P04), 10'a satırlar

**Bitti sayılır:** emülatörde canlı backend'e kayıt ve giriş oluyor, uygulama kapanıp açılınca oturum sürüyor, çıkışta token siliniyor, süresi dolmuş token login'e atıyor. `flutter analyze` temiz, testler yeşil.

---

## Faz 4 – Piyasa, emir, portföy (2 Oca)

Önce: `modules/market.md`, `modules/trading.md`, `modules/portfolio.md`, `prompts/P05_market.md`, `prompts/P06_trading.md`.

- [x] Dokümanlar yazıldı (30 Ara, P-2.16) ve commit'lendi (`9934477`)
- [x] Piyasalar #birlikte (ilk tam ekran, sonrakilerin kalıbı): arama, piyasa/sektör filtresi, Loading/Error/Empty (P05, 31 Ara)
- [x] Varlık detayı: fl_chart fiyat grafiği, ekran açıkken `Timer.periodic` ile yenileme (ekrandan çıkınca durur) (P05, 31 Ara)
- [x] Emir ver: portföy seçimi, adet validasyonu, kullanılabilir nakit/adet ve tahmini tutar (M24), piyasa kapalıysa "emrin piyasa açılınca gerçekleşecek" bilgisi (K10), sonuca göre mesaj (`FILLED` / `PENDING` / 422 ret nedeni) (P06, 31 Ara)
- [x] Emirlerim / işlem geçmişi: sayfalama, dört durum, `REJECTED` için ret nedeni, `PENDING` için bloke tutar ve iptal (`ORDER_CANCEL`), işlem geçmişi sekmesi (P06, 31 Ara)
- [x] Portföy: lig seçimi, nakit / bloke / kullanılabilir nakit, pozisyonda bloke adet, kâr/zarar (backend'den, B11) (P06, 31 Ara)
- [x] Testler: model `fromJson`, sahte repository ile Piyasalar Empty/Error, İzleyici'de "Al" butonu yok
- [x] Bitiş raporları, 10'a satırlar
- [x] **[İNSAN]** P06 adım 9: canlı sunucuyla on madde (alım, satım, ret, kuyruk, iptal, İzleyici) (31 Ara)

**Bitti sayılır:** Yatırımcı canlıda hisse alıp satıyor, portföy ve bakiye güncelleniyor. İzleyici "Al"ı görmüyor.

---

## Faz 5 – Lig, izleme listesi, alarm, bildirim (3 Oca)

Önce: `modules/league.md`, `modules/watchlist-alerts.md`, `modules/notification.md`, `prompts/P07_league.md`, `prompts/P08_watchlist-alerts.md`, `prompts/P09_notification.md`.

- [x] Dokümanlar yazıldı (31 Ara, P-2.17) ve commit'lendi (`d10f81b`)
- [x] Ligler: `LEAGUE_JOIN` varsa liglerim + davet koduyla katılma, yoksa tüm ligler (M8) (P07)
- [x] Lig oluştur / düzenle (OWNER, başlamamış ligde), izinli piyasa seçimi. Düzenlemede davet kodu ve üyeler de görünür (M38) (P07)
- [x] Lig detayı ve sıralama: davet kodu sadece üyeye; OWNER için üye çıkarma ve ligi silme (başlamamış ligde); üye için ligden ayrılma (OWNER'da yok, biten ligde yok); biten ligde sabit sıralama ve kazanan (S13) (P07)
- [x] **[İNSAN]** P07 adım 9: iki hesapla deneme, on madde (31 Ara, gerçek telefonda)
- [x] Bildirimler: dört tür, okundu işaretleme, hepsini okundu yap, AppBar'daki zil ikonunda okunmamış rozeti (B8, 06 bölüm 6) (P09)
- [x] **[İNSAN]** P09 adım 6: canlı sunucuyla deneme, sekiz madde (31 Ara)
- [x] İzleme listesi (P2): ekle, çıkar, yeniden adlandır (P08)
- [x] Fiyat alarmları (P2): listele, kur, sil (düzenleme yok, M25) (P08)
- [x] **[İNSAN]** P08 adım 8: canlı sunucuyla deneme, dokuz madde (31 Ara, telefonda)
- [x] Testler: davet kodu validasyonu, Ligler'de Empty (P07). Sıralama boş gelmez: kurucu her zaman üyedir
- [x] Bitiş raporları, 10'a satırlar
- [x] Bildirim silme (B21). Web'de bitti ve canlıda (31 Ara) 🔗
  - [x] Doküman: 02, 04, 05, 06, 07 (bölüm 5.9), 09, `modules/notification.md`, `prompts/P09B_notification-delete.md`, README indeksi (31 Ara, P-2.18), commit'lendi (`17e0590`)
  - [x] Kod ve testler: repository, provider, ekran 12'de kaydırarak ve menüden silme, "Okunmuşları sil" (31 Ara, 847 test geçiyor)
  - [x] Kapanış: P09B raporu, 10'a iki satır, B21'e web commit'i
  - [x] **[İNSAN]** P09B adım 6: canlı sunucuyla deneme, yedi madde (1 Oca)

**Bitti sayılır:** iki kullanıcı aynı lige katılıp sıralamada görünüyor, alarm tetiklenince bildirim geliyor. İkisi de kullanıcının denemelerinde görüldü (P07 ve P09, 31 Ara).

---

## Faz 6 – Dashboard, profil, ayarlar, yönetim (4 Oca)

Önce: `modules/dashboard.md`, `modules/user-management.md` (yönetim kısmı), `modules/role-management.md`, `modules/reporting.md`, `modules/market.md` (yönetim kısmı), `prompts/P10_dashboard.md` (dashboard, duyurular, profil, ayarlar), `prompts/P11_user-management.md`, `prompts/P12_role-management.md`, `prompts/P13_market-management.md`, `prompts/P14_reporting.md`.

- [x] Dokümanlar yazıldı (1 Oca, P-2.19)
- [x] Dashboard: yetki koduna göre bölümler (M6), son duyurular, girişten geçiş (FR-MOB-16) (P10)
- [x] Profil: ad ve şifre değiştirme (B2); eski şifre yanlışsa 422 mesajı, oturum kapanmaz (FR-AUTH-14); çıkış buraya taşınır (P10)
- [x] Kullanıcı yönetimi: listeleme, arama, kullanıcı ekleme (`USER_CREATE`, M26), rol değiştirme, pasifleştirme, silme (geçmişi olan silinemez, S8) (P11)
- [x] Rol ve yetki yönetimi: roller sabit (S9), rolün yetki listesini değiştirme (merkezi yönetim kanıtı); Admin rolünden `ROLE_MANAGE` çıkarılamaz (FR-ROLE-05) (P12)
- [x] Piyasa ve varlık yönetimi (P2): varlık CRUD, piyasa olayı, simülatör durdur/başlat, Duyurular sekmesi (M9). Erişim ve sekmeler M26'ya göre; piyasa ve sektör CRUD'u yok (P13)
- [x] Ayarlar (P2): tema, yenileme aralığı, geliştirici modu (M11), sunucu/sürüm bilgisi (P10)
- [x] Raporlar (P2): sayı kartları + iki grafik (M10) (P14)
- [x] **[İNSAN]** P10 adım 9: canlı sunucuyla deneme (1 Oca)
- [x] **[İNSAN]** P11 adım 7: canlı sunucuyla deneme (1 Oca)
- [x] **[İNSAN]** P12 adım 5: canlı sunucuyla deneme (1 Oca)
- [x] **[İNSAN]** P13 adım 8: canlı sunucuyla deneme (1 Oca)
- [x] **[İNSAN]** P14 adım 4: canlı sunucuyla deneme (1 Oca)
- [x] Testler: role göre menü (4 rol), geliştirici modu kapalıyken gizli buton yok (`menu_items_test`, `app_shell_test`, `permission_gate_test`)
- [x] Bitiş raporları, 10'a satırlar (P10–P14)

**Bitti sayılır:** 4 rolle giriş yapınca 4 farklı menü görünüyor. Admin yetkiyi kaldırınca kullanıcının bir sonraki isteği 403 alıyor. İkisi de kullanıcının denemelerinde görüldü (menüler P11–P14, 403 P12 madde 3, 1 Oca).

---

## Faz 7 – Test, izlenebilirlik, teslim (5 Oca)

- [x] Faz 7 dokümanları (P-2.20, 1 Oca): durum tespiti, `docs/test-plan.md`, P15 ve P16'nın prompt'ları
- [ ] `docs/test-plan.md`: elle deneme senaryoları ve sonuçları (geçti/kaldı). 112 senaryo geçti, sadece isteğe bağlı yerel backend denenmedi. Kutu, bölüm 16 (demo provası) bitince kapanır
- [x] `prompts/P15_testing.md`: eksik testleri tamamlayan prompt ve raporu
- [x] Telefon emülatöründe responsive kontrol (en az Piyasalar, Varlık detayı, Portföy). Tablet düzeni yapılmaz (M41), 800×1280 ölçüsü testle denetlenir
- [x] `10-traceability.md` eksiksiz: her gereksinim → modül → prompt → kod (mobil + web) → test
- [x] Tutarlılık turu: dokümanlar ile kodun gerçek durumu aynı mı (ekran listesi, endpoint'ler, yetkiler)
- [x] README: proje özeti, backend reposunun linki, canlı API adresi, çalıştırma, demo kullanıcıları, ekran görüntüleri (2 Oca, P16 K9)
- [x] Release APK (`--dart-define` ile canlı adres): `prompts/P16_release.md`, `08-deployment.md`. Telefonda denendi, [v1.0.0](https://github.com/MuhammedSabri-04/borsalig-mobile/releases/tag/v1.0.0) olarak yayınlandı (2 Oca, M45)
- [ ] Demo provası: 4 rolle giriş → farklı menüler, geliştirici moduyla 403, yetki değişikliği, alım → portföy → sıralama. Ücretsiz sunucuyu önceden uyandır.

**Bitti sayılır:** aşağıdaki kontrol listesi tamamen işaretli.

---

## Mobil.txt şart kontrolü

**Teknoloji ve platform**
- [x] Flutter + Dart → Faz 3–6 · Kanıt: `pubspec.yaml`, `lib/` (216 dosya), `flutter analyze` temiz (P16 K1)
- [x] Android, emülatörde ve gerçek cihazda/APK ile çalışıyor → Faz 7 · Kanıt: emülatör: P04–P06 raporları; gerçek telefon: P07, P08; release APK telefonda: P16 adım 6 (2 Oca)
- [x] Remote backend (Spring Boot, canlı HTTPS) → web repo, kontrol Faz 2 · Kanıt: P16 K8: canlı şema 09 ile aynı (68 endpoint, 2 Oca)
- [x] Mock veya statik veri yok, tüm veri canlı API'den → [[AGENTS]] kesin kural 1 · Kanıt: `lib/`'de sahte veri yok; ekranlar sadece repository'den okur (P16'da arandı, 2 Oca)

**Veri modeli**
- [x] En az 15 tablo (20), alanlar, ilişkiler → `04-database-design.md` (Faz 1) · Kanıt: 04 bölüm 3, 4, 5; web `V1__schema.sql`'de 20 tablo
- [x] Veri bütünlüğü (FK, unique, transaction, `@Version`) → 04 + web Faz 3 · Kanıt: 04 bölüm 6, 9; web `V1__schema.sql`, `ConstraintTest`
- [x] Mobilden online CRUD: varlıklar, duyurular, alarmlar, izleme listesi, kullanıcılar, ligler → Faz 4–6 · Kanıt: `lib/repositories/impl/`; test planı bölüm 6, 7, 10, 12 (P07, P08, P11, P13). Alarmda düzenleme yoktur, silinip yeniden kurulur (M25)
- [x] Veri modeli PDD'de tanımlı → 04 · Kanıt: 04 bölüm 3, 4; her modül dokümanının 2. ve 3. başlığı

**Ekranlar ve UX**
- [x] En az 15 ekran (20; P1 15) → "Ekranlar" bölümü · Kanıt: 20 ekran, alt ekranlarla 33 ekran dosyası (P15 K7)
- [x] Anlamlı navigasyon akışı → 05 (Mermaid) + go_router (Faz 3) · Kanıt: 05 bölüm 7, `app_router.dart`, `test/core/router/`
- [x] Backend entegrasyonu → her ekran · Kanıt: 09 "kullanılan adresler" kodla aynı (P15 K7: 62 adres)
- [x] Loading / Error / Empty → ortak widget'lar (Faz 3), her ekranda · Kanıt: 10'da NFR-MOB-02 satırı; `LoadingView`, `ErrorView`, `EmptyState`, `PagedListView`
- [x] Responsive (telefon + tablet) → 05 + Faz 7 · Kanıt: `test/screens/layout_test.dart` (telefon ölçüleri, yatay ve 800×1280), P15 K9, K13. Tablette yan menü vardır, yan yana düzen yoktur (M41)
- [x] UX ve görsel tasarım → `05-ui-ux-guidelines.md` · Kanıt: 05, tasarım kararları M29–M34

**Online çalışma**
- [x] Merkezi veri kaynağı (PostgreSQL), kullanıcı işlemleri backend'le → web repo · Kanıt: 01 bölüm 2, 03 bölüm 1; test planında webde görünen değişiklikler
- [x] Güvenli iletişim: HTTPS + Bearer token, token güvenli depoda → 06, Faz 3 · Kanıt: 10'da NFR-MOB-05 ve FR-MOB-01 satırları; P16 K6, K7

**Authentication**
- [x] Kayıt, giriş, çıkış → Faz 3 · Kanıt: 10'da FR-AUTH satırları; test planı bölüm 3 (P04)
- [x] Oturum yönetimi (otomatik giriş, 401'de çıkış, süreli token) → M5, Faz 3 · Kanıt: FR-MOB-02 ve FR-MOB-04 testleri, FR-AUTH-11 testleri (P15 adım 7)
- [x] Kimlik bilgilerinin güvenli yönetimi (flutter_secure_storage, şifre saklanmaz) → 06 · Kanıt: `token_storage.dart` sadece token'ı tutar; ortak denetim 3 (P16 K3)
- [x] Korumalı alanlara girişsiz erişim engeli → router (Faz 3) · Kanıt: `route_guard.dart`, FR-MOB-08 testleri

**Authorization ve çoklu rol**
- [x] 4 rol, her role farklı yetki → 06, yetki matrisi · Kanıt: canlıda 15, 10, 8 ve 1 yetki görüldü (P12 5.1)
- [x] Role göre farklı ekran ve menü → M6, Faz 3 + Faz 6 · Kanıt: FR-MOB-09 testleri, dört rol (P15 K4); dört rolle deneme (P11 7.1)
- [x] Ekran ve modül bazında erişim kontrolü → route koruması (Faz 3) · Kanıt: 06 bölüm 6'daki kodlar route'larla aynı (P15 K7), FR-MOB-08 testleri
- [x] İşlem bazında yetki (CRUD) → `PermissionGate` + backend `@PreAuthorize` · Kanıt: 06 bölüm 7; 10'da INV-08 satırı
- [ ] Yetkilendirme backend'de de uygulanıyor, demoda gösteriliyor → M11, B3, Faz 7 · Backend kısmının kanıtı var: geliştirici moduyla 403 görüldü (P10 9.8, P13 8.8, P14 4.6), Swagger'da dört rolle denendi (09 bölüm 10), web'de yetki testleri. Demoda gösterme, test planı D8 ve D9 ile işaretlenir
- [x] Merkezi rol ve yetki yönetimi → Rol ve yetki yönetimi ekranı (Faz 6) · Kanıt: `roles_screen.dart`; P12 raporu, yedi madde canlıda denendi

**PDD (en önemli şart)**
- [x] Md dokümanlar: genel bakış, gereksinimler, mimari, veritabanı, UI/UX, auth → `docs/` 01–04, 06 (Faz 1), 05, 07–09 (Faz 2) · Kanıt: `docs/01`–`10`
- [x] Modül dokümanları, her birinde 11 başlık → `modules/` (Faz 3–6) · Kanıt: on dosya, onunda da 1–11 tam (P16'da sayıldı, 2 Oca)
- [x] Prompt dokümanları: tam metin, referans dokümanlar, kabul kriterleri → `prompts/` · Kanıt: P03–P16, 15 dosya; hepsinde altı başlık ve K kriterleri (P16'da sayıldı, 2 Oca)
- [x] Hangi aşamada hangi prompt'un verildiği kayıtlı → prompt indeksi, bitiş raporları, kullanım kayıtları + commit geçmişi · Kanıt: `prompts/README.md` bölüm 5, 15 rapor
- [x] Gereksinim → prompt → kod → test izlenebilirliği → `10-traceability.md` · Kanıt: 10 bölüm 7'nin betikleri: `fark yok` (P16 K4)
- [x] Aynı dokümanlarla benzer çıktı: prompt'lar tam metin ve referanslı → prompt şablonu · Kanıt: `prompts/README.md` bölüm 1–3
- [x] Önce gereksinim, sonra kod: doküman commit'leri kod commit'lerinden önce → Git geçmişi · Kanıt: P16 K11: P03–P15'in hepsi "önce doküman"
- [x] Üretilen kod incelendi ve test edildi → testler + `test-plan.md` + "Elle yapılan düzeltmeler" sütunu · Kanıt: 1400 test (P16 K2); 112 elle deneme; 15 raporun düzeltme bölümü
- [x] Mimari değişiklikte dokümanlar güncellendi, dokümanlar kodla tutarlı → Faz 7 tutarlılık turu · Kanıt: P15 K6–K8
- [x] Backend tarafının prompt'ları da izlenebilir → M14, B15 · Kanıt: web `docs/prompts/` 01–13; 10'daki web atıflarının hepsi var olan dosyaya gider
- [x] Modüller aynı mimari ve kodlama standardıyla yazıldı → `07-coding-standards.md` · Kanıt: ortak denetim (`prompts/README.md` 3.5, P16 K3)
- [x] Her modülün prompt'u kapsamını açıkça tanımlıyor → prompt şablonu bölüm 1 · Kanıt: P03–P16'da "Amaç ve kapsam" ve YAPMA listesi
- [x] Excel girişi ve GitHub repo linki (10 Ara) · Kanıt: kullanıcı yaptığını söyledi (2 Oca)
