---
tags: [borsalig, mobil, pdd, prompts]
---

# Prompt dokümanları (PDD) – borsalig-mobile

Flutter uygulamasını ve PDD dokümanlarını yapay zekâya yazdırırken kullanılan prompt'lar bu klasörde durur. Şablon web reposunun şablonuyla aynıdır (web K9, [borsalig-web/docs/prompts/README.md](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/docs/prompts/README.md)). O şablon da hocanın örneğinden (`C:\Projects\MobilGelistirme\flutter_pdd\flutter_pdd\prompts`) türetildi: aynı başlıklar, aynı `P-x.y` / `AC-x.y` numaraları, koddan prompt'a atıf. Mobil için eklenenler: ekran davranışı, yetki koduna göre görünürlük, backend'e atıf, `flutter analyze` / `flutter test` doğrulaması (karar M21).

**Kaynak sırası:** web `docs/requirements.md` + mobil `02-functional-requirements.md` (ne yapılacak) → `docs/modules/<modül>.md` (nasıl görünecek ve davranacak) → bu klasördeki prompt (nasıl yaptırılacak) → kod → test. Kod değişecekse önce ilgili doküman ve prompt güncellenir, sonra kod.

## Yöntem

1. **Gereksinim:** Modülün `FR-...`, `FR-MOB-...` ve `INV-...` numaraları 02'de hazırdır.
2. **Modül ve prompt dosyasını yaz:** Kod yazılmadan önce. Kullanıcı inceler ve onaylar. Doküman commit'i kod commit'inden önce gider, Git geçmişi bunun kanıtıdır.
3. **Üret:** `P-x.y` prompt'ları sırayla yapay zekâya verilir. Her prompt tek bir sorumluluğa odaklanır (model, repository, provider, ekran, test).
4. **Doğrula:** "Doğrulama" bölümündeki komutlar çalıştırılır, kabul kriterleri tek tek kontrol edilir, ekran emülatörde denenir.
5. **Kaydet:** "Kullanım kaydı"na satır eklenir: hangi prompt, ne zaman, hangi model, ne çıktı, elle ne düzeltildi, hangi commit.
6. **İzlenebilirlik:** `08-traceability.md`, Dart dosyalarının ilk satırındaki `// P-x.y` yorumu ve test adlarındaki `FR-...` numarası birlikte "gereksinim → prompt → kod → test" zincirini kurar.

## Dosya adı ve numaralar

