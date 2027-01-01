---
tags: [borsalig, mobil, pdd, mimari]
---

# 03 – Teknik mimari

Mimariyi etkileyen her değişiklik önce bu dosyaya işlenir (AGENTS PDD kuralı 6). Kod bu dosyadan saparsa önce dosya güncellenir.

## 1. Genel mimari

```mermaid
flowchart LR
    subgraph istemci["İstemciler"]
        APP["Flutter uygulaması<br/>(Android)"]
        BROWSER["Tarayıcı<br/>(React arayüzü)"]
        AGENT["AI test ajanı<br/>(CI'da)"]
    end
    subgraph render["Render (web K3)"]
        SB["Spring Boot<br/>/api/v1 · JWT<br/>+ React statik dosyaları (K1)"]
    end
    NEON[("Neon PostgreSQL 16<br/>(web K4)")]
    GHA["GitHub Actions<br/>build · test · deploy"]
    APP -- "HTTPS, Bearer token" --> SB
    BROWSER -- "HTTPS" --> SB
    AGENT -- "HTTP (ci profili)" --> SB
    SB -- "JDBC, Flyway (K5)" --> NEON
    GHA -- "testten geçen jar → Docker imajı (K8)" --> render
```

- **Tek kaynak backend'dir.** Bütün veri ve iş kuralları (bakiye, komisyon, ortalama maliyet, blokaj, sıralama, piyasa açık mı) backend'de. Mobil sonucu gösterir, hesap yapmaz (B11). Mobilin kendi hesabı sadece form validasyonu ve emir ekranındaki "Yaklaşık tutar" bilgisidir (adet × son fiyat, komisyon hariç, M24).
- Mobil sadece `/api/v1` sözleşmesine bağlıdır. Sözleşme sadece genişler (NFR-API-03), `fromJson` bilinmeyen alanları yok sayar.

## 2. Backend özeti

Ayrıntı web reposunda (`borsalig-web/AGENTS.md`, `BorsaLig.md` §5, web `docs/prompts/`). Mobilin bilmesi gerekenler:

| Konu | Özet |
|---|---|
| Katmanlar | controller → service → repository. Controller ve service için `I` ön ekli arayüz + `impl/` (mobil M1 bunun karşılığı). Repository Spring Data arayüzü |
| Cevap | `RootEntity`: `{ "result": true, "data": … }` (NFR-API-01). Liste cevabı `data = { content, page, size, totalElements, totalPages }` (NFR-API-04); `page` 0'dan başlar, `size` varsayılan 20, en fazla 100. `GET /markets`, `GET /sectors`, `GET /instruments/{id}/prices`, `GET /portfolios`, `GET /leagues/{id}/ranking`, `GET /watchlists`, `GET /admin/roles` ve `GET /admin/permissions` sayfasızdır, `data` doğrudan listedir |
| Hata | `ApiError`: `{ "status", "exception": { "hostName", "path", "createTime", "code", "message" } }`, 401 ve 403 dahil (NFR-API-02). `code` `MessageType` kodudur. 400'de `message` iki tipte gelebilir: alan hatasında `[{field, message}]` listesi (NFR-API-05; aynı alandaki hatalar tek satırda ", " ile birleşik), okunamayan JSON'da düz metin ("İstek gövdesi okunamadı"). `ApiClient` ikisini de çözer |
| Sayılar | `BigDecimal`, JSON'da sayı. Para 2, fiyat 4 hane (NFR-API-07) |
| Zaman | `Clock` bean'i, İstanbul saati, ofsetsiz ISO-8601 (NFR-API-08). Testte saat ayarlanabilir (NFR-TST-02) |
| Şema | Flyway migration'ları (web K5), şema: [04](04-database-design.md) |
| Güvenlik | Tek JWT zinciri, adreste rol kuralı yok, her endpoint `@PreAuthorize(hasAuthority)` (NFR-SEC-08). Ayrıntı: [06](06-authentication-authorization.md) bölüm 10 |
| Profiller | `local` (Docker PostgreSQL), `test` (Testcontainers), `ci` (simülatör kapalı, test kullanıcıları), canlı (ortam değişkenleri). Test endpoint'leri `/api/test/**` sadece `test` ve `ci`'da (NFR-SEC-04) |
| Simülatör | Zamanlanmış görev: açık piyasalardaki aktif varlıkların fiyatını belirli aralıkla değiştirir (FR-SIM-02), dakikada bir fiyat geçmişine yazar (FR-SIM-06). Piyasa açılınca bekleyen emirleri işler (FR-TRD-20), bitiş zamanı gelen ligleri bitirir (FR-LGE-15) |

