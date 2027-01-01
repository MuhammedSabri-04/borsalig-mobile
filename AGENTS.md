# AGENTS.md – borsalig-mobile

Bu repoda çalışan her yapay zekâ ajanı için kurallar. Claude Code'a özel ekler `CLAUDE.md`'de.

## Proje

**BorsaLig Mobil:** Sanal bakiyeyle hisse alım-satımı, portföy takibi ve arkadaşlar arası yatırım ligleri. Bu repo Flutter uygulamasını ve PDD (Prompt Driven Development) dokümantasyonunu içerir (Mobil dersi). Backend ayrı bir repoda: `borsalig-web` (Spring Boot, YDG dersi, yerelde `c:\borsalig-web`). Uygulama o backend'in canlı REST API'sini kullanır.

Değerlendirmenin merkezi **PDD**'dir. Çalışan uygulama tek başına yetmez. Gereksinimden prompt'a, prompt'tan koda ve teste giden yolun dokümanlarda izlenebilmesi gerekir.

## Belgeler

| Dosya | İçerik |
|---|---|
| `docs/PLAN.md` | Fazlar, görevler, kararlar (M1…), Backend istekleri (B1…). **Sıradaki iş buradan seçilir.** |
| `Mobil.txt` | Hocanın ödev metni. Şartların asıl kaynağı. |
| `docs/01…10-*.md` | PDD temel dokümanları: genel bakış, gereksinimler, mimari, veritabanı, UI/UX, auth, kodlama standartları, yayın, API, izlenebilirlik (M35) |
| `docs/modules/*.md` | Modül dokümanları (11 başlık) |
| `docs/prompts/README.md` | Prompt yazım standardı ve şablonlar (M36), Flutter genel sistem bağlamı, prompt indeksi |
| `docs/prompts/P<nn>_*.md` | Kod prompt'ları (P03 ve sonrası): adımlar ve `K` kabul kriterleri |
| `docs/prompts/raporlar/P<nn>_rapor.md` | Kod prompt'larının bitiş raporları |
| `docs/prompts/01-project-setup.md`, `02-documentation.md` | Plan ve doküman prompt'ları (`P-x.y`, `AC-x.y`) ve kullanım kayıtları |
| `docs/test-plan.md` | Elle yapılan test senaryoları ve sonuçları |
| Web: `BorsaLig.md` | Projenin bütün ilk kararları ([link](https://github.com/MuhammedSabri-04/borsalig-web/blob/main/BorsaLig.md)). Uzun bir dosya, sadece ilgili bölümü oku. |
| Web: `docs/requirements.md` | Numaralı gereksinimler ve invariant'lar. Mobil 02 aynı numaraları kullanır. |
| Web: `docs/PLAN.md` | Web planı ve web kararları (K1…) |

**Öncelik:** Mobil konularda `docs/PLAN.md` kararları geçerlidir, sonra web `PLAN.md`, en son `BorsaLig.md`. Bir kararı değiştirmen gerekiyorsa önce kullanıcıya sor.

## Teknoloji

Flutter 3.47 (stable) · Dart 3 · Riverpod 3 (`flutter_riverpod`) · go_router · dio · flutter_secure_storage · fl_chart · shared_preferences · flutter_lints · Hedef: Android

Fiyatlar ekran açıkken 3–5 saniyede bir periyodik istekle yenilenir. WebSocket ve push bildirim yok.

## Klasör yapısı ve adlandırma

Katmana göre, hocanın örneğindeki gibi (karar M3):

```
lib/
├── main.dart              ProviderScope + uygulama
├── app.dart               MaterialApp.router, tema
├── core/
│   ├── config/            AppConfig (API_BASE_URL, --dart-define)
│   ├── router/            go_router, yönlendirme ve yetki koruması
│   ├── theme/             renkler, tipografi
│   ├── constants/         yetki kodları (Permissions.orderCreate = 'ORDER_CREATE')
│   ├── errors/            ApiException
│   └── utils/             biçimlendirme, form kontrolü, sayı ve sembol girişi
├── models/                Order, Instrument … (fromJson / toJson elle)
├── services/              ApiClient (dio + interceptor), TokenStorage, SettingsStorage  (somut)
├── repositories/          IOrderRepository …                                           (arayüz)
│   └── impl/              OrderRepositoryImpl …
├── providers/             Riverpod provider ve Notifier'lar
├── screens/<modül>/       login_screen.dart, markets_screen.dart …
└── widgets/               LoadingView, ErrorView, EmptyState, PermissionGate …
test/                      lib/ ile aynı yapı
```

- **Kullanıcının stili (M1):** Her repository için `I` ön ekli bir arayüz ve `impl/` altında implementasyonu. `services/` içindeki sınıflar somuttur. (Dart'ın resmi stili `I` ön eki önermez. Backend ile tutarlılık için bilerek böyle.)
- Bağımlılıklar arayüz tipinden alınır, provider ile verilir. Testte sahte repository `overrideWithValue` ile verilir, mock kütüphanesi gerekmez.
- **Kod üretimi yok (M2):** freezed, json_serializable, riverpod_generator, build_runner kullanılmaz.
- Dosya adları `snake_case`, sınıflar `PascalCase`, ekranlar `XxxScreen`, provider'lar `xxxProvider`. Modeller sade adlı (`Order`, `DtoOrder` değil).
- Kod İngilizce, arayüz metinleri Türkçe. Çoklu dil desteği yok.

Örnek:

```dart
// repositories/order_repository.dart
abstract interface class IOrderRepository {
  Future<Order> createOrder(OrderRequest request);
  Future<PageResult<Order>> getOrders({required int portfolioId, int page = 0});
}

// repositories/impl/order_repository_impl.dart
class OrderRepositoryImpl implements IOrderRepository {
  OrderRepositoryImpl(this._api);
  final ApiClient _api;

  @override
  Future<Order> createOrder(OrderRequest request) async {
    final payload = await _api.post('/orders', data: request.toJson());
    return Order.fromJson(payload);
  }
  // ...
}

// providers/order_providers.dart
final orderRepositoryProvider = Provider<IOrderRepository>(
  (ref) => OrderRepositoryImpl(ref.watch(apiClientProvider)),
);
```

## Ekran kuralları

- Her veri ekranı `AsyncValue.when(loading:, error:, data:)` kullanır: `LoadingView`, `ErrorView` ("Tekrar dene" butonlu), boş listede `EmptyState`.
- Responsive: `LayoutBuilder` / `MediaQuery`. 600 dp ve üstünde alt menü yerine yan menü gelir. Tablette liste + detay yan yana düzeni yapılmadı (M41). Kurallar `05-ui-ux-guidelines.md`'de.
- Menü ve butonlar **yetki koduna** göre gösterilir (`PermissionGate`, M6), rol adına göre değil. Bu sadece görünüş içindir, asıl kontrol backend'dedir.
- Periyodik yenileme sadece ekran açıkken çalışır. Timer, `ref.onDispose` veya `dispose` içinde iptal edilir.
- Async işlemden sonra `BuildContext` kullanmadan önce `context.mounted` kontrol edilir.

## Komutlar (PowerShell)

```powershell
flutter pub get
flutter analyze
flutter test
flutter emulators                      # emülatörleri listele
flutter emulators --launch <id>
flutter run --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1   # yerel backend, Android emülatör
flutter build apk --release --dart-define=API_BASE_URL=https://borsalig.onrender.com/api/v1
```

## PDD kuralları

1. **Önce doküman, sonra kod.** Bir modülün kodu yazılmadan önce `modules/<modül>.md` ve `prompts/P<nn>_<modül>.md` hazır ve commit'li olur. Doküman commit'leri kod commit'lerinden önce ve ayrı yapılır. Git geçmişi kanıttır.
2. **Modül dokümanı şablonu** (11 başlık, Mobil.txt):
   ```
   # <Modül Adı>
   1. Amaç ve kapsam
   2. Veri modelleri
   3. Tablolar
   4. Ekranlar: tasarım ve davranış
   5. Kullanıcı işlemleri ve iş kuralları
   6. API / backend iletişimi
   7. Authentication ve authorization gereksinimleri
   8. Hata yönetimi ve validasyon kuralları
   9. Diğer modüllerle ilişkiler
   10. Beklenen test senaryoları
   11. Kodlama standartları ve mimari kurallar
   ```
3. **Prompt dokümanı şablonu (M36, M37):** Her kod prompt'u ayrı dosyadır: `P<nn>_<ad>.md`. Kurallar, boş şablon, rapor şablonu ve indeks `docs/prompts/README.md`'de.
   - Başlıklar: özet tablo; 1. Amaç ve kapsam, 2. Girdi dokümanları, 3. Kısıtlar (sonda YAPMA listesi), 4. Adımlar (**[AJAN]** / **[İNSAN]**), 5. Kabul kriterleri (`K1…`, komut ve beklenen çıktı), 6. Bitiş raporu; Sürüm notları.
   - Bu bölümlerin içinde her kod prompt'unda bulunur (M37): önceki ve sonraki prompt'la bağlantı, dosya tablosu, uç durumlar, her [AJAN] adımının sonunda kısa kontrol, README 3.5'teki ortak denetim. Birden çok prompt'a bölünen işlerin tablosu README bölüm 5'tedir.
   - Bitiş raporu: `docs/prompts/raporlar/P<nn>_rapor.md`. Model, komutların gerçek çıktısı, sapmalar, elle yapılan düzeltmeler ve commit orada durur.
   - Dosya adı ve numarası commit'lendikten sonra değişmez, numara yeniden kullanılmaz. Prompt düzeltilirse aynı dosyada "Sürüm notları"na `v2` yazılır.
   - `01-project-setup.md` ve `02-documentation.md` eski biçimde (web K9: `P-x.y`, `AC-x.y`, kullanım kaydı) kalır. Doküman prompt'ları `02-documentation.md`'ye eklenmeye devam eder.
   - Görevin **ana prompt'u tam metniyle** yazılır (kullanıcının yazdığı veya yapıştırdığı metin aynen; ajanın kendi özeti prompt metni yerine geçmez). Düzeltme prompt'ları bitiş raporunda (01 ve 02'de kullanım kaydında) tek satır olur (M15). Doküman prompt'ları önceden yazılır ve onaylanır (M22).
   - Her Dart dosyasının ilk satırında hangi prompt'tan geldiği yazılır: `// P05 – Piyasalar ekranı`.
   - Görev bitince ajan kaydı ekler, kullanıcı kontrol eder. Commit sütunu commit'ten sonra doldurulur.
   - Prompt dosyaları: `P03_mobile-skeleton` … `P16_release`, sırası ve durumu README'deki indekste.
4. **Gereksinim numaraları:** Ortak gereksinimler web `requirements.md` numaralarıyla (`FR-AUTH-01`, `FR-TRD-01` …). Mobile özel olanlar `FR-MOB-xx` / `NFR-MOB-xx` (M13). Test adı gereksinim numarasını içerir (`K` numarası değil): `test('FR-AUTH-04 8 karakterden kısa şifreyle kayıt formu gönderilmez', ...)`.
5. **İzlenebilirlik:** Her modül bitince `docs/10-traceability.md`'ye satır eklenir. Web reposundaki prompt, kod ve testler repo adıyla yazılır:
   ```
   | Gereksinim | Modül | Prompt | Kod | Test |
   | FR-TRD-01 Yetersiz bakiyeyle alım reddedilir | modules/trading.md | prompts/P06_trading.md (adım 4), borsalig-web: docs/prompts/07-emir-ve-portfoy.md (P-7.3) | borsalig-web: OrderServiceImpl#buy · mobil: screens/trading/order_screen.dart | borsalig-web: OrderServiceTest · mobil: test/screens/trading/order_screen_test.dart |
   ```
6. **Tutarlılık:** Kod dokümandan saparsa kullanıcıya söylenir, önce doküman güncellenir. Mimariyi etkileyen her değişiklik `03-technical-architecture.md`'ye işlenir.
7. **Üretilen kod incelenir:** Ajan değişikliği ve kritik satırları açıklar, `flutter analyze` ve `flutter test` çalıştırır, sonucu olduğu gibi söyler. Kullanıcının elle düzelttikleri bitiş raporuna yazılır.
8. **Backend prompt'ları** web reposunda `docs/prompts/` altında web K9 şablonuyla tutulur (M14). Mobil dosyalar onlara `borsalig-web: docs/prompts/NN-ad.md (P-x.y)` biçiminde atıf yapar.

## Backend ile bağlantı 🔗

- İstekler canlı HTTPS adresine `Authorization: Bearer <token>` ile gider. Adres koda yazılmaz, `--dart-define=API_BASE_URL` ile verilir.
- `/api/v1` sözleşmesi: mevcut alanlar değişmez, sadece yeni alan eklenir. `fromJson` bilinmeyen alanları yok sayar.
- Cevap `RootEntity`, hata `ApiError` formatındadır (401/403 dahil). Çözümleme tek yerde, `ApiClient` içinde yapılır.
- **401:** token silinir, login ekranına gidilir. İstisna: login ve register cevabındaki 401 form hatasıdır, oturum kapatmaz. **403:** `ApiError` mesajı gösterilir, oturum kapanmaz, `/users/me` yenilenir. **Ağ hatası / zaman aşımı:** token silinmez, "Tekrar dene" gösterilir (M27).
- İş kuralları (bakiye, komisyon, ortalama maliyet, sıralama) mobilde hesaplanmaz. Backend'in sonucu gösterilir. Mobil sadece form validasyonu yapar (UX için, backend yine kontrol eder).
- Mobilin yeni bir endpoint'e veya alana ihtiyacı olursa backend buradan değiştirilmez. `docs/PLAN.md` "Backend istekleri" listesine yazılır ve kullanıcıya söylenir. O iş web repoda yapılır.
- İki repoda da kod dondurma yoktur (1 Oca 2027, kullanıcı kararı; web K7). Backend demo haftasında da yayınlanabilir, yukarıdaki sözleşme kuralı geçerli kalır.

## Kesin kurallar

1. Mock veya statik veri yok, uygulama tüm veriyi canlı API'den alır. (Testlerde sahte repository serbest.)
2. Token sadece `flutter_secure_storage`'da tutulur. Şifre cihazda saklanmaz. Token ve şifre loglanmaz.
3. `c:\borsalig-web` altındaki dosyalar değiştirilmez, sadece okunur.
4. Commit ve push sadece kullanıcı isteyince. Önce dokümanlar, sonra kod.
5. Kapsam dışı: WebSocket, push bildirim (FCM), iOS, Flutter web, kod üretimi (M2), gerçek piyasa verisi, limit emir.
6. Yeni paket eklemeden önce kullanıcıya sorulur.

## Bilinen tuzaklar

- **Android emülatörde `localhost` emülatörün kendisidir.** Bilgisayardaki backend'e `10.0.2.2` ile gidilir.
- Android, düz HTTP'yi (cleartext) varsayılan olarak engeller. Yerel `http://` denemesi için izin sadece `android/app/src/debug/AndroidManifest.xml`'e verilir. Canlı adres HTTPS'tir.
- Flutter şablonu `INTERNET` iznini sadece debug ve profile manifest'ine koyar. `android/app/src/main/AndroidManifest.xml`'e eklenmezse debug çalışır ama release APK ağa çıkamaz (P03).
- **Riverpod 3** hata veren provider'ı varsayılan olarak otomatik yeniden dener. Bu, Error ekranının geç görünmesine ve sunucuya gereksiz istek gitmesine yol açabilir. Yeniden deneme `ProviderScope`'ta bilinçli olarak ayarlanır.
- **`ref.onDispose` periyodik yenilemeyi durdurmaya yetmez.** Alt menüde sekme değişince ekran bellekte kalır, Timer istek atmaya devam eder. `ref.onCancel` ve `ref.onResume` da kullanılır (07 bölüm 5.8).
- **Bu bilgisayarda kullanıcı klasörünün adında "İ" var.** `PUB_CACHE` kısa yola (`HUAWE~1`) ayarlı değilse `flutter test` "PathNotFoundException … objective_c" ile başlamadan durur (08 bölüm 6).
- Paket sürümleri yeni (Riverpod 3, go_router 18, flutter_secure_storage 11). Eski örneklerden kopyalama. Emin değilsen `$env:LOCALAPPDATA\Pub\Cache\hosted\pub.dev\` altındaki paket kaynağına bak, tahmin etme.
- Ücretsiz sunucu (Render) 15 dk istek gelmezse uyur, açılışı yaklaşık 2 dk sürer (M20). dio zaman aşımı buna göre ayarlanır, ilk açılışta anlamlı bir yükleme mesajı gösterilir.
- Backend para alanları `BigDecimal` (para 2 hane, fiyat 4 hane, NFR-API-07). Mobilde sadece gösterim için `double`'a çevrilir, hesap yapılmaz.
- Backend zamanları İstanbul saatiyle ve ofsetsiz gelir (`2026-12-21T10:00:00`, NFR-API-08). `DateTime.parse` bunları cihazın yerel saati sayar; emülatör çoğu zaman UTC'dedir. Zaman dönüştürülmeden gösterilir, cihaz saatiyle karşılaştırılmaz ("5 dk önce" yok, `expiresAt` kontrolü yok), M27. Gönderilen zaman da ofsetsizdir: UTC `DateTime`'ın `toIso8601String()` çıktısı `Z` ile biter ve 400 alır (FR-LGE-02).

## Çalışma şekli

- Kullanıcı Java ve Spring Boot biliyor, Flutter ve Dart'ı bu dönem öğreniyor. Kodun çoğunu yapay zekâ yazar. Kullanıcı yönetir, çalıştırır ve kodu anlar (demoda soru gelebilir). Flutter'a özgü kavramlar (widget ağacı, Riverpod provider'ları, async, router) ilk geçtikleri yerde kısaca açıklanır.
- `#birlikte` işaretli görevlerde önce kısa plan ve kullanıcının onayı, sonra küçük adımlar. Kritik satırlar açıklanır, kullanıcı emülatörde çalıştırıp doğrular.
- Bir faz bitmeden sonrakine geçilmez. Web projesine sadece `PLAN.md`'deki 🔗 G1 ve G2 noktalarında geçilir.
- Sade kod: gereksiz soyutlama ve istenmemiş özellik yok.
- Görev bitince `docs/PLAN.md`'deki kutu işaretlenir, bitiş raporu yazılır ve izlenebilirlik satırı eklenir.
