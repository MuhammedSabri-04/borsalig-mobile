---
tags: [borsalig, mobil, pdd, modül, rol, yetki]
---

# Rol ve yetki yönetimi

**Durum:** Dokümanı ve kodu 1 Oca 2027'de yazıldı ([P12](../prompts/P12_role-management.md), [rapor](../prompts/raporlar/P12_rapor.md)). Kullanıcı aynı gün canlı sunucuyla denedi.

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Rollerin yetki listesi** | 15 Roller ve yetkiler | [P12](../prompts/P12_role-management.md) | Yazıldı (1 Oca) |

Kullanıcıya rol vermek bu modülde değildir, [user-management.md](user-management.md)'dedir (ekran 14). Yetki kodlarının mobilde nasıl kullanıldığı [06](../06-authentication-authorization.md)'dadır.

## 1. Amaç ve kapsam

Yetkili kullanıcı dört rolden birini seçer, rolün hangi işlemleri yapabildiğini görür ve değiştirir. Değişiklik, o roldeki kullanıcıların açık oturumlarında sıradaki istekte geçerli olur. Projenin yetkilendirme demosu bu ekrandan yapılır (06 bölüm 9).

**Karşılanan gereksinimler:** FR-ROLE-01…06 · FR-MOB-05, 06 (kendi rolü), 08, 09, 13 · INV-08 · NFR-MOB-01, 02, 06.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Rol ekleme, silme, adını değiştirme | Yok. Dört rol sabittir, API'de de yoktur (S9) |
| Yetki kodu ekleme | Yok. Kodlar backend'in kurallarıdır |
| Kullanıcının rolünü değiştirme | P11, [user-management.md](user-management.md) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.3 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `Role` | `DtoRole` | `id`, `name` → `code` ("ADMIN"), `permissions` (`Set<String>`). `label`: `RoleName`'deki Türkçe ad, tanınmazsa kodun kendisi |
| `PermissionInfo` | `DtoPermission` | `code`, `description` |

**API'den gelmeyen, bellekte duran sınıflar:**