## 3. Mobil mimari

### Katmanlar

```mermaid
flowchart TB
    S["screens/ · widgets/<br/>(arayüz)"] --> P["providers/<br/>(Riverpod: durum ve async)"]
    P --> R["repositories/<br/>IXxxRepository (arayüz)"]
    RI["repositories/impl/<br/>XxxRepositoryImpl"] -. implements .-> R
    RI --> SV["services/<br/>ApiClient · TokenStorage · SettingsStorage"]
    SV --> API[("Backend /api/v1")]
    M["models/<br/>fromJson / toJson"] -.-> P
    M -.-> RI
    C["core/<br/>config · router · theme · constants · errors · utils"] -.-> S
    C -.-> SV
```

| Katman | Sorumluluk | Yasak |
|---|---|---|
| `screens/<modül>/`, `widgets/` | Widget ağacı, kullanıcı etkileşimi, `AsyncValue.when` ile Loading / Error / Empty / veri, navigasyon | Doğrudan `ApiClient` veya repository çağırmak, JSON çözmek, iş kuralı hesaplamak |
| `providers/` | Ekranın durumu, repository çağrısı, periyodik yenileme Timer'ı, yazma işleminden sonra listeyi yenileme | Widget veya `BuildContext` tutmak, HTTP ayrıntısı bilmek |
| `repositories/` + `impl/` | Bir modülün API çağrıları: yol, parametre, gövde, cevabın modele çevrilmesi | Durum tutmak, arayüz metni üretmek |
| `services/` | `ApiClient` (dio, Bearer ekleme, `RootEntity` / `ApiError` çözümleme, 401 ve 403 davranışı, zaman aşımı), `TokenStorage`, `SettingsStorage`. Somut sınıflar (M1) | Modüle özel adres bilmek (o repository'nin işi) |
| `models/` | Değişmez veri sınıfları, elle yazılan `fromJson` / `toJson` (M2). Sabit değerler Dart `enum` | Hesap yapmak (bakiye, kâr/zarar backend'den gelir) |
| `core/` | `AppConfig` (`API_BASE_URL`), router, tema, yetki kodu sabitleri, `ApiException`, `utils/` (biçimlendirme, form kontrolü, sayı ve sembol girişi) | Modüle özel iş |

- Bağımlılık yönü sadece aşağı doğrudur. Bağımlılıklar arayüz tipinden alınır ve provider ile verilir (`orderRepositoryProvider = Provider<IOrderRepository>(...)`).
- Klasör yapısı ve adlandırma `AGENTS.md` "Klasör yapısı ve adlandırma"dadır, burada tekrar edilmez. `test/` aynı yapıyı izler.

### Riverpod'un rolü

Flutter'da arayüz, durum değişince yeniden çizilen widget'lardan oluşur. Riverpod bu durumu widget ağacının dışında tutar:

- **Provider:** Bir değeri (ör. `ApiClient` veya bir repository) uygulamanın her yerine veren tanım. Widget `ref.watch(xProvider)` ile okur, değer değişince yeniden çizilir.
- **Notifier / AsyncNotifier:** Değiştirilebilen bir durumu ve onu değiştiren metotları (ör. `login()`, `cancelOrder()`) tutan sınıf. `AsyncNotifier` durumu asenkron yükler.
- **AsyncValue:** Asenkron bir sonucun üç hâli: yükleniyor, hata, veri. Ekran bunu `when(loading:, error:, data:)` ile `LoadingView`, `ErrorView`, veri veya `EmptyState`'e çevirir (AGENTS "Ekran kuralları").
- **`ref.invalidate`:** Provider'ı sıfırlar, bir sonraki okumada yeniden yüklenir. Yazma işleminden sonra listeyi yenilemek ve çıkışta kullanıcı verisini temizlemek için kullanılır (06 karar 5).
- **Yeniden deneme:** Riverpod 3 hata veren provider'ı varsayılan olarak tekrar dener. Bu, hata ekranını geciktirir ve uyuyan sunucuya gereksiz istek atar. `ProviderScope(retry: (retryCount, error) => null, ...)` ile kapatılır; kullanıcı "Tekrar dene"ye basınca provider `invalidate` edilir (öneri). `Retry` tipi `riverpod-3.5.0/lib/src/core/provider_container.dart`'ta: `Duration? Function(int retryCount, Object error)`, `null` "tekrar deneme" demektir.

## 4. Veri akışı

```mermaid
sequenceDiagram
    participant E as Ekran (ör. PortfolioScreen)
    participant P as Provider (AsyncNotifier)
    participant R as IPortfolioRepository
    participant A as ApiClient
    participant B as Backend
    E->>P: ref.watch(portfolioProvider(id))
    P-->>E: AsyncLoading → LoadingView
    P->>R: getPortfolio(id)
    R->>A: get('/portfolios/{id}')
    A->>B: GET + Authorization: Bearer
    alt 200
        B-->>A: RootEntity { result, data }
        A-->>R: data (Map)
        R-->>P: Portfolio.fromJson(data)
        P-->>E: AsyncData → veri (liste boşsa EmptyState)
    else 4xx / 5xx / ağ hatası
        B-->>A: ApiError veya cevap yok
        A-->>R: throw ApiException(status, code, message, fieldErrors)
        R-->>P: hata yukarı geçer
        P-->>E: AsyncError → ErrorView ("Tekrar dene")
    end
```

- **Çözümleme tek yerde:** `ApiClient` `RootEntity`'den `data`'yı çıkarır, hatada `ApiError`'u `ApiException`'a çevirir. Repository sadece `data`'yı modele çevirir.
- **Okuma hatası** ekranda `ErrorView` olur. **Yazma hatası** (emir, form) aynı ekranda SnackBar veya form alanı hatası olur, veri ekranı bozulmaz.
- **401 ve 403** `ApiClient`'ın interceptor'ında ortak işlenir (oturum kapatma, `/users/me` yenileme). Duruma göre davranışın tamamı: [06](06-authentication-authorization.md) bölüm 4.
- Para ve fiyat alanları modelde `double`'a çevrilir, sadece gösterim içindir. Biçimlendirme (2 / 4 hane, binlik ayırıcı) tek bir yardımcıda yapılır (öneri). Zamanlar `DateTime.parse` ile okunur, dönüştürülmeden gösterilir, cihaz saatiyle karşılaştırılmaz (M27).

## 5. Oturum

Kurallar M5 ve M27'de, akışların tamamı [06](06-authentication-authorization.md) bölüm 2–4'te. Uygulama açılışı:

```mermaid
flowchart TD
    A[main: ProviderScope, retry kapalı] --> B[Açılış ekranı]
    B --> C{TokenStorage'da token var mı?}
    C -- Hayır --> L[Login]
    C -- Evet --> D["GET /users/me<br/>(zaman aşımı 150 sn;<br/>10 sn sonra 'Sunucu uyanıyor…')"]
    D -- 200 --> H[Kullanıcı + permissions bellekte → Dashboard]
    D -- 401 --> X[Token silinir] --> L
    D -- Ağ hatası / zaman aşımı --> T["'Tekrar dene' · 'Çıkış yap'<br/>(token silinmez)"]
    T -- Tekrar dene --> D
    T -- Çıkış yap --> X
```

- Router (`go_router`) `AuthNotifier`'ı dinler; durum değişince `redirect` kuralları yeniden çalışır (06 bölüm 6).
- `/users/me` uygulama öne gelince (`AppLifecycleState.resumed`) ve her 403'ten sonra yenilenir (M27).

## 6. Emir kuyruğu ve blokaj (web K10, S5)

Kuralların kesin hâli web `requirements.md` TRD bölümünde (giriş metni, FR-TRD-10, 20…27, 29). Burada sadece akış.

```mermaid
stateDiagram-v2
    [*] --> FILLED: verildi, piyasa açık, kurallar tutuyor (FR-TRD-02, 05)
    [*] --> PENDING: verildi, piyasa kapalı, kurallar son fiyatla tutuyor (FR-TRD-10)
    [*] --> REJECTED: verilirken iş kuralı tutmadı, 422 (FR-TRD-01, 07, 11, 13–15, 29)
    PENDING --> FILLED: piyasa açıldı, verilme sırasıyla işlendi (FR-TRD-20)
    PENDING --> REJECTED: gerçekleşme anında kural tutmadı (FR-TRD-21)
    PENDING --> CANCELLED: kullanıcı iptal etti (FR-TRD-22)
    PENDING --> CANCELLED: lig bitti (FR-TRD-24) veya üye süren ligden ayrıldı (FR-LGE-23)
    FILLED --> [*]
    REJECTED --> [*]
    CANCELLED --> [*]
```

- 400, 401, 403 ve 404 alan istek emir kaydı oluşturmaz, diyagramda yoktur.
- `FILLED`, `REJECTED` ve `CANCELLED` son durumlardır, iptal edilemez (FR-TRD-23).
- Bekleyen emir verildiği fiyattan değil, açılıştaki fiyattan gerçekleşir; kurallar o fiyatla yeniden denetlenir (FR-TRD-20, 21).
- Pasifleştirilen piyasanın bekleyen emirleri reddedilmez, `PENDING` kalır; piyasa yeniden aktif olup açılınca işlenir, kullanıcı o zamana kadar iptal edebilir (FR-MKT-07, FR-TRD-20).
- Süresi dolan ligin bekleyen emri kuyrukta reddedilmez; lig bitince `CANCELLED` olur ve ret nedeni taşımaz (FR-TRD-21, 24).
- `POST /orders` 200 cevabı hem `FILLED` hem `PENDING` içindir, ekran `status`'a bakar.

**Blokajın etkisi:**

| An | Nakit (`cashBalance`) | Bloke nakit / adet | Kullanılabilir nakit / adet | Pozisyon adedi | FR |
|---|---|---|---|---|---|
| Bekleyen alım verildi | Değişmez | Alım tutarı + komisyon kadar artar | Azalır | Değişmez | FR-TRD-10, 25 |
| Bekleyen satış verildi | Değişmez | Satış adedi kadar artar | Azalır | Değişmez | FR-TRD-10, 26 |
| Bekleyen emir gerçekleşti | Gerçek tutar ve komisyonla değişir | Emrin blokajı çözülür | Yeniden hesaplanır | Değişir | FR-TRD-20, 27 |
| Reddedildi veya iptal edildi | Değişmez | Emrin blokajı çözülür | Eski hâline döner | Değişmez | FR-TRD-21, 22, 24, 27 |

- Yeni emir kullanılabilir nakit ve adede göre denetlenir (FR-TRD-25, 26). Toplam varlık ve sıralama bloke dahil nakitle hesaplanır (TRD giriş metni).
- Bütün bu değerler backend'de hesaplanır ve portföy cevabında gelir (FR-PRT-05). Mobil yeniden hesaplamaz.

**Mobilde nerede görünür:**

| Ekran | Gösterilen |
|---|---|
| 6 Emir ver | Piyasa kapalıysa "Piyasa kapalı. Emrin bekleyen emir olarak kuyruğa alınır …" uyarısı (tam metin 02 "Emir (TRD)"); kullanılabilir nakit (alım) veya adet (satış); "Yaklaşık tutar" (adet × son fiyat, M24). Cevaptaki durum: `FILLED` ise "Emir gerçekleşti", `PENDING` ise "Emrin kuyruğa alındı", 422 ise ret nedeni |
| 7 Emirlerim | 4 durum rozetle, `REJECTED`'de ret nedeni, `PENDING`'de bloke tutar ve "İptal et" (`ORDER_CANCEL`), gerçekleşenlerde fiyat ve komisyon (FR-TRD-18) |
| 8 Portföy | Nakit, bloke nakit, kullanılabilir nakit; pozisyonlarda adet, bloke adet, kullanılabilir adet (FR-PRT-05) |
| 12 Bildirimler | Bekleyen emir gerçekleşince veya reddedilince bildirim (FR-NTF-06) |

## 7. Periyodik yenileme

WebSocket yoktur. Fiyatlar ekran açıkken periyodik istekle yenilenir.

| Ekran | Yenilenen | Aralık |
|---|---|---|
| 4 Piyasalar | Yüklü satırların fiyatları, tek istekle (en fazla ilk 100 satır) | Ayar: 3 veya 5 sn (M4) |
| 5 Varlık detayı, 6 Emir ver | Güncel fiyat | Ayar: 3 veya 5 sn |
| 5 Varlık detayı | Grafik. Fiyat geçmişi dakikada bir yazılır (FR-SIM-06) | 60 sn |
| 4, 5, 6 | Piyasaların açık/kapalı durumu | 60 sn |
| 8 Portföy, 5'teki pozisyon, 6'daki nakit ve adet | Seçili portföy (güncel fiyatla, FR-PRT-04) | Ayar: 3 veya 5 sn |
| 5, 6, 7, 8 | Portföy listesi (lig durumu için) | 60 sn |
| 11 Lig detayı | Sadece `ACTIVE` ligde: sıralama (FR-LGE-13) ve onunla birlikte lig detayı (`status` için, öneri) | Ayar: 3 veya 5 sn (öneri) |
| 3 Dashboard | Kişisel portföy | Ayar: 3 veya 5 sn |
| 3 Dashboard | Lig sıraları, takip listesi, piyasaların durumu, rapor, son duyurular. Ekrana dönünce de okunur (öneri) | 60 sn |
| Bildirim rozeti (AppBar) | `GET /notifications/unread-count` | 30 sn ve uygulama öne gelince (öneri) |

- Timer provider'ın içindedir ve `ref.onDispose` ile iptal edilir. Ekran kapanınca (provider `autoDispose`) istek durur (AGENTS "Ekran kuralları").
- Alt menüde başka sekmeye geçince veya üste sayfa açılınca ekran bellekte kalır, provider silinmez. Timer bu yüzden `ref.onCancel`'da da durur, `ref.onResume`'da yeniden başlar (30 Ara'da denendi; kalıp 07 bölüm 5.8).
- Uygulama arka plandayken yenileme durur, öne gelince bir kez yenilenir (öneri).
- Yenileme hatası veriyi silmez: son veri ekranda kalır, hata küçük bir uyarı olarak gösterilir. İlk yüklemedeki hata `ErrorView` olur (öneri).
- Emirlerim ekranı periyodik yenilenmez; açılınca ve aşağı çekerek yenilenir (öneri).
- Lig bitince (`status` = `FINISHED`) ekran 11'in periyodik yenilemesi durur, sıralama 10 sn sonra bir kez daha okunur (süre öneri). Bitiş görevi 5 saniyede bir çalışır, sıralama o ana kadar hâlâ değişebilir (FR-LGE-16).

## 8. Ortamlar

| Ortam | `API_BASE_URL` | Not |
|---|---|---|
| Canlı | `https://borsalig.onrender.com/api/v1` | HTTPS. Ücretsiz sunucu 15 dk istek gelmezse uyur, açılış ~2 dk (M20): uzun zaman aşımı ve "Sunucu uyanıyor" mesajı (06 bölüm 3) |
| Yerel backend, Android emülatör | `http://10.0.2.2:8080/api/v1` | Emülatörde `localhost` emülatörün kendisidir. Düz HTTP izni sadece `android/app/src/debug/AndroidManifest.xml`'de |

- Adres koda yazılmaz, `--dart-define=API_BASE_URL=...` ile verilir ve `AppConfig`'te `String.fromEnvironment` ile okunur. Değer yoksa uygulama açılışta açık bir hata mesajı gösterir (öneri).
- **Debug / release farkı:** Geliştirici modu (M11, 06 bölüm 7) ve cleartext izni sadece debug derlemede. Release APK canlı adresle derlenir (`flutter build apk --release --dart-define=...`).
- Komutlar: `AGENTS.md` "Komutlar".

## 9. Paketler

| Paket | Sürüm | Neden |
|---|---|---|
| `flutter_riverpod` | 3.5 | Durum yönetimi ve bağımlılık verme; testte `overrideWithValue` ile sahte repository (mock kütüphanesi gerekmez) |
| `go_router` | 18.2 | Bildirimsel route'lar, `redirect` ile giriş ve yetki koruması, alt menü için `StatefulShellRoute` |
| `dio` | 5.11 | Interceptor (Bearer ekleme, 401 / 403), zaman aşımı ayarı, hata türleri |
| `flutter_secure_storage` | 11.2 | Token'ı Android Keystore tabanlı şifreli saklama (kesin kural 2) |
| `fl_chart` | 1.3 | Fiyat grafiği (ekran 5), rapor grafikleri (ekran 20, M10) |
| `shared_preferences` | 2.5 | Ayarlar: tema, yenileme aralığı, geliştirici modu (M4). Ayarlar ekranı Faz 6'da |
| `flutter_localizations` | SDK | Flutter'ın kendi metinleri (kopyala / yapıştır menüsü, tarih seçici) Türkçe olur (M39, NFR-MOB-06). Çoklu dil desteği değildir |
| `flutter_lints` | — | Statik analiz kuralları (`flutter analyze`) |

- **Kod üretimi yok (M2):** freezed, json_serializable, riverpod_generator, build_runner kullanılmaz. Modeller ve Notifier'lar elle yazılır.
- Yeni paket eklemeden önce kullanıcıya sorulur (AGENTS kesin kural 6). Paket API'si tahmin edilmez, `$env:LOCALAPPDATA\Pub\Cache\hosted\pub.dev\` altındaki kaynağa bakılır.

## 10. Test mimarisi

| Tür | Ne test edilir | Nasıl |
|---|---|---|
| Model / çözümleme | `fromJson`, `RootEntity` ve `ApiError` çözümleme, bilinmeyen alanların yok sayılması | Saf Dart testi, örnek JSON |
| Provider | Giriş, çıkış, 401 / 403 davranışı, yenileme | `ProviderContainer(overrides: [xRepositoryProvider.overrideWithValue(FakeXRepository())])` |
| Router | Girişsiz kullanıcının Login'e, yetkisiz kullanıcının Dashboard'a yönlenmesi | Sahte `AuthNotifier` durumuyla `redirect` |
| Widget | Form validasyonu, Loading / Error / Empty, `PermissionGate`, rollere göre menü | `testWidgets` + `ProviderScope(overrides: ...)` |
| Elle | Emülatörde uçtan uca senaryolar, 4 rol, yetki değişikliği demosu | `docs/test-plan.md` (Faz 7) |

- Mobil testler canlı API'ye gitmez; sahte repository arayüzü (`IXxxRepository`) uygular. Uygulama kodunda mock veya statik veri yoktur (kesin kural 1).
- Test adı gereksinim numarasıyla başlar: `test('FR-AUTH-04 8 karakterden kısa şifreyle kayıt formu gönderilmez', ...)` (M12, AGENTS PDD kuralı 4).
- Kapsam M12'dedir; iş kurallarının testi backend'dedir (web `unit/`, `integration/`, `e2e/`, AI ajanı).

## 11. Mimari kararlar

| No | Karar | Nerede |
|---|---|---|
| M1 | Repository'de `I` ön ekli arayüz + `impl/`, `services/` somut | Bölüm 3 |
| M2 | Kod üretimi yok | Bölüm 9 |
| M3 | Katmana göre klasör yapısı | Bölüm 3, AGENTS |
| M4 | Ayarlar cihazda (`shared_preferences`) | Bölüm 7, 9 |
| M5 | Access token 24 saat, refresh yok, açılışta `/users/me` | Bölüm 5, 06 |
| M6 | Arayüz görünürlüğü yetki koduna göre | 06 bölüm 6, 7 |
| M11 | Geliştirici modu sadece debug | Bölüm 8, 06 bölüm 7 |
| M20 | Canlı adres Render, uzun zaman aşımı | Bölüm 8 |
| M24 | Emir ekranı komisyon hesaplamaz | Bölüm 1, 6 |
| M27 | Login 401 istisnası, ağ hatasında token kalır, `/users/me` yenileme, zaman dönüştürülmez | Bölüm 4, 5, 06 |
| M35 | Temel dokümanlar `docs/` altında, prompt'lar `docs/prompts/` altında | 01 bölüm 7 |
| Web K1 | React, Spring Boot'tan sunulur; tek JWT zinciri | Bölüm 1 |
| Web K3, K4 | Render ve Neon | Bölüm 1, 8 |
| Web K5 | Flyway | Bölüm 2, 04 |
| Web K8 | Testten geçen jar Docker imajına kopyalanır | Bölüm 1 |
| Web K10 | Kapalı piyasada emir kuyruğa alınır | Bölüm 6 |
| Riverpod retry | `ProviderScope`'ta otomatik yeniden deneme kapalı (öneri) | Bölüm 3 |
