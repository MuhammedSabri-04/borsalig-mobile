---
tags: [borsalig, mobil, pdd, gereksinimler]
---

# 02 – Fonksiyonel gereksinimler (mobil)

## Giriş

Bu dosya, web `docs/requirements.md`'deki ortak gereksinimlerin **mobilde nasıl göründüğünü** ve mobile özel gereksinimleri tanımlar.

- **Ortak gereksinimler** web numaralarıyla girer (`FR-AUTH-01`, `FR-TRD-10` …). Numaralar değişmez, mobilde yeni ortak numara verilmez. Web'de olmayan ortak bir gereksinim gerekirse `PLAN.md` "Backend istekleri"ne yazılır.
- **Kabul kriterlerinin kesin hâli webdedir.** Burada kopyalanmaz, numarayla atıf yapılır. Mobil satır sadece mobilde görüneni yazar: hangi ekran, hangi buton veya alan, form validasyonu, başarıda ve hatada ne görünür, boş durumda ne yazar, kime görünür.
- **Kapsam (M23):** Mobilde görünen davranışı olan FR satır alır. Sadece backend'i ilgilendirenler (zamanlanmış görevler, simülatörün iç kuralları, eşzamanlılık, test endpoint'leri, sadece genel HTTP yoluyla görünen token kuralları) modülün sonunda "Mobilde karşılığı yok" satırında tam numarasıyla listelenir. Web'deki her FR bu dosyada bir kez geçer.
- **Mobile özel gereksinimler** `FR-MOB-xx` ve `NFR-MOB-xx` numarası alır (M13).
- Mobil iş kuralı hesaplamaz, backend'in değerini gösterir; sadece form validasyonu yapar (B11, M24). Form validasyonu kullanıcı deneyimi içindir, backend yine kontrol eder.
- Ekran numaraları mobil `PLAN.md` "Ekranlar" tablosundandır. Görünürlük sütunu [06](06-authentication-authorization.md) bölüm 7 ile aynıdır.
- Kaynaklarda olmayan mobil kurallar **(öneri)** diye işaretlidir. 21 Ara'da kullanıcıyla verilen kararlar (P-2.7) işaretsizdir.

## Mobilde ortak kurallar

Bu kurallar her modül için geçerlidir, tablolarda tekrar yazılmaz.

**HTTP durumları:** Her durumda ekranın ne yaptığı [06](06-authentication-authorization.md) bölüm 4'tedir. Özet: 400 alan altında hata, 401 oturum kapanır (login ve register hariç), 403 mesaj ve `/users/me` yenileme, 404 "Kayıt bulunamadı", 409 ve 422 `ApiError` mesajı, ağ hatası "Tekrar dene". Mesaj metni backend'in `ApiError.message`'ıdır, mobil değiştirmez (istisna: korunan istekte 401 `1005`, FR-MOB-04). Tablolarda "422 mesajı" demek bu mesajın formda veya SnackBar'da gösterilmesidir.

**Loading, Error, Empty:** Her veri ekranı `AsyncValue.when` kullanır: yüklenirken `LoadingView`, hatada `ErrorView` ("Tekrar dene" butonlu), boş listede `EmptyState` ve ekrana özel metin (AGENTS "Ekran kuralları"). Yazma işlemi sürerken buton devre dışı kalır ve üzerinde küçük bir yükleme göstergesi olur, iki kez gönderilemez (öneri).

**Sayfalı listeler (NFR-API-04):** Sonsuz kaydırma: liste sonuna gelince sonraki sayfa yüklenir, altta küçük yükleme göstergesi. Sayfa numarası 0'dan başlar, sayfa boyutu 20 (backend'in varsayılanı, en fazla 100). Aşağı çekince ilk sayfadan yenilenir.

**Validasyon hataları (NFR-API-05):** 400 cevabında `message` çoğunlukla `[{field, message}]` listesidir ve ilgili form alanlarının altında gösterilir. Eşleşmeyen alan veya formsuz istek için mesaj SnackBar'da. `message` düz metinse (ör. okunamayan JSON) o da SnackBar'da (06 bölüm 4).

**Para, fiyat, zaman:**

| Değer | Gösterim | Kaynak |
|---|---|---|
| Para | `1.234,56 ₺` (binlik nokta, 2 hane virgülle). Bütün tutarlar sanal TL | NFR-API-07, S10 |
| Fiyat | En fazla 4 hane, sondaki sıfırlar en az 2 haneye kadar atılır: `310,00`, `43,1234`, `95.000,00` | NFR-API-07 |
| Kâr/zarar | İşaretli ve renkli: `+1.234,56 ₺ (+%2,35)` yeşil, eksi kırmızı, sıfır nötr | FR-PRT-04 |
| Zaman | `21.12.2026 10:00`. Backend'in İstanbul saati dönüştürülmeden gösterilir, cihaz saatiyle karşılaştırılmaz | NFR-API-08, M27 |
| Piyasanın para birimi | Sadece bilgi etiketi (`USD`), hesaba girmez | S10 |

Biçimlendirme kendi yazdığımız tek bir yardımcıyla yapılır, `intl` paketi eklenmez. Para ve fiyat sadece gösterim için `double`'a çevrilir.

**Sabit değerlerin Türkçe etiketleri:**

| Alan | Etiketler |
|---|---|
| Emir yönü | `BUY` Alım · `SELL` Satım |
| Emir durumu | `PENDING` Bekliyor · `FILLED` Gerçekleşti · `REJECTED` Reddedildi · `CANCELLED` İptal edildi |
| Lig durumu | `PENDING` Başlamadı · `ACTIVE` Devam ediyor · `FINISHED` Bitti |
| Lig rolü | `OWNER` Kurucu · `MEMBER` Üye |
| Alarm koşulu | `ABOVE` Fiyat üstüne çıkınca · `BELOW` Fiyat altına inince |
| Bildirim türü | `PRICE_ALERT` Fiyat alarmı · `LEAGUE_FINISHED` Lig bitti · `ORDER_FILLED` Emir gerçekleşti · `ORDER_REJECTED` Emir reddedildi |
| Rol | `ADMIN` Admin · `MARKET_MANAGER` Piyasa Yöneticisi · `INVESTOR` Yatırımcı · `VIEWER` İzleyici |

Bilinmeyen bir değer gelirse kod olduğu gibi gösterilir, uygulama çökmez (NFR-API-03: sözleşme genişleyebilir).

**Onay diyaloğu:** Silme, iptal ve ligden ayrılma gibi geri alınamayan işlemler önce onay ister (06 bölüm 7). Tek istisna tek bir bildirimi silmektir (FR-NTF-07): bildirim silinince alarm, emir veya lig etkilenmez. Web arayüzü de böyledir.

**Alt ekranlar (M30):** Form ve liste olan alt adımlar (Koduyla katıl, Alarm kur, Takip listesine ekle, Kullanıcı ekle, Varlık ekle, Duyuru yaz, Şifre değiştir) diyalog veya alt sayfa değil, geri tuşlu ayrı sayfadır. Liste `PLAN.md` "Alt ekranlar" tablosundadır.

**Arayüz adı (M32):** Ekran 17 ve WCH satırlarındaki "İzleme listesi" kullanıcıya "Takip ettiklerim", "İzleme listesine ekle" butonu "Takip listesine ekle" olarak görünür.

## Kayıt, giriş ve kendi hesabı (AUTH)