| Sınıf | Ne tutar |
|---|---|
| `RoleSettings` | `roles` ve `permissions`: ekranın iki cevabı birlikte |
| `PermissionGroup` (enum) | Beş grup, Türkçe adı ve kodları (bölüm 4). Hangi kodun hangi grupta olduğunu sadece bu enum bilir |

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablolar [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `roles` | Dört rol |
| `permissions` | 22 kod ve Türkçe açıklaması |
| `role_permissions` | Hangi rolde hangi kod var. "Kaydet" bu tabloyu değiştirir |

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### 15 Roller ve yetkiler

Geri oklu sayfa, Menü → Yönetim → "Roller ve yetkiler". Yukarıdan aşağıya:

| Öğe | Metin ve davranış |
|---|---|
| Üst bant | "Roller ve yetkiler". Altında dört sekme, 72 dp: üstte yetki sayısı (büyük), altta rol adı |
| Sekme adları | "Admin", "Piyasa Yön.", "Yatırımcı", "İzleyici". Ekran okuyucu tam adı ve sayıyı okur: "Piyasa Yöneticisi, 10 yetki" |
| Grup başlığı | Adı ve "3 / 5" biçiminde seçili / toplam sayı. Dokununca açılır, kapanır. Seçili kodu olan gruplar açık başlar |
| Yetki satırı | Onay kutusu, açıklama ve altında kod ("ORDER_CREATE"). Satırın tamamına dokunulur, en az 54 dp |
| Kilitli satır | Admin'de `ROLE_MANAGE`: işaretli ve kapalı, açıklamanın altında "Admin bu yetkiyi kaybedemez" |
| Altta | "Kaydet", istek sürerken "Kaydediliyor". Değişiklik yoksa soluk ve kapalı |

**Gruplar** (sıra ve kodlar sabittir):

| Grup | Kodlar |
|---|---|
| Kullanıcı | `USER_READ`, `USER_CREATE`, `USER_UPDATE`, `USER_DELETE`, `ROLE_MANAGE` |
| Piyasa | `MARKET_MANAGE`, `INSTRUMENT_CREATE`, `INSTRUMENT_UPDATE`, `INSTRUMENT_DELETE`, `MARKET_EVENT_TRIGGER` |
| Emir ve portföy | `ORDER_CREATE`, `ORDER_CANCEL`, `PORTFOLIO_READ` |
| Lig | `LEAGUE_CREATE`, `LEAGUE_JOIN`, `LEAGUE_READ` |
| Diğer | `ANNOUNCEMENT_CREATE`, `ANNOUNCEMENT_UPDATE`, `ANNOUNCEMENT_DELETE`, `REPORT_READ`, `WATCHLIST_MANAGE`, `ALERT_MANAGE` |

Açıklamalar backend'den gelir, mobilde yazılı değildir. Backend yeni bir kod eklerse "Diğer"in sonunda görünür, kaydedince kaybolmaz.

| Durum | Görünen |
|---|---|
| İlk yükleme | Gösterge ve "Yükleniyor" |
| Hata | `ErrorView` ve "Tekrar dene". İki istekten biri bile başarısızsa sayfa açılmaz: eksik listeyle kaydetmek yetki silerdi |
| Kaydedilmemiş değişiklik varken geri veya başka rol | Onay: "Değişiklikler kaybolacak" · "Yatırımcı rolündeki değişiklikleri kaydetmedin." · "Değişiklikleri sil". "Vazgeç"te sayfada kalınır |
| "Kaydediliyor" iken geri | Sorulmaz, sayfa kapanır. Kayıt arkada tamamlanır, sonucu SnackBar'da görünür |
| Kaydedildi | SnackBar "Yetkiler güncellendi". Sekmedeki sayı ve kutular cevaptaki role göre çizilir |

**Yatay telefon ve büyük yazı:** İçerik kayar. Kısa pencerede "Kaydet" çubuğu listeyle birlikte kayar. Sekmeler 360 dp'de ve 1,3 kat yazıda sığmazsa şerit yana kayar.

**Tuvalden ayrılan yerler:** Kilitli satırdaki açıklama ve değişiklik uyarısı tuvalde yoktur, FR-ROLE-03 ve FR-ROLE-05 istediği için eklendi. 05 bölüm 8'deki "anahtar" yerine 02'nin istediği onay kutusu kullanılır.

## 5. Kullanıcı işlemleri ve iş kuralları

| İşlem | Kural |
|---|---|
| Açma | Roller ve kodlar aynı anda okunur. Sayfa her açılışta yeniden okur, eldeki eski liste başka bir Admin'in değişikliğini silmesin |
| Açık sayfada | Periyodik yenileme ve aşağı çekme yoktur, seçim silinirdi |
| Seçme | Sadece ekranda değişir, istek atılmaz. Kutuları ilk hâline getirince "Kaydet" yeniden kapanır |
| Kaydet | Seçili kodların **tamamı** gönderilir, gönderilmeyen kod rolden çıkar. Boş liste geçerlidir |
| Kaydettikten sonra | Cevaptaki rol ekrandakinin yerine geçer |
| Kendi rolü | Kaydedilen rol oturumdaki kullanıcınınkiyse `/users/me` hemen yenilenir, menü aynı anda değişir (FR-MOB-06) |
| Etkilenen kullanıcı | Sıradaki yetkisiz isteği 403 alır, mesajı görür, menüsü güncellenir. Uygulamayı öne getirince de güncellenir (FR-ROLE-04) |
| Cevap gelmezse | Seçim ekranda kalır. Aynı liste yeniden kaydedilebilir, iki kez gitmesi sonucu değiştirmez |

Mobil bir kodun başka bir koda bağlı olup olmadığını denetlemez ve öneri göstermez. Backend'deki tek yazma işlemi (yetki listesi) bu ekrandadır.

## 6. API / backend iletişimi

İstek ve cevap örnekleri 09 bölüm 5.3'tedir. Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Gönderilen | Dönen `data` |
|---|---|---|---|
| Roller | `GET /admin/roles` | — | `Role` listesi, sırası sabit |
| Yetki kodları | `GET /admin/permissions` | — | `PermissionInfo` listesi, 22 kayıt |
| Kaydetme | `PUT /admin/roles/{id}/permissions` | `permissions`: kod listesi | `Role` |

İki liste de sayfasızdır.

## 7. Authentication ve authorization gereksinimleri

| Sayfa | Yetki kodu | Kod yoksa |
|---|---|---|
| 15 Roller ve yetkiler | `ROLE_MANAGE` | Menü öğesi ve ana sayfa kısayolu yok. Sayfaya gidilirse Dashboard ve mesaj |

- Başlangıçta bu kod sadece Admin'dedir. Admin başka bir role verirse o rol de bu sayfayı açar; karar kodla verilir (M6).
- Geliştirici modunda sayfa yetkisiz de açılır, istekler 403 alır (FR-MOB-13).
- Kilitli satır sadece arayüzdür. Asıl kuralı backend uygular: istek yine giderse 422 döner (INV-08).

## 8. Hata yönetimi ve validasyon kuralları

Formda yazı alanı yoktur, mobilde doğrulanacak kural da yoktur.

| Durum | Nerede görünür |
|---|---|
| 422 "Admin rolünden ROLE_MANAGE yetkisi çıkarılamaz" | SnackBar'da backend mesajı, değiştirilmeden. Seçim kalır |
| 400, `field`: `permissions` | SnackBar'da alan mesajı |
| 404 "Rol bulunamadı" | SnackBar'da mesaj |
| Ağ hatası | SnackBar'da ağ mesajı (07 bölüm 6). Seçim kalır |
| 403 (yetki yeni kalktı) | Oturum katmanı mesajı gösterir ve `/users/me`'yi yeniler. Kod gittiyse Dashboard açılır, kaydedilmemiş seçim sorulmadan kaybolur |
| 401 | Oturum kapanır |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Kullanıcı yönetimi ([user-management.md](user-management.md)) | `RoleName` etiketleri ve `AuthNotifier.refreshUser()` |
| Bütün modüller | Burada kaldırılan kod, o modülün menü öğesini, sayfasını ve butonunu kapatır |
| Menü ve ana sayfa | "Roller ve yetkiler" öğesi, ana sayfa kısayolu bundan kendiliğinden gelir |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-ROLE-01 | Dört sekme, adları ve sayıları; rol ekleme ve silme butonu yok | Widget |
| FR-ROLE-02 | 22 kodun hepsi bir grupta ve bir kez; grupların sayısı 5, 5, 3, 3, 6; açıklama ve kod görünür; bilinmeyen kod "Diğer"de | Birim, widget |
| FR-ROLE-03 | Değişmeden "Kaydet" kapalı, değişince açık, geri alınca kapalı; gövdede kodların tamamı; boş liste gider; cevaptaki rol çizilir; geri ve rol değişiminde onay; kaydederken geri sormadan çıkar; sayfa yeniden açılınca yeniden okunur | Birim, widget |
| FR-ROLE-04, FR-MOB-06 | Başka rolde `/users/me` yenilenmez, kendi rolünde yenilenir ve menü değişir | Widget |
| FR-ROLE-05 | Admin'de `ROLE_MANAGE` işaretli ve kapalı, diğer rollerde açık; 422 mesajı aynen, seçim kalır | Widget |
| FR-ROLE-06, FR-MOB-13 | Kodu olmayana menü öğesi ve sayfa yok; geliştirici modunda 403 mesajı | Birim, widget |
| NFR-MOB-02 | Loading ve Error; iki istekten biri hata verirse sayfa açılmaz | Widget |
| NFR-MOB-01 | 360×640, 390×844, 844×390 ve 1,3 kat yazıda taşma yok | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** 06 bölüm 9'daki demo: Yatırımcı'dan `ORDER_CREATE` kaldırılır, açık oturumdaki Yatırımcı emir veremez ve "Al" kaybolur, sonra yetki geri verilir. Adımları P12'dedir.

## 11. Kodlama standartları ve mimari kurallar

Genel kurallar [07](../07-coding-standards.md)'dedir. Bu modüle özel olanlar:

- Katman: ekran → provider → `IRoleRepository` → `ApiClient`.
- Kaydedilmemiş seçim ekranın durumudur (`State`), provider'a yazılmaz. Provider her zaman backend'deki listeyi tutar; "değişti mi" sorusu ikisinin farkıdır.
- "Admin" karşılaştırması sadece kilitli satır içindir ve `RoleName.admin.code` ile yapılır. Bu bir yetki kararı değil, backend kuralının (INV-08) gösterimidir.
- Kodlar `Permissions` sabitlerinden yazılır. 22 sabitin hepsinin bir grupta olduğunu test denetler.
- Geri tuşu `PopScope` ile tutulur: değişiklik varken sayfa kendiliğinden kapanmaz, önce sorulur.
