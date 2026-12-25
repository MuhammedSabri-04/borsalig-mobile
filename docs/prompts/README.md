---
tags: [borsalig, mobil, pdd, prompts]
---

# Prompt dokümanları – yazım standardı ve indeks

Bu klasör, yapay zekâ ajanına (Claude Code) verilen prompt'ları içerir. Amaç iki şeydir: hangi aşamada hangi komutun verildiğini kayıt altına almak ve aynı dokümanlarla benzer çıktıyı yeniden elde edebilmek.

Kod prompt'larının biçimi 25 Ara'da değişti (karar M36). Yapı, [Yakıt Pusulası](https://github.com/Baki187/Yakit-Pusulasi/tree/main/docs/prompts) projesinin prompt standardından uyarlandı. `01-project-setup.md` ve `02-documentation.md` daha önceki biçimde (web K9) yazıldı ve öyle kalır.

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

**Bu prompt'ta yoktur:** <bilerek yapılmayanlar>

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

### 3.3 YAPMA listesi
1. <…>

## 4. Adımlar
1. **[AJAN] <iş>**: <dosya, sınıf, endpoint, yetki kodu adlarıyla>
2. **[AJAN] Testler**: <hangi FR, hangi test dosyası>
3. **[İNSAN] Emülatör denemesi**: <numaralı senaryo>
4. **[AJAN] Doğrulama**: Bölüm 5'teki komutları çalıştır, gerçek çıktıyı rapora işle.

## 5. Kabul kriterleri
| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–2 | `flutter analyze` | `No issues found!` |
| K2 | 2 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |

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

1. Prompt'ta yazmayan dosya, paket veya özellik ekleme.
2. Sürümleri projedeki gibi kullan, kendi seçtiğin sürüme geçme.
3. Belirsiz bir nokta varsa tahmin etme, kullanıcıya sor. Cevap gelmediyse en dar yorumu uygula ve raporda "açık soru" olarak yaz.
4. Gerçek şifre, anahtar veya token'ı koda, loga ya da rapora yazma.
5. Commit atma, değişiklikleri çalışma dizininde bırak. Commit kullanıcı isteyince yapılır.
6. Kabul kriterlerindeki komutları gerçekten çalıştır. Çalıştırmadığını "çalıştırılmadı" diye yaz.
7. Prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma, kriteri çalıştırıp doğrula, yalnızca farkı düzelt.
8. Çalışırken prompt'u ve girdi dokümanlarını değiştirme. Hata veya çelişki bulursan söyle; önce doküman güncellenir, sonra kod. İş bitince güncellenen kayıtlar: bitiş raporu, bu indeks, `docs/10-traceability.md`, `docs/PLAN.md` kutusu.
9. Gereken alan veya endpoint API'de yoksa kod yazma, `docs/PLAN.md` "Backend istekleri"ne ekle ve kullanıcıya söyle. 🔗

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
| [02-documentation.md](02-documentation.md) | Temel dokümanlar 01–10 (P-2.x) | 01, 02, 03, 04, 06 ve 10 iskeleti ✅ · 05, 07, 08, 09 ⏳ Faz 2 |

### Kod prompt'ları

Bağımlılık ve gereksinim sütunları plandır, prompt yazılınca kesinleşir.

| ID | Ad | Faz | Ekranlar | Bağımlılık | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| P03 | Mobil iskelet ve ortak widget'lar (`mobile-skeleton`) | 3 | LoadingView, ErrorView, EmptyState, PermissionGate | yok | FR-MOB, NFR-MOB | Planlandı |
| P04 | Kimlik doğrulama (`authentication`) | 3 | Açılış, 1 Login, 2 Register, 3 Dashboard (basit hâli) | P03 | AUTH, FR-MOB | Planlandı |
| P05 | Piyasa (`market`) | 4 | 4 Piyasalar, 5 Varlık detayı | P04 | MKT, SIM | Planlandı |
| P06 | Emir ve portföy (`trading`) | 4 | 6 Emir ver, 7 Emirlerim, 8 Portföy | P05 | TRD, PRT | Planlandı |
| P07 | Ligler (`league`) | 5 | 9 Ligler, 10 Lig oluştur/düzenle, 11 Lig detayı | P06 | LGE | Planlandı |
| P08 | İzleme listesi ve alarm (`watchlist-alerts`) | 5 | 17 İzleme listesi, 18 Fiyat alarmları | P05 | WCH, ALR | Planlandı |
| P09 | Bildirim (`notification`) | 5 | 12 Bildirimler, rozet | P06, P07, P08 | NTF | Planlandı |
| P10 | Dashboard, profil ve ayarlar (`dashboard`) | 6 | 3 Dashboard, 13 Profil, 19 Ayarlar | P07, P08 | ANN, AUTH, FR-MOB | Planlandı |
| P11 | Kullanıcı yönetimi (`user-management`) | 6 | 14 Kullanıcı yönetimi | P04 | USR | Planlandı |
| P12 | Rol yönetimi (`role-management`) | 6 | 15 Rol ve yetki yönetimi | P04 | ROLE | Planlandı |
| P13 | Piyasa ve varlık yönetimi (`market-management`) | 6 | 16 Piyasa ve varlık yönetimi | P05 | MKT, SIM, ANN | Planlandı |
| P14 | Raporlar (`reporting`) | 6 | 20 İstatistikler ve raporlar | P04 | RPT | Planlandı |
| P15 | Test (`testing`) | 7 | `test/`, `docs/test-plan.md` | P03–P14 | INV, NFR-MOB | Planlandı |
| P16 | Yayın (`release`) | 7 | Release APK, kök `README.md` | P15 | NFR-MOB | Planlandı |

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
- Flutter 3.47, Dart 3, Material 3, Android. Paketler: flutter_riverpod 3, go_router, dio, flutter_secure_storage, fl_chart, shared_preferences. Yeni paket ekleme.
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