Kayıt, giriş, oturum ve kullanıcının kendi profili. Ekranlar: 1 Login, 2 Register, 13 Profil, açılış ekranı. Akışlar ve token kuralları [06](06-authentication-authorization.md) bölüm 2–3'te.

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-AUTH-01 | Kayıt olunur, rol Yatırımcı | 2 Register | E-posta, şifre, görünen ad alanları ve "Kayıt ol". Başarıda token saklanır, ayrıca giriş yapmadan Dashboard açılır. Register'dan Login'e ve Login'den Register'a bağlantı vardır | Girişsiz |
| FR-AUTH-02 | Kayıtta rol seçilemez | 2 Register | Formda rol alanı yoktur, istek gövdesinde `role` gönderilmez (M7) | Girişsiz |
| FR-AUTH-03 | Aynı e-postayla ikinci kayıt reddedilir | 2 Register | 409'da mesaj e-posta alanının altında. E-posta küçük harfe çevrilmeden gönderilir, karşılaştırmayı backend yapar | Girişsiz |
| FR-AUTH-04 | Kayıt alanları doğrulanır | 2 Register | Form validasyonu: e-posta biçimi ve en fazla 254 karakter, şifre en az 8 karakter ve UTF-8 olarak en fazla 72 bayt (`utf8.encode(password).length <= 72`; Türkçe harf 2 bayt, BCrypt'in sınırı; aşarsa "Şifre çok uzun (en fazla 72 bayt)"), görünen ad 1–50 karakter (baştaki ve sondaki boşluk atılır). E-posta gönderilmeden önce trim edilir, çünkü backend boşluğu atmaz (sonda boşluk 400 döner); şifre trim edilmez. Hatalı alan varsa istek gitmez. Backend'in 400 alan listesi de alanların altında gösterilir. Şifre alanında göster/gizle butonu (öneri) | Girişsiz |
| FR-AUTH-05 | Doğru bilgilerle giriş yapılır | 1 Login | E-posta, şifre ve "Giriş yap". E-posta gönderilmeden önce trim edilir, çünkü backend boşluğu atmaz (sonda boşluk 401 `1008` döner); şifre trim edilmez. Başarıda token saklanır, kullanıcı ve `permissions[]` bellekte tutulur, Dashboard açılır. `expiresAt` gösterilmez | Girişsiz |
| FR-AUTH-06 | Yanlış şifre ve kayıtsız e-posta aynı reddedilir | 1 Login | 401 form hatasıdır (M27): formun altında backend mesajı, şifre alanı temizlenir, e-posta kalır (öneri). Oturum kapatma yoluna girmez | Girişsiz |
| FR-AUTH-07 | Pasif kullanıcı giriş yapamaz | 1 Login | 401'deki "hesabınız pasif" mesajı formun altında | Girişsiz |
| FR-AUTH-11 | Pasifleştirilen veya silinen kullanıcının token'ı hemen geçersiz | Her ekran → 1 Login | Sıradaki istek 401 alır: token silinir, Login açılır, SnackBar'da pasifleştirmede (`1007`) backend'in "Hesabınız pasif" mesajı, silmede (`1005`) mobilin "Oturumun sona erdi, yeniden giriş yap" metni görünür (06 karar 7) | — |
| FR-AUTH-12 | Kullanıcı kendi bilgilerini okur | Açılış, 13 Profil | Açılışta token varsa `/users/me` ile otomatik giriş (FR-MOB-02). Profil'de e-posta, görünen ad ve rol (Türkçe etiketiyle) gösterilir. Menü ve butonlar buradaki `permissions[]`'a göre çizilir (FR-MOB-09) | Herkes |
| FR-AUTH-13 | Görünen ad değiştirilir | 13 Profil | Görünen ad alanı ve "Kaydet", validasyon FR-AUTH-04 ile aynı. Başarıda "Adın güncellendi", oturumdaki kullanıcı cevaptakiyle yenilenir (FR-MOB-06). E-posta ve rol değiştirilemez, sadece okunur | Herkes |
| FR-AUTH-14 | Eski şifre doğrulanarak şifre değişir | 13 Profil | Eski şifre, yeni şifre, yeni şifre (tekrar). Validasyon: yeni şifre en az 8 karakter ve en fazla 72 bayt (FR-AUTH-04 ile aynı), iki alan aynı (tekrar alanı sadece mobilde, öneri). Eski şifre alanında uzunluk kontrolü yok. 422 eski şifre alanının altında, oturum kapanmaz. Başarıda "Şifren değiştirildi", alanlar temizlenir, oturum açık kalır | Herkes |
| FR-AUTH-15 | Çıkış yapılır | 13 Profil | "Çıkış yap" onay ister (öneri). `POST /auth/logout`'un sonucu ne olursa olsun token silinir, kullanıcı verisi temizlenir, Login açılır (FR-MOB-07) | Herkes |

Mobilde karşılığı yok: FR-AUTH-08, FR-AUTH-09, FR-AUTH-10 (tokensız, oynanmış ve süresi dolmuş token backend'de 401 alır; mobildeki tek karşılıkları genel 401 yoludur, FR-MOB-04).

## Kullanıcı yönetimi (USR)

Admin'in kullanıcıları listelemesi, oluşturması, rolünü ve aktifliğini değiştirmesi, silmesi. Ekran: 14 Kullanıcı yönetimi (liste, detay, "Kullanıcı ekle" formu).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-USR-01 | Kullanıcılar listelenir | 14 Kullanıcılar | Sayfalı liste: görünen ad, e-posta, rol etiketi, pasifse "Pasif" rozeti. Üstte arama kutusu (e-posta ve ad, yazmayı bıraktıktan kısa süre sonra istek, öneri) ve rol filtresi. Liste yeniden eskiye gelir. Filtre isteğe rol koduyla gider (`role=VIEWER`), seçim yoksa gönderilmez; bilinmeyen rol 400. Boşta: "Aramana uyan kullanıcı yok" | `USER_READ` |
| FR-USR-02 | Kullanıcı detayı görülür | 14 Kullanıcılar | Satıra dokununca detay: e-posta, ad, rol, durum, kayıt zamanı ve yetkiye göre işlem butonları. Telefonda ayrı sayfa; tablette liste ve detay yan yana (05), yapılmadı (M41). 404'te "Kullanıcı bulunamadı" ve liste yenilenir | `USER_READ` |
| FR-USR-03 | Herhangi bir rolle kullanıcı oluşturulur | 14 Kullanıcılar | "Kullanıcı ekle": e-posta, şifre, görünen ad ve rol seçimi (4 rol). Validasyon FR-AUTH-04 ile aynı: e-posta biçimi ve en fazla 254 karakter (gönderilmeden önce trim edilir, şifre edilmez), şifre en az 8 karakter ve en fazla 72 bayt (`utf8.encode`, "Şifre çok uzun (en fazla 72 bayt)"), görünen ad 1–50 karakter. Rol istekte metin olarak gider (`"VIEWER"`), olmayan rol 404 "Rol bulunamadı". 409 e-posta alanının altında. Başarıda "Kullanıcı oluşturuldu" ve liste yenilenir | `USER_CREATE` |
| FR-USR-04 | Kullanıcının rolü değişir | 14 Kullanıcılar | Detayda "Rolü değiştir": 4 rolden seçim, onay. Rol metin olarak gider (`{"role": "VIEWER"}`), olmayan rol 404 "Rol bulunamadı". Başarıda yeni rol görünür. Etkilenen kullanıcının menüsü bir sonraki 403'te veya uygulama öne gelince değişir (FR-MOB-06) | `USER_UPDATE`, kendi satırında yok |
| FR-USR-05 | Kullanıcı pasifleşir veya aktifleşir | 14 Kullanıcılar | Detayda "Pasifleştir" / "Aktifleştir" anahtarı, pasifleştirmede onay ("Kullanıcı oturumdan çıkarılır, giriş yapamaz"). Başarıda durum rozeti değişir | `USER_UPDATE`, kendi satırında yok |
| FR-USR-06 | Admin kendini pasifleştiremez, rolünü değiştiremez; son aktif Admin korunur | 14 Kullanıcılar | Kendi satırında rol değiştirme, pasifleştirme ve silme butonları gösterilmez. İstek yine giderse 422 "Kendi hesabınızda bu işlemi yapamazsınız". Sistemdeki son aktif Admin'i kimse pasifleştiremez, silemez, rolünü değiştiremez: 422 "Sistemde en az bir aktif Admin kalmalı" (S16), mesaj olduğu gibi gösterilir | `USER_UPDATE`, `USER_DELETE` |
| FR-USR-07 | Geçmişi olmayan silinir, olan silinemez | 14 Kullanıcılar | Detayda "Sil", onay diyaloğu ("Bu işlem geri alınamaz"). Başarıda liste yenilenir. Reddedilmiş veya iptal edilmiş emir de geçmiş sayılır. 422'nin nedeni geçmiş, son aktif Admin veya kendi hesabı olabilir ve kodu hepsinde `1004`'tür. Bu yüzden backend mesajı olduğu gibi gösterilir, ayrıca "Pasifleştir" önerilmez: geçmiş mesajı bunu zaten söyler (S8), düğmesi detaydadır | `USER_DELETE`, kendi satırında yok |
| FR-USR-08 | Yetkisi olmayan bu işlemleri yapamaz | 14, Menü | Menü'de "Kullanıcılar" `USER_READ` yoksa görünmez, route korunur (06 bölüm 6). Butonlar kendi koduyla gizlenir. Geliştirici modunda istek gider ve 403 mesajı görünür (FR-MOB-13) | — |

Mobilde karşılığı yok: —

## Rol ve yetki yönetimi (ROLE)

Admin'in 4 sabit rolün yetki listesini düzenlemesi. Ekran: 15 Rol ve yetki yönetimi (rol listesi, rolün yetki kodları onay kutularıyla).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-ROLE-01 | Roller ve yetki kodları listelenir | 15 Roller | 4 rol Türkçe adıyla ve yetki sayısıyla. Rol eklenmez ve silinmez, buton yoktur (S9) | `ROLE_MANAGE` |
| FR-ROLE-02 | Yetki kodları açıklamalarıyla listelenir | 15 Roller | Rol seçilince 22 kod onay kutusu olarak, her birinde Türkçe açıklama ve altında kod (`ORDER_CREATE`). Kodlar konuya göre gruplanır (Kullanıcı, Piyasa, Emir ve portföy, Lig, Diğer; öneri) | `ROLE_MANAGE` |
| FR-ROLE-03 | Rolün yetki listesi güncellenir | 15 Roller | Kutular değiştirilince "Kaydet" etkinleşir. Kaydette seçili kodların tamamı gönderilir (`{"permissions": [...]}`): gönderilmeyen kod rolden çıkar. Boş liste geçerlidir (Admin rolü hariç, FR-ROLE-05), bilinmeyen kod 400 (`field`: `permissions`). Roller ekran her açıldığında yeniden okunur, eski liste başka bir Admin'in değişikliğini silmesin (öneri). Başarıda "Yetkiler güncellendi" ve cevaptaki güncel rol gösterilir. Kaydetmeden çıkılırsa "Değişiklikler kaybolacak" uyarısı (öneri). Kendi rolü değiştiyse `/users/me` hemen yenilenir | `ROLE_MANAGE` |
| FR-ROLE-04 | Değişiklik açık oturumlarda sıradaki istekte geçerli | Her ekran | Etkilenen kullanıcının sıradaki yetkisiz isteği 403 alır, `/users/me` yenilenir, menü ve butonlar güncellenir. Uygulama öne gelince de yenilenir (FR-MOB-05, 06). Demo akışı 06 bölüm 9'da | — |
| FR-ROLE-05 | Admin rolünden `ROLE_MANAGE` çıkarılamaz | 15 Roller | Admin rolünde `ROLE_MANAGE` kutusu işaretli ve kilitli, yanında "Admin bu yetkiyi kaybedemez" (öneri). İstek yine giderse 422 mesajı | `ROLE_MANAGE` |
| FR-ROLE-06 | Yetkisi olmayan bu işlemleri yapamaz | 15, Menü | Menü'de "Roller ve yetkiler" `ROLE_MANAGE` yoksa görünmez, route korunur. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: —

## Piyasa, sektör ve varlık (MKT)

Piyasaların, sektörlerin ve varlıkların listelenmesi, aranması, fiyat geçmişi ve varlık yönetimi. Ekranlar: 4 Piyasalar, 5 Varlık detayı, 16 Piyasa ve varlık yönetimi ("Varlıklar" sekmesi). Piyasa ve sektör ekleme, düzenleme ve silme mobilde yoktur, web arayüzündedir (M26).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-MKT-01 | Piyasalar listelenir | 4 Piyasalar | Üstte piyasa seçici (yatay çipler: Tümü, BIST, NASDAQ, CRYPTO, FX). Her piyasanın yanında "Açık" / "Kapalı" rozeti (`open` alanından, FR-SIM-01) ve işlem saatleri. Mobil saati kendisi hesaplamaz. `GET /markets` sayfasız listedir. Pasif piyasa (`active` = false) sadece `MARKET_MANAGE` yetkisi olana gelir, yanında "Pasif" rozeti olur (öneri) | Herkes |
| FR-MKT-02 | Sektörler listelenir | 4 Piyasalar, 16 Yönetim | Sektör filtresi (açılır liste, "Tüm sektörler"). Varlık ekleme ve düzenleme formunda sektör seçimi. `GET /sectors` sayfasız listedir (`id`, `name`); filtre ve formlar sektörün `id`'sini gönderir | Herkes |
| FR-MKT-03 | Varlıklar aranır ve süzülür | 4 Piyasalar | Arama kutusu (sembol veya ad, yazmayı bıraktıktan kısa süre sonra istek, öneri) + piyasa ve sektör filtresi birlikte uygulanır: `market` piyasa **kodu**, `sector` sektör **id**'sidir. Arama büyük-küçük harf ve ı/i ayırmaz, bunu backend yapar. Sayfalı liste sembole göre sıralı gelir: sembol, ad, piyasa kodu, güncel fiyat; fiyat periyodik yenilenir (FR-MOB-10). Satıra dokununca 5 Varlık detayı. Boşta: "Aramana uyan varlık yok" ve "Filtreleri temizle". Yönetim ekranı (16) aynı endpoint'i `includeInactive=true` ile çağırır, `active` = false olanlar "Pasif" rozetiyle görünür (B19) | Herkes |
| FR-MKT-04 | Varlık detayı görülür | 5 Varlık detayı | Sembol, ad, piyasa (para birimi etiketiyle, S10), sektör, güncel fiyat, piyasa açık/kapalı rozeti. Fiyat periyodik yenilenir. Butonlar: Al, Sat (`ORDER_CREATE`), İzleme listesine ekle (`WATCHLIST_MANAGE`), Alarm kur (`ALERT_MANAGE`). Varlık cevabında sadece `marketCode` vardır; para birimi, saatler ve `open` `GET /markets` listesinden bu kodla bulunur, kod listede yoksa (pasif piyasa) rozet ve saatler gösterilmez (öneri). Pasif varlık da 200 döner, "Pasif" rozetiyle görünür (öneri). 404'te "Varlık bulunamadı" ve geri | Herkes (butonlar kendi koduyla) |
| FR-MKT-05 | Fiyat geçmişi görülür | 5 Varlık detayı | `fl_chart` çizgi grafiği, eskiden yeniye. Aralık seçici: son 60, 240, 1.000 kayıt (öneri); `limit` 1–1.000, verilmezse 100. Etiketler "Son 60 kayıt" gibidir, saat yazmaz: dakikada bir kayıt, ayrıca her piyasa olayında bir kayıt yazılır ve canlı sunucu uyurken kayıt yazılmaz. Zaman ekseni bu yüzden kayıt sırasından değil `recordedAt`'ten çizilir. Grafikte dokunulan noktanın fiyatı ve zamanı görünür. Kayıt yoksa "Henüz fiyat geçmişi yok" | Herkes |
| FR-MKT-07 | Pasif piyasanın varlıklarına emir verilemez | 6 Emir ver, 7 Emirlerim | 422 mesajı emir ekranında; emir `REJECTED` olarak ret nedeniyle Emirlerim'de görünür (S4). Pasif piyasa ve varlıkları normal kullanıcının listesinde yer almaz (backend süzer). Piyasa pasifleşince bekleyen emirler reddedilmez: Emirlerim'de "Bekliyor" olarak kalır ve iptal edilebilir | `ORDER_CREATE` |
| FR-MKT-10 | Yönetici varlık ekler | 16 Yönetim → Varlıklar | "Varlık ekle": piyasa, sektör, sembol, ad, başlangıç fiyatı. İstek alanları `marketId`, `sectorId`, `symbol`, `name`, `initialPrice`. Validasyon: sembol 1–20 karakter, sadece A–Z ve rakam (küçük harf kabul edilir, büyük harfe backend çevirir; alan yazarken büyük harf gösterir, öneri), ad 1–100 karakter, fiyat en az 0,0001 ve en fazla 10 tam, 4 ondalık hane. 409 sembol alanının altında, 404 mesajı. Başarıda "Varlık eklendi" ve liste yenilenir | `INSTRUMENT_CREATE` |
| FR-MKT-11 | Varlığın adı, sektörü ve aktifliği düzenlenir | 16 Yönetim → Varlıklar | "Düzenle": ad (1–100 karakter), sektör, aktif anahtarı. İstekte `name`, `sectorId` ve `active` üçü de zorunludur, değişmeyen alan da gönderilir. Fiyat, sembol ve piyasa formda yoktur (fiyatı simülatör ve piyasa olayı değiştirir). Pasifleştirmede onay ("Bu varlığa emir verilemez"). Yönetim listesinde pasif varlıklar "Pasif" rozetiyle görünür | `INSTRUMENT_UPDATE` |
| FR-MKT-12 | Geçmişi olmayan varlık silinir, olan silinemez | 16 Yönetim → Varlıklar | "Sil", onay diyaloğu. Emri, pozisyonu, alarmı veya izleme kaydı olan varlıkta 422: backend mesajı ve diyalogda "Pasifleştir" önerisi | `INSTRUMENT_DELETE` |
| FR-MKT-13 | Yetkisi olmayan bu işlemleri yapamaz | 16, Menü | Menü'de "Piyasa yönetimi" ekran 16'nın kodlarından hiçbiri yoksa görünmez, route korunur. "Varlıklar" sekmesi `INSTRUMENT_*` kodlarından biri varsa görünür; ekle, düzenle ve sil butonları kendi koduyla. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-MKT-06, FR-MKT-08, FR-MKT-09 (piyasa ve sektör ekleme, düzenleme, silme web arayüzünde ve Swagger'da, M26. Sadece `MARKET_MANAGE` olan kullanıcı ekran 16'da "Piyasa ve sektör düzenleme web arayüzündedir" bilgisini görür, 06 bölüm 7).

**Yönetim listesindeki pasif varlıklar:** FR-MKT-03 pasif varlıkları ve pasif piyasanın varlıklarını listelemez. Yönetim ekranının pasif varlığı gösterip yeniden aktifleştirebilmesi için backend'den istendi: `PLAN.md` B19 (`GET /instruments?includeInactive=true`, sadece `INSTRUMENT_UPDATE` veya `INSTRUMENT_DELETE` olana etkili). Web'e işlendi (B19 → FR-MKT-03): her varlıkta `active` döner; `includeInactive=true` pasifleri de getirir, yetkisi olmayanda parametre yok sayılır (403 değil). Pasif piyasanın varlığı da bu listede gelir ama kendi `active` değeri true olabilir; "Pasif" rozeti varlığın kendi `active`'ine göredir. Ekran 4 parametreyi göndermez, ekran 16'daki Varlıklar sekmesi gönderir.

## Fiyat simülatörü ve piyasa saatleri (SIM)

Piyasa saatleri, piyasa olayları ve simülatörün yönetimi. Ekranlar: 4 Piyasalar ve 5 Varlık detayı (açık/kapalı rozeti), 6 Emir ver (kapalı piyasa uyarısı), 16 Piyasa ve varlık yönetimi ("Piyasa olayı" sekmesi).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-SIM-01 | Piyasanın açık olup olmadığı saate göre hesaplanır | 4, 5, 6 | "Açık" (yeşil) / "Kapalı" (gri) rozeti backend'in `open` alanından gelir. Mobil saati, hafta sonunu ve saat dilimini hesaplamaz (M27). Kapalı piyasada emir ekranı kuyruk uyarısı gösterir (FR-TRD-10). İşlem saatleri bilgi olarak "10:00–18:00" (`openTime` / `closeTime`, `10:00:00` biçiminde gelir), ikisi eşitse "Gün boyu açık", hafta sonu kapalıysa "Hafta sonu kapalı" yazar | Herkes |
| FR-SIM-08 | Yönetici piyasa olayı tetikler | 16 Yönetim → Piyasa olayı | Form: hedef türü (piyasa / sektör), hedef seçimi, yüzde. İstek alanları `targetType` (`MARKET` / `SECTOR`), `targetId` (piyasa veya sektör `id`'si), `percent`. Validasyon: yüzde −50 ile +50 arasında, 0'dan farklı, en fazla 2 ondalık. "Uygula" onay ister ("Bankacılık sektöründeki bütün varlıkların fiyatı %−5 değişecek"). Başarıda cevaptaki `affectedInstruments` ile "Piyasa olayı uygulandı, 2 varlığın fiyatı değişti"; 0 hata değildir: "Hedefte aktif varlık yok, fiyat değişmedi" (öneri) | `MARKET_EVENT_TRIGGER` |
| FR-SIM-09 | Simülatör durdurulur ve başlatılır | 16 Yönetim → Piyasa olayı | Simülatörün durumuna göre tek buton: "Durdur" veya "Başlat". İki istek de yeni durumu döner, satır bu cevapla güncellenir. Sunucu yeniden başlayınca simülatör yine çalışır durumda olur | `MARKET_EVENT_TRIGGER` |
| FR-SIM-10 | Simülatörün durumu görülür | 16 Yönetim → Piyasa olayı | "Simülatör çalışıyor (5 sn'de bir)" / "Simülatör durduruldu" satırı, `running` ve `intervalSeconds`'tan. Sekme açılınca okunur, işlemden sonra işlemin cevabı kullanılır | `MARKET_EVENT_TRIGGER` |
| FR-SIM-11 | Yetkisi olmayan bu işlemleri yapamaz | 16, Menü | "Piyasa olayı" sekmesi `MARKET_EVENT_TRIGGER` yoksa görünmez. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-SIM-02, FR-SIM-03, FR-SIM-04, FR-SIM-05, FR-SIM-06, FR-SIM-07 (simülatörün iç kuralları, fiyat geçmişi yazımı ve test profili; mobilde sadece sonuçları görünür: değişen fiyat ve fiyat grafiği MKT tablosundadır).

## Emir (TRD)

Kişisel veya lig portföyünden piyasa emriyle alım-satım, bekleyen emir kuyruğu ve blokaj (web K10, S4, S5). Ekranlar: 6 Emir ver, 7 Emirlerim / işlem geçmişi, 5 Varlık detayı ve 8 Portföy (Al / Sat butonları). Akış ve durum diyagramı [03](03-technical-architecture.md) bölüm 6'da. Mobil komisyon, tutar ve blokaj hesaplamaz; emir ekranındaki tek yaklaşık değer "Yaklaşık tutar"dır: adet × son fiyat, altında "Son fiyatla, komisyon hariç." yazar (M24).

**Emir ver ekranı (6):** Varlık (sembol, ad, güncel fiyat, piyasa açık/kapalı rozeti), yön seçici (Alım / Satım), portföy seçici, adet alanı, "Yaklaşık tutar" (adet × son fiyat, altında "Son fiyatla, komisyon hariç."), alımda kullanılabilir nakit veya satışta kullanılabilir adet (portföy cevabından, FR-PRT-05), "Emri gönder" (piyasa kapalıysa "Emri kuyruğa gönder"). Piyasa kapalıysa üstte uyarı: "Piyasa kapalı. Emrin bekleyen emir olarak kuyruğa alınır ve piyasa açılınca sırayla gerçekleşir. Şimdiki fiyattan değil, açılış fiyatından gerçekleşir. Bekleyen emir tutarı veya adedi bloke edilir." Emir tipi seçimi yoktur.

**Emir isteği ve cevabı (web Faz 6):**

- **İstek:** `POST /orders` gövdesi `portfolioId`, `instrumentId`, `side`, `type`, `quantity`. `side` ve `type` metindir (`"BUY"`, `"MARKET"`). `quantity` Dart'ta `int`'tir ve tam sayı yazılır: `10` olur, `10.0` ve `1.5` 400 alır.
- **200 iki anlama gelir:** `FILLED` (gerçekleşti) veya `PENDING` (kuyrukta). Ekran HTTP koduna değil `status` alanına bakar.
- **422 (`1004`):** Ret nedeni `exception.message`'dadır, olduğu gibi gösterilir.
- **409 (`1003`):** Backend'in "tekrar deneyin" mesajı gösterilir. Emir kendiliğinden yeniden gönderilmez, kullanıcı isterse yeniden gönderir.
- **Duruma göre dolan alanlar** (diğer durumlarda null): `price`, `commission`, `executedAt` sadece `FILLED`'da; `rejectReason` sadece `REJECTED`'da; `reservedAmount` sadece bekleyen alımda; `reservedQuantity` sadece bekleyen satışta.

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-TRD-01 | Yetersiz bakiyeyle alım reddedilir | 6 Emir ver | Alımda buton engellenmez, kararı backend verir (M24). 422 mesajı ekranda ("Yetersiz bakiye" gibi) ve "Emirlerim'de gör" bağlantısı; emir ret nedeniyle Emirlerim'de `REJECTED` görünür (S4) | `ORDER_CREATE` |
| FR-TRD-02 | Piyasa açıkken alım hemen gerçekleşir | 6 Emir ver | 200 ve `FILLED` → "Emir gerçekleşti", "10 adet THYAO aldın.", altında fiyat ve komisyon (değerler cevaptan). Portföy ve emir listesi yenilenir (`invalidate`) | `ORDER_CREATE` |
| FR-TRD-03 | Komisyon piyasanın oranıyla alınır | 6, 7 | Komisyon gerçekleşme sonucunda ve Emirlerim'de cevaptan gösterilir. Emir ekranında komisyon hesaplanmaz, piyasanın oranı bilgi olarak yazılır ("BIST komisyonu binde 2.", öneri) | `ORDER_CREATE` |
| FR-TRD-04 | Alımda ortalama maliyet yeniden hesaplanır | 8 Portföy | Pozisyon satırındaki "Maliyet" `avgCost`'tan gösterilir (fiyat biçimi), mobil hesaplamaz | `PORTFOLIO_READ` |
| FR-TRD-05 | Eldeki adet kadar satım gerçekleşir | 6 Emir ver | Satım yönünde kullanılabilir adet gösterilir, "Tümünü sat" kısayolu adet alanına kullanılabilir adedi yazar (öneri). Başarı mesajı FR-TRD-02 gibi | `ORDER_CREATE` |
| FR-TRD-06 | Adedi 0'a inen pozisyon silinir | 8 Portföy | Yenilenen portföy cevabında pozisyon yoksa satırı da yoktur. Hiç pozisyon kalmazsa "Henüz pozisyonun yok" | `PORTFOLIO_READ` |
| FR-TRD-07 | Elde olandan fazla satış reddedilir | 6 Emir ver | Form validasyonu: satımda adet kullanılabilir adetten büyükse alan hatası "En fazla N adet satabilirsin", istek gitmez (M24). Pozisyon yoksa Sat butonu yine görünür, kullanılabilir adet 0 yazar. Backend'in 422'si de mesajla gösterilir | `ORDER_CREATE` |
| FR-TRD-08 | Miktar en az 1 tam sayı | 6 Emir ver | Adet alanı sadece rakam kabul eder (sayısal klavye, ondalık yok). Boş veya 0 ise "Adet en az 1 olmalı", istek gitmez. 400 alan altında | `ORDER_CREATE` |
| FR-TRD-09 | Sadece piyasa emri | 6 Emir ver | Emir tipi seçimi yoktur, istekte `type` her zaman `MARKET` | `ORDER_CREATE` |
| FR-TRD-10 | Kapalı piyasada emir kuyruğa alınır | 6, 7 | Kapalı piyasa uyarısı (yukarıda). 200 ve `PENDING` → "Emrin kuyruğa alındı. Piyasa açılınca açılış fiyatından gerçekleşecek." Emirlerim'de "Bekliyor" rozeti ve bloke tutar veya adet. Kapalıyken de 422 dönebilir (son fiyatla denetim), mesaj gösterilir | `ORDER_CREATE` |
| FR-TRD-11 | Pasif varlık için emir reddedilir | 6 Emir ver | 422 mesajı, emir `REJECTED`. Pasif varlık listelerde olmadığı için bu durum nadirdir | `ORDER_CREATE` |
| FR-TRD-12 | Olmayan varlık veya portföyle emir reddedilir | 6 Emir ver | 404'te backend'in mesajı ("Varlık bulunamadı" veya "Portföy bulunamadı") ve portföy listesi yenilenir | `ORDER_CREATE` |
| FR-TRD-13 | Bitmiş ligin portföyüyle emir reddedilir | 6 Emir ver | Portföy seçicide sadece emir verilebilir portföyler: kişisel portföy ya da `leagueStatus` = `ACTIVE` ve `leftAt` boş (FR-PRT-02). Ekran açıkken lig biterse backend 422 döner, mesaj gösterilir | `ORDER_CREATE` |
| FR-TRD-14 | Başlamamış ligin portföyüyle emir reddedilir | 6 Emir ver | Aynı süzme: `PENDING` ligin portföyü seçicide yok. 422 mesajı | `ORDER_CREATE` |
| FR-TRD-15 | Ligin izin vermediği piyasada emir reddedilir | 6 Emir ver | Mobil izinli piyasaları süzmez (portföy cevabında yok), 422 mesajı gösterilir ve emir `REJECTED` olur (öneri: seçicide lig portföyünün yanında izinli piyasalar bilgi olarak yazar, lig detayından) | `ORDER_CREATE` |
| FR-TRD-17 | `ORDER_CREATE` yetkisi olmayan emir veremez | 4, 5, 6, 8 | Al ve Sat butonları görünmez, emir ekranı route'u korunur (06 bölüm 6). Geliştirici modunda İzleyici emri gönderir → 403 mesajı, emir oluşmaz (FR-MOB-13, M11) | — |
| FR-TRD-18 | Kendi portföyünün emirlerini listeler | 7 Emirlerim | Üstte portföy seçici, sayfalı liste yeniden eskiye. Her satırda varlık, yön, adet, durum rozeti (Bekliyor / Gerçekleşti / Reddedildi / İptal edildi), verilme zamanı; gerçekleşende fiyat, komisyon, gerçekleşme zamanı; reddedilende ret nedeni; bekleyende bloke tutar (alım) veya bloke adet (satım). Durum filtresi (Tümü, Bekleyen, Gerçekleşen, Reddedilen, İptal; M38) isteğe bağlı `status` parametresiyle backend'de süzülür (`PENDING`, `FILLED`, `REJECTED`, `CANCELLED`); "Tümü"nde parametre gönderilmez, bilinmeyen değer 400. Liste sayfalı olduğu için telefonda süzülmez. Boşta: "Bu portföyde henüz emir yok" | `PORTFOLIO_READ` |
| FR-TRD-22 | Kendi bekleyen emrini iptal eder | 7 Emirlerim | Bekleyen emrin satırında "İptal et", onay diyaloğu ("Emir iptal edilir, bloke tutar serbest kalır"). Başarıda durum "İptal edildi" olur, portföy yenilenir | `ORDER_CANCEL`, durum `PENDING` |
| FR-TRD-23 | Bekleyen olmayan emir iptal edilemez | 7 Emirlerim | "İptal et" sadece `PENDING` emirde görünür. Ekran açıkken emir gerçekleşmişse backend 422 döner: mesaj gösterilir, liste yenilenir | `ORDER_CANCEL` |
| FR-TRD-25 | Bekleyen alım tutarı nakitte bloke edilir | 6, 7, 8 | Bloke tutar backend'den: Emirlerim'de emrin `reservedAmount`'ı, Portföy'de `reservedCash` ve azalan `availableCash`. Emir ekranındaki kullanılabilir nakit bu blokajdan sonraki değerdir | `ORDER_CREATE` |
| FR-TRD-26 | Bekleyen satış adedi bloke edilir | 6, 7, 8 | Emirlerim'de bloke adet, Portföy'de pozisyonun `reservedQuantity` ve `availableQuantity` değerleri. Satım formunun üst sınırı `availableQuantity`'dir (FR-TRD-07) | `ORDER_CREATE` |
| FR-TRD-29 | Tutarı 0,00'a yuvarlanan alım reddedilir | 6 Emir ver, 7 Emirlerim | Çok düşük fiyatlı varlıkta az adetli alım. Form denetlemez, kararı backend verir (M24): 422 mesajı ("İşlem tutarı en az 0,01 TL olmalı") ekranda, emir `REJECTED` olarak ret nedeniyle Emirlerim'de. Satışta bu kural yoktur | `ORDER_CREATE` |

Mobilde karşılığı yok: FR-TRD-16, FR-TRD-19, FR-TRD-20, FR-TRD-21, FR-TRD-24, FR-TRD-27, FR-TRD-28 (başkasının portföyü mobilde hiç seçilemez; eşzamanlılık, kuyruğun işlenmesi, lig bitişinde iptal, blokajın çözülmesi ve transaction backend'dedir. Sonuçları Emirlerim'deki duruma, portföy değerlerine ve bildirimlere (NTF) yansır; 409'da backend'in "tekrar deneyin" mesajı gösterilir.) Emirlerim'de görünen sonuçlar: bekleyen emir açılışta yeniden denetlendiği için `REJECTED` olabilir; pasifleştirilen piyasanın emri "Bekliyor"da kalır; süresi dolan ligin bekleyen emri reddedilmez, lig bitince "İptal edildi" olur ve ret nedeni taşımaz; sonuçlanan emirde bloke tutar gösterilmez (`reservedAmount` null gelir).

## Portföy ve işlem geçmişi (PRT)

Kişisel portföy ve her lig için ayrı portföy, hesaplanmış değerleriyle (B11). Ekranlar: 8 Portföy, 7 Emirlerim / işlem geçmişi ("İşlemler" sekmesi), 3 Dashboard (portföy özeti, 05'te), 6 Emir ver (portföy seçici).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-PRT-01 | Her kullanıcının kişisel portföyü var | 8 Portföy | Portföy seçicide ilk sırada "Kişisel portföy". Yeni kullanıcı başlangıç nakdini (100.000 ₺, S12) ve "Henüz pozisyonun yok, Piyasalar'dan alım yapabilirsin" boş durumunu görür | `PORTFOLIO_READ` |
| FR-PRT-02 | Portföyler listelenir | 8, 6, 7 | `GET /portfolios` sayfasız listedir, isteğe bağlı `?leagueId=` tek ligin portföyünü döner. Portföy seçici: kişisel portföy + lig portföyleri lig adıyla, lig durumu etiketiyle. `leftAt` doluysa "Ayrıldın" etiketi. Emir verilemeyen portföylerde (lig başlamadı, bitti, kullanıcı ayrıldı) Portföy ekranında Al / Sat butonları gizlenir ve "Bu portföyle emir verilemez" bilgisi yazar. Seçilen portföy oturum boyunca hatırlanır (öneri) | `PORTFOLIO_READ` |
| FR-PRT-03 | Portföy detayı görülür | 8 Portföy | Üstte özet kartı: toplam varlık, nakit, bloke nakit, kullanılabilir nakit, hisse değeri, başlangıç bakiyesi, kâr/zarar. Altta pozisyon listesi: sembol, adet (bloke varsa "N bloke"), ortalama maliyet, güncel fiyat, piyasa değeri, kâr/zarar ve yüzdesi. Pozisyona dokununca 5 Varlık detayı. Tablette özet ve liste yan yana (05), yapılmadı (M41) | `PORTFOLIO_READ` |
| FR-PRT-04 | Değerler güncel fiyatla hesaplanır | 8 Portföy | Bütün değerler cevaptan gösterilir, mobil formül uygulamaz. Portföy periyodik yenilenir (FR-MOB-10), kâr/zarar renkli (ortak kurallar) | `PORTFOLIO_READ` |
| FR-PRT-05 | Bloke tutarlar ayrıca gösterilir | 8, 6 | "Nakit", "Bloke" ve "Kullanılabilir" ayrı satırlarda. Bloke 0 ise satır gizlenmez, 0 yazar (öneri). Emir ekranı `availableCash` ve `availableQuantity`'yi kullanır | `PORTFOLIO_READ` |
| FR-PRT-07 | İşlem geçmişi görülür | 7 → "İşlemler" sekmesi | Seçili portföyün gerçekleşen işlemleri, sayfalı, yeniden eskiye: varlık, yön, adet, fiyat, komisyon, zaman. Boşta: "Henüz gerçekleşen işlem yok" | `PORTFOLIO_READ` |
| FR-PRT-08 | `PORTFOLIO_READ` olmayan portföy okuyamaz | Alt menü, 7, 8 | Alt menüde Portföy sekmesi, Menü'de Emirlerim görünmez, route'lar korunur. Dashboard'da portföy özeti çizilmez. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-PRT-06 (başkasının portföy id'si mobilde hiçbir ekranda istenmez, sıralamadaki diğer üyelerin portföyü açılmaz; 06 bölüm 8).

## Ligler (LGE)

Arkadaşlar arası yatırım ligi: kurma, davet koduyla katılma, sıralama, bitiş ve kazanan, OWNER işlemleri, ligden ayrılma (S13). Ekranlar: 9 Ligler, 10 Lig oluştur / düzenle, 11 Lig detayı ve sıralama, 8 Portföy (lig portföyü). Lig durumu her zaman cevaptaki `status` alanından okunur (FR-LGE-25); mobil `startAt` / `endAt`'ı cihaz saatiyle karşılaştırmaz (M27), sunucu saati cihazdan birkaç saniye farklı olabilir. Buton koşulları lig detayındaki `myRole` (`OWNER`, `MEMBER`, üye değilse null), `leftAt` ve `status` alanlarından okunur. `myRole` ligden ayrılan üyede de `MEMBER` kalır, bu yüzden `leftAt`'e de bakılır. Lig içi rollerin ve butonların tam listesi [06](06-authentication-authorization.md) bölüm 7–8'de.

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-LGE-01 | Yatırımcı lig kurar | 9 → 10 | Ligler'in altında "Lig oluştur" butonu. Başarıda "Lig oluşturuldu" ve yeni ligin detayı (11) açılır; davet kodu kopyalanabilir hâlde üstte görünür (8 karakter; karışan 0, O, 1, I ve L kodda yoktur) | `LEAGUE_CREATE` |
| FR-LGE-02 | Lig alanları doğrulanır | 10 Lig oluştur | Form: ad, başlangıç bakiyesi, başlangıç ve bitiş zamanı (tarih + saat seçici), izinli piyasalar (piyasa listesinden çoklu seçim, istekte kodlarıyla: `marketCodes`). Validasyon: ad 3–50 karakter, bakiye 1.000–10.000.000 ve en fazla 2 ondalık, bitiş başlangıçtan sonra ve en fazla 1 yıl sonra (1 yıl denetimi öneri: iki form alanı karşılaştırılır, cihaz saati gerekmez), en az bir piyasa. "Başlangıç gelecekte ve en geç 1 yıl içinde olmalı" kuralını mobil cihaz saatiyle denetlemez, backend'in 400'ü `startAt` veya `endAt` alanının altında gösterilir (M27). Seçilen zaman İstanbul saati olarak ofsetsiz gönderilir: `2026-12-25T10:00:00` (NFR-API-08). `Z` veya `+03:00` içeren zaman 400 alır; Dart'ta UTC `DateTime`'ın `toIso8601String()` çıktısı `Z` ile biter, kullanılmaz. Bilinmeyen piyasa 404, pasif piyasa 422 alır, mesaj gösterilir | `LEAGUE_CREATE` |
| FR-LGE-03 | Davet koduyla lige katılınır | 9 Ligler | "Koduyla katıl" sayfası: davet kodu alanı. Baştaki ve sondaki boşluk atılır; küçük harfli kod da kabul edilir, dönüşümü backend yapar. Kod 8 karakterdir ama alana uzunluk sınırı konmaz, yoksa boşlukla yapıştırılan kod kesilir (öneri). Başarıda "Lige katıldın", ligin detayı açılır, portföy listesi yenilenir (yeni lig portföyü) | `LEAGUE_JOIN` |
| FR-LGE-04 | Geçersiz kodla katılım reddedilir | 9 Ligler | 404'te alanın altında "Bu davet koduyla bir lig bulunamadı" (backend mesajı) | `LEAGUE_JOIN` |
| FR-LGE-05 | Başlamış veya bitmiş lige katılım reddedilir | 9 Ligler | 422 mesajı alanın altında | `LEAGUE_JOIN` |
| FR-LGE-06 | Bir lige iki kez katılınmaz | 9 Ligler | 409 mesajı alanın altında ("Zaten bu ligin üyesisiniz") | `LEAGUE_JOIN` |
| FR-LGE-07 | OWNER başlamadan ayarları düzenler | 11 → 10 | Detayda "Düzenle" → aynı form dolu açılır; başlangıç bakiyesi kilitli ve yanında "Değiştirilemez" yazar, istekte gönderilmez (öneri). Diğer alanların hepsi zorunludur, değişmeyen de gönderilir. Ligde olup sonradan pasifleşen piyasa formda "Pasif" etiketiyle seçili görünür ve kalabilir; yeni bir pasif piyasa eklenemez (422). Pasif piyasa Yatırımcı'ya `GET /markets`'te gelmediği için seçim listesi lig detayındaki `markets` ile birleştirilir. Formun altında davet kodu ve üyeler de görünür (M38). Başarıda "Lig güncellendi" ve detay yenilenir | `LEAGUE_CREATE`, OWNER, `PENDING` |
| FR-LGE-08 | OWNER olmayan ve başlamış lig düzenlenemez | 11 Lig detayı | "Düzenle" sadece OWNER'a ve `PENDING` ligde görünür. Ekran açıkken lig başladıysa 422 mesajı, detay yenilenir | `LEAGUE_CREATE`, OWNER |
| FR-LGE-09 | OWNER başlamadan üye çıkarır | 11 Lig detayı, 10 (düzenleme) | Üye listesinde her üyenin yanında "Çıkar" (kendi satırında yok), onay diyaloğu ("X ligden çıkarılır, portföyü silinir"). Backend davet kodunu yeniler, eski kod 404 verir. Bu yüzden başarıda sadece üye listesi değil, bütün lig detayı yeniden okunur; yoksa ekranda eski kod kalır. Düzenleme formunda da aynıdır, ama formda yazılmış ve henüz kaydedilmemiş alanlar silinmez (M38) | `LEAGUE_CREATE`, OWNER, `PENDING` |
| FR-LGE-10 | Ligler listelenir | 9 Ligler | İki sekme: "Liglerim" (`scope=mine`, sadece `LEAGUE_JOIN` olana) ve "Tüm ligler" (`scope=all`). `LEAGUE_JOIN` yoksa sadece "Tüm ligler" (M8). Kartta ad, durum etiketi, başlangıç–bitiş, başlangıç bakiyesi, üye sayısı (`memberCount`, süren ligden ayrılanlar sayılmaz); `leftAt` doluysa "Ayrıldın" etiketi. Sayfalı. Boşta: Liglerim "Henüz bir lige üye değilsin. Lig kur veya davet koduyla katıl", Tüm ligler "Henüz lig yok" | `LEAGUE_READ` |
| FR-LGE-11 | Lig detayı görülür | 11 Lig detayı | Ad, durum etiketi, başlangıç ve bitiş zamanı, başlangıç bakiyesi, izinli piyasalar, kurucu, üyeler (sayısıyla). `members` ve `memberCount` süren ligden ayrılanları içermez. `myRole` ve `leftAt` isteği yapan kullanıcınındır; `leftAt` doluysa "Ayrıldın" etiketi (öneri). `inviteCode` doluysa kod ve "Kopyala" (panoya, "Kod kopyalandı"); üye olmayana ve ayrılana null gelir, alan görünmez. 404'te "Lig bulunamadı" ve Ligler'e dönülür | `LEAGUE_READ` |
| FR-LGE-12 | Sıralama toplam varlığa göre, eşitlikte önce katılan | 11 → "Sıralama" sekmesi | `GET /leagues/{id}/ranking` sayfasız düz listedir: `rank`, `userId`, `displayName`, `totalValue`, `profitLoss`, `joinedAt`. Satırlar backend'in sırasıyla: sıra numarası, görünen ad, toplam varlık, kâr/zarar (renkli). İlk üç sıra (`rank` 1–3) madalyayla gösterilir (M38). Kullanıcının kendi satırı `userId` ile bulunur ve vurgulanır. Portföy id'si gelmez, satırdan portföye geçilmez (INV-07). Mobil sıralamayı yeniden dizmez | `LEAGUE_READ` |
| FR-LGE-13 | Sıralama güncel fiyatla hesaplanır | 11 Sıralama | `ACTIVE` ligde sıralama periyodik yenilenir (FR-MOB-10). Sıralama cevabında `status` yoktur; ekran ligin bittiğini fark etsin diye her yenilemede lig detayı da okunur (öneri) | `LEAGUE_READ` |
| FR-LGE-14 | Başlamadan herkes aynı değerle başlar | 11 Sıralama | `PENDING` ligde üstte "Lig henüz başlamadı, sıralama katılım sırasına göre" bilgisi. Periyodik yenileme yok | `LEAGUE_READ` |
| FR-LGE-16 | Biten ligin sıralaması sabitlenir | 11 Sıralama, 8 Portföy | `FINISHED` ligde üstte "Lig bitti" ve kazanan kartı: `rank` = 1 olan üyenin adı ve toplam varlığı (ayrı bir kazanan alanı yoktur). Kullanıcı kazandıysa "Tebrikler, ligi kazandın!" (öneri). Periyodik yenileme yok. Bitiş görevi `status` `FINISHED` olduktan birkaç saniye sonra çalışabilir; sıralama o arada hâlâ değişebilir ve bu, cevaptan anlaşılmaz. Bu yüzden `FINISHED` görülünce sıralama 10 sn sonra bir kez daha okunur (süre öneri). Lig ekran açıkken bittiyse kazanan kartı bu ikinci okumadan sonra çıkar, o ana kadar "Sonuçlar hesaplanıyor" yazar (öneri). Sıralamadaki `totalValue` sabittir, portföydeki `totalValue` güncel fiyatla değişmeye devam eder. İkisi farklı olabileceği için not gösterilir (öneri): sıralamada "Sıralama bitiş anındaki değerlerle sabitlendi.", Portföy'de "Bu lig bitti. Portföy değeri güncel fiyatla değişir, lig sonucun sıralamada sabittir." | `LEAGUE_READ` |
| FR-LGE-18 | Bitiş zamanı geçmiş ligde emir verilemez | 6, 8 | Backend durumu `FINISHED` gösterdiği için (FR-LGE-25) portföy seçici ve Portföy ekranı bu ligle emir önermez. Durum `status` / `leagueStatus` alanından okunur, cihaz saatinden hesaplanmaz. Ekran açıkken süre dolarsa backend 422 döner, mesaj gösterilir | `ORDER_CREATE` |
| FR-LGE-20 | Yetkisi olmayan lig kuramaz ve katılamaz | 9 Ligler | "Lig oluştur" `LEAGUE_CREATE`, "Koduyla katıl" ve "Liglerim" `LEAGUE_JOIN` yoksa görünmez; İzleyici, Admin ve Piyasa Yöneticisi ligleri sadece görür (M8). Geliştirici modunda 403 mesajı (FR-MOB-13) | — |
| FR-LGE-21 | OWNER başlamamış ligi siler | 11 Lig detayı | "Ligi sil" (menüde, kırmızı), onay diyaloğu ("Lig, bütün üyelikler ve lig portföyleri silinir. Bu işlem geri alınamaz"). Başarıda Ligler'e dönülür, listeler ve portföy listesi yenilenir | `LEAGUE_CREATE`, OWNER, `PENDING` |
| FR-LGE-22 | Üye başlamamış ligden ayrılır | 11 Lig detayı | "Ligden ayrıl", onay diyaloğu ("Üyeliğin ve bu ligdeki portföyün silinir"). Başarıda Ligler'e dönülür, lig "Liglerim"den kalkar, portföy listesi yenilenir | `LEAGUE_JOIN`, üye, OWNER değil |
| FR-LGE-23 | Üye süren ligden ayrılır | 11 Lig detayı | `ACTIVE` ligde onay diyaloğu: "Sıralamadan çıkarsın, bekleyen emirlerin iptal edilir ve tekrar katılamazsın. Portföyün silinmez, okuyabilirsin." Başarıda lig, portföy ve emir listesi yenilenir: lig "Liglerim"de "Ayrıldın" etiketiyle kalır, portföyü emir verilemez olarak görünür (FR-PRT-02), bekleyen emirleri "İptal edildi" olur. Yeniden katılmak isterse 422 alır (409 değil), mesaj katılma sayfasında | `LEAGUE_JOIN`, üye, OWNER değil, `leftAt` boş |
| FR-LGE-24 | OWNER ve biten ligin üyesi ayrılamaz | 11 Lig detayı | "Ligden ayrıl" OWNER'a ve `FINISHED` ligde gösterilmez. OWNER'a `PENDING` ligde "Ligden ayrılmak için ligi silmelisin" bilgisi (öneri). İstek yine giderse 422 mesajı | `LEAGUE_JOIN` |
| FR-LGE-25 | API'deki lig durumu saate göre | 8, 9, 11, 6 | Bütün ekranlarda durum etiketi (Başlamadı / Devam ediyor / Bitti) `status` veya `leagueStatus`'tan gelir; mobil durum hesaplamaz. Liste ve detay yenilendikçe etiket kendiliğinden değişir | `LEAGUE_READ` |

Mobilde karşılığı yok: FR-LGE-15, FR-LGE-17, FR-LGE-19 (bitiş görevi, tekrar işlenmeme ve test endpoint'i backend'dedir. Sonuçları "Bitti" etiketi, sabit sıralama ve "Lig bitti" bildirimiyle görünür.)

## İzleme listesi (WCH)

Kullanıcının takip ettiği varlıkları adlandırılmış listelerde toplaması. Ekranlar: 17 İzleme listesi, 5 Varlık detayı ("İzleme listesine ekle").

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-WCH-01 | İzleme listesi oluşturulur | 17, 5 | "Yeni liste" diyaloğu: ad (1–50 karakter, boşluk atılır). 409 alan altında ("Bu adla bir listeniz var"). Başarıda yeni liste seçili olur | `WATCHLIST_MANAGE` |
| FR-WCH-02 | Listeler varlıklarıyla görülür | 17 İzleme listesi | Üstte liste seçici (sekme veya açılır liste), altta seçili listenin varlıkları sembole göre sıralı: sembol, ad, güncel fiyat, `active` false ise "Pasif" rozeti. Liste cevabı sayfasızdır. Varlığa dokununca 5 Varlık detayı. Ekran açılınca ve aşağı çekince yenilenir. Boşta: hiç liste yoksa "Henüz listen yok" ve "Liste oluştur"; liste boşsa "Bu listede varlık yok, Piyasalar'dan ekleyebilirsin" | `WATCHLIST_MANAGE` |
| FR-WCH-03 | Listenin adı değişir | 17 İzleme listesi | Liste menüsünde "Yeniden adlandır", FR-WCH-01 ile aynı diyalog ve kurallar | `WATCHLIST_MANAGE` |
| FR-WCH-04 | Liste silinir | 17 İzleme listesi | Liste menüsünde "Sil", onay diyaloğu ("Liste ve içindeki varlıklar listeden kalkar, varlıklar etkilenmez") | `WATCHLIST_MANAGE` |
| FR-WCH-05 | Listeye varlık eklenir | 5 Varlık detayı | "İzleme listesine ekle" → ayrı sayfada listeler ve "Yeni liste". Seçince "THYAO, Favoriler listesine eklendi"; cevap listenin son hâlidir. Pasif varlık da eklenebilir (S15). 409 mesajı ("Bu varlık listede zaten var") | `WATCHLIST_MANAGE` |
| FR-WCH-06 | Listeden varlık çıkarılır | 17 İzleme listesi | Satırı kaydırınca veya satır menüsünde "Listeden çıkar"; onay yok, SnackBar'da "Geri al" (öneri: geri al, varlığı yeniden ekler) | `WATCHLIST_MANAGE` |
| FR-WCH-08 | Yetkisi olmayan izleme listesi kullanamaz | Menü, 5 | Menü'de "İzleme listesi" ve varlık detayındaki buton `WATCHLIST_MANAGE` yoksa görünmez, route korunur. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-WCH-07 (başkasının listesi mobilde hiç seçilemez, liste cevabı sadece kendi listeleridir).

## Fiyat alarmı (ALR)

Bir varlık için hedef fiyat; fiyat hedefe ulaşınca bir kez bildirim. Düzenleme ve yeniden etkinleştirme yoktur (M25). Ekranlar: 18 Fiyat alarmları, 5 Varlık detayı ("Alarm kur").

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-ALR-01 | Fiyat alarmı kurulur | 5 → alarm formu | "Alarm kur" sayfası: varlık ve güncel fiyatı (bilgi), koşul (Fiyat üstüne çıkınca / altına inince), hedef fiyat. Validasyon: hedef en az 0,0001, en fazla 10 tam ve 4 ondalık hane. Varlığın `active` değeri false ise "Alarm kur" gösterilmez (öneri). Varlık veya piyasası pasifse 422 "Bu varlık pasif, alarm kurulamaz" (S15); pasif piyasanın varlığında `active` true olabildiği için bu mesaj her durumda gösterilir. Başarıda "Alarm kuruldu" | `ALERT_MANAGE` |
| FR-ALR-03 | Tetiklenen alarm bildirim oluşturur ve pasifleşir | 18, 12 | Tetiklenen alarm listede "Tetiklendi" rozeti ve tetiklenme zamanıyla, soluk görünür. Bildirim Bildirimler'de ve rozette (FR-NTF-05) | `ALERT_MANAGE` |
| FR-ALR-04 | Alarm bir kez tetiklenir | 18 Fiyat alarmları | Tetiklenmiş alarmda "Yeniden etkinleştir" ve "Düzenle" yoktur (M25); kullanıcı silip yenisini kurar | `ALERT_MANAGE` |
| FR-ALR-05 | Kurulduğu anda koşulu sağlanan alarm ilk fiyat denetiminde tetiklenir | 5 → alarm formu | Alarm hemen değil, fiyatın sonraki değişiminde tetiklenir. Formda kısa not (öneri): "Alarm, fiyat bir sonraki değiştiğinde denetlenir". Piyasa kapalıysa (`open` false) ek olarak "Piyasa kapalı, alarm genelde açılışı bekler". Mobil koşulun o anda sağlanıp sağlanmadığını hesaplamaz | `ALERT_MANAGE` |
| FR-ALR-06 | Alarmlar listelenir | 18 Fiyat alarmları | Sayfalı, yeniden eskiye: sembol, koşul etiketi, hedef fiyat, durum (Aktif / Tetiklendi), kurulma ve tetiklenme zamanı. Satıra dokununca 5 Varlık detayı. Üstte "Yeni alarm" varlık seçimiyle açılır (Piyasalar'a gider, öneri). Boşta: "Henüz alarmın yok. Varlık detayından alarm kurabilirsin" | `ALERT_MANAGE` |
| FR-ALR-07 | Alarm silinir | 18 Fiyat alarmları | Satır menüsünde "Sil", onay diyaloğu. Başarıda liste yenilenir. Tetiklenmiş alarm da silinir, bildirimi kalır | `ALERT_MANAGE` |
| FR-ALR-09 | Yetkisi olmayan alarm kullanamaz | Menü, 5 | Menü'de "Fiyat alarmları" ve varlık detayındaki buton `ALERT_MANAGE` yoksa görünmez, route korunur. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-ALR-02, FR-ALR-08 (alarm denetimi fiyat değişiminde backend'de yapılır, fiyat hedefe eşitse de tetiklenir; başkasının alarmı mobilde seçilemez).

## Bildirim (NTF)

Uygulama içi bildirimler, push yok. Ekranlar: 12 Bildirimler, AppBar'daki zil ve okunmamış rozeti (her ekranda, 06 bölüm 6).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-NTF-01 | Bildirimler listelenir | 12 Bildirimler | Sayfalı, yeniden eskiye: tür simgesi, başlık, metin, zaman. Okunmamışlar kalın ve solda nokta. Boşta: "Bildirimin yok" | Herkes |
| FR-NTF-02 | Bir bildirim okundu yapılır | 12 Bildirimler | Bildirime dokununca okundu yapılır ve türüne göre ilgili ekrana gidilir: fiyat alarmı → 18 Alarmlar, lig bitti → 9 Ligler, emir → 7 Emirlerim (öneri; bildirimde hedef kaydın id'si yok). Cevap bildirimin son hâlidir; okunmuş bildirimde istek yine 200 döner. Rozet yenilenir | Herkes |
| FR-NTF-03 | Bütün bildirimler okundu yapılır | 12 Bildirimler | Listenin üstünde "Tümünü okundu yap" (okunmamış varsa görünür). Başarıda liste ve rozet yenilenir | Herkes |
| FR-NTF-04 | Okunmamış sayısı görülür | Bütün ekranlar | Zil ikonunda rozet: 0 ise gizli, 99'dan fazlaysa "99+". Yenileme FR-MOB-11 | Herkes |
| FR-NTF-05 | Lig bitişi ve fiyat alarmı bildirim oluşturur | 12 Bildirimler | `LEAGUE_FINISHED` (kupa simgesi) ve `PRICE_ALERT` (zil simgesi) türleri Türkçe etiketiyle. Başlık ve metin backend'den hazır gelir, mobil yeniden kurmaz. Örnek alarm: "Fiyat alarmı: BTC" / "BTC 2.500,00 TL hedefinize ulaştı. Şu anki fiyat: 2.501,20 TL". Lig bildirimi ligden ayrılmamış her üyeye gelir, ayrılana gelmez; başlığı "Lig bitti", metni `<lig adı> ligi bitti. Kazanan: <görünen ad>` | Herkes |
| FR-NTF-06 | Bekleyen emir gerçekleşince veya reddedilince bildirim | 12 Bildirimler | `ORDER_FILLED` (onay simgesi, yeşil) ve `ORDER_REJECTED` (uyarı simgesi, kırmızı). Metin backend'den hazır gelir: "Emriniz gerçekleşti" / "THYAO: 10 adet alış, 100,50 TL fiyattan" · "Emriniz reddedildi" / "THYAO: 10 adet alış. <ret nedeni>". Hemen gerçekleşen veya hemen reddedilen emir bildirim üretmez, sonucu emir ekranında görünür. Lig bitince iptal edilen emir de ayrı bildirim üretmez | Herkes |
| FR-NTF-07 | Bir bildirim silinir | 12 Bildirimler | Satırı sola kaydırınca veya satır menüsünde "Sil". Okunmuş da okunmamış da silinir. Onay yok, geri alınamaz; SnackBar'da "Bildirim silindi". Başarıda satır kalkar, rozet yenilenir. 404'te (başka cihazda silinmiş) backend mesajı görünür ve satır yine kalkar | Herkes |
| FR-NTF-08 | Okunmuş bildirimlerin hepsi silinir | 12 Bildirimler | Listenin üstünde "Okunmuşları sil" (yüklü satırlarda okunmuş varsa görünür), onay diyaloğu. Okunmamışlar kalır. Başarıda liste ve rozet yenilenir | Herkes |

Mobilde karşılığı yok: —

## Duyuru (ANN)

Admin ve Piyasa Yöneticisinin yayınladığı, herkesin gördüğü duyurular. Ekranlar: 3 Dashboard (son 3 duyuru), 16 Piyasa ve varlık yönetimi ("Duyurular" sekmesi, M9).

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-ANN-01 | Duyurular görülür | 3 Dashboard | Son 3 duyuru (`size=3`): başlık, metnin ilk iki satırı, yazar, yayın zamanı; düzenlendiyse "düzenlendi" (`updatedAt` null ise yazılmaz). Dokununca tam metin (duyuru detayı sayfası), satır sonları korunur. "Tümünü gör" sayfalı Duyurular listesine gider. Boşta: "Henüz duyuru yok" | Herkes |
| FR-ANN-02 | Duyuru yayınlanır | 16 → Duyurular | "Yeni duyuru" formu: başlık (3–100, tek satır; satır sonu 400 alır), metin (1–2.000, çok satırlı, kalan karakter sayacı). Uzunluk ve sayaç `trim().length` ile hesaplanır (öneri): Flutter'ın `maxLength`'i emojileri tek karakter sayar, backend çoğunu iki veya daha fazla sayar. Başarıda "Duyuru yayınlandı" ve liste yenilenir | `ANNOUNCEMENT_CREATE` |
| FR-ANN-03 | Duyuru düzenlenir | 16 → Duyurular | Satırda "Düzenle", aynı form dolu açılır. Yetkisi olan herkes düzenler, sadece yazar değil | `ANNOUNCEMENT_UPDATE` |
| FR-ANN-04 | Duyuru silinir | 16 → Duyurular | Satırda "Sil", onay diyaloğu. 404'te (başkası silmiş) mesaj ve liste yenilenir | `ANNOUNCEMENT_DELETE` |
| FR-ANN-05 | Yetkisi olmayan duyuru yönetemez | 16 | "Duyurular" sekmesi `ANNOUNCEMENT_*` kodlarından biri varsa görünür, butonlar kendi koduyla. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: —

## Raporlar (RPT)

Yöneticiler için özet istatistikler (M10). Ekran: 20 İstatistikler ve raporlar.

| No | Gereksinim (web) | Ekran | Mobil davranış | Görünürlük |
|---|---|---|---|---|
| FR-RPT-01 | Özet rapor görülür | 20 Raporlar | Dört sayı kartı: "Aktif kullanıcı" (`userCount` sadece aktif hesaplardır), aktif lig sayısı, bugünkü işlem sayısı, bugünkü hacim (para biçimi). Çubuk grafik: bugün en çok işlem gören en fazla 5 varlık. Pasta grafik: bugünkü hacmin piyasalara dağılımı, bugün işlemi olmayan piyasa yer almaz; yanında piyasa adı ve tutar yazar, yüzde yazmaz (M38). Bugün işlem yoksa (iki liste boş, hacim 0) grafiklerin yerine "Bugün henüz işlem yok". Aşağı çekince yenilenir. Telefonda kartlar 2×2; tablette 4 yan yana (05), yapılmadı (M41) | `REPORT_READ` |
| FR-RPT-04 | Yetkisi olmayan raporu göremez | Menü | Menü'de "Raporlar" `REPORT_READ` yoksa görünmez, route korunur. Geliştirici modunda 403 mesajı (FR-MOB-13) | — |

Mobilde karşılığı yok: FR-RPT-02, FR-RPT-03 (değerlerin hesaplama kuralları backend'dedir; mobil gelen değerleri gösterir, yeniden hesaplamaz).

## Mobile özel gereksinimler

Bu gereksinimler sadece mobildedir, web `requirements.md`'de karşılıkları yoktur (M13). Kabul kriterleri mobil testlerle (`test/`) veya `docs/test-plan.md`'deki elle senaryolarla doğrulanır. Test adı numarayla başlar: `test('FR-MOB-04 Korunan istekte 401 token'ı siler ve Login'e götürür', ...)`.

### Fonksiyonel (FR-MOB)

| No | Gereksinim | Ekran | Kabul kriteri (ölçülebilir) | İlgili |
|---|---|---|---|---|
| FR-MOB-01 | Token güvenli saklanır | — | Başarılı giriş veya kayıttan sonra token `flutter_secure_storage`'da tek anahtarla (`auth_token`) bulunur. `shared_preferences`'ta token, şifre veya kullanıcı verisi yoktur. Şifre hiçbir depoda yoktur | Kesin kural 2, 06 bölüm 3 |
| FR-MOB-02 | Açılışta otomatik giriş | Açılış | Token varken uygulama açılınca `GET /users/me` çağrılır; 200'de Login görünmeden Dashboard açılır. Token yokken istek atılmadan Login açılır. 401'de token silinir ve Login açılır. Ağ hatası veya zaman aşımında token silinmez, "Tekrar dene" ve "Çıkış yap" görünür | M5, M27, FR-AUTH-12 |
| FR-MOB-03 | Sunucu uyanırken bekleme mesajı | Açılış, 1, 2 | Açılıştaki `/users/me`, login veya register isteği 10 saniyede cevaplanmazsa "Sunucu uyanıyor, bu 1–2 dakika sürebilir" metni görünür. Cevap gelince metin kalkar | M20, 06 karar 4 |
| FR-MOB-04 | Korunan istekte 401 oturumu kapatır | Her ekran | Login ve register dışındaki bir istek 401 alınca: token silinir, kullanıcıya bağlı provider'lar sıfırlanır, Login açılır, SnackBar'da `exception.code` `1007` ise backend mesajı ("Hesabınız pasif"), `1005` ise veya kod okunamazsa mobilin kendi metni "Oturumun sona erdi, yeniden giriş yap" görünür. Login ve register cevabındaki 401 token'ı silmez, form hatasıdır. Aynı anda gelen birden fazla 401 tek bir oturum kapatma ve tek SnackBar üretir | M5, M27, FR-AUTH-08…11 |
| FR-MOB-05 | 403 oturumu kapatmaz | Her ekran | 403'te `ApiError` mesajı SnackBar'da görünür, token ve oturum kalır, `/users/me` bir kez yenilenir (FR-MOB-06) | M27, NFR-SEC-05 |
| FR-MOB-06 | Yetki listesi yenilenir | Her ekran | `/users/me` şu anlarda yeniden okunur: her 403'ten sonra, uygulama öne gelince, ekran 15'te kendi rolü kaydedilince. Ekran 13'te ad değişince `PUT /users/me`'nin cevabı kullanılır: aynı nesnedir, ikinci istek atılmaz. Yeni `permissions[]` ile menü ve butonlar aynı karede güncellenir; açık ekranın yetkisi kalktıysa Dashboard'a gidilir. Periyodik Timer yoktur | M27, B3, FR-ROLE-04, FR-USR-04 |
| FR-MOB-07 | Çıkışta kullanıcı verisi temizlenir | 13 Profil | Çıkıştan sonra token yoktur ve kullanıcıya bağlı provider'lar sıfırlanmıştır: aynı cihazda başka kullanıcıyla girildiğinde önceki kullanıcının portföyü, emirleri, bildirimleri hiçbir karede görünmez. Logout isteği başarısız olsa da çıkış tamamlanır | FR-AUTH-15, 06 karar 5 |
| FR-MOB-08 | Route koruması | Bütün ekranlar | Girişsiz kullanıcı Login ve Register dışındaki her route'tan Login'e gider. Girişli kullanıcı Login / Register'dan Dashboard'a gider. Gereken kodu olmayan route'a gidiş Dashboard'a döner ve "Bu sayfaya erişim yetkin yok" SnackBar'ı çıkar (geliştirici modu kapalıyken). Ekran–kod eşlemesi 06 bölüm 6 | M6, 06 karar 1 |
| FR-MOB-09 | Menü yetki koduna göre | Alt menü, Menü | Alt menü ve Menü sayfası öğeleri 06 bölüm 6'daki kodlarla gösterilir; rol adına bakılmaz. Başlangıç eşlemesiyle dört rol 06'daki dört farklı menüyü görür. Öğesi kalmayan bölümün başlığı da görünmez | M6, Mobil.txt "rollere göre farklı menü" |
| FR-MOB-10 | Fiyatlar ekran açıkken periyodik yenilenir | 4, 5, 8, 11 | Ekran açıkken fiyatlar (ve portföy değerleri, sıralama) ayardaki aralıkla (3 veya 5 sn) yeniden istenir. Ekran kapanınca veya uygulama arka plana geçince istek durur (Timer iptal). Yenileme hatası ekrandaki son veriyi silmez. Ekran 11'de sadece `ACTIVE` ligde yenilenir, sıralamayla birlikte lig detayı da okunur (öneri); lig bitince sıralama 10 sn sonra bir kez daha okunur (FR-LGE-13, 16) | M4, AGENTS "Ekran kuralları", 03 bölüm 7 |
| FR-MOB-11 | Okunmamış bildirim rozeti | AppBar (her ekran) | Zil ikonundaki rozet `unread-count`'u gösterir: 0 ise gizli, 99'dan büyükse "99+". 30 saniyede bir, uygulama öne gelince ve bildirim okundu yapılınca yenilenir | B8, FR-NTF-04, 03 bölüm 7 |
| FR-MOB-12 | Ayarlar cihazda | 19 Ayarlar | Tema (açık / koyu / sistem) ve fiyat yenileme aralığı (3 / 5 sn) seçilir, `shared_preferences`'ta saklanır, uygulama yeniden açılınca korunur ve çıkışta silinmez. Ayarlar ekranında uygulama sürümü ve API adresi (bilgi) görünür (öneri) | M4 |
| FR-MOB-13 | Geliştirici modu | 19 Ayarlar | Sadece debug derlemede Ayarlar'da "Geliştirici modu" anahtarı vardır ("Gizli butonları göster. Sadece test sürümünde görünür."); release derlemede yoktur. Açıkken yetki kodu eksik butonlar ve menü öğeleri "geliştirici" işaretiyle görünür, route koruması yetki kodunu atlar; ek koşullar (OWNER, durum) uygulanmaya devam eder. Bu yolla gönderilen yetkisiz istek backend'den 403 alır ve mesajı görünür | M11, INV-08, 06 bölüm 7 |
| FR-MOB-14 | Sayfalı listeler sonsuz kaydırmayla yüklenir | 7, 9, 12, 14, 18, 4, 3 (duyurular) | İlk sayfa 20 kayıt. Liste sonuna gelince sonraki sayfa istenir, yüklenirken altta gösterge; son sayfadan sonra istek atılmaz. Aşağı çekince ilk sayfadan yenilenir. Sonraki sayfa hatası listeyi silmez, altta "Tekrar dene" | NFR-API-04, B9 |
| FR-MOB-15 | Fiyatın yönü son yenilemeye göre gösterilir | 4 | Yenilemede fiyatı bir öncekinden yüksek gelen varlığın fiyatı yeşil ve yukarı oklu, düşük gelenin kırmızı ve aşağı oklu olur; değişmeyen nötr kalır. İlk yüklemede ok yoktur. Sadece ekrandaki iki değer karşılaştırılır, yüzde hesaplanmaz ve günlük değişim gibi sunulmaz | FR-MOB-10, M33 |
| FR-MOB-16 | Girişten ana sayfaya geçiş | 1, 2 → 3 | Giriş veya kayıt başarılı olunca kullanıcının çubuğu ekranı kaplar, "Hoş geldin, <görünen ad>" yazar, sonra ana sayfadaki sıra satırına oturur; devam eden ligi yoksa kişisel portföy bölümüne (öneri). Geçiş 2,5 saniyeyi aşmaz ve ana sayfanın istekleri geçiş sürerken başlar. İstek başarısızsa geçiş oynamaz, form hatası görünür. Cihazda animasyonlar kapalıysa doğrudan ana sayfa açılır | M33, FR-AUTH-01, FR-AUTH-05 |

### Fonksiyonel olmayan (NFR-MOB)

| No | Gereksinim | Ekran | Kabul kriteri (ölçülebilir) | İlgili |
|---|---|---|---|---|
| NFR-MOB-01 | Telefon ve tablet düzeni | Bütün ekranlar | 360 dp genişlikte (küçük telefon) hiçbir ekranda taşma uyarısı (overflow) yoktur. 600 dp ve üzerinde (tablet) alt menü yerine yan menü, 720 dp ve üzerinde liste–detay ekranlarında (14, 9 → 11, 4 → 5) liste ve detay yan yana (yapılmadı, M41). Dikey ve yatay yönde çalışır. Düzenler 05 bölüm 9'da | Mobil.txt "responsive", AGENTS "Ekran kuralları" |
| NFR-MOB-02 | Loading, Error, Empty | Bütün veri ekranları | Her veri ekranı yüklenirken `LoadingView`, hatada `ErrorView` + "Tekrar dene", boş listede ekrana özel `EmptyState` metni gösterir (modül tablolarındaki metinler) | Mobil.txt, AGENTS "Ekran kuralları" |
| NFR-MOB-03 | Zaman aşımları | — | Açılıştaki `/users/me`, login ve register 150 sn, diğer istekler 30 sn sonra zaman aşımına düşer ve "Tekrar dene" gösterilir. Riverpod otomatik yeniden denemesi kapalıdır (`ProviderScope(retry:)`) | M20, 03 bölüm 3 |
| NFR-MOB-04 | Token ve şifre loglanmaz | — | Kodda token, şifre veya `Authorization` başlığını yazdıran `print` / `debugPrint` / log yoktur; dio `LogInterceptor` eklenmez. Kod incelemesi ve `grep` ile doğrulanır | Kesin kural 2, 06 bölüm 3 |
| NFR-MOB-05 | Canlıda HTTPS | — | Release derleme sadece `https://` adresle çalışır; düz HTTP izni (cleartext) sadece `android/app/src/debug/AndroidManifest.xml`'dedir. Adres koda yazılmaz, `--dart-define=API_BASE_URL` ile verilir | AGENTS "Bilinen tuzaklar", 03 bölüm 8 |
| NFR-MOB-06 | Türkçe arayüz | Bütün ekranlar | Bütün arayüz metinleri Türkçedir; sabit değerler Türkçe etiketle gösterilir (ortak kurallar). Kod, değişken ve dosya adları İngilizcedir. Çoklu dil yok | AGENTS "Klasör yapısı ve adlandırma" |
| NFR-MOB-07 | Android | — | Uygulama Android emülatörde ve release APK olarak (`flutter build apk --release`) çalışır; canlı API ile giriş, emir ve lig akışları uçtan uca tamamlanır (`docs/test-plan.md`). iOS ve Flutter web hedef değildir | Mobil.txt "en az bir platform" |
| NFR-MOB-08 | Statik analiz temiz | — | `flutter analyze` "No issues found" verir (`flutter_lints` kuralları); her görev sonunda çalıştırılır | CLAUDE.md "Oturum akışı" |
| NFR-MOB-09 | Test adlarında gereksinim numarası | — | `test/` altındaki her test adı bir gereksinim numarasıyla başlar (`FR-…`, `NFR-…`, `FR-MOB-…`, `INV-…`); kabul kriteri (`K`) numarası kullanılmaz. Bütün testler `flutter test` ile geçer | M12, AGENTS PDD kuralı 4 |
| NFR-MOB-10 | Kodun prompt'a izlenebilmesi | — | `lib/` ve `test/` altındaki her Dart dosyasının ilk satırı üreten prompt'u yazar: `// P05 – Piyasalar ekranı`. Her ekran 10'da en az bir gereksinim satırında görünür | AGENTS PDD kuralı 3, 5 |
| NFR-MOB-11 | Tek yükleme göstergesi | Bütün ekranlar | Buton, açılış ve aşağı çekince yenileme aynı göstergeyi (sırası değişen üç çubuk) kullanır; Flutter'ın yuvarlak göstergesi kullanılmaz. Yanında ne yapıldığı yazar ("Giriş yapılıyor", "Fiyatlar yenileniyor"). Listelerin ilk yüklemesinde gri iskelet satırlar görünür. Cihazda animasyonlar kapalıysa gösterge hareketsizdir, metin kalır | M33, NFR-MOB-02 |

### Web'in fonksiyonel olmayan gereksinimleri

Web Faz 10'da (AI test ajanı) eklenen veya değişen NFR'ler ve mobile etkileri. Başlıklar web'den aynen alınmıştır, kabul kriterleri web `docs/requirements.md`'dedir. Diğer web NFR'leri bu dosyada sadece mobili ilgilendirdikleri yerde numarayla geçer.

| No | Gereksinim (web) | Mobile etkisi |
|---|---|---|
| NFR-SEC-02 | Şifre, JWT secret ve API anahtarı koda ya da yml dosyasına yazılmaz | Mobilde karşılığı yok |
| NFR-API-09 | Hiçbir API isteği 500 döndürmez | Backend ayaktayken 5xx beklenmez, gelirse backend hatasıdır. Mobil yine "Sunucuda bir hata oluştu" ve "Tekrar dene" gösterir ([06](06-authentication-authorization.md) bölüm 4) |
| NFR-WEB-01 | Uygulama tek başına açılır ve arayüzü sunar | Mobilde karşılığı yok |
| NFR-CI-02 | Aşamalar sabit sırayla çalışır, jar bir kez üretilir | Mobilde karşılığı yok |
| NFR-CI-05 | Deploy'un başarısı doğrulanır | Canlıdaki commit web `main`'in son commit'i olmayabilir: sadece test değişince deploy atlanır, uygulama aynıdır |
| NFR-CI-06 | AI ajanı kesin hatada pipeline'ı durdurur, LLM'in şüphesinde durdurmaz | Kesin hatada deploy yapılmaz, canlı API eski sürümde kalır |
| NFR-CI-07 | LLM kesintisi deploy'u tek başına durdurmaz, anahtar hatası durdurur | LLM kesintisi canlıyı etkilemez. LLM anahtarı eksik veya geçersizse deploy yapılmaz, canlı API eski sürümde kalır |
| NFR-CI-09 | AI ajanının yazdığı testler sınavdan geçip PR olur | Mobilde karşılığı yok |
| NFR-CI-10 | Kırılan test, gereksinimi değişmediyse beklentisi değiştirilmeden onarılır | Mobilde karşılığı yok |

## Invariant'lar

Invariant'lar (web `requirements.md` INV-01…08) her zaman doğru olması gereken kurallardır. Onları backend, integration testleri ve AI test ajanı denetler. Mobil bir değeri düzeltmez, gizlemez veya yeniden hesaplamaz; backend'in gönderdiğini olduğu gibi gösterir. Böylece bir ihlal olursa ekranda görünür ve yakalanır.

| INV | Mobilde nasıl görünür | Ekran |
|---|---|---|
| INV-01 Nakit negatif olmaz | Nakit, bloke ve kullanılabilir nakit cevaptan olduğu gibi gösterilir; mobil eksi değeri sıfıra çekmez. Alım formu kullanılabilir nakdi gösterir ama engellemez, kararı backend verir (M24) | 8 Portföy, 6 Emir ver, 3 Dashboard |
| INV-02 Adet negatif olmaz, elde olandan fazla satılamaz | Adet, bloke ve kullanılabilir adet cevaptan. Satım formu kullanılabilir adetten fazlasını göndermez (FR-TRD-07); yine de karar backend'dedir | 8, 6, 7 |
| INV-03 Toplam varlık = nakit + hisselerin güncel değeri | Özet kartında toplam varlık, nakit ve hisse değeri ayrı ayrı ve cevaptan gösterilir; mobil toplamı kendisi toplamaz | 8, 3, 11 |
| INV-04 Ligdeki herkes aynı bakiyeyle başlar | Lig düzenlemede başlangıç bakiyesi kilitli (FR-LGE-07). Başlamamış ligin sıralamasında herkesin toplam varlığı başlangıç bakiyesidir (FR-LGE-14). Katılan üyenin lig portföyü bu bakiyeyle görünür | 10, 11, 8 |
| INV-05 Lig sıralaması toplam varlığa göre doğru dizilir | Sıralama backend'in sırasıyla gösterilir, mobil yeniden dizmez. Ayrılan üye sıralamada yoktur (FR-LGE-23) | 11 |
| INV-06 Biten ligde işlem yapılamaz, kapalı piyasada işlem gerçekleşmez | Portföy seçici biten, başlamamış ve ayrılınan ligin portföyünü sunmaz (FR-PRT-02). Kapalı piyasada emir ekranı kuyruk uyarısı gösterir, sonuç "Kuyruğa alındı" olur (FR-TRD-10) | 6, 8, 11 |
| INV-07 Kullanıcı başkasının portföyünü göremez ve değiştiremez | Hiçbir ekran başkasının portföy, emir, liste, alarm veya bildirim id'sini istemez. Sıralamadaki diğer üyelerin portföyü açılmaz | 7, 8, 11, 12, 17, 18 |
| INV-08 Yetkisi olmayan rol emir veremez; backend 403 döner | Al / Sat butonları ve emir route'u `ORDER_CREATE` ile korunur. Geliştirici modunda İzleyici emri gönderince backend 403 döner, mesaj görünür, emir oluşmaz (FR-MOB-13) | 4, 5, 6, 8 |

## Ekranlar ve gereksinimler

Bu bölüm 20 ekranın her birini, alt ekranlarıyla (M30) birlikte, tek başına yeniden kurulabilecek ayrıntıda özetler: amaç, kim görür, ekranda ne var, hangi işlemler yapılır, hangi API'ler çağrılır, yenileme, boş ve hata durumları, gezinme ve ilgili gereksinim numaraları. 10 (izlenebilirlik) bu listeyi kullanır. Görsel düzen (renk, boşluk, kırılım noktaları) 05'tedir; davranışın kesin hâli yukarıdaki modül tablolarındadır.

**Uygulama iskeleti:** Açılış ekranı → (girişsiz) Login / Register veya (girişli) ana kabuk. Ana kabukta alt menü (Ana sayfa, Piyasalar, Portföy, Ligler, Menü; yetki koduna göre, 06 bölüm 6), her ekranın AppBar'ında bildirim zili ve okunmamış rozeti (FR-MOB-11); form sayfalarında zil yoktur. Ana sayfa, Piyasalar, Portföy ve Takip ettiklerim'de zilin yanında Fiyat alarmları kısayolu (`ALERT_MANAGE`), Piyasalar'da ayrıca Takip ettiklerim kısayolu (`WATCHLIST_MANAGE`) bulunur. Tablette (≥ 600 dp) alt menü yerine yan menü (NFR-MOB-01). Menü sayfası: İşlemler (Emirlerim, Takip ettiklerim, Fiyat alarmları), Yönetim (Kullanıcılar, Roller ve yetkiler, Piyasa yönetimi, Raporlar), Hesap (Profil, Ayarlar). Her veri ekranı Loading / Error / Empty durumlarını gösterir (NFR-MOB-02).

### Açılış ekranı (numarasız)

- **Amaç:** Token'ı okuyup otomatik giriş yapmak, sunucu uyanırken kullanıcıyı bilgilendirmek.
- **Görünen:** Uygulama adı, sırası değişen lig çubukları, yükleme göstergesi (NFR-MOB-11), "Sunucuya bağlanılıyor…"; 10 saniye sonra "Sunucu uyanıyor, bu 1–2 dakika sürebilir". Hata hâlinde "Sunucuya ulaşılamadı", "Tekrar dene" ve "Çıkış yap".
- **API:** `GET /users/me` (sadece token varsa, 150 sn zaman aşımı).
- **Gezinme:** 200 → Dashboard; token yok veya 401 → Login.
- **Gereksinimler:** FR-AUTH-12, FR-MOB-01, FR-MOB-02, FR-MOB-03, FR-MOB-04, NFR-MOB-03.

### 1. Login

- **Amaç:** Kayıtlı kullanıcının e-posta ve şifreyle girişi.
- **Kim görür:** Girişsiz kullanıcı. Girişli kullanıcı bu route'a gelirse Dashboard'a yönlenir.
- **Görünen:** Üstte sırası değişen lig çubukları (kullanıcınınki "Sen" etiketli, süs amaçlı) ve uygulama adı, altta e-posta alanı (e-posta klavyesi), şifre alanı (göster/gizle), "Giriş yap" butonu, "Hesabın yok mu? Kayıt ol" bağlantısı. Form altında hata alanı.
- **İşlemler:** Giriş yap → istek sürerken alanlar kilitli, butonda yükleme göstergesi ve "Giriş yapılıyor". Başarıda token saklanır, kullanıcı ve yetkiler bellekte, geçiş animasyonuyla (FR-MOB-16) Dashboard açılır. 401 (yanlış bilgi veya pasif hesap) formun altında backend mesajı; şifre temizlenir, e-posta kalır. 10 sn'de cevap gelmezse "Sunucu uyanıyor" metni. Ağ hatasında "Sunucuya ulaşılamadı" ve "Tekrar dene".
- **Validasyon:** E-posta boş olamaz ve biçimi geçerli olmalı, şifre boş olamaz.
- **API:** `POST /auth/login`.
- **Gezinme:** → Register, → Dashboard. Oturum düşünce (FR-MOB-04) buraya gelinir, SnackBar'da sebep görünür.
- **Gereksinimler:** FR-AUTH-05, FR-AUTH-06, FR-AUTH-07, FR-AUTH-11, FR-MOB-01, FR-MOB-03, FR-MOB-04, FR-MOB-08, FR-MOB-16, NFR-MOB-04, NFR-MOB-11.

### 2. Register

- **Amaç:** Yeni kullanıcının Yatırımcı rolüyle kaydı.
- **Kim görür:** Girişsiz kullanıcı.
- **Görünen:** E-posta, şifre (en az 8 karakter ipucuyla), görünen ad alanları, "Kayıt ol", "Zaten hesabın var mı? Giriş yap". Rol seçimi yoktur.
- **İşlemler:** Kayıt ol → başarıda token saklanır, ayrıca giriş yapmadan Dashboard açılır. 400 alan altında, 409 e-posta alanının altında.
- **Validasyon:** E-posta biçimi, şifre ≥ 8, görünen ad 1–50 (boşluk atılır). Hatalıysa istek gitmez.
- **API:** `POST /auth/register`.
- **Gezinme:** → Login, → Dashboard.
- **Gereksinimler:** FR-AUTH-01, FR-AUTH-02, FR-AUTH-03, FR-AUTH-04, FR-PRT-01, FR-MOB-01, FR-MOB-03, NFR-MOB-06.

### 3. Dashboard (Ana sayfa)

- **Amaç:** Giriş sonrası özet; kullanıcının rolüne (yetki koduna) göre farklı bölümler.
- **Düzen (M31):** Üst çubuk ve alt menü sabit, içerik aşağı kayar. Yatırımcı'da sıra: lig sırası, kişisel portföy, takip ettikleri, diğer ligleri, piyasalar, duyurular. `REPORT_READ` olanda en üstte bugünkü işlem ve hacim, altında yönetim kısayolları.
- **Kim görür:** Giriş yapmış herkes. Bölümler koda göre:
  - `PORTFOLIO_READ`: kişisel portföy özeti kartı (toplam varlık, kâr/zarar renkli, kullanılabilir nakit) ve "Portföye git".
  - `LEAGUE_READ`: devam eden en fazla 3 ligde kullanıcının sırası (sayı öneri; `LEAGUE_JOIN` yoksa son ligler). Listedeki ilk lig (öneri) en üstte, kullanıcının satırı ve sıralamadaki bir üst, bir alt komşusuyla; diğerleri "Diğer liglerin" bölümünde ad ve sırayla, "Liglere git" bağlantısıyla.
  - `WATCHLIST_MANAGE`: takip ettikleri, ilk listenin (öneri) en fazla 4 varlığı (sembol, ad, güncel fiyat) ve "Listeyi aç" (→ 17). Liste yoksa veya boşsa "Takip listesi oluştur" bağlantısı.
  - `REPORT_READ`: bugünkü işlem sayısı ve hacim mini kartı, "Raporlara git".
  - Ekran 16'nın kodlarından biri: "Piyasa yönetimi" kısayolu.
  - `USER_READ` / `ROLE_MANAGE`: "Kullanıcılar" / "Roller" kısayolları.
  - Herkes: son 3 duyuru, piyasaların açık/kapalı durumu.
- **İşlemler:** Duyuruya dokununca duyuru detayı; "Tümünü gör" → Duyurular (sayfalı, yeniden eskiye). Bölümlerden ilgili ekrana geçiş. Aşağı çekince bütün bölümler yenilenir.
- **API:** `GET /portfolios` ve kişisel portföy için `GET /portfolios/{id}` (kâr/zarar ve kullanılabilir nakit sadece detayda), `GET /leagues?scope=mine` veya `scope=all`, devam eden en fazla 3 lig için `GET /leagues/{id}/ranking` (sıra lig listesinde gelmez), `GET /admin/reports`, `GET /watchlists`, `GET /announcements?size=3`, `GET /markets` (her biri yetkisi varsa). Duyurular listesinde `GET /announcements?page=`; duyuru detayı listedeki kayıttan açılır, ayrı istek yoktur.
- **Durumlar:** Her bölüm kendi Loading / Error'unu gösterir, biri hata verince diğerleri çalışır (öneri). Duyuru yoksa "Henüz duyuru yok".
- **Gereksinimler:** FR-ANN-01, FR-PRT-02, FR-PRT-03, FR-LGE-10, FR-LGE-12, FR-RPT-01, FR-MKT-01, FR-WCH-02, FR-MOB-09, FR-MOB-11, FR-MOB-16, NFR-MOB-01, NFR-MOB-02. Ayrıntılı düzen 05'te (Faz 6).

### 4. Piyasalar

- **Amaç:** Varlıkları arama, süzme ve güncel fiyatları izleme.
- **Kim görür:** Giriş yapmış herkes.
- **Görünen:** Arama kutusu, piyasa çipleri (Tümü, BIST, NASDAQ, CRYPTO, FX; her biri açık/kapalı noktasıyla), sektör filtresi, sayfalı varlık listesi (sembol, ad, piyasa kodu, güncel fiyat). Seçili piyasanın işlem saatleri ve "Açık"/"Kapalı" rozeti.
- **İşlemler:** Arama (yazmayı bırakınca), filtreleme, varlığa dokunma → 5. "Al" satırda yoktur, sadece detaydadır (`ORDER_CREATE`).
- **API:** `GET /markets`, `GET /sectors`, `GET /instruments?market=<kod>&sector=<id>&q=&page=0&size=20`.
- **Yenileme:** Fiyatlar ayardaki aralıkla (3/5 sn), ekran açıkken (FR-MOB-10); değişen fiyatın yönü okla (FR-MOB-15). Sonsuz kaydırma (FR-MOB-14).
- **Boş:** "Aramana uyan varlık yok" + "Filtreleri temizle".
- **Tablet:** Liste solda, seçilen varlığın detayı sağda. Yapılmadı (M41).
- **Gereksinimler:** FR-MKT-01, FR-MKT-02, FR-MKT-03, FR-SIM-01, FR-TRD-17, FR-MOB-10, FR-MOB-14, FR-MOB-15, NFR-MOB-01.

### 5. Varlık detayı

- **Amaç:** Bir varlığın fiyatını, grafiğini ve işlem kısayollarını göstermek.
- **Kim görür:** Giriş yapmış herkes; butonlar kendi koduyla.
- **Görünen:** Sembol, ad, piyasa (para birimi etiketi), sektör, güncel fiyat (büyük), piyasa açık/kapalı rozeti ve saatleri, fiyat grafiği (aralık seçici 60 / 240 / 1.000 kayıt), kullanıcının bu varlıktaki pozisyonu varsa adedi (öneri, portföyden).
- **İşlemler:** Al, Sat (`ORDER_CREATE` → 6), İzleme listesine ekle (`WATCHLIST_MANAGE`, liste seçim sayfası; varlığın zaten bulunduğu liste seçilemez), Alarm kur (`ALERT_MANAGE`, alarm sayfası; pasif varlıkta gösterilmez, öneri).
- **API:** `GET /instruments/{id}`, `GET /markets` (para birimi, saatler, `open`), `GET /instruments/{id}/prices?limit=`, `GET /watchlists` (liste seçimi), `POST /watchlists/{id}/items`, `POST /watchlists`, `POST /alerts`.
- **Yenileme:** Ekran açıkken fiyat ayardaki aralıkla, grafik 60 sn'de bir (FR-MOB-10, 03 bölüm 7).
- **Hata:** 404 "Varlık bulunamadı" ve geri. Grafik boşsa "Henüz fiyat geçmişi yok".
- **Gereksinimler:** FR-MKT-04, FR-MKT-05, FR-SIM-01, FR-WCH-01, FR-WCH-05, FR-ALR-01, FR-ALR-05, FR-TRD-17, FR-MOB-10, NFR-MOB-01.

### 6. Emir ver

- **Amaç:** Seçilen varlık için alım veya satım emri vermek.
- **Kim görür:** `ORDER_CREATE` (route korumalı).
- **Görünen:** Varlık özeti (sembol, güncel fiyat, açık/kapalı rozeti), piyasa kapalıysa kuyruk uyarısı (emir açılış fiyatından gerçekleşir), yön seçici (Alım / Satım), portföy seçici (sadece emir verilebilir portföyler), adet alanı, "Yaklaşık tutar" (adet × son fiyat, altında "Son fiyatla, komisyon hariç."), alımda kullanılabilir nakit, satımda kullanılabilir adet ("Tümünü sat", öneri), piyasanın komisyon oranı (bilgi, öneri), "Emri gönder".
- **İşlemler ve sonuçlar:** 200'de `status`'a bakılır: `FILLED` → Emir sonucu sayfası: "Emir gerçekleşti" (adet, fiyat, komisyon, zaman cevaptan), "Portföye git" ve "Emirlerim". `PENDING` → "Emrin kuyruğa alındı". 422 → ret nedeni ve "Emirlerim'de gör". 400 alan altında. 404 backend'in mesajı ("Varlık bulunamadı" veya "Portföy bulunamadı"). 409 backend'in "tekrar deneyin" mesajı, emir kendiliğinden yeniden gönderilmez. Başarıdan sonra portföy ve emir listesi yenilenir.
- **Validasyon:** Adet tam sayı ve ≥ 1; satımda ≤ kullanılabilir adet. Alımda bakiye kontrolü yok (M24).
- **API:** `GET /portfolios`, `GET /portfolios/{id}`, `GET /instruments/{id}`, `GET /markets` (`open`, `commissionRate`), `POST /orders` (gövde TRD bölümünde).
- **Gereksinimler:** FR-TRD-01, FR-TRD-02, FR-TRD-03, FR-TRD-05, FR-TRD-07, FR-TRD-08, FR-TRD-09, FR-TRD-10, FR-TRD-11, FR-TRD-12, FR-TRD-13, FR-TRD-14, FR-TRD-15, FR-TRD-17, FR-TRD-25, FR-TRD-26, FR-TRD-29, FR-MKT-07, FR-SIM-01, FR-PRT-02, FR-PRT-05, FR-LGE-18, FR-LGE-25, FR-MOB-08, FR-MOB-13.

### 7. Emirlerim / işlem geçmişi

- **Amaç:** Bir portföyün emirlerini (dört durum) ve gerçekleşen işlemlerini görmek, bekleyen emri iptal etmek.
- **Kim görür:** `PORTFOLIO_READ`. İptal butonu `ORDER_CANCEL`.
- **Görünen:** Portföy seçici; iki sekme: "Emirler" ve "İşlemler". Emirler: varlık, yön, adet, durum rozeti, verilme zamanı; gerçekleşende fiyat, komisyon, gerçekleşme zamanı; reddedilende ret nedeni; bekleyende bloke tutar veya adet ve "İptal et". Durum filtresi (öneri; `status` parametresiyle). İşlemler: varlık, yön, adet, fiyat, komisyon, zaman.
- **İşlemler:** İptal et (onay diyaloğu) → "İptal edildi", portföy yenilenir. 422 (artık bekleyen değil) veya 409 (aynı anda değişti) → mesaj ve liste yenilenir.
- **API:** `GET /portfolios`, `GET /orders?portfolioId=&status=&page=&size=20` (`portfolioId` zorunlu, `status` isteğe bağlı), `POST /orders/{id}/cancel`, `GET /portfolios/{id}/trades?page=&size=20`.
- **Yenileme:** Açılınca ve aşağı çekince; periyodik değil (öneri). Sonsuz kaydırma.
- **Boş:** "Bu portföyde henüz emir yok" / "Henüz gerçekleşen işlem yok".
- **Gereksinimler:** FR-TRD-01, FR-TRD-10, FR-TRD-18, FR-TRD-22, FR-TRD-23, FR-TRD-25, FR-TRD-26, FR-TRD-29, FR-MKT-07, FR-PRT-07, FR-PRT-08, FR-MOB-14, INV-07.

### 8. Portföy

- **Amaç:** Kişisel veya lig portföyünün değerini, nakit ayrımını ve pozisyonlarını izlemek.
- **Kim görür:** `PORTFOLIO_READ` (alt menü sekmesi).
- **Görünen:** Portföy seçici (kişisel + lig portföyleri, lig durumu ve "Ayrıldın" etiketleri). Özet kartı: toplam varlık, kâr/zarar (tutar, renkli; yüzde sadece pozisyonlarda gelir), başlangıç bakiyesi, nakit, bloke nakit, kullanılabilir nakit, hisse değeri. Pozisyon listesi: sembol, adet ve bloke adet, ortalama maliyet, güncel fiyat, piyasa değeri, kâr/zarar. Emir verilemeyen portföyde "Bu portföyle emir verilemez". Biten ligin portföyünde (`leagueStatus` = `FINISHED`, `leftAt` boş) "Bu lig bitti. Portföy değeri güncel fiyatla değişir, lig sonucun sıralamada sabittir." (öneri).
- **İşlemler:** Pozisyona dokununca 5; pozisyonda Al / Sat (`ORDER_CREATE`, emir verilebilir portföyde); "İşlem geçmişi" → 7.
- **API:** `GET /portfolios`, `GET /portfolios/{id}`.
- **Yenileme:** Ekran açıkken periyodik (FR-MOB-10).
- **Boş:** "Henüz pozisyonun yok, Piyasalar'dan alım yapabilirsin".
- **Hata:** Seçili portföy 404 verirse (kullanıcı ligden çıkarıldı veya lig silindi; bunlar için bildirim gelmez) portföy listesi yenilenir ve kişisel portföye dönülür (öneri).
- **Tablet:** Özet kartı solda, pozisyonlar sağda. Yapılmadı (M41).
- **Gereksinimler:** FR-PRT-01, FR-PRT-02, FR-PRT-03, FR-PRT-04, FR-PRT-05, FR-PRT-08, FR-TRD-04, FR-TRD-06, FR-TRD-13, FR-TRD-14, FR-TRD-25, FR-TRD-26, FR-LGE-09, FR-LGE-16, FR-LGE-18, FR-LGE-21, FR-LGE-23, FR-LGE-25, FR-MOB-10, INV-01, INV-02, INV-03.

### 9. Ligler

- **Amaç:** Kullanıcının liglerini ve bütün ligleri listelemek, lig kurmak, koduyla katılmak.
- **Kim görür:** `LEAGUE_READ`. "Liglerim" sekmesi, "Koduyla katıl" `LEAGUE_JOIN`; "Lig oluştur" `LEAGUE_CREATE`.
- **Görünen:** Sekmeler "Liglerim" / "Tüm ligler". Lig kartı: ad, durum etiketi, başlangıç–bitiş, başlangıç bakiyesi, üye sayısı, "Ayrıldın" etiketi. Altta "Koduyla katıl" ve "Lig oluştur" butonları.
- **İşlemler:** Lige dokununca 11. Koduyla katıl sayfası → başarıda 11 açılır; 404, 409, 422 mesajı kod alanının altında.
- **API:** `GET /leagues?scope=mine|all&page=`, `POST /leagues/join`.
- **Yenileme:** Açılınca, aşağı çekince ve lig işlemlerinden sonra. Sonsuz kaydırma.
- **Boş:** Liglerim "Henüz bir lige üye değilsin. Lig kur veya davet koduyla katıl"; Tüm ligler "Henüz lig yok".
- **Tablet:** Liste solda, lig detayı sağda. Yapılmadı (M41).
- **Gereksinimler:** FR-LGE-01, FR-LGE-03, FR-LGE-04, FR-LGE-05, FR-LGE-06, FR-LGE-10, FR-LGE-20, FR-LGE-23, FR-LGE-25, FR-MOB-14.

### 10. Lig oluştur / düzenle

- **Amaç:** Yeni lig kurmak veya OWNER olarak başlamamış ligi düzenlemek.
- **Kim görür:** `LEAGUE_CREATE`; düzenleme sadece OWNER'a ve `PENDING` ligde.
- **Görünen:** Ad, başlangıç bakiyesi (düzenlemede kilitli, "Değiştirilemez"), başlangıç tarihi ve saati, bitiş tarihi ve saati, izinli piyasalar (çoklu seçim, piyasa listesinden; düzenlemede ligdeki pasif piyasa "Pasif" etiketiyle seçili), "Lig oluştur" / "Kaydet". Düzenlemede butonun altında davet kodu ("Kopyala") ve üyeler, kurucu dışındakilerin yanında "Çıkar" (M38).
- **Validasyon:** Ad 3–50, bakiye 1.000–10.000.000 (en fazla 2 ondalık), bitiş > başlangıç ve en fazla 1 yıl sonra (öneri), en az bir piyasa. Başlangıcın gelecekte ve en geç 1 yıl içinde olması backend'de denetlenir (M27).
- **Sonuç:** Oluşturmada "Lig oluşturuldu" → 11 (davet kodu üstte). Düzenlemede "Lig güncellendi". 400 alan altında; 404 (bilinmeyen piyasa) ve 422 (lig başladı, pasif piyasa) mesaj.
- **API:** `GET /markets`, `GET /leagues/{id}` (düzenlemede, `markets` için), `POST /leagues`, `PUT /leagues/{id}`, `DELETE /leagues/{id}/members/{userId}` (düzenlemede). `startAt` ve `endAt` `Z` ve ofset olmadan gider; düzenlemede `startingBalance` gönderilmez (öneri).
- **Gereksinimler:** FR-LGE-01, FR-LGE-02, FR-LGE-07, FR-LGE-08, FR-LGE-09, FR-LGE-11, FR-MKT-01, INV-04.

### 11. Lig detayı ve sıralama

- **Amaç:** Ligin bilgilerini, üyelerini ve sıralamasını göstermek; OWNER ve üye işlemleri.
- **Kim görür:** `LEAGUE_READ`. Butonlar 06 bölüm 7–8'deki koşullarla.
- **Görünen:** Başlıkta ad ve durum etiketi, `leftAt` doluysa "Ayrıldın" (öneri). "Bilgi" sekmesi: başlangıç–bitiş, başlangıç bakiyesi, izinli piyasalar, kurucu, davet kodu ("Kopyala", sadece doluysa), üyeler listesi. "Sıralama" sekmesi: sıra, görünen ad, toplam varlık, kâr/zarar; kendi satırı vurgulu; ilk üç madalyalı (M38). Durum bilgisi: `PENDING` "Lig henüz başlamadı", `FINISHED` kazanan kartı (`rank` = 1) ve "Sıralama bitiş anındaki değerlerle sabitlendi." notu (öneri).
- **İşlemler:** `myRole` = `OWNER` + `PENDING`: Düzenle (→ 10), üye Çıkar, Ligi sil. `myRole` = `MEMBER`, `leftAt` boş + `PENDING` / `ACTIVE`: Ligden ayrıl. Hepsi onay diyaloğuyla. Üye çıkarılınca bütün detay yeniden okunur (yeni davet kodu).
- **API:** `GET /leagues/{id}`, `GET /leagues/{id}/ranking`, `DELETE /leagues/{id}/members/{userId}`, `DELETE /leagues/{id}`, `POST /leagues/{id}/leave`.
- **Yenileme:** Sadece `ACTIVE` ligde periyodik (FR-MOB-10): sıralama ve lig detayı birlikte (öneri). `FINISHED` görülünce sıralama 10 sn sonra bir kez daha okunur (süre öneri), sonra yenileme durur.
- **Hata:** 404 "Lig bulunamadı" → 9. 403/422 mesaj ve detay yenilenir.
- **Gereksinimler:** FR-LGE-07, FR-LGE-08, FR-LGE-09, FR-LGE-11, FR-LGE-12, FR-LGE-13, FR-LGE-14, FR-LGE-16, FR-LGE-21, FR-LGE-22, FR-LGE-23, FR-LGE-24, FR-LGE-25, FR-MOB-10, INV-04, INV-05, INV-07.

### 12. Bildirimler

- **Amaç:** Uygulama içi bildirimleri okumak.
- **Kim görür:** Giriş yapmış herkes; AppBar'daki zilden açılır.
- **Görünen:** Sayfalı liste: tür simgesi ve rengi, başlık, metin, zaman; okunmamışlar kalın ve noktalı. Satırlar backend'in tarihine göre gün başlıkları altında toplanır ("24.12.2026"; "Bugün", "Dün" yazılmaz, M27). Listenin üstünde okunmamış sayısı, "Tümünü okundu yap" ve "Okunmuşları sil".
- **İşlemler:** Dokununca okundu yapılır ve türüne göre 18 / 9 / 7 açılır (öneri). Tümünü okundu yap. Satırı kaydırınca veya satır menüsünden tek bildirimi sil. Okunmuşları sil (onay). Rozet her işlemden sonra yenilenir.
- **API:** `GET /notifications?page=`, `PUT /notifications/{id}/read`, `PUT /notifications/read-all`, `DELETE /notifications/{id}`, `DELETE /notifications/read`, `GET /notifications/unread-count`.
- **Boş:** "Bildirimin yok".
- **Gereksinimler:** FR-NTF-01, FR-NTF-02, FR-NTF-03, FR-NTF-04, FR-NTF-05, FR-NTF-06, FR-NTF-07, FR-NTF-08, FR-ALR-03, FR-MOB-11, FR-MOB-14, INV-07.

### 13. Profil

- **Amaç:** Kullanıcının kendi bilgilerini görmesi, adını ve şifresini değiştirmesi, çıkış.
- **Kim görür:** Giriş yapmış herkes (Menü → Hesap).
- **Görünen:** E-posta (salt okunur), rol (Türkçe etiket, salt okunur), görünen ad alanı ve "Kaydet"; "Şifre değiştir" satırı → ayrı sayfa (eski, yeni, yeni tekrar); "Çıkış yap".
- **İşlemler:** Ad kaydet → `/users/me` yenilenir. Şifre değiştir → 422 eski şifre alanında, oturum açık kalır. Çıkış (onay) → token silinir, veriler temizlenir, Login.
- **API:** `GET /users/me`, `PUT /users/me`, `PUT /users/me/password`, `POST /auth/logout`.
- **Gereksinimler:** FR-AUTH-12, FR-AUTH-13, FR-AUTH-14, FR-AUTH-15, FR-MOB-06, FR-MOB-07.

### 14. Kullanıcı yönetimi

- **Amaç:** Admin'in kullanıcıları listelemesi, eklemesi, rolünü ve aktifliğini değiştirmesi, silmesi.
- **Kim görür:** `USER_READ`; ekle `USER_CREATE`, rol/aktiflik `USER_UPDATE`, sil `USER_DELETE`. Kendi satırında değiştirme ve silme yok.
- **Görünen:** Arama kutusu, rol filtresi, sayfalı liste (ad, e-posta, rol, "Pasif" rozeti), altta "Kullanıcı ekle" (ayrı sayfa). Detay: e-posta, ad, rol, durum, kayıt zamanı, işlem butonları.
- **İşlemler:** Kullanıcı ekle formu (e-posta, şifre, ad, rol). Rolü değiştir (4 rolden seçim, onay). Pasifleştir / aktifleştir (onay). Sil (onay; 422'de backend mesajı olduğu gibi).
- **API:** `GET /admin/users?q=&role=&page=`, `GET /admin/users/{id}`, `POST /admin/users`, `PUT /admin/users/{id}/role`, `PUT /admin/users/{id}/active`, `DELETE /admin/users/{id}`.
- **Boş:** "Aramana uyan kullanıcı yok".
- **Tablet:** Liste solda, detay sağda. Yapılmadı (M41).
- **Gereksinimler:** FR-USR-01, FR-USR-02, FR-USR-03, FR-USR-04, FR-USR-05, FR-USR-06, FR-USR-07, FR-USR-08, FR-MOB-14, NFR-MOB-01.

### 15. Rol ve yetki yönetimi

- **Amaç:** 4 sabit rolün yetki listesini düzenlemek (merkezi rol-yetki yönetimi).
- **Kim görür:** `ROLE_MANAGE`.
- **Görünen:** Rol listesi (Türkçe ad, yetki sayısı). Rol seçilince 22 yetki kodu, konuya göre gruplu onay kutuları (açıklama + kod). Admin rolünde `ROLE_MANAGE` kilitli. "Kaydet" (değişiklik varsa etkin). Roller ekran açılınca yeniden okunur (öneri).
- **İşlemler:** Kaydet → tam liste gider, "Yetkiler güncellendi"; kendi rolü değiştiyse menü hemen güncellenir. Kaydetmeden çıkışta uyarı (öneri). 422 (Admin'den `ROLE_MANAGE`) mesaj.
- **API:** `GET /admin/roles`, `GET /admin/permissions`, `PUT /admin/roles/{id}/permissions`.
- **Demo:** Yatırımcı rolünden `ORDER_CREATE` kaldırılır → Yatırımcı'nın emri 403 → menüsü güncellenir → kod geri eklenir (06 bölüm 9).
- **Gereksinimler:** FR-ROLE-01, FR-ROLE-02, FR-ROLE-03, FR-ROLE-04, FR-ROLE-05, FR-ROLE-06, FR-MOB-06, INV-08.

### 16. Piyasa ve varlık yönetimi

- **Amaç:** Piyasa Yöneticisi ve Admin için varlık yönetimi, piyasa olayları, simülatör ve duyurular.
- **Kim görür:** Kodlardan biri: `MARKET_MANAGE`, `INSTRUMENT_*`, `MARKET_EVENT_TRIGGER`, `ANNOUNCEMENT_*` (M26). Her sekme kendi koduyla.
- **Görünen ve işlemler:**
  - **Varlıklar** (`INSTRUMENT_*`): piyasa ve sektör filtreli liste (`includeInactive=true`, pasifler "Pasif" rozetiyle, B19); Ekle (piyasa, sektör, sembol, ad, başlangıç fiyatı), Düzenle (ad, sektör, aktif), Sil (422'de "Pasifleştir" önerisi).
  - **Piyasa olayı** (`MARKET_EVENT_TRIGGER`): simülatör durumu ("Simülatör çalışıyor (5 sn'de bir)" / "Simülatör durduruldu") ve Durdur / Başlat; olay formu (hedef türü piyasa/sektör, hedef, yüzde −50…+50, ≠ 0, en fazla 2 ondalık, onay).
  - **Duyurular** (`ANNOUNCEMENT_*`): liste, Yeni (başlık 3–100, metin 1–2.000), Düzenle, Sil.
  - Sadece `MARKET_MANAGE` varsa: "Piyasa ve sektör düzenleme web arayüzündedir".
- **API:** `GET /instruments?includeInactive=true` (B19), `GET /markets`, `GET /sectors`, `POST /admin/instruments`, `PUT/DELETE /admin/instruments/{id}`, `GET /admin/simulator`, `POST /admin/simulator/pause|resume`, `POST /admin/market-events`, `GET/POST/PUT/DELETE /announcements`.
- **Gereksinimler:** FR-MKT-02, FR-MKT-10, FR-MKT-11, FR-MKT-12, FR-MKT-13, FR-SIM-08, FR-SIM-09, FR-SIM-10, FR-SIM-11, FR-ANN-01, FR-ANN-02, FR-ANN-03, FR-ANN-04, FR-ANN-05, FR-MOB-13.

### 17. İzleme listesi

- **Amaç:** Takip edilen varlıkları adlandırılmış listelerde görmek.
- **Kim görür:** `WATCHLIST_MANAGE`.
- **Görünen:** Liste seçici, seçili listenin varlıkları (sembol sırasıyla: sembol, ad, güncel fiyat, pasifse "Pasif" rozeti), "Yeni liste", liste menüsü (Yeniden adlandır, Sil).
- **İşlemler:** Varlığa dokununca 5. Kaydırarak "Listeden çıkar" ve "Geri al" (öneri). Liste oluştur, adlandır, sil (onay).
- **API:** `GET /watchlists`, `POST /watchlists`, `PUT /watchlists/{id}`, `DELETE /watchlists/{id}`, `DELETE /watchlists/{id}/items/{instrumentId}`, `POST /watchlists/{id}/items` ("Geri al").
- **Boş:** "Henüz listen yok" + "Liste oluştur"; boş listede "Bu listede varlık yok, Piyasalar'dan ekleyebilirsin".
- **Gereksinimler:** FR-WCH-01, FR-WCH-02, FR-WCH-03, FR-WCH-04, FR-WCH-06, FR-WCH-08, INV-07.

### 18. Fiyat alarmları

- **Amaç:** Kurulan alarmları görmek ve silmek.
- **Kim görür:** `ALERT_MANAGE`.
- **Görünen:** Sayfalı liste: sembol, koşul etiketi, hedef fiyat, durum (Aktif / Tetiklendi, tetiklenen soluk), kurulma ve tetiklenme zamanı. "Yeni alarm" (Piyasalar'a yönlendirir, öneri).
- **İşlemler:** Sil (onay). Düzenleme ve yeniden etkinleştirme yok (M25). Satıra dokununca 5.
- **API:** `GET /alerts?page=`, `DELETE /alerts/{id}`.
- **Boş:** "Henüz alarmın yok. Varlık detayından alarm kurabilirsin".
- **Gereksinimler:** FR-ALR-01, FR-ALR-03, FR-ALR-04, FR-ALR-06, FR-ALR-07, FR-ALR-09, FR-MOB-14, INV-07.

### 19. Ayarlar

- **Amaç:** Cihazda tutulan tercihler.
- **Kim görür:** Giriş yapmış herkes.
- **Görünen:** Tema (açık / koyu / sistem), fiyat yenileme aralığı (3 / 5 sn), sadece debug derlemede "Geliştirici modu" ("Gizli butonları göster. Sadece test sürümünde görünür."), uygulama sürümü ve API adresi (bilgi, öneri).
- **İşlemler:** Seçimler anında uygulanır ve `shared_preferences`'ta saklanır. API çağrısı yok.
- **Gereksinimler:** FR-MOB-10, FR-MOB-12, FR-MOB-13, NFR-MOB-05.

### 20. İstatistikler ve raporlar

- **Amaç:** Yöneticiler için günlük özet.
- **Kim görür:** `REPORT_READ`.
- **Görünen:** Dört sayı kartı (aktif kullanıcı, aktif lig, bugünkü işlem, bugünkü hacim), en çok işlem gören en fazla 5 varlık çubuk grafiği, piyasaya göre hacim pasta grafiği (M10). Telefonda kartlar 2×2; tablette 4 yan yana, yapılmadı (M41).
- **İşlemler:** Aşağı çekince yenilenir.
- **API:** `GET /admin/reports`.
- **Boş:** Bugün işlem yoksa grafiklerin yerine "Bugün henüz işlem yok".
- **Gereksinimler:** FR-RPT-01, FR-RPT-04, NFR-MOB-01.

**Her ekranda geçerli olanlar** (tek tek yazılmadı): FR-MOB-04, FR-MOB-05, FR-MOB-08, FR-MOB-09, NFR-MOB-02, NFR-MOB-06; giriş yapılmış ekranlarda FR-MOB-11 (rozet). Ekrana bağlı olmayan, bütün projeyi kapsayanlar: NFR-MOB-07 (Android), NFR-MOB-08 (analiz), NFR-MOB-09 (test adları), NFR-MOB-10 (dosya başı prompt satırı).

## Açık noktalar

| # | Konu | Durum |
|---|---|---|
| 1 | Yönetim ekranında pasif varlıkların listelenmesi | Kapandı: B19 web'e işlendi (FR-MKT-03, `includeInactive`, `active`; web Faz 5) |
| 2 | Bildirimde hedef kaydın id'si yok, dokununca sadece türün genel ekranı açılabilir (FR-NTF-02) | Öneriyle kapalı. Gerekirse sonradan `targetId` alanı istenir (yeni alan, sözleşmeyi bozmaz) |
| 3 | Emir ekranında ligin izinli piyasaları portföy cevabında yok; izinsiz piyasada backend 422 döner (FR-TRD-15) | Öneri: lig detayından okunup bilgi olarak yazılır. Backend isteği gerekmez |
| 4 | `flutter_secure_storage` 11'in Android şifreleme ayarı | Kapandı (30 Ara): paketin varsayılanı, 06 bölüm 3 |
| 5 | Kırılım noktaları, tablet düzenleri, renkler | Kapandı (30 Ara): 05. Yan menü 600 dp'de. 720 dp'deki liste–detay düzeni yapılmadı (M41) |
| 6 | API alan adlarının kesin hâli (bu dosya web `requirements.md` adlarını kullanır) | Kapandı (30 Ara): 09. Canlı şemayla karşılaştırıldı, fark çıkmadı |

## Doğrulama

Bash aracında, proje kökünden (`prompts/02-documentation.md` Doğrulama kontrol 2, 3, 4):

```bash
w=/c/borsalig-web/docs/requirements.md; m=docs/02-functional-requirements.md
grep -oE "N?FR-[A-Z]+-[0-9]{2}|INV-0[1-8]" $m | grep -v MOB | sort -u | while read n; do grep -q "$n" $w || echo "$n web'de yok"; done   # 2 boş çıktı
grep -oE "^\| FR-[A-Z]+-[0-9]{2}" $w | cut -c3- | while read n; do grep -q "$n" $m || echo "$n 02'de yok"; done                         # 3 boş çıktı
grep -oE "^\| N?FR-MOB-[0-9]{2}" $m | sort | uniq -d                                       # 4 boş çıktı
```

Ek kontrol (her FR'nin tam bir kez, ya satırda ya "Mobilde karşılığı yok" listesinde olması):

```bash
for n in $(grep -oE "^\| FR-[A-Z]+-[0-9]{2}" $w | cut -c3-); do r=$(grep -c "^| $n " $m); l=$(grep "^Mobilde karşılığı yok" $m | grep -c "$n"); [ $((r+l)) -eq 1 ] || echo "$n satır=$r liste=$l"; done
```
