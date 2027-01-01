---
tags: [borsalig, mobil, pdd, modül, auth]
---

# Kullanıcı yönetimi

**Durum:** Bu dosya üç parçada yazılır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Kayıt, giriş, oturum, çıkış** | Açılış, 1 Login, 2 Register, 3 Dashboard'un ilk hâli, Menü | [P04](../prompts/P04_authentication.md) | Yazıldı (30 Ara) |
| **Profil: ad ve şifre değiştirme, çıkış** | 13 Profil, Şifre değiştir | [P10](../prompts/P10_dashboard.md) | Yazıldı, canlıda denendi (1 Oca) |
| **Yönetim: kullanıcı listesi, ekleme, rol, pasifleştirme, silme** | 14 Kullanıcılar, Kullanıcı detayı, Kullanıcı ekle | [P11](../prompts/P11_user-management.md) | Kodu yazıldı ve denendi (1 Oca) |

Her bölümde önce ilk parça, sonra "Profil" ve "Yönetim" alt başlıklarıyla eklenen parçalar durur. Alt başlığı olmayan metin ilk parçanındır.

## 1. Amaç ve kapsam

Kullanıcı hesap açar, giriş yapar, uygulamayı kapatıp açınca girişli kalır ve çıkış yapar. Uygulama kullanıcının yetki kodlarını bu modülden öğrenir; diğer bütün modüllerin menüsü, sayfaları ve butonları bu listeye göre açılır.

**Karşılanan gereksinimler:** FR-AUTH-01…07, 11, 12, 15 · FR-MOB-01…09 · FR-MOB-13'ün route koruması · NFR-MOB-01…06, 11. Mobil davranışları [02](../02-functional-requirements.md) "AUTH" ve "Mobile özel gereksinimler" bölümlerindedir.

**Profil (P10):** Kullanıcı adını ve şifresini değiştirir, çıkış yapar. FR-AUTH-12…15 · FR-MOB-06, 07.

**Yönetim (P11):** Yetkili kullanıcı hesapları arar, yeni hesap açar, rolü ve aktifliği değiştirir, geçmişi olmayan hesabı siler. FR-USR-01…08 · FR-MOB-06, 08, 09, 13, 14 · INV-08.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Girişten ana sayfaya animasyonlu geçiş (FR-MOB-16), ana sayfanın içeriği (M31) | P10, [dashboard.md](dashboard.md) |
| Bildirim zili ve rozeti (FR-MOB-11) | P09 |
| Rolün yetki listesini değiştirme | P12, [role-management.md](role-management.md) |
| Başka kullanıcının adını, e-postasını veya şifresini değiştirme | Yok. API'de yoktur, gereksinimi de yoktur. Kullanıcı adını ve şifresini Profil'den değiştirir |
| Şifremi unuttum, e-posta doğrulama, refresh token | Yok (M5) |
| Listeyle detayı yan yana gösteren tablet düzeni | Yapılmadı (M41) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.1 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `User` | `DtoUser` | `id` (int), `email`, `displayName`, `role` → `roleCode` (String), `permissions` (`Set<String>`) |
| `AuthResult` | `DtoAuth` | `token`, `user`. `expiresAt` okunmaz (M27) |
| `LoginRequest` | `DtoLoginIU` | `email`, `password` |
| `RegisterRequest` | `DtoRegisterIU` | `email`, `password`, `displayName`. Rol alanı yoktur (FR-AUTH-02) |
| `RoleName` (enum) | `role` değerleri | Kod ve Türkçe etiket (02 "Sabit değerlerin Türkçe etiketleri") |

- `User.roleLabel` etiketi verir. Bilinmeyen bir rol gelirse kodu gösterir, uygulama çökmez.
- Rol sadece metin olarak gösterilir. Hiçbir karar rol adıyla verilmez (M6).

