# P15 – Test ve tutarlılık

| Alan | Değer |
|---|---|
| ID | P15 |
| Modül | bütün modüller |
| Bağımlılık | P03–P14 |
| Girdi dokümanları | docs/02-functional-requirements.md, docs/05-ui-ux-guidelines.md bölüm 9, 13, docs/06-authentication-authorization.md bölüm 6, docs/07-coding-standards.md, docs/10-traceability.md, docs/test-plan.md, docs/modules/*.md bölüm 10 |
| Hedef | Testi olmayan senaryo ve dokümanla kodun uyuşmadığı yer kalmaz, ikisi de komutla gösterilir |

## 1. Amaç ve kapsam

Yeni ekran veya özellik yoktur. 1 Oca'daki durum tespitinde çıkan eksikler kapatılır: eksik testler, `InstrumentRow` taşması, 10'daki hatalı satırlar, eskimiş doküman metinleri. Karşılanan gereksinimler: FR-AUTH-11 · FR-MOB-09 · INV-01, 03, 05 · NFR-MOB-01, 08, 09, 10.

**Bu prompt'ta yoktur:** 720 dp'de yan yana düzen (M41) · release APK, simge, kök README ve `08-deployment.md`'nin eskimiş notları (P16) · backend testi · yeni paket.

**Öncekinden gelir (P03–P14):** `pumpSession`, `pumpApp`, `smallPhone`, `normalPhone`, `landscapePhone`, `FakeAuthRepository`, `FakeBackend`, `test_users.dart` (`investor`, `viewer`, `marketManager`, `admin`), `layout_test.dart`'ın `_cases` listesi, `menuItems`, `shellTabs`, `MenuScreen`, `InstrumentRow`, `PriceText`, `apiClientProvider`.
**Sonrakine kalır:** P16 release APK'yı, README'yi ve demo provasını yapar.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/10-traceability.md`: tamamı. `docs/02`: satır adları ve bölüm 3.2'deki metinler.
2. `docs/05`: bölüm 9, 13. `docs/06`: bölüm 6 ("dört rolün görünümü" tablosu).
3. `docs/test-plan.md`: bölüm 1, 15.
4. `docs/prompts/raporlar/P13_rapor.md`: "Açık sorular" (`InstrumentRow`).

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. `lib/` altında sadece `lib/widgets/instrument_row.dart` değişir. Tam test yaklaşık 7 dakika sürebilir, aynı anda tek `flutter test` çalışır.

### 3.2 Tespitten gelen işler

Doküman ile kod uyuşmadığında kod doğrudur, doküman düzelir (kullanıcı kararı, 1 Oca).

| Bulgu | Karar | Adım |
|---|---|---|
| Eski ekran metinleri. 02: "Emir (TRD)" girişi, FR-TRD-02, 03, 04, FR-MOB-13, ekran 6, 16 (simülatör durumu) ve 19. 03: bölüm 1 ve ekran 6 satırı. 06: bölüm 7 "Ligden ayrıl" | Metin kaynak dosyadan aynen alınır: `order_result_screen.dart`, `order_screen.dart`, `holding_row.dart`, `market_event_tab.dart`, `settings_screen.dart`, `league_dialogs.dart` | 1 |
| 02 ekran 4: "Satırda hızlı Al … olabilir" | "Al" sadece detaydadır | 1 |
| 07 bölüm 3: `formatMoney` ve benzerleri | `Formatters.money`, `price`, `signedMoney`, `percent`, `percentChange`, `quantity`, `commissionRate`, `dateTime`, `shortDateTime`, `date` | 1 |
| AGENTS ve 03 bölüm 3'te `core/utils/` yok | Eklenir: biçimlendirme, form kontrolü, sayı ve sembol girişi | 1 |
| AGENTS ve 10 bölüm 3'te örnek test yolu `test/screens/order_screen_test.dart` | `test/screens/trading/order_screen_test.dart` | 1 |
| Tablet: 02 (FR-USR-02, FR-PRT-03, FR-RPT-01, NFR-MOB-01, ekran 4, 8, 9, 14, 20, "Açık noktalar" 5), 05 bölüm 9 ve 13, AGENTS "Ekran kuralları", beş modülde "Ertelendi (M40)" | 600 dp'de yan menü vardır ve kalır. 720 dp'deki düzenler "yapılmadı (M41)" diye yazılır, tarifleri silinmez | 2 |
| 10: NFR-MOB-09 satırı yok; 24 kısa ad 02'den farklı | Satır eklenir, adlar 02'den aynen | 3 |
| 10: FR-MOB-08 `reports_screen_test.dart`'ı, INV-08 üç yönetim testini gösteriyor; o dosyalarda o adla test yok | Dosya hücreden çıkar. Test adları değişmez | 3 |
| 10: FR-USR-07, NFR-MOB-03, 04, 11'de prompt hücresi dosyanın ilk satırındaki numarayı içermiyor | Eksik prompt ve adımı eklenir | 3 |
| 10: FR-LGE-20'de `LeagueController` | `LeagueControllerImpl` | 3 |
| 10: "iskelet" notu, bölüm 4'te NTF satırında P09B yok, bölüm 7'de 1, 3 ve 4. komut birleşik numaralı adları ve `testWidgets`'ı görmüyor, çalışması iki dakikayı geçiyor | Notlar güncellenir; üç komutun yerine K6 ve K7'nin betikleri konur | 3 |
| Dokuz web NFR'sinin (NFR-SEC-02, NFR-API-09, NFR-WEB-01, NFR-CI-02, 05, 06, 07, 09, 10) 10'da satırı yok | Bölüm 2'ye not: backend'i veya webi ilgilendirir, satırı web reposundadır | 3 |
| P14 raporunda commit boş | `2cbb3fc` | 3 |
| `InstrumentRow` uzun fiyatta taşıyor | Bölüm 3.3 | 5 |
| Dört rolün menüsü birlikte denenmiyor | Yeni test | 6 |
| FR-AUTH-11 adıyla test yok | Yeni test | 7 |
| INV-01, 03, 05 ana sayfada kendi adıyla denenmiyor | Yeni test | 8 |
| 05 bölüm 13'teki 800×1280 hiç denenmiyor | Yeni test | 9 |

**Yapılmayacaklar ve sebebi:** INV-07'nin mobil testi: mobil başkasının id'sini istemez, kontrol backend'dedir; üyenin satırının sayfa açmadığını FR-LGE-12 testi gösterir. P09B'nin açık noktası (Takip ettiklerim'de kaydırılan satırda dokunma rengi görünmez): işlevi etkilemez. P12'nin iki açık noktası: raporda gerekçesiyle kapatıldı. FR-ALR-08, FR-PRT-06 gibi "Mobilde karşılığı yok" satırları: testleri web reposundadır.

### 3.3 Kararlar

| Konu | Karar |
|---|---|
| `InstrumentRow` | Fiyat, sembol sütunundan kalan genişliği aşmaz: iç `Row` bir `LayoutBuilder`'a alınır, `PriceText` en fazla `maxWidth − sembolün üst sınırı − 20` genişliktedir ve `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight)` ile küçülür. Sembol genişlikleri (82, 140, 100) ve sığan satırın görünüşü değişmez. 1 Oca'da geçici kopyada 48 durumla denendi, hepsi sığdı |
| Menü testi | `pumpSession` ile uygulama açılır, alt menünün etiketleri ve Menü sayfasındaki bütün yazılar sırasıyla okunur, 06 bölüm 6'daki tabloyla **tam liste** olarak karşılaştırılır. "İçeriyor" denetimi yetmez, fazladan öğe de testi bozmalıdır |
| FR-AUTH-11 testi | `onUnauthorized` `1007` ve `1005` ile çağrılır: Login açılır, ilkinde "Hesabınız pasif", ikincide "Oturumun sona erdi, yeniden giriş yap" görünür, token silinmiştir |
| INV testleri | Sahte cevap bilerek tutarsız verilir (eksi nakit, toplamı tutmayan portföy, `rank` sırası karışık sıralama). Ana sayfa değerleri geldiği gibi yazar |
| 800×1280 | `pump_app.dart`'a `tablet` ölçüsü eklenir. `_cases`'teki her ekran bu ölçüde 1,0 ve 1,3 kat yazıyla açılır. Ayrı testtir, var olan testler değişmez |

### 3.4 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `AGENTS.md`, `docs/02`, `03`, `05`, `06`, `07`, `10`; `docs/modules/` `league`, `market`, `portfolio`, `reporting`, `user-management`; `docs/prompts/raporlar/P14_rapor.md` | değişir | Bölüm 3.2 |
| `lib/widgets/instrument_row.dart` | değişir | Bölüm 3.3. İlk satıra "P15 – uzun fiyat" eklenir |
| `test/widgets/market_widgets_test.dart` | değişir | Uzun fiyat testi |
| `test/screens/menu/menu_screen_test.dart` | yeni | Dört rolün menüsü |
| `test/core/router/app_router_test.dart` | değişir | FR-AUTH-11 |
| `test/screens/dashboard/dashboard_screen_test.dart` | değişir | INV-01, 03, 05 |
| `test/support/pump_app.dart`, `test/screens/layout_test.dart` | değişir | 800×1280 |

### 3.5 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| 360 dp, 1,3 kat yazı, 20 harfli sembol, 9.999.999.999,9999 fiyat; oklu ve oksuz, menülü ve menüsüz | Taşma yok, fiyat sağ kenarda tam görünür | Test, adım 5 |
| Aynı ölçüde `THYAO` 318,40 | Fiyatın boyu ve yeri değişmez | Test, adım 5 |
| Menüye ileride öğe eklenir | 06 güncellenmeden test geçmez | Test, adım 6 |
| Silinen hesap (`1005`) | Genel metin, backend mesajı değil | Test, adım 7 |
| Portföyde nakit −50,00 | "−50,00 ₺" yazar, sıfır yazmaz | Test, adım 8 |
| Yeni test bir hata bulur | Kod değiştirilmez, kullanıcıya söylenir | Adım 6–9 |

### 3.6 YAPMA listesi

1. Testi geçirmek için uygulamanın davranışını değiştirme. Hata çıkarsa dur ve sor.
2. Var olan testlerin adını, beklenen değerini veya ölçüsünü değiştirme.
3. Gereksinimin anlamını değiştirme: 02'de sadece ekran metni ve tablet notu düzelir.
4. Commit'lenmiş prompt'ların metnini ve geçmiş kayıtları düzeltme. Tek istisna P14 raporundaki commit.
5. `docs/09-api-specification.md`'ye dokunma.
6. Denenmeyen maddeye "geçti" yazma.

## 4. Adımlar

1. **[AJAN] Metin ve adlar**: bölüm 3.2'de "1" yazan satırlar.
   Kontrol: K8'in ilk komutu → boş
2. **[AJAN] Tablet kararı**: bölüm 3.2'de "2" yazan satır.
   Kontrol: K8'in ikinci ve üçüncü komutu → boş
3. **[AJAN] İzlenebilirlik**: bölüm 3.2'de "3" yazan satırlar. Betikler 10 bölüm 7'ye aynen konur.
   Kontrol: K6 → sadece INV-01, 03 ve 05'in `dashboard_screen_test.dart` satırları kalır (adım 8 kapatır); K7 → `fark yok`
4. **[İNSAN] Doküman commit'i**: Ajan değişiklikleri gösterir. Kullanıcı onaylar ve doküman commit'ini ister; kod ondan sonra başlar.
5. **[AJAN] `InstrumentRow`**: kod ve testi (`NFR-MOB-01`, bölüm 3.5'in ilk iki satırı).
   Kontrol: `flutter test test/widgets/market_widgets_test.dart` → hepsi geçer
6. **[AJAN] Dört rolün menüsü**: dört test (`FR-MOB-09`).
   Kontrol: `flutter test test/screens/menu` → hepsi geçer
7. **[AJAN] Geçersiz oturum**: iki test (`FR-AUTH-11`).
   Kontrol: `flutter test test/core/router/app_router_test.dart` → hepsi geçer
8. **[AJAN] Ana sayfada invariant'lar**: üç test (`INV-01`, `INV-03`, `INV-05`).
   Kontrol: `flutter test test/screens/dashboard` → hepsi geçer
9. **[AJAN] 800×1280**: ölçü ve her ekran için bir test. Adı `NFR-MOB-01 <ekran> tablet genişliğine sığar`.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
10. **[AJAN] Testlerin denenmesi**: yeni testlerin koruduğu satırlar projenin geçici kopyasında tek tek bozulur: menüden öğe silme, menüye fazladan öğe, `1007` mesajı, eksi nakdi sıfırlama, toplamı yeniden hesaplama, sıralamayı yeniden dizme, `FittedBox`'ı kaldırma. Kopya sonra silinir.
    Kontrol: her bozma en az bir testi düşürür
11. **[İNSAN] Telefon ölçüleri**, emülatörde veya telefonda, canlı backend'le (test planı bölüm 15).
    1. Piyasalar: cihazın yazı boyutunu en büyüğe al, listeyi kaydır, telefonu yan çevir. Yazılar kesilmez, fiyatlar sağda hizalıdır.
    2. Varlık detayı: aynı ayarla grafik, butonlar ve iki bağlantı görünür.
    3. Portföy: aynı ayarla özet ve pozisyonlar okunur.
12. **[AJAN] Doğrulama**: 10'a yeni testler işlenir, bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 5–9 | `flutter analyze` | `No issues found!` |
| K2 | 5–9 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda (P14 sonunda 1306) |
| K3 | 5–9 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 6 | `flutter test test/screens/menu/menu_screen_test.dart` | `+4: All tests passed!` |
| K5 | 5, 7, 8 | Aşağıda | Listedeki her numara için "var" |
| K6 | 3, 12 | Aşağıda | `fark yok (… satır, … test dosyası)` |
| K7 | 3, 12 | Aşağıda | `fark yok (22 yetki, 62 adres, 20 ekran, 33 ekran dosyası, 9 menü öğesi)` |
| K8 | 1, 2 | Aşağıda | Üçü de boş |
| K9 | 9 | Aşağıda | `81`, `+81: All tests passed!`, `+6: All tests passed!` |
| K10 | 5–9 | Aşağıda | Sadece `lib/widgets/instrument_row.dart` |
| K11 | 5–9 | P03'teki K11 komutu | Boş |
| K12 | 10 | Adım 10'un tablosu raporda | Yedi bozmanın yedisi yakalandı |
| K13 | 11 | [İNSAN] adım 11 | Üç madde görüldü |

```bash
# K5
while read n f; do grep -qE "'$n " "$f" && echo "$n var" || echo "$n YOK"; done <<'SON'
FR-MOB-09 test/screens/menu/menu_screen_test.dart
FR-AUTH-11 test/core/router/app_router_test.dart
INV-01 test/screens/dashboard/dashboard_screen_test.dart
INV-03 test/screens/dashboard/dashboard_screen_test.dart
INV-05 test/screens/dashboard/dashboard_screen_test.dart
SON
# K6: 10'un satırları, adları, test dosyaları ve prompt numaraları
python -I -X utf8 - <<'SON'
import re, glob
oku = lambda f: open(f, encoding="utf-8").read()
t, m = oku("docs/10-traceability.md"), oku("docs/02-functional-requirements.md")
no = r"(?:N?FR|INV)-(?:[A-Z]+-)?\d\d"
satir = lambda s: {x[1]: [c.strip() for c in x[0].split("|")[1:-1]] for x in re.findall(r"^(\| (" + no + r") .*\|)$", s, re.M)}
a, b = satir(t), satir(m)
adlar = {f.replace("\\", "/"): [n for ns in re.findall(r"['\"]((?:" + no + r" )+)", oku(f)) for n in ns.split()] for f in glob.glob("test/**/*_test.dart", recursive=True)}
fark = ["1 satır yok: " + n for n in b if n not in a and ("MOB" in n or n.startswith("FR"))]
for n, c in a.items():
    for f in re.findall(r"test/[\w/]+\.dart", c[2] if n.startswith("INV") else c[6]):
        if n not in adlar.get(f, []): fark.append(f"2 testte yok: {n} {f}")
    if "" in c: fark.append("3 boş hücre: " + n)
    if n in b and not n.startswith("INV") and c[0] != n + " " + b[n][1]: fark.append("4 ad farklı: " + n)
    if not n.startswith("INV"):
        for f in re.findall(r"(?:lib|test)/[\w/]+\.dart", c[4] + c[6]):
            ilk = oku(f).split("\nimport")[0]
            if not set(re.findall(r"P\d\d[A-Z]?", ilk)) & set(re.findall(r"P\d\d[A-Z]?", c[2])): fark.append(f"6 prompt farklı: {n} {f}")