- Dosya: `NN-modul-adi.md`. `NN` yapım sırasıdır (aşağıdaki tablo). Adlar `Mobil.txt` örneğindeki gibi İngilizcedir.
- Temel dokümanlar (`01-project-overview.md` … `08-traceability.md`) da bu klasördedir (M28). Prompt içermezler; numaraları `Mobil.txt` sırasıdır ve aynı numaralı prompt dosyasıyla ilgisi yoktur. Bir temel dokümanı yazan prompt `02-documentation.md`'dedir (P-2.3 → `04-database-design.md` gibi).
- Prompt: `P-6.2` (06 numaralı dosyanın 2. prompt'u). Kabul kriteri: `AC-6.2`.
- Commit'lenmiş bir dosyanın adı ve içindeki `P` / `AC` numaraları **değişmez**. Sonradan eklenen prompt sona eklenir, mantıken arada olsa bile. Kalkan prompt silinmez, başına "İptal:" yazılır.
- Numaralarda düz tire (`-`) kullanılır.
- Web reposunda da `P-7.3` gibi numaralar var. Karışmaması için başka repoya yapılan atıf her zaman repo adıyla başlar: `borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3)`.

## Şablon

| Başlık | İçerik |
|---|---|
| **Amaç** | Kümenin tek cümlelik hedefi |
| **Bağlam** | Önceki prompt kümelerinden ve mevcut koddan gelen bağımlılıklar |
| **Gereksinimler** | Bu kümenin karşıladığı `FR-...`, `FR-MOB-...`, `INV-...` numaraları |
| **Referans dokümanlar** | Prompt'la birlikte yapay zekâya verilen dosyalar ve bölümler |
| **Promptlar** | `P-x.y`, kopyala-yapıştır hazır `text` blokları |
| **Kabul kriterleri** | `AC-x.y`, ölçülebilir maddeler, her biri ilgili `FR` / `INV` ile |
| **Kapsam dışı** | Bilerek yapılmayanlar |
| **Çıktılar** | Üretilen veya değişen dosyalar ve testler |
| **Doğrulama** | Çalıştırılan komutlar ve sonucu |
| **Kullanım kaydı** | Prompt'ların ne zaman, hangi modelle kullanıldığı ve sonucu |

Boş şablon:

````markdown
# NN – Modül adı

**Amaç:** <tek cümle>

**Bağlam:** <önceki kümeler: P-3.x ortak widget'lar, P-4.x ApiClient …>

**Gereksinimler:** FR-XXX-01 … · FR-MOB-03 · INV-01

**Referans dokümanlar:** `AGENTS.md`, `docs/prompts/02-functional-requirements.md` (<bölüm>), `docs/modules/<modül>.md`, `docs/prompts/06-authentication-authorization.md`, `docs/prompts/07-api-specification.md` (<endpoint'ler>)

## Promptlar

### P-N.1 – <tek sorumluluk>
```text
<yapay zekâya aynen verilecek metin>
```

## Kabul kriterleri
- **AC-N.1** (FR-XXX-01) <ölçülebilir sonuç: ekranda ne görünür, hangi buton, hangi mesaj, hangi istek gider>

## Kapsam dışı
- <…>

## Çıktılar
<dosyalar ve testler>

## Doğrulama
| Komut | Sonuç |
|---|---|
| `flutter analyze` | |
| `flutter test` | |

## Kullanım kaydı
| Tarih | Prompt | Model / araç | Çıktı özeti | Elle yapılan düzeltmeler | Commit |
|---|---|---|---|---|---|
````

## Prompt yazma kuralları

Bir `P-x.y` şunları açıkça söyler (ilgisiz olanlar atlanır):

- **Nereye:** `lib/` altındaki dosya ve sınıf adı; repository için `I` ön ekli arayüz + `impl/` sınıfı (M1).
- **Sözleşme:** endpoint, HTTP metodu, modelin alanları (`fromJson` elle, M2), sayfa formatı, `ApiError` kodları.
- **Ekran davranışı:** `AsyncValue.when` ile yükleniyor / hata / boş durumları, butonlar, Türkçe mesajlar, responsive düzen (05).
- **Yetki:** ekranın ve her butonun yetki kodu (`PermissionGate`, M6), ek koşul (sahiplik, OWNER, emir durumu). Asıl kontrol backend'dedir.
- **İş kuralı sınırı:** mobil hesap yapmaz (B11), backend'in değerini gösterir. Sadece form validasyonu yapılır.
- **Test:** hangi `FR` / `FR-MOB`, hangi tür (model, widget, router), sahte repository ile (`overrideWithValue`).
- **Sınır:** "Yalnızca şu dosyaları üret veya değiştir." Mevcut davranışı bozmaz.
- **Backend etkisi 🔗:** Gereken alan veya endpoint API'de yoksa kod yazılmaz, `PLAN.md` "Backend istekleri"ne yazılır.

Kabul kriterleri ölçülebilir olur. "Doğru çalışır" yazılmaz, "İzleyici ile girişte 'Al' butonu görünmez" yazılır.

Bir görevin ana prompt'u tam metin olarak yazılır. Kullanıcının yazdığı veya yapıştırdığı metin aynen girer, ajanın özeti onun yerine geçmez. Sonradan verilen küçük düzeltme istekleri kullanım kaydında tek satırla geçer (M15).

## Genel sistem bağlamı (kod prompt'ları)

Faz 3'ten itibaren her kod prompt'unun başına eklenir. Kısa bir özettir, çelişirse `AGENTS.md` geçerlidir.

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
- Yalnızca istenen dosyaları üret, mevcut davranışı bozma. Ürettiğin her Dart dosyasının ilk satırına hangi prompt'tan geldiğini yaz: // P-x.y – kısa açıklama
```

Doküman prompt'larının (`02-documentation.md`) bağlamı kendi dosyasındadır.

## Koda ve teste atıf

- **Dart dosyası:** ilk satır `// P-5.2 – Piyasalar ekranı`. Dosya birden çok prompt'tan geliyorsa hepsi yazılır (`// P-6.1 – Emir ekranı, P-6.4 – iptal`).
- **Test:** adında `FR-...` veya `FR-MOB-...` numarası olur: `test('FR-AUTH-04 8 karakterden kısa şifreyle kayıt formu gönderilmez', ...)`. `AC` numarası test adına yazılmaz, `AC` ile `FR` arasındaki bağ prompt dosyasında durur.

## Kalite kapısı

Bir prompt kümesi şu koşullarda bitmiş sayılır:

1. `flutter analyze` temiz
2. `flutter test` yeşil
3. İlgili ekranlar emülatörde canlı backend'le denendi (`docs/test-plan.md`)
4. Bütün `AC` maddeleri kontrol edildi, "Doğrulama" tablosu dolu
5. Kullanım kaydı, `08-traceability.md` ve aşağıdaki tablo güncel

## Prompt kümeleri

| # | Prompt kümesi | Faz | Ekranlar / dokümanlar | Durum |
|---|---|---|---|---|
| [01](01-project-setup.md) | Proje kurulumu: plan, kurallar, Flutter iskeleti | 0, 3 | `PLAN.md`, `AGENTS.md`, `CLAUDE.md`; iskelet Faz 3'te | ✅ plan (17 Ara) · ⏳ iskelet |
| [02](02-documentation.md) | PDD temel dokümanları | 1, 2 | 01–08 | ⏳ |
| 03 | Ortak widget'lar (`ui-components`) | 3 | LoadingView, ErrorView, EmptyState, PermissionGate | ⏳ |
| 04 | Kimlik doğrulama (`authentication`) | 3 | 1 Login, 2 Register, 13 Profil | ⏳ |
| 05 | Piyasa (`market`) | 4, 6 | 4 Piyasalar, 5 Varlık detayı, 16 Piyasa ve varlık yönetimi | ⏳ |
| 06 | Emir ve portföy (`trading`) | 4 | 6 Emir ver, 7 Emirlerim, 8 Portföy | ⏳ |
| 07 | Ligler (`league`) | 5 | 9 Ligler, 10 Lig oluştur/düzenle, 11 Lig detayı | ⏳ |
| 08 | İzleme listesi ve alarm (`watchlist-alerts`) | 5 | 17 İzleme listesi, 18 Fiyat alarmları | ⏳ |
| 09 | Bildirim (`notification`) | 5 | 12 Bildirimler, rozet | ⏳ |
| 10 | Dashboard ve ayarlar (`dashboard`) | 6 | 3 Dashboard, 19 Ayarlar | ⏳ |
| 11 | Kullanıcı yönetimi (`user-management`) | 6 | 14 Kullanıcı yönetimi | ⏳ |
| 12 | Rol yönetimi (`role-management`) | 6 | 15 Rol ve yetki yönetimi | ⏳ |
| 13 | Raporlar (`reporting`) | 6 | 20 İstatistikler ve raporlar | ⏳ |
| 14 | Test (`testing`) | 7 | `test/`, `docs/test-plan.md` | ⏳ |

Liste büyürse yeni küme sona eklenir (`15-...`).