**Oturum durumu** (`AuthState`, API'den gelmez, bellektedir):

| Durum | Anlamı | Taşıdığı |
|---|---|---|
| `AuthChecking` | Açılışta `/users/me` bekleniyor veya cevap alınamadı | `error` (isteğe bağlı) |
| `SignedOut` | Girişsiz | — |
| `SignedIn` | Girişli | `user` |

**Profil (P10), 09 bölüm 5.1:** İki istek gövdesi (`DtoProfileIU`: `displayName` · `DtoPasswordIU`: `oldPassword`, `newPassword`) tek kullanımlıktır, ayrı model sınıfı yazılmaz; repository metodunun parametreleridir. Ad değişince cevap `User`'dır, şifre değişince `data` null'dır.

**Yönetim (P11), 09 bölüm 5.2:**

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `AdminUser` | `DtoAdminUser` | `id`, `email`, `displayName`, `role` → `roleCode`, `active` → `isActive`, `createdAt` (DateTime). `roleLabel` `User`'daki gibi |
| `UserCreateRequest` | `DtoUserCreateIU` | `email`, `password`, `displayName`, `roleCode` → `role` |
| `UserFilter` | `q`, `role` parametreleri | `query`, `roleCode` (null: bütün roller). Değer eşitliği vardır, provider'ın parametresidir |

`RoleName` bu parçada `description` alanı alır: rol seçilen iki yerde adın altında görünür (bölüm 4).

## 3. Tablolar

Mobilde veritabanı yoktur. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `users` | Hesap: e-posta (benzersiz), şifrenin özeti, görünen ad, aktiflik |
| `roles` | Kullanıcının tek global rolü. Kayıtta `INVESTOR` |
| `permissions`, `role_permissions` | Rolün yetki kodları. Her istekte buradan okunur, `/users/me` bu listeyi döner |

Kayıt sırasında backend 100.000 ₺ bakiyeli kişisel portföyü de açar (`portfolios`). Mobil bunun için ayrı istek atmaz.

**Cihazda saklanan:** sadece token, `flutter_secure_storage`'da `auth_token` anahtarıyla (06 bölüm 3). Kullanıcı bilgisi, yetkiler ve şifre saklanmaz.

**Profil ve yönetim** yeni tablo kullanmaz ve cihazda bir şey saklamaz. Yönetim `users` satırını ekler, değiştirir, siler. Kullanıcının geçmişi `orders`, `league_members` ve `announcements` tablolarındaki kayıtlarıdır: biri bile varsa backend silmez.

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### Açılış

Petrol zemin (`band`), beş çubuk, uygulama adı ve "Sanal parayla al sat, arkadaşlarını geç."

| Durum | Görünen |
|---|---|
| Token yok | Beklemeden Login açılır, istek atılmaz |
| `/users/me` bekleniyor | `RankBarsIndicator` ve "Sunucuya bağlanılıyor" |
| 10 saniye geçti | Altında "Sunucu uyanıyor, bu 1–2 dakika sürebilir." |
| Cevap yok, zaman aşımı veya 5xx | `ErrorView` metni, "Tekrar dene" ve "Çıkış yap" |

"Çıkış yap" burada istek atmaz, sadece token'ı siler ve Login'e gider. Böylece sunucuya ulaşamayan kullanıcı başka hesapla girebilir.

### 1 Login

Üstte çubuklu petrol bant, altta form.

| Öğe | Metin ve davranış |
|---|---|
| Alanlar | "E-posta", "Şifre" (sağda "Şifreyi göster" / "Şifreyi gizle" simgesi) |
| Buton | "Giriş yap". İstek sürerken "Giriş yapılıyor", alanlar kilitli, çubuklar yer değiştirir |
| 10 saniye geçti | Butonun altında "Sunucu uyanıyor, bu 1–2 dakika sürebilir." |
| Hata | Şifre alanı ile buton arasında kırmızı kutu (`badgeRed` zemin, uyarı simgesi) içinde mesaj |
| En altta | "Hesabın yok mu? Kayıt ol" → Register |

Başarıda Dashboard açılır. Hatada e-posta kalır; hata 401 ise şifre alanı temizlenir.

### 2 Register

Geri oklu üst çubuk ("Kayıt ol"), zil yoktur.

| Öğe | Metin ve davranış |
|---|---|
| Açıklama | "Hesabın 100.000 ₺ sanal parayla açılır. Gerçek para yatırılmaz." |
| Alanlar | "Görünen ad" (yardım: "Lig arkadaşların seni bu adla görür."), "E-posta", "Şifre" (yardım: "En az 8 karakter") |
| Buton | "Kayıt ol", istek sürerken "Kayıt yapılıyor" |
| Hata | Alan hatası alanın altında, alanı olmayan hata butonun üstündeki kutuda |
| En altta | "Zaten hesabın var mı? Giriş yap" → Login |

Başarıda ayrıca giriş istenmez, Dashboard açılır.

### 3 Dashboard, ilk hâli

Üst çubukta "Ana sayfa". İçerikte "Merhaba, <görünen ad>", rolün Türkçe adı ve kırmızı çerçeveli "Çıkış yap" butonu. P10'da asıl içerikle değişir ([dashboard.md](dashboard.md)), "Çıkış yap" Profil'e taşınır.

**Çıkış:** Onay diyaloğu "Çıkış yapılsın mı?" · "Yeniden girmek için e-posta ve şifren gerekir." · "Vazgeç" ve "Çıkış yap". İstek sürerken buton "Çıkış yapılıyor" olur.

### Menü sayfası ve alt menü

- Üst çubukta "Menü", altında kullanıcının adı ve rolü.
- Bölümler ve öğeler 06 bölüm 6'daki tablodandır: İşlemler, Yönetim, Hesap. Öğesi kalmayan bölümün başlığı da görünmez.
- Ekranı henüz yazılmamış öğe ne alt menüde ne Menü'de bulunur. Bu parçada alt menü "Ana sayfa" ve "Menü"den oluşur.

**Yatay telefon** (tablet düzeni yapılmadı, M41): 600 dp ve üstünde alt menü yerine yan menü gelir. Formlar en fazla 560 dp genişliktedir ve ortada durur. Yükseklik 480 dp'den azsa Login bandı küçülür, sadece uygulama adı kalır. Bütün formlar kaydırılabilir.

### 13 Profil (P10)

Geri oklu sayfa, Menü → Hesap → "Profil".

| Öğe | Metin ve davranış |
|---|---|
| Ad | "Görünen ad" alanı, oturumdaki adla dolu |
| Buton | "Kaydet", istek sürerken "Kaydediliyor" |
| Bilgi satırları | "E-posta" ve "Rol" (Türkçe etiket). Değiştirilemez |
| Bağlantı | "Şifre değiştir" → ayrı sayfa |
| En altta | Kırmızı çerçeveli "Çıkış yap", istek sürerken "Çıkış yapılıyor". Onay diyaloğu "3 Dashboard, ilk hâli"ndeki gibidir |

Başarıda SnackBar "Adın güncellendi", sayfa açık kalır. Yeni ad Menü'nün üst bandında hemen görünür.

### 13 Şifre değiştir (P10)

Geri oklu form sayfası, zil yoktur.

| Öğe | Metin ve davranış |
|---|---|
| Alanlar | "Eski şifre", "Yeni şifre" (yardım: "En az 8 karakter"), "Yeni şifre (tekrar)". Üçünde de göster/gizle simgesi |
| Buton | "Şifreyi değiştir", istek sürerken "Şifre değiştiriliyor" |

Başarıda SnackBar "Şifren değiştirildi" ve Profil'e dönülür; alanlar sayfayla birlikte silinir. Hatada üç alan dolu kalır.

### 14 Kullanıcılar (P11)

Geri oklu sayfa, Menü → Yönetim → "Kullanıcılar".

| Öğe | Metin ve davranış |
|---|---|
| Arama | Bandın içinde, 4 Piyasalar'daki kutunun aynısı. İpucu "Ad veya e-posta ara" |
| Rol süzgeci | "Rol" satırı: "Tüm roller" veya seçili rol |
| Satır | Ad, altında e-posta · sağda rol etiketi, pasifse altında gri "Pasif" rozeti. Dokununca detay |
| Altta | "Kullanıcı ekle" (`USER_CREATE`) |
| Boş | "Aramana uyan kullanıcı yok" · "Başka bir ad veya e-posta dene ya da süzgeci temizle." · "Süzgeci temizle" |

İlk yüklemede iskelet satırlar, hatada `ErrorView`. Aşağı çekince "Kullanıcılar yenileniyor"; yenileme hata alırsa satırlar kalır, üstte "Kullanıcılar güncellenemiyor" şeridi çıkar.

### 14 Kullanıcı detayı (P11)

Geri oklu sayfa. Üst bantta ad, altında e-posta.

| Öğe | Metin ve davranış |
|---|---|
| Bilgi satırları | "Durum": yeşil "Aktif" veya gri "Pasif" rozeti · "Rol" · "Kayıt": "15.12.2026 13:22" |
| "Rolü değiştir" | Çerçeveli buton. Aynı başlıklı diyalog açar: dört rol açıklamasıyla, bugünkü rol seçili; "Vazgeç" ve "Rolü değiştir". Başka rol seçilmeden ikinci buton etkin değildir |
| "Pasifleştir" / "Aktifleştir" | Çerçeveli buton. Pasifleştirmede onay: "Onur Çelik pasifleştirilsin mi?" · "Kullanıcı oturumdan çıkarılır, giriş yapamaz. Sonra yeniden aktifleştirebilirsin." · "Pasifleştir". Aktifleştirmede onay yoktur |
| En altta | Kırmızı çerçeveli "Kullanıcıyı sil". Onay: "Kullanıcı silinsin mi?" · "Onur Çelik silinir. Bu işlem geri alınamaz." · "Kullanıcıyı sil" |
| Kendi hesabı | Üç buton da yoktur. Yerinde gri not: "Bu senin hesabın. Adını ve şifreni Profil'den değiştirirsin." |

İstek sürerken basılan butonda "Rol değiştiriliyor", "Pasifleştiriliyor", "Aktifleştiriliyor" veya "Kullanıcı siliniyor" yazar, üçü de kilitlidir. SnackBar'lar: "Rol değiştirildi", "Kullanıcı pasifleştirildi", "Kullanıcı aktifleştirildi", "Kullanıcı silindi". Silinince listeye dönülür. Yeniden okuma hata alırsa son bilgiler kalır, üstte "Kullanıcı güncellenemiyor" şeridi çıkar.

### 14 Kullanıcı ekle (P11)

Geri oklu form sayfası, zil yoktur.

| Öğe | Metin ve davranış |
|---|---|
| Alanlar | "Görünen ad", "E-posta", "Şifre" (yardım: "En az 8 karakter") |
| Rol | Dört seçenek, her birinin altında açıklaması. Açılışta "Yatırımcı" seçili |
| Buton | "Kullanıcıyı ekle", istek sürerken "Kullanıcı ekleniyor" |

Hatalı alan varsa form başa kayar. Başarıda SnackBar "Kullanıcı oluşturuldu", listeye dönülür ve liste baştan okunur.

**Rol açıklamaları** (seçeneklerin sırası da budur): Yatırımcı "Emir verir, lig kurar ve katılır" · İzleyici "Sadece görür, işlem yapamaz" · Piyasa Yöneticisi "Varlık, piyasa olayı ve duyuru yönetir" · Admin "Her şeyi yönetir, emir vermez". Bunlar başlangıç eşlemesini anlatır. Admin 15 Roller'de yetkileri değiştirirse metin değişmez, karar yine yetki koduyla verilir.

**Tuvalden ayrılan yerler (13, 14):** Profil'deki "Kaydet" tuvalde çerçeveli, burada doludur (05 bölüm 8: birincil eylem). Pasifleştirme açıklaması sayfada değil onay diyaloğundadır, çünkü 02 onay ister. "Durum" düz metin değil rozettir. Kendi hesabındaki not tuvalde yoktur.

## 5. Kullanıcı işlemleri ve iş kuralları

| İşlem | Kural |
|---|---|
| Kayıt | Rol her zaman Yatırımcı'dır, formda seçilmez. Kayıt aynı zamanda giriştir |
| Giriş | Yanlış şifre ile kayıtsız e-posta aynı mesajı alır (FR-AUTH-06). Pasif hesap giremez (FR-AUTH-07) |
| Otomatik giriş | Token varsa açılışta `/users/me` okunur. Süre (`expiresAt`) cihazda kontrol edilmez, süresi dolmuş token'ı backend 401 ile söyler |
| Çıkış | Logout isteğinin sonucu ne olursa olsun token silinir, kullanıcı verisi temizlenir, Login açılır |
| Yetki yenileme | `/users/me` her 403'ten sonra ve uygulama öne gelince yeniden okunur. Aynı anda tek istek gider. Periyodik değildir |

**Oturum kapanınca eski veri görünmez (FR-MOB-07):**

- Kullanıcıya ait veri tutan her provider `autoDispose` olur, ekranı kapanınca silinir. `autoDispose` olamayan bir provider yazılırsa `AuthNotifier`'ın çıkışta sıfırladığı listeye eklenir.
- Çıkıştan veya yeni girişten sonra gelen eski `/users/me` cevabı atılır: istekteki token ile o anki token karşılaştırılır.
- Eski token'la atılmış bir isteğin 401'i yeni oturumu kapatmaz, aynı karşılaştırmayla elenir.

Mobil şifreyi doğrulamaz, rol ve yetki hesaplamaz. Bunların sahibi backend'dir.

**Profil (P10):**

| İşlem | Kural |
|---|---|
| Ad değiştirme | Boşluklar atılıp gönderilir. Cevap `/users/me` ile aynı nesnedir ve oturumdaki kullanıcının yerine geçer; `/users/me` böyle yenilenmiş olur, ikinci istek atılmaz (FR-MOB-06). Cevap beklenirken çıkış yapıldıysa atılır |
| Şifre değiştirme | Eski şifrenin uzunluğuna bakılmaz. Üç alanın hiçbirinden boşluk atılmaz. Token geçerli kalır, yeniden giriş istenmez |
| Çıkış | Kural yukarıdadır, sadece yeri değişti |

**Yönetim (P11):**

| İşlem | Kural |
|---|---|
| Arama | 400 ms bekler, klavyede "ara"ya basınca beklemez. Ad ve e-postada arar, eşleştirmeyi backend yapar |
| Rol süzgeci | Rol koduyla gider, "Tüm roller"de parametre gönderilmez |
| Ekleme | E-posta ve adın boşlukları atılır, şifreninki atılmaz. Backend her role kişisel portföy de açar, mobil bunun için istek atmaz |
| Rol ve aktiflik | Cevaptaki kullanıcı detayda ve listedeki satırda hemen görünür. Rol süzgeci seçiliyse ve yeni rol ona uymuyorsa ya da kullanıcı listede yoksa liste baştan okunur |
| Silme | Satır listeden çıkar, kaydırma yeri bozulmaz |
| Etkilenen kullanıcı | Pasifleşen kullanıcının sıradaki isteği 401 alır ve çıkar. Rolü değişen kullanıcının menüsü sıradaki 403'te veya uygulaması öne gelince değişir (FR-USR-04) |
| Kendi hesabı | `id` oturumdaki kullanıcınınkine eşitse üç buton çizilmez, geliştirici modunda da (06 bölüm 7) |
| Cevap gelmezse | İstek yinelenmez. İşlem yapılmış olabilir, liste ve detay yeniden okunur. Kullanıcı gerçekten silinmişse detayda `ErrorView` görünür |
| Geç gelen okuma | Liste veya detay okunurken işlem yapıldıysa o cevap eskidir, yeniden istenir. Yoksa eski rol ekrana geri dönerdi |

Backend'deki dört yazma işleminin (ekle, rol, aktiflik, sil) dördü de bu ekrandadır.

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.1'dedir.

| İşlem | Endpoint | Gönderilen | Dönen `data` | Token | Zaman aşımı |
|---|---|---|---|---|---|
| Kayıt | `POST /auth/register` | `RegisterRequest` | `AuthResult` | Eklenmez | 150 sn |
| Giriş | `POST /auth/login` | `LoginRequest` | `AuthResult` | Eklenmez | 150 sn |
| Çıkış | `POST /auth/logout` | — | null | Eklenir | 30 sn |
| Açılış | `GET /users/me` | — | `User` | Eklenir | 150 sn |
| Yetki yenileme | `GET /users/me` | — | `User` | Eklenir | 30 sn |

150 saniye, uyuyan ücretsiz sunucunun açılması içindir (M20, NFR-MOB-03).

**Profil (P10) ve yönetim (P11)** (örnekler 09 bölüm 5.1 ve 5.2, zaman aşımı 30 sn):

| İşlem | Endpoint | Gönderilen | Dönen `data` |
|---|---|---|---|
| Ad değiştirme | `PUT /users/me` | `displayName` | `User` |
| Şifre değiştirme | `PUT /users/me/password` | `oldPassword`, `newPassword` | null |
| Liste | `GET /admin/users` | `q`, `role`, `page`, `size` | `AdminUser` sayfası, yeniden eskiye |
| Detay | `GET /admin/users/{id}` | — | `AdminUser` |
| Ekleme | `POST /admin/users` | `UserCreateRequest` | `AdminUser` |
| Rol | `PUT /admin/users/{id}/role` | `role` | `AdminUser` |
| Aktiflik | `PUT /admin/users/{id}/active` | `active` | `AdminUser` |
| Silme | `DELETE /admin/users/{id}` | — | null |

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Kim açabilir | Değilse |
|---|---|---|
| Açılış | Oturum durumu bilinmiyorken herkes | Duruma göre Login veya Dashboard |
| Login, Register | Girişsiz | Girişliyse Dashboard |
| Dashboard, Menü | Giriş yapmış herkes | Girişsizse Login |

- Beş yönlendirme kuralı 06 bölüm 6'dadır ("Route koruması"). Bu modül kuralları yazar, sonraki modüller sadece kendi sayfasının kodunu ekler.
- Kod isteyen bir sayfaya kodu olmayan kullanıcı giderse Dashboard açılır ve "Bu sayfaya erişim yetkin yok" görünür. Bu, sayfa açıkken yetki kalkarsa da geçerlidir.
- Geliştirici modu (sadece debug) yetki kodu kuralını atlar, giriş kuralını atlamaz (FR-MOB-13). Anahtarı P10'da Ayarlar'a gelir.
- Görünürlük sadece arayüz içindir. Asıl kontrol backend'dedir (NFR-SEC-05).

**Profil ve yönetim:**

| Sayfa veya buton | Yetki kodu | Kod yoksa |
|---|---|---|
| 13 Profil, Şifre değiştir, Çıkış yap | Giriş yapmış herkes | — |
| 14 Kullanıcılar, Kullanıcı detayı | `USER_READ` | Menü öğesi ve kısayol yok. Sayfaya gidilirse Dashboard ve mesaj |
| 14 Kullanıcı ekle (buton ve sayfa) | `USER_CREATE` | Buton yok, sayfa korunur |
| Rolü değiştir, Pasifleştir, Aktifleştir | `USER_UPDATE` | Buton yok |
| Kullanıcıyı sil | `USER_DELETE` | Buton yok |

Başlangıçta bu dört kod sadece Admin'dedir.

## 8. Hata yönetimi ve validasyon kuralları

**Form kuralları.** Hatalı alan varken istek gitmez. Backend yine kontrol eder.

| Alan | Kural | Mesaj |
|---|---|---|
| E-posta (iki form) | Boş olamaz. Baştaki ve sondaki boşluk gönderilmeden atılır, harfler küçültülmez | "E-posta boş olamaz" |
| E-posta (kayıt) | E-posta biçimi, en fazla 254 karakter | "Geçerli bir e-posta yaz" · "E-posta en fazla 254 karakter olabilir" |
| Şifre (giriş) | Sadece boş olamaz. Uzunluğa bakılmaz | "Şifre boş olamaz" |
| Şifre (kayıt) | En az 8 karakter, UTF-8 olarak en fazla 72 bayt. Boşluk atılmaz | "Şifre en az 8 karakter olmalı" · "Şifre çok uzun (en fazla 72 bayt)" |
| Görünen ad | Boşluklar atılınca 1–50 karakter | "Görünen ad boş olamaz" · "Görünen ad en fazla 50 karakter olabilir" |

Türkçe harfler 2 bayttır: 36 Türkçe harf (72 bayt) geçer, 37'si (74 bayt) geçmez.

**Backend hataları.** Backend mesajı değiştirilmeden gösterilir (M34).

| Durum | Nerede görünür |
|---|---|
| 400 alan listesi (`email`, `password`, `displayName`) | İlgili alanın altında. Düz metin gelirse butonun üstündeki kutuda |
| 401 `1008`, `1007` (girişte) | Kutuda. Oturum kapatma yoluna girmez (M27) |
| 409 "Bu e-posta kayıtlı" (kayıtta) | E-posta alanının altında |
| Cevap yok, 5xx | Kutuda "Sunucuya ulaşılamadı" veya "Sunucuda bir hata oluştu". Form dolu kalır, kullanıcı butona yeniden basar |
| 401 (korunan istekte) | Token silinir, Login açılır, tek SnackBar: `1007`'de backend mesajı, diğerlerinde "Oturumun sona erdi, yeniden giriş yap" |
| 403 | SnackBar'da backend mesajı, oturum açık kalır, `/users/me` yenilenir |

Son iki satırın mesajını **oturum katmanı** gösterir. İstek atan ekran aynı hatayı ikinci kez göstermez: `ApiException.handledBySession` doğruysa mesaj zaten verilmiştir (07 bölüm 5.6).

**Kayıt isteğine cevap gelmezse** hesap açılmış olabilir. İstek kendiliğinden yinelenmez. Kullanıcı yeniden "Kayıt ol"a basınca 409 görürse Login'den girer.

**Profil (P10):**

| Alan veya durum | Kural ve mesaj |
|---|---|
| Görünen ad | Kayıttaki kural ve mesajlar |
| Eski şifre | Boş olamaz: "Eski şifre boş olamaz" |
| Yeni şifre | Kayıttaki kural ve mesajlar |
| Yeni şifre (tekrar) | Yeni şifreyle aynı olmalı: "Şifreler aynı değil" |
| 422 "Eski şifre yanlış" | Eski şifre alanının altında. Oturum kapanmaz (FR-AUTH-14) |
| 400 alan listesi | İlgili alanın altında |
| Diğer hatalar | Butonun üstündeki kutuda |

**Yönetim (P11):**

| Durum | Nerede görünür |
|---|---|
| Form kuralları | Kayıttaki kural ve mesajlar. Rol her zaman seçilidir |
| 409 "Bu e-posta kayıtlı" | E-posta alanının altında |
| 404 "Rol bulunamadı", diğer form hataları | Butonun üstündeki kutuda |
| Detayda 422 | SnackBar'da backend mesajı, değiştirilmeden: "Sistemde en az bir aktif Admin kalmalı" · "Emri, lig üyeliği veya duyurusu olan kullanıcı silinemez, pasifleştirebilirsiniz" · "Kendi hesabınızda bu işlemi yapamazsınız". Üçünün kodu aynıdır (`1004`), mobil nedeni ayırt etmeye çalışmaz ve ayrıca öneri göstermez (FR-USR-07) |
| Detayda 404 "Kullanıcı bulunamadı" | Başka bir Admin silmiş. İlk okumada `ErrorView`, işlemde SnackBar; liste yeniden okunur |
| 401, 403 | Oturum katmanı işler (yukarıda) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Bütün modüller | `permissionsProvider`'dan yetki kodlarını okur. Kullanıcıya bağlı provider'ları `autoDispose` yazar |
| Bütün ekranlar | `Routes` ve route tanımındaki gereken kod, `AppShell`, `AppTopBar` |
| Piyasa, portföy, lig (P05–P07) | Periyodik yenileme `appActiveProvider`'a bakar: uygulama arkadayken istek atılmaz |
| Bildirim (P09) | Zil ve rozet `AppTopBar`'a eklenir |
| Dashboard (P10, [dashboard.md](dashboard.md)) | Giriş geçişini `AuthNotifier` başlatır. Yönetim kısayolları menü öğelerinden gelir |
| Rol yönetimi (P12, [role-management.md](role-management.md)) | Admin kendi rolünü kaydedince `/users/me` `refreshUser()` ile yenilenir. Rolün adı ve açıklaması `RoleName`'den |
| Piyasalar (P05) | Arama kutusu P11'de ortak widget olur (`SearchField`), 4 ve 14 kullanır |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-AUTH-04 | Kayıt formu: boş ad, bozuk e-posta, kısa şifre, 74 baytlık şifre → alan hatası, istek yok; 72 bayt geçer | Birim, widget |
| FR-AUTH-02 | Kayıt gövdesinde `role` yok | Birim |
| FR-AUTH-01, 05 | Başarılı kayıt ve giriş → token yazılır, Dashboard açılır | Widget |
| FR-AUTH-05 | E-postanın boşlukları atılır, şifreninki atılmaz | Widget |
| FR-AUTH-06, 07 | Girişte 401 → mesaj kutuda, e-posta kalır, şifre temizlenir, Login'de kalınır | Widget |
| FR-AUTH-03 | 409 e-posta alanının altında | Widget |
| FR-AUTH-12, FR-MOB-02 | Açılış: token yok, 200, 401, ağ hatası | Widget |
| FR-MOB-03 | 10 saniye sonra uyanma metni, cevap gelince kalkar | Widget |
| FR-MOB-01, NFR-MOB-03 | Token'ın yazılması ve silinmesi; login 150 sn, diğerleri 30 sn | Birim |
| FR-MOB-04 | Aynı anda iki 401 → tek kapanış, tek SnackBar. Eski token'ın 401'i yok sayılır | Provider |
| FR-MOB-05, 06 | 403 → mesaj, tek `/users/me`, menü güncellenir. Öne gelince yenilenir | Provider, widget |
| FR-MOB-07, FR-AUTH-15 | Logout isteği hata alsa da çıkış tamamlanır. İkinci kullanıcı girince birincinin adı hiçbir karede yok | Widget |
| FR-MOB-08 | Beş yönlendirme kuralı. Açık sayfanın yetkisi kalkınca Dashboard ve mesaj | Birim, widget |
| FR-MOB-09 | Menü öğeleri koda göre süzülür, boş bölümün başlığı yok | Birim |
| FR-MOB-13 | Geliştirici modu yetki kuralını atlar, giriş kuralını atlamaz | Birim |
| NFR-API-03 | Bilinmeyen rol ve bilinmeyen alan uygulamayı çökertmez | Birim |
| NFR-MOB-01 | 360×640, 390×844, 844×390 ve 1,3 kat yazıda taşma yok; 600 dp'de yan menü | Widget |

**Profil (P10) ve yönetim (P11):**

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-AUTH-12, 13 | Profil'de e-posta ve rol okunur; ad kaydedilince Menü'de yeni ad; boş ve 51 karakterlik ad gönderilmez; cevap beklenirken çıkış → eski ad dönmez | Provider, widget |
| FR-AUTH-14 | Tekrar farklı → istek yok; kısa eski şifre gönderilir; 422 alanın altında ve oturum açık; başarıda Profil'e dönülür | Widget |
| FR-AUTH-15 | Çıkış Profil'den; vazgeçince istek yok | Widget |
| FR-USR-01 | Liste, arama 400 ms sonra tek istek, rol koduyla süzme, boş durum, "Pasif" rozeti, ikinci sayfa | Widget |
| FR-USR-02 | Detay alanları; 404'te mesaj ve liste yenilenir | Widget |
| FR-USR-03 | Form kuralları, seçilen rol gövdede, 409 alanın altında, başarıda liste baştan | Birim, widget |
| FR-USR-04 | Diyalogda bugünkü rol seçili, aynı rolde buton etkin değil; başarıda detay ve satır değişir; süzgece uymayan satır kalkar | Widget |
| FR-USR-05 | Pasifleştirmede onay var, aktifleştirmede yok; rozet değişir | Widget |
| FR-USR-06 | Kendi hesabında üç buton yok, geliştirici modunda da yok; 422 mesajı aynen | Widget |
| FR-USR-07 | Onay; başarıda satır kalkar; 422 mesajı aynen, "Pasifleştir" önerisi yok | Widget |
| FR-USR-08, FR-MOB-13 | Kodu olmayana menü öğesi, sayfa ve buton yok; geliştirici modunda 403 mesajı | Birim, widget |
| NFR-MOB-01 | Beş yeni sayfa üç ölçüde ve 1,3 kat yazıda taşmaz | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** kayıt, giriş, uygulamayı kapatıp açma, uçak modunda açılış, çıkış, başka hesapla giriş. Adımları P04'tedir. Ad ve şifre değiştirme P10'da, kullanıcı ekleme, rol, pasifleştirme ve silme P11'dedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → `AuthNotifier` → `IAuthRepository` → `ApiClient`. Token'a sadece `AuthNotifier` ve `ApiClient` dokunur, ikisi de `TokenStorage` üzerinden.
- `services/` provider bilmez. `ApiClient` 401 ve 403'ü iki geri çağrıyla (`onUnauthorized`, `onForbidden`) bildirir, bunları `AuthNotifier` bağlar.
- Yönlendirme kararı ekranlarda değil router'dadır. Login ekranı başarıda sayfa açmaz, durum değişince router açar.
- Provider'lar SnackBar gösteremez. Mesajı `messageProvider`'a yazar, `App` gösterir.
- Şifre sadece `TextEditingController`'da ve istek gövdesinde bulunur. `AuthState`'e, loga ve hata mesajına girmez (NFR-MOB-04).
- Profil (P10): Ad değişikliği `AuthNotifier`'dan geçer, ekran oturumdaki kullanıcıyı kendisi değiştirmez. Şifre değişikliği oturumu etkilemez, yine de aynı repository'dedir (`IAuthRepository`).
- Yönetim (P11): Katman ekran → provider → `IUserRepository` → `ApiClient`. Ekranın süzgeci `userFilterProvider`'dadır; detaydaki işlem, altında açık duran listeyi bu süzgeçle bulup sadece ilgili satırı değiştirir.
- Dört rolün kodu, adı ve açıklaması sadece `lib/models/role_name.dart`'tadır. Buton kararı rolle değil yetki koduyla verilir.
