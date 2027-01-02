---
tags: [borsalig, mobil, pdd, prompts]
---

# Prompt dokümanları – yazım standardı ve indeks

Bu klasör, yapay zekâ ajanına (Claude Code) verilen prompt'ları içerir. Amaç iki şeydir: hangi aşamada hangi komutun verildiğini kayıt altına almak ve aynı dokümanlarla benzer çıktıyı yeniden elde edebilmek.

Kod prompt'larının biçimi 25 Ara'da değişti (karar M36). Yapı, [Yakıt Pusulası](https://github.com/Baki187/Yakit-Pusulasi/tree/main/docs/prompts) projesinin prompt standardından uyarlandı. `01-project-setup.md` ve `02-documentation.md` daha önceki biçimde (web K9) yazıldı ve öyle kalır.

30 Ara'da aynı altı bölümün içine eklemeler yapıldı (karar M37). [SahaBul](https://github.com/eneshasanbese/SahaBul/tree/main/docs)'dan: önceki ve sonraki prompt'la bağlantı, dosya tablosu, uç durumlar, adım sonu kontrolü. Yakıt Pusulası'ndan: `grep` ile denetlenen ortak kurallar. Bölüm sayısı, modül dokümanı, bitiş raporu ve "önce doküman commit'i" kuralı değişmedi.

**Kaynak sırası:** web `docs/requirements.md` + [02](../02-functional-requirements.md) (ne yapılacak) → `docs/modules/<modül>.md` (nasıl görünecek ve davranacak) → bu klasördeki prompt (nasıl yaptırılacak) → kod → test → bitiş raporu → [10](../10-traceability.md) (izlenebilirlik). Kod değişecekse önce ilgili doküman ve prompt güncellenir, sonra kod.

## 1. Dosya adı ve numaralandırma

1. Kod prompt'u: `P<nn>_<kebab-case-ingilizce-ad>.md` (ör. `P05_market.md`). Her dosyada tek prompt vardır.
2. Numara çalıştırma sırasını gösterir. Numaralar P03'ten başlar; 01 ve 02, eski biçimdeki iki kayıt dosyasınındır.
3. Numara **yeniden kullanılmaz**, commit'lenen dosyanın adı değişmez. Prompt düzeltilirse aynı dosyanın sonundaki "Sürüm notları"na `v2`, `v3` yazılır (ne değişti, neden). İptal edilen prompt silinmez, indekste "İptal" olur.
4. İki numara arasına giren prompt harfli numara alır (ör. `P05B`). Geçerli çalıştırma sırası bölüm 5'teki indeks sırasıdır.
5. Bitiş raporu: `raporlar/P<nn>_rapor.md`. Klasör ilk raporla birlikte açılır.
6. Prompt'un aynen kopyaladığı dosyalar (ör. simge) `ekler/` altında durur.
7. Doküman yazdıran prompt'lar kod prompt'u değildir: `02-documentation.md`'nin sonuna `P-2.x` numarasıyla eklenir (M22).
8. Web reposunda da `P-7.3` gibi numaralar var. Başka repoya atıf her zaman repo adıyla başlar: `borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)`.

## 2. Prompt içi numaralandırma

1. Adımlar tek bir sayı dizisidir: `1`, `2`, `3`. Alt adımlar `3.1`, `3.2`.
2. Kabul kriterleri `K1`, `K2` … Her kriter hangi adıma bağlı olduğunu yazar.
3. Bitiş raporu aynı numaraları kullanır.
4. Her adım tek bir iş yapar. Bir adım "ve" ile iki iş içeriyorsa bölünür.
5. Adımı yapanın kim olduğu başında yazar: **[AJAN]** yapay zekâ, **[İNSAN]** kullanıcı (emülatör denemesi gibi).

## 3. Prompt şablonu

````markdown
# P<nn> – Başlık

| Alan | Değer |
|---|---|
| ID | P<nn> |
| Modül | <modül> |
| Bağımlılık | P<mm> (veya yok) |
| Girdi dokümanları | docs/07-coding-standards.md, docs/modules/<modül>.md, … (bölüm numaralarıyla) |
| Hedef | <tek cümle> |

## 1. Amaç ve kapsam
<ne kurulur, hangi FR / FR-MOB karşılanır, hangi ekranlar>

**Bu prompt'ta yoktur:** <bilerek yapılmayanlar ve hangi prompt'ta yapılacakları>

**Öncekinden gelir:** <P<mm>'nin bıraktığı sınıf, provider, widget, route; koddaki adıyla>
**Sonrakine kalır:** <bu prompt'un bıraktığı adlar ve onları kullanacak prompt>

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları
1. <ajanın önce okuyacağı dosya ve bölümler>

## 3. Kısıtlar
### 3.1 Sabit sürümler ve ayarlar
| Öğe | Değer |
|---|---|

### 3.2 Kararlar
| Konu | Karar |
|---|---|

### 3.3 Dosyalar
| Yol | Yeni / değişir | İçerik |
|---|---|---|

### 3.4 Uç durumlar
| Durum | Beklenen davranış | Nasıl denenir (test veya [İNSAN] adımı) |
|---|---|---|

### 3.5 YAPMA listesi
1. <…>

## 4. Adımlar
1. **[AJAN] <iş>**: <dosya, sınıf, endpoint, yetki kodu adlarıyla>
   Kontrol: `<kısa komut>` → <beklenen>
2. **[AJAN] Testler**: <hangi FR, hangi test dosyası>
   Kontrol: `flutter test test/<dosya>` → hepsi geçer
3. **[İNSAN] Emülatör denemesi**: <numaralı senaryo>
4. **[AJAN] Doğrulama**: Bölüm 5'teki komutları çalıştır, gerçek çıktıyı rapora işle.

## 5. Kabul kriterleri
| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–2 | `flutter analyze` | `No issues found!` |
| K2 | 2 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–2 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1–7 beklenen sonuçta |

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu
`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P<nn>_rapor.md`. Ek: <prompt'a özgü bilgiler>

## Sürüm notları
- v1 (<tarih>): ilk yazım.
````

### 3.1 Standart yapı

Prompt'ların içeriği farklı, iskeleti aynıdır:

1. Başlığın hemen altında beş satırlı özet tablosu bulunur.
2. Altı numaralı bölüm yukarıdaki sırayla ve adlarla gelir, en sonda "Sürüm notları" vardır.
3. Bölüm 3'ün en son alt başlığı her zaman "YAPMA listesi"dir. Gereksiz alt başlık yazılmaz, kalanlar yeniden numaralanır.
4. Bölüm 4'te doğrulama adımı bulunur, bölüm 5 tek tablodur.
5. Kabul kriteri ölçülebilir olur ve bir komuta bağlanır. Komutla denenemeyen kriter **[İNSAN]** adımına bağlanır: "İzleyici ile girişte 'Al' butonu görünmez". "Doğru çalışır" yazılmaz.
6. "Öncekinden gelir / Sonrakine kalır", "Dosyalar" ve "Uç durumlar" her kod prompt'unda bulunur. Adlar tahminle değil koddan yazılır: prompt'un taslağı, bir önceki prompt çalıştırıldıktan sonra gerçek dosya ve sınıf adlarıyla karşılaştırılır.
7. Kod değiştiren her [AJAN] adımı tek satırlık bir "Kontrol" ile biter. Kontrol geçmeden sonraki adıma geçilmez, böylece hata çıktığı adımda bulunur.
8. Bir prompt yaklaşık 1.200–2.500 kelimedir. Modül dokümanında yazan kural kopyalanmaz, bölüm numarasıyla atıf verilir. Daha uzunu genellikle bölünmesi gereken bir iştir.

Hızlı denetim (her dosya için sonuç `7` olmalı):

```bash
grep -cE "^## [1-6]\. |^## Sürüm notları" docs/prompts/P[0-9][0-9]*_*.md
```

### 3.2 Modül prompt'larında zorunlu içerik

Aşağıdakiler `docs/modules/<modül>.md`'de 11 başlıkla tanımlıdır. Prompt bunlara atıf verir ve adımlara somut adlarla yansıtır (ilgisiz olanlar atlanır):

- **Nereye:** `lib/` altındaki dosya ve sınıf adı; repository için `I` ön ekli arayüz + `impl/` sınıfı (M1).
- **Sözleşme:** endpoint, HTTP metodu, modelin alanları (`fromJson` elle, M2), sayfa formatı, `ApiError` kodları.
- **Ekran davranışı:** `AsyncValue.when` ile yükleniyor / hata / boş durumları, butonlar, Türkçe mesajlar, responsive düzen (05).
- **Yetki:** ekranın ve her butonun yetki kodu (`PermissionGate`, M6), ek koşul (sahiplik, OWNER, emir durumu). Asıl kontrol backend'dedir.
- **İş kuralı sınırı:** mobil hesap yapmaz (B11), backend'in değerini gösterir. Sadece form validasyonu yapılır.
- **Test:** hangi `FR` / `FR-MOB`, hangi tür (model, widget, router), sahte repository ile (`overrideWithValue`).

### 3.3 Ajan için sabit kurallar (her prompt'ta geçerli)

1. Prompt'ta yazmayan dosya, paket veya özellik ekleme (tek istisna kural 11).
2. Sürümleri projedeki gibi kullan, kendi seçtiğin sürüme geçme.
3. Belirsiz bir nokta varsa tahmin etme, kullanıcıya sor. Cevap gelmediyse en dar yorumu uygula ve raporda "açık soru" olarak yaz.
4. Gerçek şifre, anahtar veya token'ı koda, loga ya da rapora yazma.
5. Commit atma, değişiklikleri çalışma dizininde bırak. Commit kullanıcı isteyince yapılır.
6. Kabul kriterlerindeki komutları gerçekten çalıştır. Çalıştırmadığını "çalıştırılmadı" diye yaz.
7. Prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma, kriteri çalıştırıp doğrula, yalnızca farkı düzelt.
8. Çalışırken prompt'u ve girdi dokümanlarını değiştirme. Hata veya çelişki bulursan söyle; önce doküman güncellenir, sonra kod. İş bitince güncellenen kayıtlar: bitiş raporu, bu indeks, `docs/10-traceability.md`, `docs/PLAN.md` kutusu.
9. Gereken alan veya endpoint API'de yoksa kod yazma, `docs/PLAN.md` "Backend istekleri"ne ekle ve kullanıcıya söyle. 🔗
10. "Öncekinden gelir" listesindeki bir şey kodda yoksa veya adı farklıysa ikinci bir kopyasını yazma. Adı farklıysa koddakini kullan; hiç yoksa en küçük çalışan hâlini ait olduğu klasörde kur. İkisini de raporda sapma olarak yaz.
11. "Dosyalar" tablosunda olmayan küçük bir ortak yardımcı gerçekten gerekiyorsa eklenebilir, raporda sebebiyle sapma olarak yazılır. Yeni paket bu istisnaya girmez.

### 3.4 Uç durum listesi

Prompt yazılırken bu listeden ilgili olanlar "Uç durumlar" tablosuna alınır, ekrana özel olanlar eklenir. Her satır bir teste veya bir **[İNSAN]** adımına bağlanır.

| # | Durum | Beklenen | Kaynak |
|---|---|---|---|
| 1 | Aynı anda birkaç istek 401 alır | Oturum bir kez kapanır, tek SnackBar çıkar | FR-MOB-04 |
| 2 | Çıkıştan veya yeni girişten sonra eski istek cevap verir | Önceki kullanıcının verisi görünmez, eski token'ın 401'i yeni oturumu kapatmaz | FR-MOB-07 |
| 3 | Ekran kapandıktan sonra cevap gelir | Hata oluşmaz (`context.mounted`), timer durmuştur | FR-MOB-10 |
| 4 | Sunucu uyuyor, ilk cevap yaklaşık 2 dakika sürer | 10 saniyeden sonra "Sunucu uyanıyor" metni, 150 saniyelik zaman aşımı | FR-MOB-03, NFR-MOB-03 |
| 5 | Yazma isteğine cevap gelmez | İşlem yapılmış olabilir: otomatik tekrar gönderilmez, kullanıcı ilgili listeye yönlendirilir (öneri, web emir formu da böyle) | M27 |
| 6 | Butona iki kez basılır | İstek bir kez gider, buton cevap gelene kadar kapalıdır | 02 ortak kurallar |
| 7 | Periyodik yenileme hata alır | Son veri ekranda kalır, küçük uyarı görünür | FR-MOB-10 |
| 8 | Eski arama veya filtrenin cevabı yenisinden sonra gelir | Ekranda son seçimin sonucu kalır | FR-MOB-14 |
| 9 | Ekran açıkken yetki kalkar veya kayıt silinir | 403'te mesaj ve yetki yenileme, 404'te "Kayıt bulunamadı" | FR-MOB-05, 06 |
| 10 | 360 dp ekran, büyük sistem yazısı, uzun ad | Taşma uyarısı yoktur | NFR-MOB-01 |
| 11 | Backend bilinmeyen bir sabit değer veya yeni alan gönderir | Kod olduğu gibi gösterilir, uygulama çökmez | NFR-API-03 |
| 12 | Cihazın saat dilimi UTC | Zaman dönüştürülmeden gösterilir | NFR-API-08, M27 |

### 3.5 Ortak denetim

Her kod prompt'unun kriterlerinden biri budur. Bash aracında, proje kökünden:

```bash
# 1 Sabit renk sadece temada → boş
grep -rnE "\bColors\.|\bColor\(0x" lib --include=*.dart | grep -vE "^lib/core/theme/|Colors\.transparent"
# 2 Rol adıyla karar yok (M6) → sadece rol etiketlerinin tanımlandığı dosya
grep -rnE "['\"](ADMIN|MARKET_MANAGER|INVESTOR|VIEWER)['\"]" lib --include=*.dart
# 3 Loglama yok (NFR-MOB-04) → boş
grep -rnE "\b(print|debugPrint)\(|LogInterceptor|dart:developer" lib --include=*.dart
# 4 Adres koda yazılmamış (NFR-MOB-05) → boş
grep -rnE "https?://" lib --include=*.dart
# 5 Ekran ve widget'lar servise veya repository'ye doğrudan gitmiyor (03 bölüm 3) → boş
grep -rnE "^import .*(services|repositories)/" lib/screens lib/widgets --include=*.dart
# 6 Her Dart dosyasının ilk satırı prompt numarası (NFR-MOB-10) → boş
for f in $(find lib test -name "*.dart"); do head -1 "$f" | grep -qE "^// P[0-9]{2}[A-Z]? " || echo "$f"; done
# 7 Paket listesi değişmemiş → boş (prompt'un 3.1 tablosunda yazan paket hariç)
git diff --stat HEAD -- pubspec.yaml
```

`pubspec.yaml` veya `android/` değiştiyse ek kriter: `flutter build apk --debug --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1` hatasız biter.

## 4. Bitiş raporu şablonu

Ajan işin sonunda bu başlıklarla `docs/prompts/raporlar/P<nn>_rapor.md` dosyasını yazar:

```markdown
# P<nn> raporu

Tarih: … · Prompt sürümü: v1 · Model / araç: … · Commit: (commit'ten sonra)

## Adım sonuçları
| Adım | Sonuç (geçti / kaldı / atlandı) | Not |
|---|---|---|

## Kabul kriterleri
| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|

## Değişen ve oluşan dosyalar
## Prompt'tan sapmalar ve sebepleri
## Düzeltme istekleri ve elle yapılan düzeltmeler
## Açık sorular ve sorunlar
```

- Rapor ajanın beyanıdır, asıl kanıt kabul kriterlerindeki komutlardır. Kullanıcı aynı komutları çalıştırıp kontrol eder.
- "Düzeltme istekleri ve elle yapılan düzeltmeler": kullanıcının sonradan verdiği her düzeltme isteği ve elle yaptığı her değişiklik tek satır (M15).

## 5. İndeks

**Durum:** Planlandı (henüz yazılmadı) → Taslak (yazıldı) → Çalıştırıldı (ajan uyguladı) → Doğrulandı (kabul kriterlerinin hepsi geçti).

### Plan ve doküman prompt'ları (eski biçim)

| Dosya | İçerik | Durum |
|---|---|---|
| [01-project-setup.md](01-project-setup.md) | `PLAN.md`, `AGENTS.md`, `CLAUDE.md` (P-1.1, P-1.2) | ✅ 17 Ara |
| [02-documentation.md](02-documentation.md) | Temel dokümanlar 01–10 (P-2.x) | 01–09 ve 10 iskeleti ✅ (05, 07, 08, 09: P-2.11–P-2.14, 30 Ara). Faz 3 dokümanları ✅ (P-2.15, 30 Ara). Faz 4 dokümanları ✅ (P-2.16, 30 Ara). Faz 5 dokümanları ✅ (P-2.17, bildirim silme P-2.18, 31 Ara). Faz 6 dokümanları ✅ (P-2.19, 1 Oca). Faz 7 dokümanları ✅ (P-2.20, 1 Oca) |

### Kod prompt'ları

Bağımlılık ve gereksinim sütunları plandır, prompt yazılınca kesinleşir.

| ID | Ad | Faz | Ekranlar | Bağımlılık | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| [P03](P03_mobile-skeleton.md) | Mobil iskelet ve ortak widget'lar (`mobile-skeleton`) | 3 | Açılış (sadece ad), ortak widget'lar | yok | FR-MOB-01, 12, 13 · NFR-MOB-02…08, 10, 11 | Çalıştırıldı (30 Ara, [rapor](raporlar/P03_rapor.md)) |
| [P04](P04_authentication.md) | Kimlik doğrulama (`authentication`) | 3 | Açılış, 1 Login, 2 Register, 3 Dashboard (basit hâli), Menü | P03 | FR-AUTH-01…07, 11, 12, 15 · FR-MOB-01…09, 13 · NFR-MOB-01…04, 06, 09…11 | Çalıştırıldı (30 Ara, [rapor](raporlar/P04_rapor.md)) |
| [P05](P05_market.md) | Piyasa (`market`) | 4 | 4 Piyasalar, 5 Varlık detayı | P04 | FR-MKT-01…05 · FR-SIM-01 · FR-MOB-10, 14, 15 · NFR-MOB-01, 02, 11 · NFR-API-03, 07, 08 | Çalıştırıldı (31 Ara, [rapor](raporlar/P05_rapor.md)) |
| [P06](P06_trading.md) | Emir ve portföy (`trading`) | 4 | 6 Emir ver, 7 Emirlerim, 8 Portföy, 5'teki "Al" ve "Sat" | P05 | FR-TRD-01…15, 17, 18, 22, 23, 25, 26, 29 · FR-PRT-01…05, 07, 08 · FR-MKT-07 · FR-LGE-09, 16, 18, 21, 23, 25 (portföye etkisi) · FR-MOB-08, 10, 13, 14 · INV-01, 02, 03, 06, 07, 08 | Çalıştırıldı (31 Ara, [rapor](raporlar/P06_rapor.md)) |
| [P07](P07_league.md) | Ligler (`league`) | 5 | 9 Ligler, Koduyla katıl, 10 Lig oluştur/düzenle, 11 Lig detayı | P06 | FR-LGE-01…14, 16, 20…25 · FR-MOB-08, 09, 10, 13, 14 · INV-03…07 · NFR-MOB-01, 02, 06 | Çalıştırıldı (31 Ara, [rapor](raporlar/P07_rapor.md)) |
| [P08](P08_watchlist-alerts.md) | İzleme listesi ve alarm (`watchlist-alerts`) | 5 | 17 İzleme listesi, 18 Fiyat alarmları, Takip listesine ekle, Alarm kur | P05, P07 | FR-WCH-01…06, 08 · FR-ALR-01, 03…07, 09 · FR-MKT-04 · FR-MOB-08, 09, 13, 14 · INV-07 · NFR-MOB-01, 02, 06 | Çalıştırıldı (31 Ara, [rapor](raporlar/P08_rapor.md)) |
| [P09](P09_notification.md) | Bildirim (`notification`) | 5 | 12 Bildirimler, zil ve rozet | P06, P07, P08 | FR-NTF-01…06 · FR-ALR-03 · FR-MOB-07, 11, 14 · INV-07 · NFR-API-08 · NFR-MOB-01, 02, 06 | Çalıştırıldı (31 Ara, [rapor](raporlar/P09_rapor.md)) |
| [P09B](P09B_notification-delete.md) | Bildirim silme (`notification-delete`) | 5 | 12 Bildirimler | P09, web B21 | FR-NTF-04, 07, 08 · FR-MOB-14 · INV-07 · NFR-MOB-01, 02, 06 | Çalıştırıldı (31 Ara, [rapor](raporlar/P09B_rapor.md)) |
| [P10](P10_dashboard.md) | Ana sayfa, duyurular, profil ve ayarlar (`dashboard`) | 6 | 3 Dashboard, Duyurular, 13 Profil, Şifre değiştir, 19 Ayarlar | P07, P08, P09 | FR-ANN-01 · FR-AUTH-12…15 · FR-MOB-06, 07, 09, 10, 12, 13, 14, 16 · özetleriyle FR-LGE-10, 12, FR-PRT-02, 03, 08, FR-WCH-02, FR-MKT-01, FR-RPT-01 · INV-01, 03, 05 · NFR-MOB-01, 02, 06, 11 | Çalıştırıldı (1 Oca, [rapor](raporlar/P10_rapor.md)) |
| [P11](P11_user-management.md) | Kullanıcı yönetimi (`user-management`) | 6 | 14 Kullanıcılar, Kullanıcı detayı, Kullanıcı ekle | P04, P09B, P10 | FR-USR-01…08 · FR-MOB-06, 08, 09, 13, 14 · INV-08 · NFR-MOB-01, 02, 06 | Çalıştırıldı (1 Oca, [rapor](raporlar/P11_rapor.md)) |
| [P12](P12_role-management.md) | Rol yönetimi (`role-management`) | 6 | 15 Roller ve yetkiler | P04, P10 | FR-ROLE-01…06 · FR-MOB-05, 06, 08, 09, 13 · INV-08 · NFR-MOB-01, 02, 06 | Çalıştırıldı (1 Oca, [rapor](raporlar/P12_rapor.md)) |
| [P13](P13_market-management.md) | Piyasa ve varlık yönetimi (`market-management`) | 6 | 16 Piyasa yönetimi, Varlık ekle/düzenle, Duyuru yaz/düzenle | P05, P09B, P10 | FR-MKT-10…13 · FR-SIM-08…11 · FR-ANN-02…05 · FR-MOB-08, 09, 13, 14 · NFR-MOB-01, 02, 06 | Çalıştırıldı (1 Oca, [rapor](raporlar/P13_rapor.md)) |
| [P14](P14_reporting.md) | Raporlar (`reporting`) | 6 | 20 Raporlar | P05, P10 | FR-RPT-01, 04 · FR-MOB-08, 09, 13 · NFR-MOB-01, 02, 06, 11 | Çalıştırıldı (1 Oca, [rapor](raporlar/P14_rapor.md)) |
| [P15](P15_testing.md) | Test ve tutarlılık (`testing`) | 7 | `test/`, `docs/test-plan.md` | P03–P14 | FR-AUTH-11 · FR-MOB-09 · INV-01, 03, 05 · NFR-MOB-01, 08, 09, 10 | Çalıştırıldı (2 Oca, [rapor](raporlar/P15_rapor.md)) |
| [P16](P16_release.md) | Yayın ve teslim (`release`) | 7 | Release APK, simge, kök `README.md`, demo provası | P15 | FR-MOB-12, 13 · NFR-MOB-05, 07, 08 | Çalışıyor (v2, 2 Oca, [rapor](raporlar/P16_rapor.md)). [İNSAN] adım 11 demo provası kaldı |

### Birden çok prompt'a bölünen işler

Bir işin hangi parçasının hangi prompt'ta yapılacağı burada durur; prompt'ların "Bu prompt'ta yoktur" ve "Sonrakine kalır" satırları buna uyar. Bölünme plandır, ilgili prompt yazılınca kesinleşir.

| İş | İlk prompt | Sonraki prompt'lar |
|---|---|---|
| Route'lar ve menü | P03 router iskeleti · P04 `redirect`, yetki koruması, alt menü, Menü sayfası | Her ekran prompt'u kendi route'unu ve menü öğesini ekler. Ekranı henüz olmayan öğe menüde görünmez |
| Ana sayfa (3) | P04 basit hâli (ad ve çıkış) | P10 tam hâli (M31) · yönetim kısayolları P11–P14'ün menü öğesiyle kendiliğinden gelir · P13 "Yeni duyuru" · P14 "Raporlara git" |
| Girişten ana sayfaya geçiş (FR-MOB-16) | P04 geçişsiz açılış | P10, çubuğun oturacağı satır orada oluşur |
| `/users/me` yenileme (FR-MOB-06) | P04 403 sonrası ve öne gelince | P10 ad değişince · P12 kendi rolü kaydedilince |
| Ayarlar (19) | P03 `SettingsStorage` ve varsayılanlar | P05 yenileme aralığını okur · P10 ekranı |
| Geliştirici modu (FR-MOB-13) | P03 `PermissionGate` desteği · P04 route korumasında | P06 İzleyici'nin 403 denemesi, testle · P10 anahtarı (sadece debug) ve aynı denemenin emülatörde yapılması |
| Periyodik yenileme (FR-MOB-10) | P05 ortak kalıp, ekran 4 ve 5 | P06 emir formu ve portföy · P07 lig detayı (sadece süren ligde) · P09 okunmamış sayısı · P10 ana sayfa bölümleri (60 sn) · P13 yönetim listesi |
| Sayfalı liste (FR-MOB-14) | P05 ortak kalıp, ekran 4 | P06 emirler ve işlemler · P07 ligler · P08 alarmlar · P09 bildirimler · P09B satır silme (`removeItem`) · P10 duyurular · P11 kullanıcılar · P13 varlık ve duyuru yönetimi |
| Tablet düzeni (NFR-MOB-01) | P04 yan menü (600 dp) | P15 800×1280'de taşma denetimi. Yan yana düzen yapılmadı (M41) |
| Varlık detayı (5) butonları | P05 ekranın kendisi | P06 "Al" ve "Sat" · P08 "Takip listesine ekle" ve "Alarm kur" |
| Üst çubuk simgeleri | P04 üst çubuk | P08 alarm ve takip kısayolları · P09 zil ve rozet (FR-MOB-11) |
| Ondalık sayı alanı | P07 başlangıç bakiyesi | P08 hedef fiyat · P13 varlık fiyatı |
| Duyurular | P10 gösterim | P13 yönetim (ekran 16) |
| Rapor | P10 model, provider ve ana sayfadaki iki sayı | P14 ekran 20 ve grafikler |
| Arama kutusu | P05 Piyasalar'ın içinde | P11 ortak widget (`SearchField`) |
| `modules/user-management.md` | P04 kayıt ve giriş | P10 profil · P11 yönetim |
| `modules/market.md` | P05 piyasa ve varlık | P13 yönetim |

## 6. Koda ve teste atıf, kalite kapısı

- **Dart dosyası:** ilk satır `// P05 – Piyasalar ekranı`. Dosya birden çok prompt'tan geliyorsa hepsi yazılır (`// P05 – Piyasalar ekranı, P13 – yönetim bağlantısı`).
- **Test:** adında `FR-...` veya `FR-MOB-...` numarası olur: `test('FR-AUTH-04 8 karakterden kısa şifreyle kayıt formu gönderilmez', ...)`. `K` numarası test adına yazılmaz.

Bir prompt şu koşullarda "Doğrulandı" olur:

1. `flutter analyze` temiz, `flutter test` yeşil
2. İlgili ekranlar emülatörde canlı backend'le denendi (`docs/test-plan.md`)
3. Bütün `K` satırları raporda gerçek çıktıyla dolu
4. İndeks, `docs/10-traceability.md` ve `docs/PLAN.md` güncel

## 7. Genel sistem bağlamı (kod prompt'ları)

Her kod prompt'uyla birlikte verilir. Kısa bir özettir, çelişirse `AGENTS.md` geçerlidir.

```text
Sen deneyimli bir Flutter geliştiricisisin. Proje: "BorsaLig Mobil" (sanal bakiyeyle hisse alım-satımı ve yatırım ligleri), repo: borsalig-mobil. Backend ayrı bir repoda (borsalig-web, Spring Boot), uygulama onun canlı /api/v1 REST API'sini kullanır.
- Flutter 3.47, Dart 3, Material 3, Android. Paketler: flutter_riverpod 3, go_router, dio, flutter_secure_storage, fl_chart, shared_preferences, flutter_localizations (sadece Türkçe). Yeni paket ekleme.
- Klasörler: core (config, router, theme, constants, errors), models, services, repositories (+ impl), providers, screens/<modül>, widgets.
- Her repository için I ön ekli arayüz ve impl/ altında implementasyon. services/ somuttur. Bağımlılıklar arayüz tipinden, provider ile verilir.
- Kod üretimi yok: fromJson / toJson ve Notifier'lar elle yazılır. fromJson bilinmeyen alanları yok sayar.
- Cevap RootEntity, hata ApiError; çözümleme sadece ApiClient'ta. 401'de token silinir ve login'e gidilir (login ve register cevabındaki 401 hariç), 403'te mesaj gösterilir.
- Mock veya statik veri yok, bütün veri API'den gelir. Mobil iş kuralı hesaplamaz, backend'in değerini gösterir.
- Her veri ekranı AsyncValue.when ile LoadingView, ErrorView (Tekrar dene) ve EmptyState kullanır. Butonlar yetki koduna göre PermissionGate ile gösterilir.
- Periyodik yenileme sadece ekran açıkken çalışır, timer dispose'da iptal edilir. Async işlemden sonra context.mounted kontrol edilir.
- Token ve şifre loglanmaz; token sadece flutter_secure_storage'da tutulur.
- Kod İngilizce; arayüz metinleri ve dokümanlar Türkçe.
- Testler: test adında gereksinim numarası (FR-..., FR-MOB-...). Sahte repository overrideWithValue ile verilir.
- Yalnızca istenen dosyaları üret, mevcut davranışı bozma. Ürettiğin her Dart dosyasının ilk satırına hangi prompt'tan geldiğini yaz: // P<nn> – kısa açıklama
```