fark += ["5 satırı olmayan test: " + n for n in sorted({x for v in adlar.values() for x in v} - set(a))]
print("\n".join(fark) or f"fark yok ({len(a)} satır, {len(adlar)} test dosyası)")
SON
# K7: yetki kodları, adresler, ekranlar ve menü dokümanla aynı
python -I -X utf8 - <<'SON'
import re, glob
oku = lambda f: open(f, encoding="utf-8").read()
d6, d9, d10 = (oku("docs/" + f) for f in ("06-authentication-authorization.md", "09-api-specification.md", "10-traceability.md"))
arasi = lambda s, a, b: s[s.index(a):s.index(b)]
fark = []
# yetki kodları: 06'daki kod × rol tablosu = Permissions
kod = set(re.findall(r"= '([A-Z_]+)'", oku("lib/core/constants/permissions.dart")))
fark += ["yetki " + x for x in kod ^ set(re.findall(r"^\| `([A-Z_]+)` \|(?:[^|\n]*\|){5}$", d6, re.M))]
# adresler: 09 bölüm 5 = repository'lerin istekleri, bölüm 7'de "mobil kullanmaz" yazanlar hariç
sade = lambda p: re.sub(r"\{\w+\}|\$\{[^}]+\}|\$\w+", "{}", p)
src = "".join(oku(f) for f in glob.glob("lib/repositories/impl/*.dart"))
kodda = {m.upper() + " " + sade(p) for m, p in re.findall(r"_api\s*\.\s*(get|post|put|delete)\w*(?:<[^>]*>)?\(\s*'([^'?]+)", src)}
kodda |= {"POST " + p for p in re.findall(r"_authenticate\('([^']+)'", src)}
uc = lambda s: {m + " " + sade(p) for m, p in re.findall(r"^\| `(GET|POST|PUT|DELETE) (/[^`?]+)", s, re.M)}
b5, b7 = uc(arasi(d9, "## 5.", "## 6.")), uc(arasi(d9, "## 7.", "## 8."))
fark += ["adres 09'da yok: " + x for x in kodda - b5] + ["adres kodda yok: " + x for x in b5 - b7 - kodda]
# ekranlar: 06 bölüm 6'da 20 satır, her ekran dosyası 10'da
b6 = arasi(d6, "## 6.", "## 7.")
ekran = len(re.findall(r"^\| \d+ \| [^|\n]+\|[^|\n]+\|[^|\n]+\| [3-6]", b6, re.M))
dosya = [f.replace("\\", "/") for f in glob.glob("lib/screens/**/*_screen.dart", recursive=True)]
fark += ["10'da yok: " + f for f in dosya if f not in d10]
# menü öğeleri ve sırası
menu = [x.split(" (")[0] for x in re.findall(r"^\| (?:İşlemler|Yönetim|Hesap) \| ([^|]+?) \|", b6, re.M)]
if menu != re.findall(r"label: '([^']+)'", oku("lib/screens/menu/menu_items.dart")): fark.append("menü farklı")
print("\n".join(sorted(fark)) or f"fark yok ({len(kod)} yetki, {len(kodda)} adres, {ekran} ekran, {len(dosya)} ekran dosyası, {len(menu)} menü öğesi)")
SON
# K8
grep -rnE "Ortalama maliyet\"|Komisyon: binde 2|Emir gerçekleşti: 10|≈ adet|Geliştirici modu: gizli|Sıralamadan çıkarsın, tekrar|\"çalışıyor, 5 sn|hızlı Al|formatMoney|test/screens/order_screen_test" AGENTS.md docs/0*.md docs/10-traceability.md
grep -rnE "Ertelendi \(M40\)|ertelendi, M40" docs/modules; grep -nE "\*\*Tablet:\*\*|[Tt]ablette" docs/02-functional-requirements.md | grep -vE "M41|600 dp"
grep -L "M41" docs/02-functional-requirements.md docs/05-ui-ux-guidelines.md AGENTS.md
# K9
grep -cE "^  .*: _Case\($" test/screens/layout_test.dart
flutter test test/screens/layout_test.dart --name "tablet genişliğine sığar" | tail -1
flutter test test/screens/layout_test.dart --name "NFR-MOB-01 (Piyasalar|Varlık detayı|Portföy) " | tail -1
# K10 (kod commit'lenmeden önce)
git status --short -- lib | cut -c4-
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P15_rapor.md`. Ek olarak:

- Adım 10'un tablosu: bozulan satır, düşen test.
- Adım 11'in her maddesi için görülen sonuç; aynı sonuç `docs/test-plan.md` bölüm 15'e ve özetteki sayılara işlenir.
- İlk kez geçen kavramlar ikişer cümleyle: `LayoutBuilder` ile kalan genişliği okuma, testin testi (mutasyon).
- `docs/10`'da FR-AUTH-11, FR-MOB-09, NFR-MOB-01, 09 ve INV-01, 03, 05 satırlarına P15 ve yeni testler.
- `docs/PLAN.md` Faz 7'de P15, telefon ölçüleri, 10 ve tutarlılık kutuları; README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. K6 ve K7'nin betikleri, `InstrumentRow` düzeltmesi ve 800×1280 ölçüsü yazılmadan önce denendi: K7 bugün `fark yok` veriyor, K6 bölüm 3.2'deki farkları buluyor, 81 ekranın hepsi 800×1280'e sığıyor.
