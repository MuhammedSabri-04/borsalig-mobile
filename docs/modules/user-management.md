---
tags: [borsalig, mobil, pdd, modül, auth]
---

# Kullanıcı yönetimi

**Durum:** Bu dosya üç parçada yazılır.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Kayıt, giriş, oturum, çıkış** | Açılış, 1 Login, 2 Register, 3 Dashboard'un ilk hâli, Menü | [P04](../prompts/P04_authentication.md) | Yazıldı (30 Ara) |
| Profil: ad ve şifre değiştirme | 13 Profil, Şifre değiştir | P10 | Faz 6'da eklenecek |
| Yönetim: kullanıcı listesi, rol, pasifleştirme | 14 Kullanıcı yönetimi | P11 | Faz 6'da eklenecek |

Aşağıdaki 11 bölüm sadece ilk parçayı anlatır. Sonraki parçalar aynı başlıkların altına eklenir.

## 1. Amaç ve kapsam

Kullanıcı hesap açar, giriş yapar, uygulamayı kapatıp açınca girişli kalır ve çıkış yapar. Uygulama kullanıcının yetki kodlarını bu modülden öğrenir; diğer bütün modüllerin menüsü, sayfaları ve butonları bu listeye göre açılır.

**Karşılanan gereksinimler:** FR-AUTH-01…07, 11, 12, 15 · FR-MOB-01…09 · FR-MOB-13'ün route koruması · NFR-MOB-01…06, 11. Mobil davranışları [02](../02-functional-requirements.md) "AUTH" ve "Mobile özel gereksinimler" bölümlerindedir.

**Bu parçada yoktur:**

| Konu | Nerede |
|---|---|
| Ad ve şifre değiştirme (FR-AUTH-13, 14), 13 Profil | P10 |
| Girişten ana sayfaya animasyonlu geçiş (FR-MOB-16) | P10. O zamana kadar ana sayfa geçişsiz açılır |
| Ana sayfanın asıl içeriği (M31) | P10 |
| Bildirim zili ve rozeti (FR-MOB-11) | P09 |
| Şifremi unuttum, e-posta doğrulama, refresh token | Yok (M5) |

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

## 3. Tablolar

Mobilde veritabanı yoktur. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `users` | Hesap: e-posta (benzersiz), şifrenin özeti, görünen ad, aktiflik |
| `roles` | Kullanıcının tek global rolü. Kayıtta `INVESTOR` |
| `permissions`, `role_permissions` | Rolün yetki kodları. Her istekte buradan okunur, `/users/me` bu listeyi döner |

Kayıt sırasında backend 100.000 ₺ bakiyeli kişisel portföyü de açar (`portfolios`). Mobil bunun için ayrı istek atmaz.

**Cihazda saklanan:** sadece token, `flutter_secure_storage`'da `auth_token` anahtarıyla (06 bölüm 3). Kullanıcı bilgisi, yetkiler ve şifre saklanmaz.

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

Üst çubukta "Ana sayfa". İçerikte "Merhaba, <görünen ad>", rolün Türkçe adı ve kırmızı çerçeveli "Çıkış yap" butonu. P10'da asıl içerikle değişir, "Çıkış yap" Profil'e taşınır.

**Çıkış:** Onay diyaloğu "Çıkış yapılsın mı?" · "Yeniden girmek için e-posta ve şifren gerekir." · "Vazgeç" ve "Çıkış yap". İstek sürerken buton "Çıkış yapılıyor" olur.

### Menü sayfası ve alt menü

- Üst çubukta "Menü", altında kullanıcının adı ve rolü.
- Bölümler ve öğeler 06 bölüm 6'daki tablodandır: İşlemler, Yönetim, Hesap. Öğesi kalmayan bölümün başlığı da görünmez.
- Ekranı henüz yazılmamış öğe ne alt menüde ne Menü'de bulunur. Bu parçada alt menü "Ana sayfa" ve "Menü"den oluşur.

**Yatay telefon** (tablet ertelendi, M40): 600 dp ve üstünde alt menü yerine yan menü gelir. Formlar en fazla 560 dp genişliktedir ve ortada durur. Yükseklik 480 dp'den azsa Login bandı küçülür, sadece uygulama adı kalır. Bütün formlar kaydırılabilir.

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

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Bütün modüller | `permissionsProvider`'dan yetki kodlarını okur. Kullanıcıya bağlı provider'ları `autoDispose` yazar |
| Bütün ekranlar | `Routes` ve route tanımındaki gereken kod, `AppShell`, `AppTopBar` |
| Piyasa, portföy, lig (P05–P07) | Periyodik yenileme `appActiveProvider`'a bakar: uygulama arkadayken istek atılmaz |
| Bildirim (P09) | Zil ve rozet `AppTopBar`'a eklenir |
| Dashboard (P10) | Ana sayfanın içeriği, giriş geçişi, Profil ve Ayarlar |
| Rol yönetimi (P12) | Admin kendi rolünü kaydedince `/users/me` bu modülün metoduyla yenilenir |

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

**Emülatörde, canlı backend'le [İNSAN]:** kayıt, giriş, uygulamayı kapatıp açma, uçak modunda açılış, çıkış, başka hesapla giriş. Adımları P04'tedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → `AuthNotifier` → `IAuthRepository` → `ApiClient`. Token'a sadece `AuthNotifier` ve `ApiClient` dokunur, ikisi de `TokenStorage` üzerinden.
- `services/` provider bilmez. `ApiClient` 401 ve 403'ü iki geri çağrıyla (`onUnauthorized`, `onForbidden`) bildirir, bunları `AuthNotifier` bağlar.
- Yönlendirme kararı ekranlarda değil router'dadır. Login ekranı başarıda sayfa açmaz, durum değişince router açar.
- Provider'lar SnackBar gösteremez. Mesajı `messageProvider`'a yazar, `App` gösterir.
- Şifre sadece `TextEditingController`'da ve istek gövdesinde bulunur. `AuthState`'e, loga ve hata mesajına girmez (NFR-MOB-04).
