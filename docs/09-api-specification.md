---
tags: [borsalig, mobil, pdd, api]
---

# 09 – API şartnamesi

Mobilin kullandığı `/api/v1` sözleşmesi: hangi ekran hangi adresi çağırır, ne gönderir, ne alır, hangi hatayı görür. Model (`fromJson` / `toJson`), repository ve hata çözümlemesi bu dosyadan yazılır.

**Kaynaklar:** Canlı şema `https://borsalig.onrender.com/v3/api-docs` (30 Ara 2026, 66 endpoint; 31 Ara'da iki bildirim silme adresiyle 68). Şemada olmayan bilgiler (null olabilme, kısıtlar, hata mesajları, sıralama) `borsalig-web` kodundan okundu (`dto`, `service/impl`, `handler`, `exception`; web `3b62068`; bildirim silme `0d3e96e`). Hata örnekleri canlı sunucunun gerçek cevaplarıdır.

**Diğer dosyalarla sınır:** Hangi HTTP durumunda mobilin ne yapacağı [06](06-authentication-authorization.md) bölüm 4'te, ekranların davranışı [02](02-functional-requirements.md)'de, `ApiClient`'ın yapısı [03](03-technical-architecture.md)'tedir. Burada tekrar edilmez.

## 1. Genel

| Konu | Kural |
|---|---|
| Taban adres | Canlı: `https://borsalig.onrender.com/api/v1`. Koda yazılmaz, `--dart-define=API_BASE_URL` ile verilir ([08](08-deployment.md)) |
| Kimlik | `Authorization: Bearer <token>`. Tokensız çalışan iki adres vardır: `POST /auth/register` ve `POST /auth/login` |
| Gövde | JSON, `Content-Type: application/json`. Gövdesi olmayan `POST` ve `PUT` isteklerinde gövde gönderilmez (bölüm 5'te yazılı) |
| Başarı kodu | Her başarılı istek 200 döner. 201 ve 204 kullanılmaz |
| Zaman | `2026-12-21T10:00:00`: İstanbul saati, `Z` ve ofset yok (NFR-API-08). Dönüştürülmeden gösterilir (M27). Gönderilirken de aynı biçimdedir: Dart'ta UTC olmayan `DateTime` kullanılır, yoksa sona `Z` gelir ve 400 alınır |
| Saat | `10:00:00` (`openTime`, `closeTime`). Ekranda ilk beş karakteri gösterilir |
| Para | JSON sayısı, 2 ondalık: nakit, tutar, komisyon, kâr/zarar (NFR-API-07) |
| Fiyat | JSON sayısı, 4 ondalık: `currentPrice`, `price`, `avgCost`, `targetPrice` |
| Oran ve yüzde | `commissionRate` orandır (`0.002` = binde 2). `profitLossPercent` ve `percent` yüzdedir (`2.88` = %2,88) |
| Dart'ta sayı | `(json['price'] as num).toDouble()`. `as double` yazılmaz: tam sayı gelen değerde çöker. Hesap yapılmaz, sadece gösterilir |
| Sabit değerler | İngilizce, büyük harf metin (bölüm 6). Sayı olarak gönderilirse 400 alınır |
| Sözleşme | Alanlar değişmez ve silinmez, sadece yenisi eklenir (NFR-API-03). `fromJson` bilmediği alanı yok sayar |

## 2. Zarflar

**Başarı (`RootEntity`).** Asıl içerik `data`'dadır. Tek kayıtta nesne, sayfasız listede dizi, içerik dönmeyen işlemlerde null olur.

```json
{ "result": true, "data": { "count": 3 } }
```

**Sayfa.** `GET` ile okunan ve bölüm 5'te "sayfası" yazan cevaplarda `data` şudur:

```json
{ "result": true, "data": { "content": [], "page": 0, "size": 20, "totalElements": 45, "totalPages": 3 } }
```

`page` 0'dan başlar (varsayılan 0, en fazla 1.000.000). `size` 1–100 arasındadır, varsayılan 20. Aralık dışı değer 400 alır. Son sayfa: `page + 1 >= totalPages`. Kayıt yoksa `totalPages` 0'dır.

**Hata (`ApiError`).** Bütün 4xx ve 5xx cevapları bu biçimdedir. Aşağıdaki örnek gerçek cevaptır, sadece `hostName` kısaltıldı:

```json
{
  "status": 401,
  "exception": {
    "hostName": "sunucu-adi",
    "path": "/api/v1/users/me",
    "createTime": "2026-12-30T18:04:50",
    "code": "1005",
    "message": "Kimlik doğrulaması gerekli"
  }
}
```

`message` iki tipte gelir, `ApiClient` ikisini de çözer:

- **Düz metin:** 400 dışındaki bütün hatalar ve bazı 400'ler (ör. bozuk JSON'da "İstek gövdesi okunamadı").
- **Alan listesi:** form hatası olan 400'ler. `field` istekteki alanın adıdır. Aynı alanda birden fazla hata tek satırda ", " ile birleşir.

```json
{
  "status": 400,
  "exception": {
    "hostName": "sunucu-adi",
    "path": "/api/v1/auth/login",
    "createTime": "2026-12-30T18:04:52",
    "code": "1002",
    "message": [
      { "field": "email", "message": "E-posta boş olamaz" },
      { "field": "password", "message": "Şifre boş olamaz" }
    ]
  }
}
```

## 3. Hata kodları

`exception.code` web'deki `MessageType`'tır. Mobil kararını HTTP durumuna göre verir, kod sadece 401'de mesajı seçmek için okunur. Durumlara göre davranış [06](06-authentication-authorization.md) bölüm 4'tedir.

| Kod | HTTP | Anlamı ve varsayılan mesajı | Nerede çıkar |
|---|---|---|---|
| `1001` | 404 | Kayıt bulunamadı | Yolda, gövdede veya `portfolioId` parametresinde olmayan id. Olmayan adres de bu kodu alır ("Adres bulunamadı") |
| `1002` | 400 | Geçersiz istek | Form hatası, yanlış tip, aralık dışı `page`/`size`/`limit`, bozuk JSON |
| `1003` | 409 | Kayıt çakışması | Benzersizlik (e-posta, sembol, liste adı, lig üyeliği) ve eşzamanlı değişiklik: "Bu kayıt aynı anda başka bir işlemle değişti, lütfen tekrar deneyin" |
| `1004` | 422 | İş kuralı ihlali | Yetersiz bakiye, başlamış lig, eski şifre yanlış … Mesaj her zaman nedeni yazar |
| `1005` | 401 | Kimlik doğrulaması gerekli | Token yok, geçersiz, süresi dolmuş veya kullanıcı silinmiş |
| `1006` | 403 | Bu işlem için yetkiniz yok | Yetki kodu yok ya da kayıt başkasının |
| `1007` | 401 | Hesabınız pasif | Girişte ve eldeki token'la atılan istekte |
| `1008` | 401 | E-posta veya şifre hatalı | Sadece `POST /auth/login` |
| `9999` | 500 | Genel bir hata oluştu | Beklenmeyen hata |

**Ortak hatalar.** Bölüm 5'teki tablolarda yazılmaz, her endpoint dönebilir: girdi hatasında 400 (`1002`), tokensız veya geçersiz token'da 401 (`1005`, `1007`), yetki kodu yoksa 403 (`1006`). Geçersiz bir `/api/**` adresi tokensız 401, token'la 404 döner.

**Emir ret nedenleri (422, `POST /orders`).** Metin `rejectReason` alanına da yazılır ve olduğu gibi gösterilir: "Bu varlık pasif, emir verilemez" · "Bu varlığın piyasası pasif, emir verilemez" · "Lig bitti, emir verilemez" · "Lig henüz başlamadı, emir verilemez" · "Bu ligden ayrıldınız, emir verilemez" · "Bu ligde bu piyasada işlem yapılamaz" · "İşlem tutarı en az 0,01 TL olmalı" · "Yetersiz bakiye: kullanılabilir nakit bu alıma yetmiyor" · "Yetersiz adet: elinizde satılabilir bu kadar adet yok".

## 4. Ekran → endpoint tablosu

Sıra, ekranın çağırdığı sıradır. "→" bir öncekinin sonucuna bağlı isteği, "+" aynı anda atılabilenleri gösterir. Yetki koşulu olan istek, yetki yoksa hiç atılmaz.

| Ekran | Açılışta | İşlemlerde |
|---|---|---|
| Açılış | Token varsa `GET /users/me` | — |
| Ana iskelet (alt menü, zil) | `GET /notifications/unread-count` (FR-MOB-11) | Öne gelince ve her 403'te `GET /users/me` |
| 1 Login | — | `POST /auth/login` |
| 2 Register | — | `POST /auth/register` |
| 3 Dashboard | `GET /markets` + `GET /announcements?size=3` + `GET /portfolios` → `GET /portfolios/{id}` (`PORTFOLIO_READ`) + `GET /leagues?scope=mine` (`LEAGUE_JOIN` yoksa `all`) → süren en fazla 3 lig için `GET /leagues/{id}/ranking` (`LEAGUE_READ`) + `GET /watchlists` (`WATCHLIST_MANAGE`) + `GET /admin/reports` (`REPORT_READ`) | — |
| 3 Duyurular, duyuru detayı | `GET /announcements?page=` (detay listeden gelen kaydı gösterir) | — |
| 4 Piyasalar | `GET /markets` + `GET /sectors` + `GET /instruments` | Süzgeç, arama ve sayfa: `GET /instruments?market=&sector=&q=&page=` |
| 5 Varlık detayı | `GET /instruments/{id}` + `GET /markets` + `GET /instruments/{id}/prices?limit=` | Aralık değişince `GET /instruments/{id}/prices?limit=` |
| 5 Takip listesine ekle | `GET /watchlists` | `POST /watchlists/{id}/items`, yeni liste için `POST /watchlists` |
| 5, 18 Alarm kur | `GET /instruments/{id}` | `POST /alerts` |
| 6 Emir ver | `GET /instruments/{id}` + `GET /markets` + `GET /portfolios` → `GET /portfolios/{id}` | `POST /orders` |
| 6 Emir sonucu | — (`POST /orders` cevabını gösterir) | — |
| 7 Emirlerim | `GET /portfolios` → `GET /orders?portfolioId=` | Durum süzgeci `GET /orders?portfolioId=&status=`; `POST /orders/{id}/cancel` |
| 7 İşlem geçmişi | `GET /portfolios/{id}/trades` | — |
| 8 Portföy | `GET /portfolios` → `GET /portfolios/{id}` | — |
| 9 Ligler | `GET /leagues?scope=mine` (`LEAGUE_JOIN` yoksa `all`) | Sekme değişince `GET /leagues?scope=all` |
| 9 Koduyla katıl | — | `POST /leagues/join` |
| 10 Lig oluştur / düzenle | `GET /markets`, düzenlemede ayrıca `GET /leagues/{id}` | `POST /leagues`, `PUT /leagues/{id}`, düzenlemede `DELETE /leagues/{id}/members/{userId}` |
| 11 Lig detayı ve sıralama (başlamamış ve biten lig dahil) | `GET /leagues/{id}` + `GET /leagues/{id}/ranking` | `DELETE /leagues/{id}/members/{userId}`, `DELETE /leagues/{id}`, `POST /leagues/{id}/leave` |
| 12 Bildirimler | `GET /notifications?page=` | `PUT /notifications/{id}/read`, `PUT /notifications/read-all`, `DELETE /notifications/{id}`, `DELETE /notifications/read` → `GET /notifications/unread-count` |
| 13 Profil | `GET /users/me` | `PUT /users/me` (cevap `GET /users/me` ile aynı nesne, yeniden okunmaz); `POST /auth/logout` |
| 13 Şifre değiştir | — | `PUT /users/me/password` |
| 14 Kullanıcı yönetimi | `GET /admin/users?q=&role=&page=` | — |
| 14 Kullanıcı detayı | `GET /admin/users/{id}` | `PUT /admin/users/{id}/role`, `PUT /admin/users/{id}/active`, `DELETE /admin/users/{id}` |
| 14 Kullanıcı ekle | — | `POST /admin/users` |
| 15 Rol ve yetki yönetimi | `GET /admin/roles` + `GET /admin/permissions` | `PUT /admin/roles/{id}/permissions` → `GET /users/me` |
| 16 Varlıklar | `GET /instruments?includeInactive=true` + `GET /markets` + `GET /sectors` | `DELETE /admin/instruments/{id}` |
| 16 Varlık ekle / düzenle | `GET /markets` + `GET /sectors` | `POST /admin/instruments`, `PUT /admin/instruments/{id}` |
| 16 Piyasa olayı | `GET /admin/simulator` + `GET /markets` + `GET /sectors` | `POST /admin/simulator/pause`, `POST /admin/simulator/resume`, `POST /admin/market-events` |
| 16 Duyurular, duyuru yaz / düzenle | `GET /announcements?page=` | `POST /announcements`, `PUT /announcements/{id}`, `DELETE /announcements/{id}` |
| 17 İzleme listesi | `GET /watchlists` | `POST /watchlists`, `PUT /watchlists/{id}`, `DELETE /watchlists/{id}`, `DELETE /watchlists/{id}/items/{instrumentId}`, "Geri al" için `POST /watchlists/{id}/items` |
| 18 Fiyat alarmları | `GET /alerts?page=` | `DELETE /alerts/{id}` |
| 19 Ayarlar | — (API çağrısı yok) | — |
| 20 İstatistikler ve raporlar | `GET /admin/reports` | — |


## 5. Endpoint'ler

Yollar taban adrese eklenir. "Herkes" giriş yapmış herkestir. **Hatalar** sütunu sadece o endpoint'e özgü olanları yazar; her endpoint ayrıca bölüm 3'teki ortak hataları (400, 401, 403) dönebilir. Örneklerdeki değerler örnektir, gerçek kayıt değildir. `page` ve `size` kuralı bölüm 2'dedir.

### 5.1 Kimlik ve profil (AUTH)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `POST /auth/register` | Hesap açar ve giriş yapar | Açık | gövde `DtoRegisterIU` | `DtoAuth` | 409 "Bu e-posta kayıtlı" | FR-AUTH-01…04 |
| `POST /auth/login` | Giriş yapar | Açık | gövde `DtoLoginIU` | `DtoAuth` | 401 `1008` "E-posta veya şifre hatalı" · 401 `1007` "Hesabınız pasif" | FR-AUTH-05…07 |
| `POST /auth/logout` | Çıkış | Herkes | — | null | — | FR-AUTH-15 |
| `GET /users/me` | Oturumdaki kullanıcı ve yetkileri | Herkes | — | `DtoUser` | — | FR-AUTH-12 |
| `PUT /users/me` | Görünen adı değiştirir | Herkes | gövde `DtoProfileIU` | `DtoUser` | — | FR-AUTH-13 |
| `PUT /users/me/password` | Şifreyi değiştirir | Herkes | gövde `DtoPasswordIU` | null | 422 "Eski şifre yanlış" | FR-AUTH-14 |

- `POST /auth/register`: Rol her zaman `INVESTOR` olur (B4). Token gönderilmez.
- `POST /auth/login`: Bu 401 oturum kapatmaz, form hatasıdır (M27).
- `POST /auth/logout`: Token sunucuda geçerli kalır (S7), mobil cihazdan siler.
- `GET /users/me`: Açılışta, öne gelince ve her 403'te okunur (FR-MOB-06).
- `PUT /users/me/password`: Oturum açık kalır.

**İstek `DtoRegisterIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `email` | metin | evet | E-posta biçimi, en fazla 254 karakter |
| `password` | metin | evet | En az 8 karakter, UTF-8 olarak en fazla 72 bayt |
| `displayName` | metin | evet | 1–50 karakter |

```json
{
  "email": "elif@example.com",
  "password": "<şifre>",
  "displayName": "Elif Demir"
}
```

**İstek `DtoLoginIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `email` | metin | evet | Boş olamaz |
| `password` | metin | evet | Boş olamaz; uzunluğa bakılmaz |

```json
{
  "email": "elif@example.com",
  "password": "<şifre>"
}
```

**İstek `DtoProfileIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `displayName` | metin | evet | 1–50 karakter |

```json
{
  "displayName": "Elif D."
}
```

**İstek `DtoPasswordIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `oldPassword` | metin | evet | Boş olamaz |
| `newPassword` | metin | evet | En az 8 karakter, en fazla 72 bayt |

```json
{
  "oldPassword": "<eski şifre>",
  "newPassword": "<yeni şifre>"
}
```

**Cevap `DtoAuth`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `token` | metin | hayır | JWT, 24 saat geçerli |
| `expiresAt` | zaman | hayır | Cihaz saatiyle karşılaştırılmaz (M27) |
| `user` | `DtoUser` | hayır | — |

```json
{
  "token": "<token>",
  "expiresAt": "2026-12-31T10:00:00",
  "user": {
    "id": 12,
    "email": "elif@example.com",
    "displayName": "Elif Demir",
    "role": "INVESTOR",
    "permissions": ["ALERT_MANAGE", "LEAGUE_CREATE", "LEAGUE_JOIN", "LEAGUE_READ", "ORDER_CANCEL", "ORDER_CREATE", "PORTFOLIO_READ", "WATCHLIST_MANAGE"]
  }
}
```

**Cevap `DtoUser`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `email` | metin | hayır | — |
| `displayName` | metin | hayır | — |
| `role` | `RoleName` | hayır | Sadece etiket için; karar `permissions` ile verilir (M6) |
| `permissions` | metin listesi | hayır | Yetki kodları, alfabetik |

### 5.2 Kullanıcı yönetimi (USR)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /admin/users` | Kullanıcıları listeler | `USER_READ` | `q` ad veya e-posta · `role` bir `RoleName` · `page`, `size` | `DtoAdminUser` sayfası | — | FR-USR-01, 02 |
| `GET /admin/users/{id}` | Tek kullanıcı | `USER_READ` | — | `DtoAdminUser` | 404 "Kullanıcı bulunamadı" | FR-USR-02 |
| `POST /admin/users` | Kullanıcı ekler | `USER_CREATE` | gövde `DtoUserCreateIU` | `DtoAdminUser` | 404 "Rol bulunamadı" · 409 "Bu e-posta kayıtlı" | FR-USR-03 |
| `PUT /admin/users/{id}/role` | Rolü değiştirir | `USER_UPDATE` | gövde `DtoUserRoleIU` | `DtoAdminUser` | 404 · 422 kendi hesabı veya son aktif Admin | FR-USR-04, 06 |
| `PUT /admin/users/{id}/active` | Pasifleştirir veya aktifleştirir | `USER_UPDATE` | gövde `DtoUserActiveIU` | `DtoAdminUser` | 404 · 422 kendi hesabı veya son aktif Admin | FR-USR-05, 06 |
| `DELETE /admin/users/{id}` | Kullanıcıyı siler | `USER_DELETE` | — | null | 404 · 422 kendi hesabı, son aktif Admin veya geçmişi olan kullanıcı | FR-USR-06, 07 |

- `GET /admin/users`: Yeniden eskiye.

**İstek `DtoUserCreateIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `email` | metin | evet | E-posta biçimi, en fazla 254 karakter |
| `password` | metin | evet | En az 8 karakter, en fazla 72 bayt |
| `displayName` | metin | evet | 1–50 karakter |
| `role` | `RoleName` | evet | Olmayan rol 404 |

```json
{
  "email": "yeni@example.com",
  "password": "<şifre>",
  "displayName": "Yeni Kullanıcı",
  "role": "VIEWER"
}
```

**İstek `DtoUserRoleIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `role` | `RoleName` | evet | Olmayan rol 404 |

```json
{
  "role": "VIEWER"
}
```

**İstek `DtoUserActiveIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `active` | doğru/yanlış | evet | — |

```json
{
  "active": false
}
```

**Cevap `DtoAdminUser`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `email` | metin | hayır | — |
| `displayName` | metin | hayır | — |
| `role` | `RoleName` | hayır | — |
| `active` | doğru/yanlış | hayır | false ise "Pasif" |
| `createdAt` | zaman | hayır | Kayıt zamanı |

```json
{
  "id": 31,
  "email": "onur@example.com",
  "displayName": "Onur Çelik",
  "role": "INVESTOR",
  "active": true,
  "createdAt": "2026-12-15T13:22:00"
}
```

### 5.3 Roller ve yetkiler (ROLE)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /admin/roles` | Dört rol ve yetkileri | `ROLE_MANAGE` | — | `DtoRole` listesi | — | FR-ROLE-01 |
| `GET /admin/permissions` | 22 yetki kodu ve açıklaması | `ROLE_MANAGE` | — | `DtoPermission` listesi | — | FR-ROLE-02 |
| `PUT /admin/roles/{id}/permissions` | Rolün yetki listesini değiştirir | `ROLE_MANAGE` | gövde `DtoRolePermissionsIU` | `DtoRole` | 404 "Rol bulunamadı" · 422 "Admin rolünden ROLE_MANAGE yetkisi çıkarılamaz" | FR-ROLE-03, 05 |

- `PUT /admin/roles/{id}/permissions`: Liste eskisinin yerine geçer, fark gönderilmez.

**İstek `DtoRolePermissionsIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `permissions` | metin listesi | evet | Rolün yeni listesinin tamamı; bilinmeyen kod 400 |

```json
{
  "permissions": ["LEAGUE_READ", "PORTFOLIO_READ"]
}
```

**Cevap `DtoRole`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `name` | `RoleName` | hayır | — |
| `permissions` | metin listesi | hayır | Yetki kodları, alfabetik |

```json
{
  "id": 3,
  "name": "INVESTOR",
  "permissions": ["ORDER_CREATE", "PORTFOLIO_READ"]
}
```

**Cevap `DtoPermission`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `code` | metin | hayır | — |
| `description` | metin | hayır | Türkçe açıklama |

```json
{
  "code": "ORDER_CREATE",
  "description": "Emir verme"
}
```

### 5.4 Piyasa ve varlık (MKT)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /markets` | Piyasalar ve açık/kapalı durumu | Herkes | — | `DtoMarket` listesi | — | FR-MKT-01 |
| `GET /sectors` | Sektörler | Herkes | — | `DtoSector` listesi | — | FR-MKT-02 |
| `GET /instruments` | Varlıkları arar ve süzer | Herkes | `market` piyasa **kodu** · `sector` sektör **id**'si · `q` sembol veya ad · `includeInactive` · `page`, `size` | `DtoInstrument` sayfası | — | FR-MKT-03 |
| `GET /instruments/{id}` | Tek varlık | Herkes | — | `DtoInstrument` | 404 "Varlık bulunamadı" | FR-MKT-04 |
| `GET /instruments/{id}/prices` | Fiyat geçmişi | Herkes | `limit` 1–1000, varsayılan 100 | `DtoPrice` listesi | 404 "Varlık bulunamadı" | FR-MKT-05 |
| `POST /admin/instruments` | Varlık ekler | `INSTRUMENT_CREATE` | gövde `DtoInstrumentCreateIU` | `DtoInstrument` | 404 piyasa veya sektör yok · 409 "Bu sembol kayıtlı" | FR-MKT-10 |
| `PUT /admin/instruments/{id}` | Ad, sektör ve aktiflik | `INSTRUMENT_UPDATE` | gövde `DtoInstrumentUpdateIU` | `DtoInstrument` | 404 varlık veya sektör yok | FR-MKT-11 |
| `DELETE /admin/instruments/{id}` | Varlığı siler | `INSTRUMENT_DELETE` | — | null | 404 · 422 emri, pozisyonu, alarmı veya izleme kaydı olan varlık | FR-MKT-12 |

- `GET /sectors`: Ada göre sıralı.
- `GET /instruments`: Sembole göre sıralı. `includeInactive=true` sadece `INSTRUMENT_UPDATE` veya `INSTRUMENT_DELETE` olana etki eder, diğerlerinde yok sayılır (B19).
- `GET /instruments/{id}/prices`: Son `limit` kayıt, eskiden yeniye.
- `PUT /admin/instruments/{id}`: Üç alan birlikte gönderilir. Sembol, piyasa ve fiyat değişmez.

**İstek `DtoInstrumentCreateIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `marketId` | tam sayı | evet | `DtoMarket.id` |
| `sectorId` | tam sayı | evet | `DtoSector.id` |
| `symbol` | metin | evet | 1–20 karakter, A–Z ve rakam; küçük harfi backend büyütür |
| `name` | metin | evet | 1–100 karakter |
| `initialPrice` | fiyat | evet | En az 0,0001; 10 tam ve 4 ondalık hane |

```json
{
  "marketId": 1,
  "sectorId": 4,
  "symbol": "PGSUS",
  "name": "Pegasus",
  "initialPrice": 240.5
}
```

**İstek `DtoInstrumentUpdateIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `name` | metin | evet | 1–100 karakter |
| `sectorId` | tam sayı | evet | — |
| `active` | doğru/yanlış | evet | — |

```json
{
  "name": "Pegasus Hava Taşımacılığı",
  "sectorId": 4,
  "active": true
}
```

**Cevap `DtoMarket`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `code` | metin | hayır | Süzgeçte ve lig isteğinde bu kullanılır |
| `name` | metin | hayır | — |
| `currency` | metin | hayır | Sadece etiket (S10) |
| `openTime` | saat | hayır | — |
| `closeTime` | saat | hayır | `openTime` ile aynıysa bütün gün açık |
| `commissionRate` | oran | hayır | 0,002 = binde 2 |
| `weekendOpen` | doğru/yanlış | hayır | — |
| `active` | doğru/yanlış | hayır | Pasif piyasa sadece `MARKET_MANAGE` olana gelir |
| `open` | doğru/yanlış | hayır | Şu an açık mı; mobil saatten hesaplamaz |

```json
{
  "id": 1,
  "code": "BIST",
  "name": "Borsa İstanbul",
  "currency": "TRY",
  "openTime": "10:00:00",
  "closeTime": "18:00:00",
  "commissionRate": 0.0020,
  "weekendOpen": false,
  "active": true,
  "open": true
}
```

**Cevap `DtoSector`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | Süzgeçte ve formda bu gönderilir |
| `name` | metin | hayır | — |

```json
{
  "id": 4,
  "name": "Havacılık"
}
```

**Cevap `DtoInstrument`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `name` | metin | hayır | — |
| `marketCode` | metin | hayır | `DtoMarket.code` ile eşleşir |
| `sectorId` | tam sayı | hayır | — |
| `sectorName` | metin | hayır | — |
| `currentPrice` | fiyat | hayır | — |
| `active` | doğru/yanlış | hayır | — |

```json
{
  "id": 1,
  "symbol": "THYAO",
  "name": "Türk Hava Yolları",
  "marketCode": "BIST",
  "sectorId": 4,
  "sectorName": "Havacılık",
  "currentPrice": 318.4000,
  "active": true
}
```

**Cevap `DtoPrice`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `price` | fiyat | hayır | — |
| `recordedAt` | zaman | hayır | — |

```json
{
  "price": 318.4000,
  "recordedAt": "2026-12-24T14:12:00"
}
```

### 5.5 Simülatör ve piyasa olayı (SIM)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /admin/simulator` | Simülatörün durumu | `MARKET_EVENT_TRIGGER` | — | `DtoSimulator` | — | FR-SIM-10 |
| `POST /admin/simulator/pause` | Durdurur | `MARKET_EVENT_TRIGGER` | — | `DtoSimulator` | — | FR-SIM-09 |
| `POST /admin/simulator/resume` | Başlatır | `MARKET_EVENT_TRIGGER` | — | `DtoSimulator` | — | FR-SIM-09 |
| `POST /admin/market-events` | Piyasa olayı uygular | `MARKET_EVENT_TRIGGER` | gövde `DtoMarketEventIU` | `DtoMarketEvent` | 404 piyasa veya sektör yok | FR-SIM-08 |

- `POST /admin/simulator/pause`: Gövde yok.
- `POST /admin/simulator/resume`: Gövde yok.

**İstek `DtoMarketEventIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `targetType` | `MarketEventTarget` | evet | — |
| `targetId` | tam sayı | evet | Piyasanın veya sektörün `id`'si |
| `percent` | yüzde | evet | −50 ile 50 arası, 0 olamaz, en fazla 2 ondalık |

```json
{
  "targetType": "SECTOR",
  "targetId": 2,
  "percent": -5
}
```

**Cevap `DtoSimulator`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `running` | doğru/yanlış | hayır | — |
| `intervalSeconds` | tam sayı | hayır | Fiyatların değişme aralığı |

```json
{
  "running": true,
  "intervalSeconds": 5
}
```

**Cevap `DtoMarketEvent`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `affectedInstruments` | tam sayı | hayır | Fiyatı değişen aktif varlık sayısı, 0 hata değildir |

```json
{
  "affectedInstruments": 2
}
```

### 5.6 Emir (TRD)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `POST /orders` | Emir verir | `ORDER_CREATE` | gövde `DtoOrderIU` | `DtoOrder` | 403 başkasının portföyü · 404 "Varlık bulunamadı", "Portföy bulunamadı" · 409 eşzamanlı değişiklik · 422 ret nedeni | FR-TRD-01…16 |
| `GET /orders` | Portföyün emirleri | `PORTFOLIO_READ` | `portfolioId` **zorunlu** · `status` bir `OrderStatus` · `page`, `size` | `DtoOrder` sayfası | 403 · 404 "Portföy bulunamadı" | FR-TRD-18 |
| `POST /orders/{id}/cancel` | Bekleyen emri iptal eder | `ORDER_CANCEL` | — | `DtoOrder` | 403 · 404 "Emir bulunamadı" · 422 "Sadece bekleyen emir iptal edilebilir" | FR-TRD-22, 23 |

- `POST /orders`: 200 iki anlama gelir: `FILLED` veya `PENDING` (piyasa kapalı). 422'de de emir `REJECTED` olarak saklanır. Kendiliğinden yeniden gönderilmez.
- `GET /orders`: Yeniden eskiye.
- `POST /orders/{id}/cancel`: Gövde yok.

**İstek `DtoOrderIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `portfolioId` | tam sayı | evet | — |
| `instrumentId` | tam sayı | evet | — |
| `side` | `OrderSide` | evet | — |
| `type` | `OrderType` | evet | Her zaman `MARKET` |
| `quantity` | tam sayı | evet | 1 ile 2147483647 arası; `10.0` ve `1.5` 400 alır |

```json
{
  "portfolioId": 20,
  "instrumentId": 1,
  "side": "BUY",
  "type": "MARKET",
  "quantity": 10
}
```

**Cevap `DtoOrder`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `portfolioId` | tam sayı | hayır | — |
| `instrumentId` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `side` | `OrderSide` | hayır | — |
| `type` | `OrderType` | hayır | — |
| `quantity` | tam sayı | hayır | — |
| `status` | `OrderStatus` | hayır | Ekran HTTP koduna değil buna bakar |
| `createdAt` | zaman | hayır | — |
| `price` | fiyat | olabilir | Sadece `FILLED` |
| `commission` | para | olabilir | Sadece `FILLED` |
| `executedAt` | zaman | olabilir | Sadece `FILLED` |
| `rejectReason` | metin | olabilir | Sadece `REJECTED` |
| `reservedAmount` | para | olabilir | Sadece `PENDING` alımda |
| `reservedQuantity` | tam sayı | olabilir | Sadece `PENDING` satışta |

```json
{
  "id": 501,
  "portfolioId": 20,
  "instrumentId": 1,
  "symbol": "THYAO",
  "side": "BUY",
  "type": "MARKET",
  "quantity": 10,
  "status": "FILLED",
  "createdAt": "2026-12-24T14:31:00",
  "price": 318.4000,
  "commission": 6.37,
  "executedAt": "2026-12-24T14:31:00",
  "rejectReason": null,
  "reservedAmount": null,
  "reservedQuantity": null
}
```

### 5.7 Portföy (PRT)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /portfolios` | Kişisel portföy ve lig portföyleri | `PORTFOLIO_READ` | `leagueId` tek ligin portföyü | `DtoPortfolioSummary` listesi | — | FR-PRT-02 |
| `GET /portfolios/{id}` | Portföy detayı ve pozisyonlar | `PORTFOLIO_READ` | — | `DtoPortfolio` | 403 · 404 "Portföy bulunamadı" | FR-PRT-03…06 |
| `GET /portfolios/{id}/trades` | İşlem geçmişi | `PORTFOLIO_READ` | `page`, `size` | `DtoTrade` sayfası | 403 · 404 | FR-PRT-07 |

- `GET /portfolios`: Oluşturulma sırasıyla; kişisel portföy `leagueId`'si null olandır. Emir verilebilen portföy: kişisel olan, ya da `leagueStatus` `ACTIVE` ve `leftAt` null (B17).
- `GET /portfolios/{id}`: Bütün hesaplar backend'dedir (B11).
- `GET /portfolios/{id}/trades`: Yeniden eskiye.

**Cevap `DtoPortfolioSummary`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `leagueId` | tam sayı | olabilir | Kişisel portföyde null |
| `leagueName` | metin | olabilir | Kişisel portföyde null |
| `leagueStatus` | `LeagueStatus` | olabilir | Kişisel portföyde null |
| `leftAt` | zaman | olabilir | Süren ligden ayrıldıysa dolu |
| `cashBalance` | para | hayır | — |
| `totalValue` | para | hayır | — |

```json
{
  "id": 21,
  "leagueId": 7,
  "leagueName": "Kampüs Ligi",
  "leagueStatus": "ACTIVE",
  "leftAt": null,
  "cashBalance": 18042.52,
  "totalValue": 104285.40
}
```

**Cevap `DtoPortfolio`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `cashBalance` | para | hayır | Bloke nakdi de içerir |
| `reservedCash` | para | hayır | Bekleyen alımların bloke ettiği |
| `availableCash` | para | hayır | Yeni emirde kullanılabilecek |
| `holdingsValue` | para | hayır | Pozisyonların güncel değeri |
| `totalValue` | para | hayır | `cashBalance` + `holdingsValue` |
| `startingBalance` | para | hayır | — |
| `profitLoss` | para | hayır | Yüzdesi gelmez |
| `holdings` | `DtoHolding` listesi | hayır | Sembole göre sıralı, boş olabilir |

```json
{
  "id": 20,
  "cashBalance": 18042.52,
  "reservedCash": 1847.85,
  "availableCash": 16194.67,
  "holdingsValue": 25472.00,
  "totalValue": 43514.52,
  "startingBalance": 43000.00,
  "profitLoss": 514.52,
  "holdings": [
    {
      "instrumentId": 1,
      "symbol": "THYAO",
      "name": "Türk Hava Yolları",
      "marketCode": "BIST",
      "quantity": 80,
      "reservedQuantity": 0,
      "availableQuantity": 80,
      "avgCost": 309.5000,
      "currentPrice": 318.4000,
      "marketValue": 25472.00,
      "profitLoss": 712.00,
      "profitLossPercent": 2.88
    }
  ]
}
```

**Cevap `DtoTrade`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `orderId` | tam sayı | hayır | — |
| `instrumentId` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `side` | `OrderSide` | hayır | — |
| `quantity` | tam sayı | hayır | — |
| `price` | fiyat | hayır | — |
| `commission` | para | hayır | — |
| `executedAt` | zaman | hayır | — |

```json
{
  "id": 410,
  "orderId": 501,
  "instrumentId": 1,
  "symbol": "THYAO",
  "side": "BUY",
  "quantity": 10,
  "price": 318.4000,
  "commission": 6.37,
  "executedAt": "2026-12-24T14:31:00"
}
```

**Cevap `DtoHolding`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `instrumentId` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `name` | metin | hayır | — |
| `marketCode` | metin | hayır | — |
| `quantity` | tam sayı | hayır | — |
| `reservedQuantity` | tam sayı | hayır | Bekleyen satışların bloke ettiği |
| `availableQuantity` | tam sayı | hayır | Satılabilecek adet |
| `avgCost` | fiyat | hayır | Ortalama maliyet |
| `currentPrice` | fiyat | hayır | — |
| `marketValue` | para | hayır | — |
| `profitLoss` | para | hayır | — |
| `profitLossPercent` | yüzde | hayır | 2,88 = %2,88 |

### 5.8 Lig (LGE)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /leagues` | Ligleri listeler | `LEAGUE_READ` | `scope` `mine` (varsayılan) veya `all` · `page`, `size` | `DtoLeagueSummary` sayfası | — | FR-LGE-10 |
| `POST /leagues` | Lig kurar | `LEAGUE_CREATE` | gövde `DtoLeagueCreateIU` | `DtoLeague` | 404 "Seçilen piyasa bulunamadı" · 422 "Pasif piyasa lige eklenemez" | FR-LGE-01, 02 |
| `GET /leagues/{id}` | Lig detayı | `LEAGUE_READ` | — | `DtoLeague` | 404 "Lig bulunamadı" | FR-LGE-11 |
| `PUT /leagues/{id}` | Ayarları değiştirir | `LEAGUE_CREATE` | gövde `DtoLeagueUpdateIU` | `DtoLeague` | 403 kuran değil · 404 · 422 "Lig başladı, ayarları değiştirilemez" | FR-LGE-07, 08 |
| `DELETE /leagues/{id}` | Başlamamış ligi siler | `LEAGUE_CREATE` | — | null | 403 · 404 · 422 "Lig başladı, silinemez" | FR-LGE-21 |
| `POST /leagues/join` | Davet koduyla katılır | `LEAGUE_JOIN` | gövde `DtoLeagueJoinIU` | `DtoLeague` | 404 "Bu davet koduyla bir lig bulunamadı" · 409 "Zaten bu ligin üyesisiniz" · 422 "Lig başladı, artık katılamazsınız" | FR-LGE-03…06 |
| `POST /leagues/{id}/leave` | Ligden ayrılır | `LEAGUE_JOIN` | — | null | 404 üye değil · 422 kuran veya biten lig | FR-LGE-22…24 |
| `DELETE /leagues/{id}/members/{userId}` | Üyeyi çıkarır | `LEAGUE_CREATE` | — | null | 403 · 404 "Üye bulunamadı" · 422 lig başladı veya kendini çıkarma | FR-LGE-09 |
| `GET /leagues/{id}/ranking` | Sıralama | `LEAGUE_READ` | — | `DtoLeagueRank` listesi | 404 "Lig bulunamadı" | FR-LGE-12…16 |

- `GET /leagues`: Yeniden eskiye.
- `POST /leagues`: Kuran `OWNER` olur, lig portföyü açılır.
- `POST /leagues/{id}/leave`: Gövde yok.
- `DELETE /leagues/{id}/members/{userId}`: Davet kodu yenilenir, lig detayı yeniden okunur.
- `GET /leagues/{id}/ranking`: Büyükten küçüğe, sayfasız.

**İstek `DtoLeagueCreateIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `name` | metin | evet | 3–50 karakter |
| `startingBalance` | para | evet | 1.000 ile 10.000.000 arası, en fazla 2 ondalık |
| `startAt` | zaman | evet | Gelecekte, en geç bir yıl içinde; `Z` ve ofset olmaz |
| `endAt` | zaman | evet | `startAt`'tan sonra, en fazla bir yıl |
| `marketCodes` | metin listesi | evet | En az bir `DtoMarket.code` |

```json
{
  "name": "Kampüs Ligi",
  "startingBalance": 100000,
  "startAt": "2027-01-04T10:00:00",
  "endAt": "2027-01-29T18:00:00",
  "marketCodes": ["BIST", "CRYPTO"]
}
```

**İstek `DtoLeagueUpdateIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `name` | metin | evet | 3–50 karakter |
| `startingBalance` | para | hayır | Değiştirilemez. Mobil göndermez; farklı gönderilirse 422 |
| `startAt` | zaman | evet | Oluşturmadaki kurallar |
| `endAt` | zaman | evet | — |
| `marketCodes` | metin listesi | evet | En az bir kod |

```json
{
  "name": "Kampüs Kupası",
  "startAt": "2027-01-04T10:00:00",
  "endAt": "2027-01-29T18:00:00",
  "marketCodes": ["BIST"]
}
```

**İstek `DtoLeagueJoinIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `inviteCode` | metin | evet | Küçük harf ve baştaki/sondaki boşluk kabul edilir |

```json
{
  "inviteCode": "KMP7X4QA"
}
```

**Cevap `DtoLeagueSummary`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `name` | metin | hayır | — |
| `status` | `LeagueStatus` | hayır | Backend saate göre hesaplar |
| `startAt` | zaman | hayır | — |
| `endAt` | zaman | hayır | — |
| `startingBalance` | para | hayır | — |
| `memberCount` | tam sayı | hayır | Ayrılanlar sayılmaz |
| `leftAt` | zaman | olabilir | İsteği yapan ayrıldıysa dolu |

```json
{
  "id": 7,
  "name": "Kampüs Ligi",
  "status": "ACTIVE",
  "startAt": "2026-12-14T10:00:00",
  "endAt": "2027-01-15T18:00:00",
  "startingBalance": 100000.00,
  "memberCount": 8,
  "leftAt": null
}
```

**Cevap `DtoLeague`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `name` | metin | hayır | — |
| `status` | `LeagueStatus` | hayır | — |
| `startAt` | zaman | hayır | — |
| `endAt` | zaman | hayır | — |
| `startingBalance` | para | hayır | — |
| `inviteCode` | metin | olabilir | Sadece ayrılmamış üyeye dolu gelir |
| `ownerId` | tam sayı | hayır | — |
| `ownerName` | metin | hayır | — |
| `markets` | `DtoLeagueMarket` listesi | hayır | — |
| `members` | `DtoLeagueMember` listesi | hayır | Ayrılanlar yok, katılma sırasıyla |
| `memberCount` | tam sayı | hayır | — |
| `myRole` | `LeagueMemberRole` | olabilir | Üye değilse null |
| `leftAt` | zaman | olabilir | İsteği yapan ayrıldıysa dolu |

```json
{
  "id": 7,
  "name": "Kampüs Ligi",
  "status": "ACTIVE",
  "startAt": "2026-12-14T10:00:00",
  "endAt": "2027-01-15T18:00:00",
  "startingBalance": 100000.00,
  "inviteCode": "KMP7X4QA",
  "ownerId": 9,
  "ownerName": "Zeynep Arslan",
  "markets": [
    {
      "code": "BIST",
      "name": "Borsa İstanbul"
    }
  ],
  "members": [
    {
      "userId": 9,
      "displayName": "Zeynep Arslan",
      "role": "OWNER",
      "joinedAt": "2026-12-13T21:05:00"
    }
  ],
  "memberCount": 8,
  "myRole": "MEMBER",
  "leftAt": null
}
```

**Cevap `DtoLeagueRank`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `rank` | tam sayı | hayır | 1'den başlar; biten ligde 1 kazanandır |
| `userId` | tam sayı | hayır | `DtoUser.id` ile eşitse kendi satırın |
| `displayName` | metin | hayır | — |
| `totalValue` | para | hayır | Biten ligde sabit |
| `profitLoss` | para | hayır | `totalValue` − başlangıç bakiyesi |
| `joinedAt` | zaman | hayır | Eşitlikte önce katılan üsttedir |

```json
{
  "rank": 3,
  "userId": 12,
  "displayName": "Elif Demir",
  "totalValue": 104285.40,
  "profitLoss": 4285.40,
  "joinedAt": "2026-12-13T22:10:00"
}
```

**Cevap `DtoLeagueMarket`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `code` | metin | hayır | — |
| `name` | metin | hayır | — |

**Cevap `DtoLeagueMember`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `userId` | tam sayı | hayır | — |
| `displayName` | metin | hayır | — |
| `role` | `LeagueMemberRole` | hayır | — |
| `joinedAt` | zaman | hayır | — |

### 5.9 İzleme listesi (WCH)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /watchlists` | Listeler ve içindekiler | `WATCHLIST_MANAGE` | — | `DtoWatchlist` listesi | — | FR-WCH-02 |
| `POST /watchlists` | Liste oluşturur | `WATCHLIST_MANAGE` | gövde `DtoWatchlistIU` | `DtoWatchlist` | 409 "Bu adla bir listeniz var" | FR-WCH-01 |
| `PUT /watchlists/{id}` | Adını değiştirir | `WATCHLIST_MANAGE` | gövde `DtoWatchlistIU` | `DtoWatchlist` | 403 · 404 · 409 "Bu adla bir listeniz var" | FR-WCH-03 |
| `DELETE /watchlists/{id}` | Listeyi siler | `WATCHLIST_MANAGE` | — | null | 403 · 404 | FR-WCH-04 |
| `POST /watchlists/{id}/items` | Varlık ekler | `WATCHLIST_MANAGE` | gövde `DtoWatchlistItemIU` | `DtoWatchlist` | 403 · 404 liste veya varlık yok · 409 "Bu varlık listede zaten var" | FR-WCH-05 |
| `DELETE /watchlists/{id}/items/{instrumentId}` | Varlığı çıkarır | `WATCHLIST_MANAGE` | — | null | 403 · 404 "Bu varlık listede yok" | FR-WCH-06 |

- `GET /watchlists`: Oluşturulma sırasıyla.
- `POST /watchlists/{id}/items`: Pasif varlık da eklenebilir (S15).

**İstek `DtoWatchlistIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `name` | metin | evet | 1–50 karakter, kullanıcıda benzersiz |

```json
{
  "name": "Favoriler"
}
```

**İstek `DtoWatchlistItemIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `instrumentId` | tam sayı | evet | — |

```json
{
  "instrumentId": 1
}
```

**Cevap `DtoWatchlist`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `name` | metin | hayır | — |
| `items` | `DtoWatchlistItem` listesi | hayır | Sembole göre sıralı, boş olabilir |

```json
{
  "id": 5,
  "name": "Favoriler",
  "items": [
    {
      "instrumentId": 1,
      "symbol": "THYAO",
      "name": "Türk Hava Yolları",
      "currentPrice": 318.4000,
      "active": true
    }
  ]
}
```

**Cevap `DtoWatchlistItem`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `instrumentId` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `name` | metin | hayır | — |
| `currentPrice` | fiyat | hayır | — |
| `active` | doğru/yanlış | hayır | Pasif varlık listede kalır (S15) |

### 5.10 Fiyat alarmı (ALR)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /alerts` | Alarmları listeler | `ALERT_MANAGE` | `page`, `size` | `DtoAlert` sayfası | — | FR-ALR-06 |
| `POST /alerts` | Alarm kurar | `ALERT_MANAGE` | gövde `DtoAlertIU` | `DtoAlert` | 404 "Varlık bulunamadı" · 422 "Bu varlık pasif, alarm kurulamaz" | FR-ALR-01 |
| `DELETE /alerts/{id}` | Alarmı siler | `ALERT_MANAGE` | — | null | 403 · 404 "Alarm bulunamadı" | FR-ALR-07, 08 |

- `GET /alerts`: Yeniden eskiye.

**İstek `DtoAlertIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `instrumentId` | tam sayı | evet | — |
| `condition` | `AlertCondition` | evet | — |
| `targetPrice` | fiyat | evet | En az 0,0001; 10 tam ve 4 ondalık hane |

```json
{
  "instrumentId": 1,
  "condition": "ABOVE",
  "targetPrice": 325
}
```

**Cevap `DtoAlert`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `instrumentId` | tam sayı | hayır | — |
| `symbol` | metin | hayır | — |
| `name` | metin | hayır | — |
| `condition` | `AlertCondition` | hayır | — |
| `targetPrice` | fiyat | hayır | — |
| `active` | doğru/yanlış | hayır | Tetiklenince false olur |
| `createdAt` | zaman | hayır | — |
| `triggeredAt` | zaman | olabilir | Tetiklenmediyse null |

```json
{
  "id": 14,
  "instrumentId": 1,
  "symbol": "THYAO",
  "name": "Türk Hava Yolları",
  "condition": "ABOVE",
  "targetPrice": 325.0000,
  "active": true,
  "createdAt": "2026-12-24T13:48:00",
  "triggeredAt": null
}
```

### 5.11 Bildirim (NTF)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /notifications` | Bildirimleri listeler | Herkes | `page`, `size` | `DtoNotification` sayfası | — | FR-NTF-01 |
| `GET /notifications/unread-count` | Okunmamış sayısı | Herkes | — | `DtoUnreadCount` | — | FR-NTF-04 |
| `PUT /notifications/{id}/read` | Okundu yapar | Herkes | — | `DtoNotification` | 403 · 404 "Bildirim bulunamadı" | FR-NTF-02 |
| `PUT /notifications/read-all` | Hepsini okundu yapar | Herkes | — | null | — | FR-NTF-03 |
| `DELETE /notifications/{id}` | Bildirimi siler | Herkes | — | null | 403 · 404 "Bildirim bulunamadı" | FR-NTF-07 |
| `DELETE /notifications/read` | Okunmuşların hepsini siler | Herkes | — | null | — | FR-NTF-08 |

- `GET /notifications`: Yeniden eskiye.
- `GET /notifications/unread-count`: Rozet (FR-MOB-11).
- `PUT /notifications/{id}/read`: Gövde yok.
- `PUT /notifications/read-all`: Gövde yok.
- `DELETE /notifications/{id}`: Gövde yok. Okunmamış bildirim de silinir, okunmamış sayısı 1 azalır. İkinci silme 404 alır.
- `DELETE /notifications/read`: Gövde yok. Kullanıcının bütün okunmuş bildirimlerini siler, okunmamışlar kalır. Silinecek bildirim yoksa da 200.

**Cevap `DtoNotification`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `type` | `NotificationType` | hayır | — |
| `title` | metin | hayır | Backend metni |
| `body` | metin | hayır | Backend metni, "siz" dilinde (M34) |
| `read` | doğru/yanlış | hayır | — |
| `createdAt` | zaman | hayır | — |

```json
{
  "id": 88,
  "type": "PRICE_ALERT",
  "title": "Fiyat alarmı: BTC",
  "body": "BTC 96.000,00 TL hedefinize ulaştı. Şu anki fiyat: 96.420,00 TL",
  "read": false,
  "createdAt": "2026-12-24T14:12:00"
}
```

**Cevap `DtoUnreadCount`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `count` | tam sayı | hayır | — |

```json
{
  "count": 3
}
```

### 5.12 Duyuru (ANN)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /announcements` | Duyuruları listeler | Herkes | `page`, `size` | `DtoAnnouncement` sayfası | — | FR-ANN-01 |
| `POST /announcements` | Duyuru yayınlar | `ANNOUNCEMENT_CREATE` | gövde `DtoAnnouncementIU` | `DtoAnnouncement` | — | FR-ANN-02 |
| `PUT /announcements/{id}` | Düzenler | `ANNOUNCEMENT_UPDATE` | gövde `DtoAnnouncementIU` | `DtoAnnouncement` | 404 "Duyuru bulunamadı" | FR-ANN-03 |
| `DELETE /announcements/{id}` | Siler | `ANNOUNCEMENT_DELETE` | — | null | 404 "Duyuru bulunamadı" | FR-ANN-04 |

- `GET /announcements`: Yeniden eskiye. Tek duyuru endpoint'i yoktur, detay sayfası listeden gelen kaydı gösterir.

**İstek `DtoAnnouncementIU`**

| Alan | Tür | Zorunlu | Kural |
|---|---|---|---|
| `title` | metin | evet | 3–100 karakter |
| `body` | metin | evet | 1–2000 karakter, satır sonu serbest |

```json
{
  "title": "Euro/TL eklendi",
  "body": "EURTRY artık FX piyasasında işlem görüyor."
}
```

**Cevap `DtoAnnouncement`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `id` | tam sayı | hayır | — |
| `title` | metin | hayır | — |
| `body` | metin | hayır | Çok satırlı olabilir |
| `authorName` | metin | hayır | — |
| `publishedAt` | zaman | hayır | — |
| `updatedAt` | zaman | olabilir | Hiç düzenlenmediyse null |

```json
{
  "id": 6,
  "title": "Euro/TL eklendi",
  "body": "EURTRY artık FX piyasasında işlem görüyor.",
  "authorName": "Barış Güneş",
  "publishedAt": "2026-12-22T16:05:00",
  "updatedAt": null
}
```

### 5.13 Rapor (RPT)

| Endpoint | Ne yapar | Yetki | Parametre / gövde | Cevap (`data`) | Hatalar | Gereksinim |
|---|---|---|---|---|---|---|
| `GET /admin/reports` | Özet sayılar ve bugünün hacmi | `REPORT_READ` | — | `DtoReport` | — | FR-RPT-01…03 |

- `GET /admin/reports`: Yüzdeler gelmez; pasta grafiğin payı `volume` / `todayVolume` ile sadece çizim için bulunur.

**Cevap `DtoReport`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `userCount` | tam sayı | hayır | Aktif kullanıcı sayısı |
| `activeLeagueCount` | tam sayı | hayır | — |
| `todayTradeCount` | tam sayı | hayır | İstanbul gününe göre |
| `todayVolume` | para | hayır | `volumeByMarket` toplamına eşit |
| `topInstruments` | `DtoInstrumentTradeCount` listesi | hayır | En fazla 5, çoktan aza |
| `volumeByMarket` | `DtoMarketVolume` listesi | hayır | Bugün işlemi olmayan piyasa yoktur |

```json
{
  "userCount": 47,
  "activeLeagueCount": 9,
  "todayTradeCount": 164,
  "todayVolume": 412680.00,
  "topInstruments": [
    {
      "symbol": "THYAO",
      "tradeCount": 38
    }
  ],
  "volumeByMarket": [
    {
      "marketCode": "BIST",
      "volume": 412680.00
    }
  ]
}
```

**Cevap `DtoInstrumentTradeCount`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `symbol` | metin | hayır | — |
| `tradeCount` | tam sayı | hayır | — |

**Cevap `DtoMarketVolume`**

| Alan | Tür | Null | Not |
|---|---|---|---|
| `marketCode` | metin | hayır | — |
| `volume` | para | hayır | — |

## 6. Sabit değerler

Arayüzdeki Türkçe karşılıkları 02'deki etiket tablosundadır. Dart'ta `enum` olur; bilinmeyen değer gelirse uygulama çökmez, ham metin gösterilir.

| Ad | Değerler |
|---|---|
| `RoleName` | `ADMIN`, `MARKET_MANAGER`, `INVESTOR`, `VIEWER` |
| `OrderSide` | `BUY`, `SELL` |
| `OrderType` | `MARKET` |
| `OrderStatus` | `PENDING`, `FILLED`, `REJECTED`, `CANCELLED` |
| `LeagueStatus` | `PENDING`, `ACTIVE`, `FINISHED` |
| `LeagueMemberRole` | `OWNER`, `MEMBER` |
| `AlertCondition` | `ABOVE`, `BELOW` |
| `NotificationType` | `PRICE_ALERT`, `LEAGUE_FINISHED`, `ORDER_FILLED`, `ORDER_REJECTED` |
| `MarketEventTarget` | `MARKET`, `SECTOR` |

Lig listesinin `scope` parametresi küçük harftir: `mine`, `all`. Yetki kodları (22 adet) 06 bölüm 5'tedir.

## 7. Mobilin kullanmadığı endpoint'ler

Piyasa ve sektör ekleme, düzenleme ve silme mobilde yoktur, web arayüzünden ve Swagger'dan yapılır (M26). `MARKET_MANAGE` ister.

| Endpoint | Gereksinim |
|---|---|
| `POST /admin/markets` | FR-MKT-06 |
| `PUT /admin/markets/{id}` | FR-MKT-07 |
| `DELETE /admin/markets/{id}` | FR-MKT-08 |
| `POST /admin/sectors` | FR-MKT-09 |
| `PUT /admin/sectors/{id}` | FR-MKT-09 |
| `DELETE /admin/sectors/{id}` | FR-MKT-09 |

`/api/test/**` adresleri sadece web'in `test` ve `ci` profillerinde vardır, canlı şemada görünmez.

## 8. Kontrol sonucu (30 Ara 2026)

**Backend istekleri:**

| İstek | Şemada | Not |
|---|---|---|
| B1 Login cevabı | ✅ | `DtoAuth`, `DtoUser` |
| B2 Profil adresleri | ✅ | Üç endpoint |
| B3 Yetkinin her istekte okunması | Şemadan görülmez | Web'de canlıda denendi (PLAN B3); bölüm 10'da tekrar denenir |
| B4 Kayıtta rol yok | ✅ | `DtoRegisterIU`'da rol alanı yok |
| B5 `scope=all` | ✅ | `GET /leagues` |
| B6 Duyuru yazma | ✅ | Üç endpoint |
| B7 Rapor alanları | ✅ | Altı alan birebir |
| B8 Bildirim okundu | ✅ | Üç endpoint |
| B9 Sayfa biçimi | ✅ | Sekiz sayfalı liste de aynı biçimde |
| B10 Alan bazlı hata | ✅ | Canlı 400 cevabıyla görüldü (bölüm 2) |
| B11 Hesaplanmış portföy alanları | ✅ | `DtoPortfolio`, `DtoHolding` |
| B12 Fiyat geçmişi `limit` | ✅ | 1–1000 |
| B13 Simülatör durumu | ✅ | `running`, `intervalSeconds` |
| B17 Emir verilebilir portföy | ✅ | `leagueStatus`, `leftAt` |
| B19 Pasif varlıklar | ✅ | `includeInactive`, `active` |
| B21 Bildirim silme | ✅ (31 Ara) | `DELETE /notifications/{id}`, `DELETE /notifications/read` |

**Sonuç:** 20 ekranın çağırdığı bütün endpoint'ler canlıda var. Yeni bir backend isteği çıkmadı.

**02 ile karşılaştırma:** 01, 02, 03, 04 ve 06'daki alan adları, parametreler ve yollar şemayla aynıdır, düzeltme gerekmedi.

**Bilinen sınırlar** (backend isteği değil, mobil bunlara göre yazılır):

- Tek duyuru endpoint'i yoktur: duyuru detayı listedeki kaydı gösterir.
- Bildirimde hedef kaydın id'si yoktur: dokununca türün genel ekranı açılır (FR-NTF-02).
- Portföy cevabında ligin izinli piyasaları yoktur: gerekirse `GET /leagues/{id}`'deki `markets` okunur (FR-TRD-15).
- Sıralama sayfasızdır, bütün üyeler tek cevapta gelir.

## 9. Doğrulama

Bash aracında, proje kökünden. Şemadaki yollar ve alan adları bu dosyayla karşılaştırılır. Beklenen çıktı: `fark yok (68 endpoint, 49 model)`.

```bash
curl -s -m 170 https://borsalig.onrender.com/v3/api-docs -o /tmp/sema.json
python -I -X utf8 -c '
import json, re, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
t = open("docs/09-api-specification.md", encoding="utf-8").read()
sema = {m.upper() + " " + p[7:] for p, v in d["paths"].items() for m in v}
dosya = set(re.findall(r"^\| `((?:GET|POST|PUT|DELETE) /[^`]+)`", t, re.M))
fark = [sorted(sema - dosya), sorted(dosya - sema)]
modeller = re.findall(r"\*\*(?:İstek|Cevap) `(\w+)`\*\*\n\n.*\n.*\n((?:\|.*\n)+)", t)
for ad, satirlar in modeller:
    a, b = set(re.findall(r"^\| `(\w+)`", satirlar, re.M)), set(d["components"]["schemas"][ad]["properties"])
    if a != b: fark.append([ad, sorted(a ^ b)])
print(f"fark yok ({len(sema)} endpoint, {len(modeller)} model)" if fark == [[], []] else fark)
' /tmp/sema.json
```

## 10. Canlıda dört rolle deneme **[İNSAN]**

Şifreleri sadece kullanıcı girer, bu dosyaya ve rapora yazılmaz. Demo hesaplarının nasıl açılacağı PLAN Faz 7'dedir; bugün elde olan hesaplarla denenir, olmayan rol için Admin hesabıyla kullanıcı eklenir.

1. `https://borsalig.onrender.com/swagger-ui/index.html` açılır (sunucu uyuyorsa yaklaşık 2 dakika beklenir).
2. `POST /api/v1/auth/login` → "Try it out" → e-posta ve şifre → "Execute". 200 ve `role` beklenir.
3. Cevaptaki `token` kopyalanır, "Authorize" penceresine yapıştırılır.
4. Tablodaki istekler atılır ve sonuç yazılır. Sonraki rol için "Authorize" → "Logout".

| Rol | `permissions` sayısı | 200 dönmeli | 403 dönmeli | Sonuç |
|---|---|---|---|---|
| Admin | 15 | `GET /admin/roles` | `GET /portfolios` | ✅ 2 Oca |
| Piyasa Yöneticisi | 10 | `GET /admin/simulator` | `GET /admin/users` | ✅ 2 Oca |
| Yatırımcı | 8 | `GET /portfolios` | `GET /admin/reports` | ✅ 2 Oca |
| İzleyici | 1 | `GET /leagues?scope=all` | `GET /watchlists` | ✅ 2 Oca |

Sayılar varsayılan yetki eşlemesine göredir. Admin bir rolün yetkilerini değiştirdiyse farklı çıkar, bu hata değildir.
