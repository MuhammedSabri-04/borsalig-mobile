---
tags: [borsalig, mobil, pdd, auth, yetki]
---

# 06 – Kimlik doğrulama ve yetkilendirme

## 1. Amaç ve kapsam

Kullanıcının kim olduğunun (kimlik doğrulama) ve ne yapabileceğinin (yetkilendirme) mobilde ve backend'de nasıl ele alındığının kesin tanımı.

- **Mobil tarafı:** Kayıt, giriş, otomatik giriş, çıkış ve şifre değiştirme akışları. Token'ın saklanması. HTTP durumlarına göre davranış. Ekran erişimi (route koruması), alt menü ve butonların yetki koduna göre gösterilmesi (`PermissionGate`, M6). Geliştirici modu (M11).
- **Backend tarafı:** JWT, yetki kodları, endpoint → `@PreAuthorize` eşlemesi, açık adresler, sahiplik. Web Faz 4 (`borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md`) bu dosyayı referans alır (mobil M17, B16).
- **Temel ilke:** Mobildeki görünürlük sadece arayüz içindir. Asıl kontrol backend'dedir. Gizlenen bir butona ait istek API'ye doğrudan atılsa da 403 döner (NFR-SEC-05, INV-08).

**Kaynaklar:** `borsalig-web/docs/requirements.md` ("Roller ve varsayılan yetkiler", "Ortak kabul kuralları", AUTH, USR, ROLE, her modülün "yetkisi olmayan" FR'si, NFR-SEC, NFR-API-02, INV-07, INV-08). `borsalig-web/BorsaLig.md` §8 ve §15. Mobil `PLAN.md` M5–M8, M11, M26, M27 ve "Ekranlar" tablosu. Bu dosyanın kararları 21 Ara'da kullanıcıyla verildi (`prompts/02-documentation.md` P-2.4). Kaynaklarda olmayan kurallar **(öneri)** diye işaretlidir.

## 2. Kimlik doğrulama akışları

Katmanlar: ekran (`screens/auth/`), provider (`AuthNotifier`, `providers/auth_providers.dart`), repository (`IAuthRepository`), `ApiClient` (dio + interceptor), `TokenStorage` (`flutter_secure_storage`). Kodun ayrıntısı `03-technical-architecture.md`'de.

`AuthNotifier`'ın üç durumu vardır: **bilinmiyor** (açılışta `/users/me` bekleniyor), **girişsiz**, **girişli** (kullanıcı ve `permissions[]` bellekte). Router bu duruma göre yönlendirir (bölüm 6).

### Kayıt (FR-AUTH-01…04)

```mermaid
sequenceDiagram
    actor K as Kullanıcı
    participant E as RegisterScreen
    participant P as AuthNotifier
    participant A as ApiClient
    participant B as Backend
    participant T as TokenStorage
    K->>E: e-posta, şifre, ad
    E->>E: form validasyonu (FR-AUTH-04)
    alt form geçersiz
        E-->>K: alan hataları, istek gitmez
    else form geçerli
        E->>P: register(...)
        P->>A: POST /auth/register (token yok)
        A->>B: istek
        alt 200
            B-->>A: token, expiresAt, user (rol INVESTOR)
            A-->>P: AuthResult
            P->>T: token'ı yaz
            P-->>E: girişli
            E-->>K: Dashboard
        else 400 / 409 / 401
            B-->>A: ApiError
            A-->>P: ApiException
            P-->>E: hata (oturum açılmaz)
            E-->>K: 400: alan hataları · 409: "Bu e-posta kayıtlı" · 401: form hatası (M27)
        end
    end
```

- Formda rol alanı yoktur. İstek gövdesinde `role` gönderilmez, backend gönderilse de yok sayar (FR-AUTH-02, M7).
- Form validasyonu backend'in kurallarıyla aynıdır: e-posta biçimi, şifre en az 8 karakter ve UTF-8 olarak en fazla 72 bayt, görünen ad 1–50 karakter (FR-AUTH-04). Backend yine kontrol eder.
- **Şifre üst sınırı (web Faz 4, 22 Ara):** Sınır karakter değil bayttır, çünkü BCrypt 72 bayttan uzun şifreyi işleyemez. Türkçe harfler (ç, ğ, ı, ö, ş, ü) 2 bayttır. Formda `utf8.encode(password).length <= 72` ile sayılır (`dart:convert`, paket gerekmez). Aşarsa alan hatası "Şifre çok uzun (en fazla 72 bayt)" (backend mesajıyla aynı), istek gitmez. Kural kayıtta ve yeni şifre alanında geçerlidir; login'de ve eski şifre alanında uzunluk kontrolü yoktur.
- **İstek alanları:** `POST /auth/register` gövdesi `email`, `password`, `displayName`. 400 cevabındaki `field` değerleri de bu adlardır; mobil alan hatasını bu adla eşler (bölüm 4).
- Başarılı kayıt girişle aynı cevabı döner, ayrıca giriş yapılmaz (FR-AUTH-01).

### Giriş (FR-AUTH-05…07)

```mermaid
sequenceDiagram
    actor K as Kullanıcı
    participant E as LoginScreen
    participant P as AuthNotifier
    participant A as ApiClient
    participant B as Backend
    participant T as TokenStorage
    K->>E: e-posta, şifre
    E->>P: login(email, password)
    P->>A: POST /auth/login (token yok)
    A->>B: istek
    alt 200
        B-->>A: token, expiresAt, user{..., permissions[]}
        A-->>P: AuthResult
        P->>T: token'ı yaz (sadece token)
        P-->>E: girişli
        E-->>K: Dashboard
    else 401 (1008 yanlış şifre veya kayıtsız e-posta · 1007 pasif hesap)
        B-->>A: ApiError
        A-->>P: ApiException(401)
        Note over A,P: login ve register 401'i oturum kapatma yoluna girmez (M27)
        P-->>E: hata
        E-->>K: formun altında ApiError mesajı
    else ağ hatası / zaman aşımı
        A-->>P: ApiException(network)
        P-->>E: hata
        E-->>K: "Sunucuya ulaşılamadı" + Tekrar dene
    end
```

- Yanlış şifre ile kayıtsız e-posta aynı kodu (`1008`) ve aynı mesajı alır (FR-AUTH-06). Mobil mesajı değiştirmez, `ApiError.message`'ı gösterir. Pasif hesap `1007` "Hesabınız pasif" döner (FR-AUTH-07); ama pasif hesaba **yanlış** şifreyle girilirse `1008` döner, hesabın pasif olduğu sadece doğru şifreyi girene söylenir (web Faz 4, 22 Ara). Mobil iki kodu ayırt etmez, ikisi de formun altında backend mesajıdır.
- **İstek alanları:** `POST /auth/login` gövdesi `email`, `password`. Login'de şifre uzunluğu kontrol edilmez, sadece boş olmaması.
- Şifre sadece istek gövdesinde gider. Hiçbir yerde saklanmaz, loglanmaz, `AuthNotifier` durumunda tutulmaz.
- Login butonuna basıldıktan 10 saniye sonra cevap gelmemişse butonun altında "Sunucu uyanıyor, bu 1–2 dakika sürebilir" yazar (karar 4, M20).

### Otomatik giriş (M5, FR-AUTH-12)

```mermaid
sequenceDiagram
    participant S as SplashScreen
    participant P as AuthNotifier
    participant T as TokenStorage
    participant A as ApiClient
    participant B as Backend
    P->>T: token oku
    alt token yok
        P-->>S: girişsiz
        S-->>S: hemen Login (bekleme yok)
    else token var
        S-->>S: "Sunucuya bağlanılıyor…" (10 sn sonra: "Sunucu uyanıyor…")
        P->>A: GET /users/me (Bearer)
        A->>B: istek (zaman aşımı 150 sn)
        alt 200
            B-->>A: user{..., permissions[]}
            P-->>S: girişli → Dashboard
        else 401
            A->>T: token'ı sil
            P-->>S: girişsiz → Login
        else ağ hatası / zaman aşımı
            Note over A,T: token silinmez (M27)
            P-->>S: hata → "Tekrar dene"
        end
    end
```

- `expiresAt` cihaz saatiyle karşılaştırılmaz. Süresi dolmuş token'ı backend 401 ile söyler (FR-AUTH-10, M27).
- Açılış ekranı hata hâlinde "Tekrar dene" ve "Çıkış yap" gösterir. "Çıkış yap" token'ı siler ve Login'e gider (öneri). Böylece sunucuya ulaşılamayan bir kullanıcı başka hesapla girebilir.

### Çıkış (FR-AUTH-15, S7)

```mermaid
sequenceDiagram
    actor K as Kullanıcı
    participant E as ProfileScreen
    participant P as AuthNotifier
    participant A as ApiClient
    participant B as Backend
    participant T as TokenStorage
    K->>E: Çıkış yap
    E->>P: logout()
    P->>A: POST /auth/logout (Bearer)
    A->>B: istek
    B-->>A: 200 / hata / cevap yok
    Note over P: cevap ne olursa olsun devam (karar 5)
    P->>T: token'ı sil
    P->>P: kullanıcıya bağlı provider'ları temizle (ref.invalidate)
    P-->>E: girişsiz
    E-->>K: Login
```

- Sunucuda oturum olmadığı için token süresi dolana kadar geçerli kalır (S7). Mobil token'ı sildiği için kendisi bir daha kullanmaz.
- Provider temizliği, aynı cihazda giren sonraki kullanıcının bir önceki kullanıcının verisini bir an bile görmemesi içindir (karar 5).

### Şifre değiştirme (FR-AUTH-14)

```mermaid
sequenceDiagram
    actor K as Kullanıcı
    participant E as ProfileScreen
    participant P as AuthNotifier
    participant A as ApiClient
    participant B as Backend
    K->>E: eski şifre, yeni şifre, yeni şifre (tekrar)
    E->>E: validasyon: yeni ≥ 8 karakter ve ≤ 72 bayt, iki alan aynı
    E->>P: changePassword(old, new)
    P->>A: PUT /users/me/password (Bearer)
    A->>B: istek
    alt 200
        E-->>K: "Şifren değiştirildi" (oturum açık kalır)
    else 422 (eski şifre yanlış)
        E-->>K: eski şifre alanında ApiError mesajı, oturum kapanmaz
    else 400
        E-->>K: alan hataları
    end
```

- Eski şifre yanlışsa backend 401 değil 422 döner, çünkü 401 mobilde oturumu kapatır (FR-AUTH-14, M5).
- "Yeni şifre (tekrar)" sadece mobilde kontrol edilir, backend'e gitmez (öneri).
- Yeni şifre kayıttaki kuralla aynıdır: en az 8 karakter, en fazla 72 bayt (FR-AUTH-04). Eski şifre alanında uzunluk kontrolü yoktur.
- **İstek alanları:** `PUT /users/me/password` gövdesi `oldPassword`, `newPassword`; `PUT /users/me` (ad değiştirme, FR-AUTH-13) gövdesi `displayName`. 400'deki `field` değerleri bu adlardır.
- Şifre değişince mevcut token geçerli kalır (sunucuda oturum yok, S7), kullanıcı yeniden giriş yapmaz.

## 3. Token yönetimi

| Konu | Kural | Kaynak |
|---|---|---|
| Saklama | Sadece token, `flutter_secure_storage`'da tek bir anahtarla (`auth_token`). Kullanıcı bilgisi ve yetki listesi sadece bellekte, her açılışta `/users/me`'den gelir | Kesin kural 2, karar 6, B3 |
| Saklanmayanlar | Şifre, `expiresAt`, `permissions[]`. `shared_preferences`'a token veya kullanıcı verisi yazılmaz (orada sadece ayarlar, M4) | Karar 6 |
| Süre | 24 saat. Refresh token yok. Süre dolunca sıradaki istek 401 alır, kullanıcı yeniden giriş yapar | M5, FR-AUTH-05, 10 |
| `expiresAt` | Gösterilmez ve cihaz saatiyle karşılaştırılmaz (emülatör çoğu zaman UTC'dedir, backend İstanbul saati gönderir) | M27, NFR-API-08 |
| Ekleme | `ApiClient`'ın interceptor'ı token varsa her isteğe `Authorization: Bearer <token>` ekler. `/auth/login` ve `/auth/register`'a eklemez | AGENTS "Backend ile bağlantı" |
| Loglama | Token, şifre ve `Authorization` başlığı hiçbir yere yazılmaz. dio'nun `LogInterceptor`'ı eklenmez (öneri). Hata mesajlarında ve `ApiException.toString()`'de istek başlıkları yer almaz | Kesin kural 2 |
| Silme | 401 (login ve register hariç), çıkış, açılış ekranındaki "Çıkış yap". Ağ hatası ve zaman aşımında silinmez | M5, M27 |
| Şifreleme ayarı | `flutter_secure_storage` 11.2.0'ın varsayılanı kullanılır, ayar verilmez: veri AES/GCM ile, anahtarı Android KeyStore'daki RSA/OAEP (SHA-256) anahtarıyla şifrelenir. Biyometri istenmez. Okunamayan veri silinir (`resetOnError`), kullanıcı yeniden giriş yapar. En düşük Android sürümü 24'tür, Flutter'ın varsayılanıyla aynı | Karar 6. 30 Ara'da paketin kaynağından okundu |
| Yedekleme | `main` manifest'inde `android:allowBackup="false"`. Başka cihaza dönen yedekteki token'ın anahtarı o cihazda yoktur, okunamaz | Paketin kendi önerisi (08 bölüm 4) |

**Zaman aşımları** (karar 4, M20): açılıştaki `/users/me`, `/auth/login` ve `/auth/register` için 150 saniye; diğer bütün istekler için 30 saniye. Ücretsiz sunucunun uyanması yaklaşık 2 dakika sürer. Bağlantı zaman aşımı da aynı değerlerdir (öneri).

## 4. HTTP durumlarına göre mobil davranış

Çözümleme tek yerde, `ApiClient`'ta yapılır. Her hata `ApiException`'a çevrilir: HTTP durumu, `ApiError.exception.code` (`MessageType`, ör. `"1004"`), mesaj ve 400'de varsa alan listesi (NFR-API-02, 05; 400'de `message` liste veya düz metindir).

| Durum | Ne zaman ("Ortak kabul kuralları") | Mobil ne yapar |
|---|---|---|
| 200 | Başarılı, `RootEntity` (NFR-API-01) | `data` modele çevrilir. `POST /auth/logout`, `PUT /users/me/password`, `DELETE /admin/instruments/{id}`, `DELETE /leagues/{id}`, `DELETE /leagues/{id}/members/{userId}`, `POST /leagues/{id}/leave`, `PUT /notifications/read-all`, `DELETE /notifications/{id}`, `DELETE /notifications/read`, `DELETE /watchlists/{id}`, `DELETE /watchlists/{id}/items/{instrumentId}`, `DELETE /alerts/{id}`, `DELETE /announcements/{id}` ve `DELETE /admin/users/{id}` cevabında `data` null'dır, modele çevrilmez. Yazma işleminden sonra ilgili liste yenilenir |
| 400 | Validasyon: eksik alan, yanlış tip, aralık dışı değer; okunamayan JSON | `exception.message` iki tipte gelebilir, `ApiClient` ikisini de çözer. **Liste** `[{field, message}]` (alan hatası): formda ilgili alanların altında gösterilir (NFR-API-05); aynı alanda birden fazla hata tek satırda ", " ile birleşik gelir. Alan eşleşmezse veya form yoksa mesaj SnackBar'da. **Düz metin** (ör. "İstek gövdesi okunamadı"): SnackBar'da |
| 401 | `exception.code` üç değerden biri (web Faz 4, 22 Ara): `1005` token yok, geçersiz, oynanmış, süresi dolmuş veya kullanıcı silinmiş (FR-AUTH-08…11) · `1007` hesap pasif, login'de ve eldeki token'la atılan istekte (FR-AUTH-07, 11) · `1008` e-posta veya şifre hatalı, sadece login (FR-AUTH-06) | Davranış HTTP 401'e göredir, kod sadece SnackBar metnini seçer. Login ve register cevabında: form hatası (backend mesajı), oturum zaten yok (M27). Diğer bütün isteklerde: token silinir, provider'lar temizlenir, Login'e gidilir. SnackBar: `1007`'de backend mesajı ("Hesabınız pasif"), `1005`'te ve kod okunamazsa mobilin kendi metni "Oturumun sona erdi, yeniden giriş yap" (karar 7, 22 Ara'da güncellendi: backend'in `1005` mesajı "Kimlik doğrulaması gerekli" kullanıcıya nedeni anlatmıyor) |
| 403 | Gerekli yetki kodu yok **ya da kayıt başkasına ait** | `ApiError` mesajı SnackBar'da (ör. "Bu işlem için yetkiniz yok"). Oturum kapanmaz. `/users/me` yenilenir, menü ve butonlar yeni yetki listesine göre güncellenir (M27, FR-ROLE-04). Ekranın kendi yetkisi kalktıysa router kullanıcıyı Dashboard'a çıkarır (bölüm 6) |
| 404 | Kayıt yok | Detay ekranında `ErrorView` ("Kayıt bulunamadı", geri butonu). İşlemde mesaj SnackBar'da ve liste yenilenir (kayıt başka biri tarafından silinmiş olabilir) |
| 409 | Benzersizlik ihlali, eşzamanlı güncelleme (FR-AUTH-03, FR-TRD-19, FR-WCH-01 …) | `ApiError` mesajı formda veya SnackBar'da. Emirde backend'in "tekrar deneyin" mesajı gösterilir ve portföy yenilenir; emir kendiliğinden yeniden gönderilmez |
| 422 | İş kuralı (yetersiz bakiye, başlamış lig, eski şifre yanlış …) | `ApiError` mesajı formda veya SnackBar'da. Reddedilen emir `REJECTED` olarak saklandığı için Emirlerim'de ret nedeniyle görünür (K10) |
| 5xx | Sunucu hatası, iç ayrıntı içermez (NFR-SEC-07) | "Sunucuda bir hata oluştu" + "Tekrar dene". Oturum kapanmaz |
| Ağ hatası / zaman aşımı | Cevap yok | Token silinmez. Veri ekranında `ErrorView` + "Tekrar dene", işlemde SnackBar (M27). Yazma isteği kendiliğinden tekrar gönderilmez (öneri): emir iki kez gitmesin |

- Bir istekte birden fazla sorun varsa hangi kodun döneceği tanımlı değildir. Mobil sadece gelen koda göre davranır.
- Aynı anda birden fazla istek 401 alırsa oturum kapatma bir kez yapılır, SnackBar bir kez görünür (öneri).
- 403 sonrası `/users/me` yenilemesi aynı anda tek istekle yapılır. Yenileme isteği kendisi 403 alamaz (`/users/me` giriş yapmış herkese açık).

## 5. Roller ve yetki kodları

**Global roller** (S9, roller sabit: Admin rol oluşturmaz ve silmez):

| `role` (API) | Arayüzdeki ad | Kısa tanım |
|---|---|---|
| `ADMIN` | Admin | Kullanıcı, rol ve yetki yönetimi; piyasa yönetimi, duyurular, raporlar |
| `MARKET_MANAGER` | Piyasa Yöneticisi | Piyasa ve varlık yönetimi, piyasa olayları, simülatör, duyurular, raporlar |
| `INVESTOR` | Yatırımcı | Al-sat, portföy, lig, izleme listesi, alarm. Kayıtta verilen rol (FR-AUTH-01, 02) |
| `VIEWER` | İzleyici | Piyasaları, ligleri, sıralamaları ve duyuruları görür, işlem yapamaz |

Mobil rol adını sadece metin olarak gösterir (Profil, kullanıcı listesi). Hiçbir görünürlük kararı rol adıyla verilmez (M6).

**Yetki kodları ve başlangıç eşlemesi** (`requirements.md` "Roller ve varsayılan yetkiler" ile birebir, 22 kod). Admin bu eşlemeyi ekran 15'ten değiştirebilir (FR-ROLE-03), bu yüzden tablo sadece başlangıç hâlidir.

| Kod | Ne için | Admin | Piyasa Yön. | Yatırımcı | İzleyici |
|---|---|:-:|:-:|:-:|:-:|
| `USER_READ` | Kullanıcıları listeleme ve görüntüleme | ✓ | | | |
| `USER_CREATE` | Kullanıcı oluşturma | ✓ | | | |
| `USER_UPDATE` | Kullanıcının rolünü ve aktifliğini değiştirme | ✓ | | | |
| `USER_DELETE` | Kullanıcı silme | ✓ | | | |
| `ROLE_MANAGE` | Rollerin yetki listesini yönetme | ✓ | | | |
| `MARKET_MANAGE` | Piyasa ve sektör ekleme, düzenleme, silme | ✓ | ✓ | | |
| `INSTRUMENT_CREATE` | Varlık ekleme | ✓ | ✓ | | |
| `INSTRUMENT_UPDATE` | Varlık düzenleme | ✓ | ✓ | | |
| `INSTRUMENT_DELETE` | Varlık silme | ✓ | ✓ | | |
| `MARKET_EVENT_TRIGGER` | Piyasa olayı, simülatörü durdurma ve başlatma | ✓ | ✓ | | |
| `ANNOUNCEMENT_CREATE` | Duyuru yayınlama | ✓ | ✓ | | |
| `ANNOUNCEMENT_UPDATE` | Duyuru düzenleme | ✓ | ✓ | | |
| `ANNOUNCEMENT_DELETE` | Duyuru silme | ✓ | ✓ | | |
| `REPORT_READ` | Raporları görüntüleme | ✓ | ✓ | | |
| `ORDER_CREATE` | Emir verme | | | ✓ | |
| `ORDER_CANCEL` | Kendi bekleyen emrini iptal etme | | | ✓ | |
| `PORTFOLIO_READ` | Kendi portföyünü, emirlerini ve işlem geçmişini görme | | | ✓ | |
| `LEAGUE_CREATE` | Lig kurma ve kendi ligini yönetme | | | ✓ | |
| `LEAGUE_JOIN` | Davet koduyla katılma, ligden ayrılma | | | ✓ | |
| `LEAGUE_READ` | Ligleri ve sıralamayı görme | ✓ | ✓ | ✓ | ✓ |
| `WATCHLIST_MANAGE` | İzleme listesi | | | ✓ | |
| `ALERT_MANAGE` | Fiyat alarmı | | | ✓ | |

Toplam: Admin 15, Piyasa Yöneticisi 10, Yatırımcı 8, İzleyici 1 kod. Seed'i `04-database-design.md` bölüm 8'de.

- Mobilde kodlar sabit olarak `core/constants/permissions.dart`'ta tutulur (`Permissions.orderCreate = 'ORDER_CREATE'`). Kodlar elle yazılan string olarak ekranlara dağılmaz.
- Piyasaları, varlıkları, duyuruları ve kendi bildirimlerini görmek için kod gerekmez: "Giriş yapmış herkes".

**Lig içi roller:** `OWNER` (ligi kuran) ve `MEMBER`. Global rolden bağımsızdır, `league_members.role`'de tutulur. Ayrıntısı bölüm 8'de.

## 6. Ekran erişimi

Her route'un bir **gereken kodu** vardır (veya "Giriş yapmış herkes" / "Girişsiz"). Ekran numaraları mobil `PLAN.md` "Ekranlar" tablosundandır.

| # | Ekran | Gereken kod | Kod yoksa | Faz |
|---|---|---|---|---|
| — | Açılış (splash) | Yok | — | 3 |
| 1 | Login | Girişsiz | Girişliyse Dashboard'a | 3 |
| 2 | Register | Girişsiz | Girişliyse Dashboard'a | 3 |
| 3 | Dashboard | Giriş yapmış herkes. Bölümler koda göre (ayrıntısı `05-ui-ux-guidelines.md`) | — | 3 → 6 |
| 4 | Piyasalar | Giriş yapmış herkes | — | 4 |
| 5 | Varlık detayı | Giriş yapmış herkes | — | 4 |
| 6 | Emir ver | `ORDER_CREATE` | Dashboard + SnackBar | 4 |
| 7 | Emirlerim / işlem geçmişi | `PORTFOLIO_READ` | Dashboard + SnackBar | 4 |
| 8 | Portföy | `PORTFOLIO_READ` | Dashboard + SnackBar | 4 |
| 9 | Ligler | `LEAGUE_READ` | Dashboard + SnackBar | 5 |
| 10 | Lig oluştur / düzenle | `LEAGUE_CREATE` | Dashboard + SnackBar | 5 |
| 11 | Lig detayı ve sıralama | `LEAGUE_READ` | Dashboard + SnackBar | 5 |
| 12 | Bildirimler | Giriş yapmış herkes | — | 5 |
| 13 | Profil | Giriş yapmış herkes | — | 6 |
| 14 | Kullanıcı yönetimi | `USER_READ` | Dashboard + SnackBar | 6 |
| 15 | Rol ve yetki yönetimi | `ROLE_MANAGE` | Dashboard + SnackBar | 6 |
| 16 | Piyasa ve varlık yönetimi | Kodlardan biri: `MARKET_MANAGE`, `INSTRUMENT_CREATE`, `INSTRUMENT_UPDATE`, `INSTRUMENT_DELETE`, `MARKET_EVENT_TRIGGER`, `ANNOUNCEMENT_CREATE`, `ANNOUNCEMENT_UPDATE`, `ANNOUNCEMENT_DELETE` (M26) | Dashboard + SnackBar | 6 |
| 17 | İzleme listesi | `WATCHLIST_MANAGE` | Dashboard + SnackBar | 5 |
| 18 | Fiyat alarmları | `ALERT_MANAGE` | Dashboard + SnackBar | 5 |
| 19 | Ayarlar | Giriş yapmış herkes | — | 6 |
| 20 | İstatistikler ve raporlar | `REPORT_READ` | Dashboard + SnackBar | 6 |

**Alt ekranlar (M30)** de kendi route'uyla korunur; kod yoksa davranış yukarıdakiyle aynıdır:

| Bağlı ekran | Alt ekran | Gereken kod |
|---|---|---|
| 3 | Duyurular, duyuru detayı | Giriş yapmış herkes |
| 5 | Takip listesine ekle | `WATCHLIST_MANAGE` |
| 5, 18 | Alarm kur | `ALERT_MANAGE` |
| 6 | Emir sonucu | `ORDER_CREATE` |
| 9 | Koduyla katıl | `LEAGUE_JOIN` |
| 13 | Şifre değiştir | Giriş yapmış herkes |
| 14 | Kullanıcı detayı | `USER_READ` |
| 14 | Kullanıcı ekle | `USER_CREATE` |
| 16 | Varlık ekle, varlık düzenle | `INSTRUMENT_CREATE`, `INSTRUMENT_UPDATE` |
| 16 | Duyuru yaz, duyuru düzenle | `ANNOUNCEMENT_CREATE`, `ANNOUNCEMENT_UPDATE` |

### Route koruması (go_router `redirect`, karar 1)

Router `AuthNotifier`'ı dinler ve her durum değişikliğinde (giriş, çıkış, `/users/me` yenilemesi) yönlendirmeyi yeniden değerlendirir. Kurallar sırayla uygulanır:

1. Auth durumu **bilinmiyor** → açılış ekranı.
2. **Girişsiz** ve hedef Login veya Register değil → Login.
3. **Girişli** ve hedef Login, Register veya açılış → Dashboard.
4. Hedefin gereken kodu kullanıcının `permissions[]`'ında yok → Dashboard ve "Bu sayfaya erişim yetkin yok" SnackBar'ı. Geliştirici modu açıkken bu kural atlanır (bölüm 7).
5. Diğer durumlarda hedefe gidilir.

- Menü dışı bir yoldan (geri tuşu, eski bir route) yetkisiz ekrana gidilmesi 4. kuralla engellenir.
- go_router'ın `redirect`'i `push` ile üste açılmış sayfayı yeniden denetlemez (30 Ara'da denendi). Router bu yüzden durum her değiştiğinde en üstteki sayfayı da aynı kurallarla denetler (P04).
- Ekran açıkken yetki kalkarsa: sıradaki istek 403 alır, `/users/me` yenilenir, router 4. kuralla kullanıcıyı ekrandan çıkarır (karar 1, M27).
- Route koruması sadece arayüz içindir. Backend her endpoint'te kodu yine kontrol eder (NFR-SEC-05).

### Alt menü ve Menü sayfası (karar 2)

Alt menü (`NavigationBar`) en fazla 5 öğedir. Tablet genişliğinde yerine yan menü (`NavigationRail`) gelir, ayrıntısı `05-ui-ux-guidelines.md`'de (G2).

| Sıra | Öğe | Gereken kod | Ekran |
|---|---|---|---|
| 1 | Ana sayfa | Herkes | 3 |
| 2 | Piyasalar | Herkes | 4 |
| 3 | Portföy | `PORTFOLIO_READ` | 8 |
| 4 | Ligler | `LEAGUE_READ` | 9 |
| 5 | Menü | Herkes | Menü sayfası |

**Menü sayfası:**

| Bölüm | Öğe | Gereken kod | Ekran |
|---|---|---|---|
| İşlemler | Emirlerim | `PORTFOLIO_READ` | 7 |
| İşlemler | Takip ettiklerim (izleme listesi, M32) | `WATCHLIST_MANAGE` | 17 |
| İşlemler | Fiyat alarmları | `ALERT_MANAGE` | 18 |
| Yönetim | Kullanıcılar | `USER_READ` | 14 |
| Yönetim | Roller ve yetkiler | `ROLE_MANAGE` | 15 |
| Yönetim | Piyasa yönetimi | Ekran 16'nın kodlarından biri | 16 |
| Yönetim | Raporlar | `REPORT_READ` | 20 |
| Hesap | Profil | Herkes | 13 |
| Hesap | Ayarlar | Herkes | 19 |

- Öğesi kalmayan bölümün başlığı da görünmez.
- **Bildirimler:** AppBar'daki zil ikonunda, okunmamış sayısı rozetiyle (FR-NTF-04, B8). Form sayfaları dışında her ekranda görünür. Giriş yapmış herkes.
- **Kısayollar:** Zilin yanında Fiyat alarmları (Ana sayfa, Piyasalar, Portföy ve Takip ettiklerim'de, `ALERT_MANAGE`) ve Takip ettiklerim (Piyasalar'da, `WATCHLIST_MANAGE`). Kod yoksa simge çizilmez.

**Başlangıç eşlemesiyle dört rolün görünümü:**

| Rol | Alt menü | Menü → İşlemler | Menü → Yönetim |
|---|---|---|---|
| Yatırımcı | Ana sayfa, Piyasalar, Portföy, Ligler, Menü | Emirlerim, Takip ettiklerim, Fiyat alarmları | Yok |
| İzleyici | Ana sayfa, Piyasalar, Ligler, Menü | Yok | Yok |
| Piyasa Yöneticisi | Ana sayfa, Piyasalar, Ligler, Menü | Yok | Piyasa yönetimi, Raporlar |
| Admin | Ana sayfa, Piyasalar, Ligler, Menü | Yok | Kullanıcılar, Roller ve yetkiler, Piyasa yönetimi, Raporlar |

Admin ile Piyasa Yöneticisi'nin alt menüsü aynıdır, fark Menü'nün Yönetim bölümündedir. Dört rolün menüsü birlikte farklıdır (Faz 6, M12).

## 7. İşlem ve buton eşlemesi

Butonlar `PermissionGate` ile gösterilir: gereken kod `permissions[]`'ta yoksa buton hiç çizilmez (devre dışı değil, gizli). "Ek koşul" sütunundaki durumlar (sahiplik, OWNER, lig ve emir durumu) API cevabındaki alanlardan okunur; mobil bunları hesaplamaz.

| Ekran | Buton / işlem | Yetki kodu | Ek koşul | FR |
|---|---|---|---|---|
| 1 Login | Giriş yap | Girişsiz | — | FR-AUTH-05…07 |
| 2 Register | Kayıt ol | Girişsiz | — | FR-AUTH-01…04 |
| 4 Piyasalar, 5 Varlık detayı | Al, Sat | `ORDER_CREATE` | Varlık aktif. Piyasa kapalıysa da görünür, emir kuyruğa girer (K10) | FR-TRD-01…10 |
| 5 Varlık detayı | İzleme listesine ekle | `WATCHLIST_MANAGE` | Kendi listesi | FR-WCH-05 |
| 5 Varlık detayı | Alarm kur | `ALERT_MANAGE` | — | FR-ALR-01 |
| 6 Emir ver | Emri gönder | `ORDER_CREATE` | Portföy seçicide sadece işlem yapılabilir portföyler: kişisel portföy veya `leagueStatus = ACTIVE` ve `leftAt` boş | FR-TRD-13…16, FR-PRT-02, FR-LGE-18, 23 |
| 7 Emirlerim | İptal et | `ORDER_CANCEL` | Emrin `status`'u `PENDING` | FR-TRD-22, 23 |
| 8 Portföy | Pozisyonda Al, Sat | `ORDER_CREATE` | Portföy işlem yapılabilir (yukarıdaki koşul) | FR-TRD-01…10 |
| 8 Portföy | İşlem geçmişi | `PORTFOLIO_READ` | Kendi portföyü | FR-PRT-07 |
| 9 Ligler | Lig oluştur | `LEAGUE_CREATE` | — | FR-LGE-01 |
| 9 Ligler | Koduyla katıl | `LEAGUE_JOIN` | — | FR-LGE-03…06 |
| 9 Ligler | "Liglerim" sekmesi | `LEAGUE_JOIN` | Kod yoksa sadece "Tüm ligler" (`scope=all`) | FR-LGE-10, M8 |
| 10 Lig oluştur / düzenle | Kaydet | `LEAGUE_CREATE` | Düzenlemede: `myRole` = `OWNER` ve `status` = `PENDING`. `startingBalance` düzenlemede kilitli | FR-LGE-01, 02, 07, 08 |
| 10 Lig düzenle | Üye çıkar; davet kodu, kopyala | `LEAGUE_CREATE` | 11'deki koşullarla aynı (M38) | FR-LGE-09, 11 |
| 11 Lig detayı | Düzenle | `LEAGUE_CREATE` | `myRole` = `OWNER` ve `status` = `PENDING` | FR-LGE-07, 08 |
| 11 Lig detayı | Üye çıkar | `LEAGUE_CREATE` | `myRole` = `OWNER`, `status` = `PENDING`, kendi satırında yok | FR-LGE-09 |
| 11 Lig detayı | Ligi sil | `LEAGUE_CREATE` | `myRole` = `OWNER` ve `status` = `PENDING`. Onay diyaloğu | FR-LGE-21 |
| 11 Lig detayı | Ligden ayrıl | `LEAGUE_JOIN` | `myRole` = `MEMBER`, `leftAt` boş, `status` = `PENDING` veya `ACTIVE`. `myRole` ayrılan üyede de `MEMBER` kalır, bu yüzden `leftAt`'e de bakılır. `ACTIVE`'de onay diyaloğu "Sıralamadan çıkarsın, bekleyen emirlerin iptal edilir ve tekrar katılamazsın. Portföyün silinmez, okuyabilirsin." | FR-LGE-22…24 |
| 11 Lig detayı | Davet kodu, kopyala | `LEAGUE_READ` | `inviteCode` doluysa (backend sadece ayrılmamış üyeye gönderir, diğerlerine null) | FR-LGE-11 |
| 12 Bildirimler | Okundu yap, Tümünü okundu yap, Sil, Okunmuşları sil | Herkes | Kendi bildirimi. Sadece "Okunmuşları sil" onay diyaloğu açar | FR-NTF-02, 03, 07, 08 |
| 13 Profil | Adı kaydet | Herkes | — | FR-AUTH-13 |
| 13 Profil | Şifre değiştir | Herkes | — | FR-AUTH-14 |
| 13 Profil | Çıkış yap | Herkes | — | FR-AUTH-15 |
| 14 Kullanıcılar | Liste, arama, detay | `USER_READ` | — | FR-USR-01, 02 |
| 14 Kullanıcılar | Kullanıcı ekle | `USER_CREATE` | — | FR-USR-03 |
| 14 Kullanıcılar | Rol değiştir | `USER_UPDATE` | Kendi satırında yok | FR-USR-04, 06 |
| 14 Kullanıcılar | Pasifleştir / aktifleştir | `USER_UPDATE` | Kendi satırında yok | FR-USR-05, 06 |
| 14 Kullanıcılar | Sil | `USER_DELETE` | Kendi satırında yok. Onay diyaloğu. 422'de backend mesajı olduğu gibi (neden geçmiş, son aktif Admin veya kendi hesabı olabilir) | FR-USR-07 |
| 15 Roller | Yetki listesini kaydet | `ROLE_MANAGE` | Admin rolünde `ROLE_MANAGE` kutusu kilitli (öneri). Kendi rolü değiştiyse `/users/me` yenilenir | FR-ROLE-03…05 |
| 16 Piyasa yönetimi | Varlık ekle | `INSTRUMENT_CREATE` | — | FR-MKT-10 |
| 16 Piyasa yönetimi | Varlık düzenle | `INSTRUMENT_UPDATE` | — | FR-MKT-11 |
| 16 Piyasa yönetimi | Varlık sil | `INSTRUMENT_DELETE` | Onay diyaloğu, 422'de mesaj | FR-MKT-12 |
| 16 Piyasa yönetimi | Piyasa olayı tetikle | `MARKET_EVENT_TRIGGER` | — | FR-SIM-08 |
| 16 Piyasa yönetimi | Simülatörü durdur / başlat, durumu gör | `MARKET_EVENT_TRIGGER` | — | FR-SIM-09, 10 |
| 16 Piyasa yönetimi | Duyuru yayınla, düzenle, sil | `ANNOUNCEMENT_CREATE`, `_UPDATE`, `_DELETE` | Silmede onay diyaloğu | FR-ANN-02…04, M9 |
| 16 Piyasa yönetimi | Piyasa ve sektör CRUD | `MARKET_MANAGE` | Mobilde yok, web arayüzünde (M26). Sadece `MARKET_MANAGE` olan kullanıcı ekranda "Piyasa ve sektör düzenleme web arayüzündedir" bilgisini görür (öneri) | FR-MKT-06…09 |
| 17 İzleme listesi | Liste oluştur, yeniden adlandır, sil; varlık çıkar | `WATCHLIST_MANAGE` | Kendi listesi | FR-WCH-01…06 |
| 18 Alarmlar | Alarm kur | `ALERT_MANAGE` | — | FR-ALR-01 |
| 18 Alarmlar | Sil | `ALERT_MANAGE` | Kendi alarmı | FR-ALR-07 |
| 19 Ayarlar | Geliştirici modu | Herkes | Sadece debug derleme | M11 |
| 20 Raporlar | Raporu görüntüle | `REPORT_READ` | — | FR-RPT-01 |

### Geliştirici modu (M11, karar 3)

- Ayarlar'da bir anahtar. Sadece debug derlemede (`kDebugMode`) vardır; release derlemede ayar ve kodu hiç görünmez.
- Açıkken:
  - `PermissionGate` yetki kodu eksik olan butonları ve menü öğelerini de çizer, üzerlerinde küçük bir "geliştirici" işareti olur.
  - Router bölüm 6'daki 4. kuralı atlar, sadece giriş yapılmış mı diye bakar.
- **Sadece yetki kodu kontrolünü etkiler.** Ek koşullar (OWNER, lig durumu, emir durumu, kendi satırı) geliştirici modunda da uygulanır (öneri). Amaç yetkisiz rolün backend'den 403 aldığını göstermektir (INV-08, NFR-SEC-05).
- Demo örneği: İzleyici geliştirici modunu açar, varlık detayında "Al"a basar, emir ekranı açılır, emri gönderir → backend 403 → SnackBar'da `ApiError` mesajı, emir oluşmaz. İzleyici portföylerini de okuyamadığı için istek `portfolioId: 0` ile gider; backend yetkiyi portföyden önce kontrol eder (modules/trading.md bölüm 7).
- Ayar `shared_preferences`'ta tutulur (M4), çıkışta kapanmaz.

## 8. Sahiplik ve lig içi roller

**Sahiplik** kaydın isteği yapan kullanıcıya ait olmasıdır. Portföy, emir, izleme listesi, alarm ve bildirim için geçerlidir. Başkasının kaydına yapılan her okuma ve değiştirme isteği 403, olmayan kayıt 404 döner. Admin için de geçerlidir: Admin başkasının portföyünü göremez (INV-07, FR-PRT-06).

| Kayıt | Sahiplik kontrolü olan işlemler | FR |
|---|---|---|
| Portföy | Detay, işlem geçmişi, emir listesi, o portföyle emir | FR-PRT-03, 06, 07 · FR-TRD-16, 18 |
| Emir | İptal | FR-TRD-22 |
| İzleme listesi | Ad değiştirme, silme, varlık ekleme ve çıkarma | FR-WCH-03…07 |
| Alarm | Silme | FR-ALR-07, 08 |
| Bildirim | Okundu yapma | FR-NTF-02 |

- Liste endpoint'leri (`GET /portfolios`, `/watchlists`, `/alerts`, `/notifications`) sadece kullanıcının kendi kayıtlarını döner. Başkasının id'si istekle verilmez.
- Mobil başkasının id'sini hiçbir ekranda istemez. Sıralamada diğer üyelerin portföy id'si gösterilmez ve tıklanınca portföy açılmaz (öneri).

**Lig içi roller** (`league_members.role`):

| İşlem | Kim | Lig durumu | Aksi hâlde | FR |
|---|---|---|---|---|
| Lig ayarlarını düzenleme | OWNER | `PENDING` | OWNER değilse 403, lig başladıysa 422 | FR-LGE-07, 08 |
| Üye çıkarma | OWNER (kendini değil) | `PENDING` | OWNER değilse 403, kendini çıkarırsa veya lig başladıysa 422 | FR-LGE-09 |
| Ligi silme | OWNER | `PENDING` | OWNER değilse 403, başladıysa 422 | FR-LGE-21 |
| Ligden ayrılma | MEMBER | `PENDING` (üyelik silinir) veya `ACTIVE` (`leftAt` dolar) | OWNER ise veya lig bittiyse 422, üye değilse 404 | FR-LGE-22…24 |
| Davet kodunu görme | Ligden ayrılmamış üyeler | Her durum | Üye olmayana ve ayrılana null döner | FR-LGE-11 |
| Sıralamayı görme | `LEAGUE_READ` olan herkes | Her durum | — | FR-LGE-12 |

- OWNER işlemleri `LEAGUE_CREATE`, ayrılma `LEAGUE_JOIN` kodu da ister. Kod kontrolü (403) lig içi rol kontrolünden bağımsızdır.
- Üye çıkarılınca davet kodu yenilenir, eski kod 404 verir: çıkarılan üye onunla geri giremez (FR-LGE-09). Mobil bütün lig detayını yeniden okur.
- Lig durumu API'de saate göre hesaplanır (FR-LGE-25). Mobil durumu cevaptaki `status` / `leagueStatus` alanından okur, `startAt` / `endAt`'ı cihaz saatiyle karşılaştırmaz (M27).
- İzleyici, Admin ve Piyasa Yöneticisi `LEAGUE_JOIN` olmadığı için lige katılamaz, ligleri sadece görür (M8).

## 9. Yetki değişikliğinin etkisi

| Olay | Backend | Mobil |
|---|---|---|
| Admin bir rolün yetki listesini değiştirir | Yetkiler her istekte veritabanından okunur; değişiklik o roldeki kullanıcıların bir sonraki isteğinde geçerli, yeniden giriş gerekmez (FR-ROLE-04, B3) | Etkilenen kullanıcının sıradaki yetkisiz isteği 403 alır → `/users/me` yenilenir → menü ve butonlar güncellenir. Uygulama öne gelince de `/users/me` yenilenir (M27). Kod geri eklenince bir sonraki yenilemede menü geri gelir |
| Admin bir kullanıcının rolünü değiştirir | Bir sonraki istekte geçerli (FR-USR-04) | Yukarıdakiyle aynı |
| Admin kendi rolünün yetkilerini değiştirir | Aynı | Kaydetten sonra `/users/me` hemen yenilenir (öneri) |
| Admin bir kullanıcıyı pasifleştirir veya siler | O kullanıcının elindeki token hemen geçersiz, sıradaki istek 401; yeniden giriş de 401 (FR-AUTH-11, FR-AUTH-07). Pasifleştirmede 401 mesajı "hesabınız pasif" (FR-AUTH-07 ile aynı), silinmede genel 401 mesajı | 401 yolu: token silinir, Login açılır, SnackBar'da pasifleştirmede (`1007`) backend'in mesajı, silinmede (`1005`) mobilin "Oturumun sona erdi, yeniden giriş yap" metni görünür; böylece kullanıcı neden çıkış yapıldığını görür (karar 7) |
| Admin rolünden `ROLE_MANAGE` çıkarılmaya çalışılır | 422 (FR-ROLE-05) | Kutu kilitli (öneri); yine de istek giderse 422 mesajı |
| Admin kendini pasifleştirmeye veya rolünü değiştirmeye çalışır | 422 (FR-USR-06) | Kendi satırında buton yok; istek giderse 422 mesajı |
| Sistemdeki son aktif Admin pasifleştirilmeye, silinmeye veya rolü değiştirilmeye çalışılır (ör. `USER_UPDATE` verilmiş başka bir rol tarafından) | 422 "Sistemde en az bir aktif Admin kalmalı" (FR-USR-06, S16) | Mesaj olduğu gibi gösterilir |

- **`/users/me` yenileme anları:** açılış (otomatik giriş), uygulama öne gelince (`AppLifecycleState.resumed`), her 403'ten sonra, ekran 15'te kendi rolü kaydedilince (M27). Ekran 13'te ad değişince aynı nesne `PUT /users/me` cevabında gelir.
- Yenileme periyodik değildir (Timer yok). Yetki değişikliğini demoda göstermek için: Admin Yatırımcı rolünden `ORDER_CREATE`'i çıkarır → Yatırımcı "Al"a bastığında (buton henüz görünür) 403 alır → menü ve Al butonu kaybolur → kod geri eklenir → Yatırımcı uygulamayı arka plana alıp öne getirince butonlar geri gelir (FR-ROLE-04, INV-08).

## 10. Backend tarafı (web Faz 4 için)

**JWT ve filtre:**
- Token durumsuzdur, sunucuda oturum yoktur (`SessionCreationPolicy.STATELESS`). Süre 24 saat (FR-AUTH-05). İmza anahtarı `JWT_SECRET` ortam değişkeninden okunur (NFR-SEC-02). Token'ın içinde kullanıcı kimliği (`sub`) ve süre bulunur; yetkiler token'dan okunmaz (B3).
- `JwtAuthenticationFilter` cevap yazmaz, sadece kimliği kurar ya da kurmaz; 401'i zincirin sonu (`AuthenticationEntryPoint`) üretir (web Faz 4, 22 Ara). `Authorization` başlığı yoksa istek olduğu gibi geçer. Başlık varsa token doğrulanır: geçersiz, oynanmış veya süresi dolmuşsa kimlik kurulmaz; **korunan adreste** bu 401 (`1005`, FR-AUTH-08…10) olur, **açık adreslerde** (login, register) token yok sayılır ve istek çalışır. Kullanıcı veritabanından okunur: silinmişse 401 `1005`, pasifse 401 `1007` (FR-AUTH-11).
- Giriş kuralını Spring'in hazır `DaoAuthenticationProvider`'ı değil backend'in kendi servisi (`AuthServiceImpl`) uygular. Hazır olan pasif hesabı şifreden önce denetler ve yanlış şifreyle bile hesabın var olduğunu belli ederdi. Sıra: kullanıcı yoksa veya şifre yanlışsa `1008`; şifre doğru ve hesap pasifse `1007` (FR-AUTH-06, 07).
- Hata kodları (`MessageType`): `1005` kimlik doğrulanamadı, `1007` hesap pasif ("Hesabınız pasif"), `1008` e-posta veya şifre hatalı. Üçünün de HTTP kodu 401'dir; testler ve AI ajanı hatayı Türkçe mesajla değil kodla ayırt eder (NFR-API-02). Kaynak: `borsalig-web: docs/prompts/05-kimlik-dogrulama-ve-yetki.md`.
- Şifre üst sınırı UTF-8 olarak 72 bayt, aşarsa 400 (FR-AUTH-04). Sınır olmazsa `BCryptPasswordEncoder.encode` hata fırlatır ve kayıt 500 döner.
- `User.getAuthorities()` hem `ROLE_<name>`'i hem de rolün yetki kodlarını döner (§8). Kontroller `@PreAuthorize("hasAuthority('ORDER_CREATE')")` ile yapılır (`@EnableMethodSecurity`).
- Tek güvenlik zinciri: `/api/**` korumalı, React'in statik dosyaları açık (web K1, web `PLAN.md` Faz 4). CORS açılmaz (NFR-SEC-06).
- Adres seviyesinde rol kuralı yoktur (`/api/v1/admin/**` için `hasRole` gibi). Korunan adresler zincirde sadece `authenticated()` ister, yetki kodunu her endpoint `@PreAuthorize` ile kendisi ister (NFR-SEC-08). Böylece Admin'in rol-yetki eşlemesinde yaptığı her değişiklik çalışır (FR-ROLE-04).
- 401 ve 403 de `ApiError` formatındadır: `AuthenticationEntryPoint` ve `AccessDeniedHandler` Spring'in varsayılan sayfası yerine `ApiError` döner (NFR-API-02).

**Açık adresler (tokensız, NFR-SEC-03):** `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `/actuator/health`, `/actuator/info`, `/swagger-ui/**`, `/v3/api-docs/**`, React'in statik dosyaları. Geri kalan her `/api/**` adresi tokensız 401 döner. `/api/v1/auth/**` toptan açılmaz: `POST /auth/logout` tokenlıdır, tokensız 401 (FR-AUTH-15).

**Endpoint → yetki kodu** (`requirements.md`'deki her modülün "API:" satırı ve "Yetki" sütunu). "Herkes" giriş yapmış herkes demektir (`authenticated()`, kod yok). Sahiplik ve lig içi rol serviste kontrol edilir.

| Endpoint | Yetki | Ek kontrol | FR |
|---|---|---|---|
| `POST /auth/register` | Açık | — | FR-AUTH-01…04 |
| `POST /auth/login` | Açık | — | FR-AUTH-05…07 |
| `POST /auth/logout` | Herkes | — | FR-AUTH-15 |
| `GET /users/me` | Herkes | — | FR-AUTH-12 |
| `PUT /users/me` | Herkes | — | FR-AUTH-13 |
| `PUT /users/me/password` | Herkes | Eski şifre yanlışsa 422 | FR-AUTH-14 |
| `GET /admin/users`, `GET /admin/users/{id}` | `USER_READ` | — | FR-USR-01, 02 |
| `POST /admin/users` | `USER_CREATE` | — | FR-USR-03 |
| `PUT /admin/users/{id}/role`, `PUT /admin/users/{id}/active` | `USER_UPDATE` | Kendi id'si ve son aktif Admin 422 | FR-USR-04…06 |
| `DELETE /admin/users/{id}` | `USER_DELETE` | Kendi id'si, son aktif Admin ve geçmişi olan 422 | FR-USR-06, 07 |
| `GET /admin/roles`, `GET /admin/permissions` | `ROLE_MANAGE` | — | FR-ROLE-01, 02 |
| `PUT /admin/roles/{id}/permissions` | `ROLE_MANAGE` | Admin'den `ROLE_MANAGE` çıkarma 422 | FR-ROLE-03, 05 |
| `GET /markets`, `/sectors`, `/instruments`, `/instruments/{id}`, `/instruments/{id}/prices` | Herkes | Pasif piyasayı sadece `MARKET_MANAGE` olan görür; `includeInactive=true` sadece `INSTRUMENT_UPDATE` veya `INSTRUMENT_DELETE` olana etkili, diğerlerinde yok sayılır | FR-MKT-01…05 |
| `POST/PUT/DELETE /admin/markets` | `MARKET_MANAGE` | — | FR-MKT-06…08 |
| `POST/PUT/DELETE /admin/sectors` | `MARKET_MANAGE` | — | FR-MKT-09 |
| `POST /admin/instruments` | `INSTRUMENT_CREATE` | — | FR-MKT-10 |
| `PUT /admin/instruments/{id}` | `INSTRUMENT_UPDATE` | — | FR-MKT-11 |
| `DELETE /admin/instruments/{id}` | `INSTRUMENT_DELETE` | Geçmişi olan 422 | FR-MKT-12 |
| `POST /admin/market-events`, `POST /admin/simulator/pause`, `POST /admin/simulator/resume`, `GET /admin/simulator` | `MARKET_EVENT_TRIGGER` | — | FR-SIM-08…10 |
| `POST /orders` | `ORDER_CREATE` | Portföy sahipliği | FR-TRD-01…16, 19, 25, 26, 29 |
| `GET /orders?portfolioId=` (`&status=`) | `PORTFOLIO_READ` | Portföy sahipliği. `status` isteğe bağlı (`PENDING`, `FILLED`, `REJECTED`, `CANCELLED`), bilinmeyen değer 400 | FR-TRD-18 |
| `POST /orders/{id}/cancel` | `ORDER_CANCEL` | Emir sahipliği, `PENDING` değilse 422 | FR-TRD-22, 23 |
| `GET /portfolios` (`?leagueId=`) | `PORTFOLIO_READ` | Sadece kendi portföyleri | FR-PRT-02 |
| `GET /portfolios/{id}`, `GET /portfolios/{id}/trades` | `PORTFOLIO_READ` | Sahiplik | FR-PRT-03…07 |
| `GET /leagues`, `GET /leagues/{id}`, `GET /leagues/{id}/ranking` | `LEAGUE_READ` | `inviteCode` sadece ayrılmamış üyeye, diğerlerine null | FR-LGE-10…14, 16 |
| `POST /leagues` | `LEAGUE_CREATE` | — | FR-LGE-01, 02 |
| `PUT /leagues/{id}` | `LEAGUE_CREATE` | OWNER, `PENDING` | FR-LGE-07, 08 |
| `DELETE /leagues/{id}` | `LEAGUE_CREATE` | OWNER, `PENDING` | FR-LGE-21 |
| `DELETE /leagues/{id}/members/{userId}` | `LEAGUE_CREATE` | OWNER, `PENDING`, kendini değil | FR-LGE-09 |
| `POST /leagues/join` | `LEAGUE_JOIN` | — | FR-LGE-03…06 |
| `POST /leagues/{id}/leave` | `LEAGUE_JOIN` | Üyelik, OWNER değil, bitmemiş | FR-LGE-22…24 |
| `GET /watchlists`, `POST /watchlists` | `WATCHLIST_MANAGE` | Kendi listeleri | FR-WCH-01, 02 |
| `PUT/DELETE /watchlists/{id}`, `POST /watchlists/{id}/items`, `DELETE /watchlists/{id}/items/{instrumentId}` | `WATCHLIST_MANAGE` | Sahiplik | FR-WCH-03…07 |
| `GET /alerts`, `POST /alerts` | `ALERT_MANAGE` | Kendi alarmları | FR-ALR-01, 06 |
| `DELETE /alerts/{id}` | `ALERT_MANAGE` | Sahiplik | FR-ALR-07, 08 |
| `GET /notifications`, `PUT /notifications/read-all`, `DELETE /notifications/read`, `GET /notifications/unread-count` | Herkes | Kendi bildirimleri | FR-NTF-01, 03, 04, 08 |
| `PUT /notifications/{id}/read`, `DELETE /notifications/{id}` | Herkes | Sahiplik | FR-NTF-02, 07 |
| `GET /announcements` | Herkes | — | FR-ANN-01 |
| `POST /announcements` | `ANNOUNCEMENT_CREATE` | — | FR-ANN-02 |
| `PUT /announcements/{id}` | `ANNOUNCEMENT_UPDATE` | — | FR-ANN-03 |
| `DELETE /announcements/{id}` | `ANNOUNCEMENT_DELETE` | — | FR-ANN-04 |
| `GET /admin/reports` | `REPORT_READ` | — | FR-RPT-01…03 |
| `/api/test/**` (lig bitirme, fiyat, saat, bekleyen emirler) | Herkes (öneri) | Sadece `test` ve `ci` profilinde var, canlıda 404 | NFR-SEC-04, FR-LGE-19, NFR-TST-01…03 |

`/admin/users`, `/admin/roles` ve `/admin/permissions` web Faz 8'de yazıldı (24 Ara, web `40510e8`, `f56603a`); adresleri ve yetki kodları tablodaki gibidir. Böylece tablodaki bütün `/api/v1` adresleri canlıdadır.

Bütün yollar `/api/v1` altındadır (test endpoint'leri hariç). Kontrol sırası (öneri): token (401) → yetki kodu (403) → kayıt var mı (404) → sahiplik veya OWNER (403) → validasyon (400) → iş kuralı (422). Birden fazla sorunlu istekte hangi kodun döneceği tanımlı değildir, testler tek sorunlu istekle yazılır.

**Web'e iletilenler** (mobil `PLAN.md` B18, 21 Ara'da web gereksinimlerine işlendi):

| # | Konu | Web'deki karşılığı |
|---|---|---|
| 1 | `BorsaLig.md` §15 taslağında `/api/v1/admin/**` için `hasAnyRole("ADMIN", "MARKET_MANAGER")` URL kuralı vardı. FR-ROLE-04 ile çelişiyordu: Admin bir `/admin/**` yetkisini (ör. `REPORT_READ`) Yatırımcı'ya verse URL kuralı yine 403 dönerdi | Yeni NFR-SEC-08: adreste rol kuralı yok, her endpoint kendi kodunu `@PreAuthorize("hasAuthority('…')")` ile ister. Yatırımcı rolüne `REPORT_READ` verilince `GET /admin/reports` 200. §14 ve §15 taslağı düzeltildi |
| 2 | Aynı taslakta `/api/v1/auth/**` toptan açıktı, `logout` da tokensız çalışırdı | NFR-SEC-03, FR-AUTH-15: sadece `register` ve `login` açık, tokensız `logout` 401 |
| 3 | Pasifleştirilen kullanıcının token'ıyla gelen istekteki 401 mesajı | FR-AUTH-11: mesaj FR-AUTH-07 ile aynı ("hesabınız pasif"). Silinen kullanıcı genel 401 mesajı alır |

## 11. Güvenlik notları ve riskler

| Risk | Etki | Önlem |
|---|---|---|
| Çalınan token 24 saat geçerli (S7) | Saldırgan kullanıcı adına istek atabilir | Token sadece `flutter_secure_storage`'da (Android Keystore tabanlı şifreleme). Loglanmaz. Pasifleştirme token'ı hemen geçersiz kılar (FR-AUTH-11), Admin şüpheli hesabı pasifleştirebilir |
| Cihazda veri | Telefon başkasının eline geçerse | Şifre saklanmaz. Kullanıcı ve yetki bilgisi bellekte. Çıkışta token silinir ve provider'lar temizlenir |
| Düz HTTP | Token ağda açık gider | Canlı adres HTTPS. Cleartext izni sadece `android/app/src/debug/AndroidManifest.xml`'de (yerel backend denemesi için); release derlemede yok |
| Gizli butona güvenmek | Yetkisiz işlem | Görünürlük sadece arayüz içindir. Her endpoint backend'de `@PreAuthorize` ile korunur, AI test ajanı doğrudan istekle dener (NFR-SEC-05, NFR-SEC-08, INV-08) |
| Geliştirici modu | Release'te açık kalırsa kullanıcı yetkisiz ekranları görür | Sadece `kDebugMode`; release derlemede kod yolu yok. Açık olsa bile backend 403 döner |
| Test endpoint'leri | Canlıda fiyat veya saat değiştirilebilir | Controller canlı profilde hiç oluşmaz, istek 404 (NFR-SEC-04). Mobil bu adresleri hiç çağırmaz |
| Hata mesajında iç ayrıntı | Saldırgana bilgi | 500 cevabı genel mesaj (NFR-SEC-07). Mobil `ApiError.message` ve kendi sabit metinleri dışında bir şey göstermez |
| Kullanıcı numaralandırma | E-postanın kayıtlı olup olmadığı anlaşılır | Login'de aynı mesaj (FR-AUTH-06). Register'daki 409 bu bilgiyi verir; kabul edilen risk (kayıt formunun doğası) |
| Yetki listesi gecikmesi | Yetkisi kalkan kullanıcı butonu bir süre görür | Sıradaki istek 403 alır, menü yenilenir (bölüm 9). Asıl kontrol backend'de |

## 12. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar (AGENTS PDD kuralı 4). Mobil testlerde sahte repository `overrideWithValue` ile verilir. Mobile özel davranışların `FR-MOB` numaraları `02-functional-requirements.md`'de (P-2.7) verilir; o zamana kadar aşağıdaki en yakın ortak numara kullanılır ve 02 yazılınca güncellenir.

**Mobil (Faz 3 ve sonrası, `test/`):**

| Test | Tür | Beklenen |
|---|---|---|
| FR-AUTH-04 Geçersiz e-posta, 8 karakterden kısa veya 72 bayttan uzun şifre ya da boş adla kayıt formu gönderilmez | Widget | Alan hataları görünür, repository çağrılmaz. Sınır bayt: 36 Türkçe harf (72 bayt) geçer, 37 (74 bayt) geçmez; 72 ASCII karakter geçer |
| FR-AUTH-05 Başarılı girişte token yazılır ve Dashboard açılır | Provider + router | `TokenStorage`'da token var, route `/dashboard` |
| FR-AUTH-06 Login cevabındaki 401 form hatasıdır, oturum kapatma yoluna girmez | Provider | Mesaj formda, `TokenStorage.delete` çağrılmaz, route Login'de kalır |
| FR-AUTH-12 Açılışta token varsa `/users/me` ile otomatik giriş yapılır | Provider + router | Route `/dashboard`, `permissions[]` bellekte |
| FR-AUTH-12 Açılışta ağ hatası token'ı silmez | Provider | Hata durumu, "Tekrar dene"; token duruyor |
| FR-AUTH-10 Korunan istekte 401 token'ı siler ve Login'e götürür | ApiClient + provider | Token silindi, route `/login`. SnackBar: `1005`'te "Oturumun sona erdi, yeniden giriş yap", `1007`'de backend mesajı |
| FR-AUTH-14 Şifre değiştirmede 422 oturumu kapatmaz | Widget | Eski şifre alanında mesaj, token duruyor |
| FR-AUTH-15 Çıkış, logout isteği başarısız olsa da token'ı siler | Provider | Token silindi, provider'lar temizlendi, route `/login` |
| FR-TRD-17 Yetkisiz kullanıcı emir ekranına route'tan giremez | Router | İzleyici `/orders/new` → `/dashboard` + SnackBar |
| FR-TRD-17 PermissionGate kodu olmayan kullanıcıya Al butonunu göstermez | Widget | İzleyici: buton yok; Yatırımcı: buton var |
| FR-TRD-17 Geliştirici modunda gizli buton görünür ve 403 mesajı gösterilir | Widget (debug) | Buton "geliştirici" işaretli; sahte repository 403 → SnackBar, oturum açık |
| FR-ROLE-04 403 sonrası `/users/me` yenilenir ve menü güncellenir | Provider + widget | Yeni `permissions[]` ile Portföy sekmesi kaybolur |
| FR-ROLE-01 Dört rol dört farklı menü görür | Widget | Bölüm 6'daki dört rol tablosu |
| FR-LGE-11 Davet kodu sadece doluysa (üyeye) görünür | Widget | `inviteCode` boşken alan yok |
| FR-LGE-23 Ligden ayrılmış üyeye "Ligden ayrıl" butonu gösterilmez | Widget | `myRole` = `MEMBER`, `leftAt` dolu ve `ACTIVE`: yok (`myRole` ayrılan üyede de `MEMBER` kalır) |
| FR-LGE-24 OWNER'a "Ligden ayrıl" butonu gösterilmez | Widget | OWNER: yok; MEMBER, `leftAt` boş ve `ACTIVE`: var |
| FR-USR-06 Admin kendi satırında rol değiştir, pasifleştir ve sil butonlarını görmez | Widget | Kendi satırında yok, diğerlerinde var |

**Backend (web, `requirements.md` numaralarıyla):**

| Gereksinim | Test | Web fazı |
|---|---|---|
| FR-AUTH-01…07, 12…15 | Kayıt, giriş, `/users/me`, şifre değiştirme, çıkış integration testleri | 4 |
| FR-AUTH-08…11 | Tokensız, oynanmış, süresi dolmuş (Clock), pasifleştirilen kullanıcının token'ı 401 | 4 |
| NFR-SEC-01 | `password_hash` `$2` ile başlar, cevaplarda yok | 4 |
| NFR-SEC-03 | Açık adresler tokensız 200, diğer `/api/**` 401 | 4 |
| NFR-SEC-04 | Canlı profilde `/api/test/**` 404 | 5 |
| NFR-API-02 | 401 ve 403 cevabı `ApiError` formatında | 4 |
| FR-USR-08, FR-ROLE-06 | Yönetim endpoint'leri Admin dışı rollerle 403 | 8 |
| FR-ROLE-04, FR-USR-04 | Yetki ve rol değişikliği aynı token'la bir sonraki istekte geçerli | 4 (mekanizma), 8 (gerçek yönetim adresleriyle, `AuthorizationTest`) |
| NFR-SEC-08 | Yatırımcı rolüne `REPORT_READ` verilince `GET /admin/reports` 200, geri alınınca 403 (adreste rol kuralı yok) | 4 (mekanizma), 8 (`GET /admin/reports` ile, `AuthorizationTest`) |
| FR-AUTH-15, NFR-SEC-03 | Tokensız `POST /auth/logout` 401 | 4 |
| FR-ROLE-05, FR-USR-06 | Admin'in kendini kilitleyen işlemleri ve son aktif Admin'i kaldıran işlemler 422 | 8 |
| FR-MKT-13, FR-SIM-11, FR-TRD-17, FR-PRT-08, FR-LGE-20, FR-WCH-08, FR-ALR-09, FR-ANN-05, FR-RPT-04 | Her modülün "yetkisi olmayan kullanıcı" testi | 5–8 |
| INV-07 | İki Yatırımcı ile bütün sahiplik endpoint'leri 403, A'nın verisi değişmez | 6–8, AI ajanı |
| INV-08 | İzleyici, Admin ve Piyasa Yöneticisi ile `POST /orders` 403; yetki kaldırılıp geri eklenince 403 → 200 | 4 (mekanizma), 6, 8 (gerçek yönetim adresleriyle, `AuthorizationTest`), AI ajanı |

Web Faz 4–8 testleri yazıldı ve yeşil (24 Ara). AI ajanı henüz yazılmadı.

Elle yapılan senaryolar (emülatörde 4 rolle giriş, yetki değişikliği demosu, geliştirici modu) `docs/test-plan.md`'ye Faz 7'de yazılır.
