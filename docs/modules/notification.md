---
tags: [borsalig, mobil, pdd, modül, bildirim]
---

# Bildirim

**Durum:** İki parçadır. Silme, P09 denemesinde kullanıcının isteğiyle eklendi (`PLAN.md` B21).

| Parça | Ekran | Prompt | Durum |
|---|---|---|---|
| **Bildirimler ve rozet** | 12 Bildirimler, üst banttaki zil | [P09](../prompts/P09_notification.md) | Yazıldı (31 Ara) |
| **Bildirim silme** | 12 Bildirimler | [P09B](../prompts/P09B_notification-delete.md) | Yazıldı (31 Ara), canlıda denendi (1 Oca) |

## 1. Amaç ve kapsam

Kullanıcı uygulamada değilken olanları öğrenir: alarmı tetiklendi, ligi bitti, bekleyen emri gerçekleşti veya reddedildi. Bildirimler uygulama içidir. Üst banttaki zil okunmamış sayısını gösterir.

**Karşılanan gereksinimler:** FR-NTF-01…08 · FR-ALR-03 (bildirim tarafı) · FR-MOB-11, 14 · INV-07.

**Bu modülde yoktur:**

| Konu | Nerede |
|---|---|
| Telefona düşen (push) bildirim | Kapsam dışı (AGENTS) |
| Silinen bildirimi geri getirme | API'de yok, bu yüzden "Geri al" da yoktur |
| Bildirimi okunmadı yapma | API'de yok |
| Bildirimi doğuran kayda (o emre, o lige) gitme | Yok: cevapta kaydın id'si gelmez (02 açık nokta 2). Türün genel ekranı açılır |
| Hemen gerçekleşen veya reddedilen emir | Bildirim üretmez, sonucu emir ekranındadır (FR-NTF-06) |

## 2. Veri modelleri

Alanlar [09](../09-api-specification.md) bölüm 5.11 ile aynıdır.

| Dart sınıfı | API'deki adı | Alanlar |
|---|---|---|
| `AppNotification` | `DtoNotification` | `id`, `type` → `typeCode`, `title`, `body`, `read` → `isRead`, `createdAt` (DateTime) |
| `NotificationType` (enum) | `NotificationType` | `priceAlert`, `leagueFinished`, `orderFilled`, `orderRejected` ve Türkçe etiketleri |

- Sınıfın adı `Notification` değildir, çünkü Flutter'da aynı adlı bir sınıf vardır.
- `AppNotification.type` bilinmeyen kodda null'dır, `typeLabel` o zaman kodun kendisidir.
- `DtoUnreadCount` için sınıf yazılmaz, repository `int` döner.

| Tür | Etiket | Simge |
|---|---|---|
| `PRICE_ALERT` | "Fiyat alarmı" | Zil |
| `LEAGUE_FINISHED` | "Lig bitti" | Kupa |
| `ORDER_FILLED` | "Emir gerçekleşti" | Onay, `profit` renginde |
| `ORDER_REJECTED` | "Emir reddedildi" | Uyarı, `loss` renginde |
| Bilinmeyen | Kodun kendisi | Bilgi |

Etiket ekranda ayrı yazılmaz, çünkü başlık aynı şeyi söyler. Simgenin ekran okuyucudaki adıdır.

## 3. Tablolar

Mobilde veritabanı yoktur, bu modül cihazda bir şey saklamaz. Backend'de kullanılan tablo [04](../04-database-design.md)'tedir:

| Tablo | Bu modülde ne için |
|---|---|
| `notifications` | Tür, başlık, metin, okundu bilgisi, zaman. Satırları backend yazar, mobil okundu yapar ve siler |

## 4. Ekranlar: tasarım ve davranış

Renk, yazı ve ölçüler [05](../05-ui-ux-guidelines.md)'tedir. Metinler aynen kullanılır.

### Zil ve rozet (üst bant)

| Öğe | Metin ve davranış |
|---|---|
| Zil | Üst bandın en sağında, kısayolların yanında. Dokununca 12 açılır |
| Rozet | Kehribar zeminde okunmamış sayısı. 0 ise yoktur, 99'dan büyükse "99+" |
| `tooltip` | "Bildirimler, 3 okunmamış", okunmamış yoksa "Bildirimler" |

Zil, girişli bütün ekranlarda vardır. Olmadığı yerler: Kayıt ol (oturum yoktur), form sayfaları (Emir ver, Koduyla katıl, Lig oluştur / düzenle, Takip listesine ekle, Alarm kur) ve 12'nin kendisi.

### 12 Bildirimler (`/notifications`)

Alt menüsüz sayfa.

| Öğe | Metin ve davranış |
|---|---|
| Üst satır | "3 okunmamış", okunmamış yoksa "Hepsini okudun". Sayı okunamadıysa ve listede okunmamış varsa yazı yoktur. Yanında metin butonlar: "Tümünü okundu yap" (okunmamış varsa) ve "Okunmuşları sil" (yüklü satırlarda okunmuş varsa). Sığmayan buton alt satıra iner. İkisi de yoksa satır çizilmez, istek sürerken ikisi de kapalıdır |
| Gün başlığı | "24.12.2026". Günün ilk bildiriminin üstünde |
| Satır | Solda tür simgesi, başlık, metin, saat ("24.12 14:12"). Okunmamışsa başlık kalın, solda nokta ve ekran okuyucuda "okunmamış" |
| Dokunma | Okundu yapılır ve türün ekranı açılır (bölüm 5) |
| Satırı silme | Sola kaydırınca kırmızı zeminde "Sil", cevap beklenirken "Siliniyor". Aynı iş satırın "⋮" menüsünde de vardır ("Sil"), `tooltip` "Fiyat alarmı: BTC seçenekleri" |
| "Okunmuşları sil" onayı | "Okunmuş bildirimler silinsin mi?" · "Okunmuş bildirimlerinin hepsi silinir, geri getirilemez. Okunmamış olanlar kalır." · "Vazgeç", "Okunmuşları sil" |
| Sonuç mesajları | "Bildirim silindi" · "Okunmuş bildirimler silindi" |

| Durum | Görünen |
|---|---|
| İlk yükleme | İskelet satırlar |
| Boş | "Bildirimin yok" |
| Aşağı çekme | "Bildirimler yenileniyor" |

Başlık ve metin backend'dendir ve değiştirilmez, "siz" dilinde kalabilir (M34).

**Tuvalden ayrılan yerler:** Gün başlıkları tuvalde "Bugün" ve "Dün" olabilir; burada tarih yazılır, çünkü cihaz saatiyle karşılaştırma yapılmaz (M27).

## 5. Kullanıcı işlemleri ve iş kuralları

| Tür | Açılan ekran | Gereken kod |
|---|---|---|
| `PRICE_ALERT` | 18 Fiyat alarmları | `ALERT_MANAGE` |
| `LEAGUE_FINISHED` | 9 Ligler | `LEAGUE_READ` |
| `ORDER_FILLED`, `ORDER_REJECTED` | 7 Emirlerim | `PORTFOLIO_READ` |
| Bilinmeyen | — | — |

| Kural | Ayrıntı |
|---|---|
| Yetkisi yoksa gidilmez | Rolü sonradan değişen kullanıcının eski bildirimleri kalır. Bildirim okundu yapılır, sayfa yerinde kalır; "erişim yetkin yok" mesajı çıkmaz |
| Açılan ekran günceldir | Gitmeden önce o ekranın verisi geçersiz sayılır. Aynı ekran altta zaten açıksa eski satırlar sadece yeni cevap gelene kadar görünür |
| Gitmek cevabı beklemez | Okundu isteği arkada sürer. Hata alırsa mesaj çıkmaz, bildirim okunmamış kalır |
| Okunmuş bildirim | Yeniden istek gönderilmez, ekranı yine açılır |
| Emir bildirimi | Emirlerim seçili portföyle açılır. Emir başka portföydeyse kullanıcı portföyü değiştirir: bildirim hangi portföy olduğunu söylemez |
| Sayı backend'indir | Rozet ve 12'nin üst satırı `unread-count`'tan gelir, yüklü satırlardan sayılmaz. Okundu işleminden sonraki okuma, o sırada süren okumanın bitmesini bekler: yoksa rozette eski sayı kalırdı |

**Silme (FR-NTF-07, 08):**

| Kural | Ayrıntı |
|---|---|
| Tek bildirim onaysız silinir | Alarm, emir veya lig etkilenmez, web arayüzü de böyledir. Toplu silme onay ister (05 bölüm 12, 02 "Onay diyaloğu") |
| Okunmamış da silinir | Silmek bildirimi okundu yapmaz ve sayfa açmaz |
| Satırı cevap kaldırır | İstek sürerken satır durur, 200'de kalkar. Kaydırma yeri bozulmaz, gün başlığı kalan ilk satıra geçer |
| Başka cihazda silinmişse | 404: "Bildirim bulunamadı" görünür, satır yine kalkar |
| Sonraki sayfalar | Silinen satır yüzünden arada bildirim atlanmaz (07 bölüm 5.9). Yüklü satırların hepsi silindi ama sonrası varsa liste baştan okunur, "Bildirimin yok" görünmez |
| "Okunmuşları sil" bütün sayfaları kapsar | Buton yüklü satırlara bakar: okunmuşlar henüz yüklenmemiş bir sayfadaysa o sayfa gelince görünür |
| Toplu işlemler birbirini bekler | "Tümünü okundu yap" sürerken "Okunmuşları sil" kapalıdır, yoksa yeni okunanlar da silinirdi |

**Yenileme (FR-MOB-11):** Sayı 30 saniyede bir, uygulama öne gelince, okundu ve silme işlemlerinden sonra istenir. Zil görünmüyorsa istek atılmaz. Liste periyodik değildir: açılınca ve aşağı çekince okunur, aşağı çekince sayı da istenir.

## 6. API / backend iletişimi

Bütün istekler token'lıdır, zaman aşımı 30 saniyedir.

| İşlem | Endpoint | Parametre | Dönen `data` |
|---|---|---|---|
| Bildirimler | `GET /notifications` | `page`, `size` | `AppNotification` sayfası, yeniden eskiye |
| Okunmamış sayısı | `GET /notifications/unread-count` | — | `{"count": 3}` |
| Okundu yap | `PUT /notifications/{id}/read` | gövde yok | `AppNotification`, son hâli |
| Tümünü okundu yap | `PUT /notifications/read-all` | gövde yok | null |
| Bildirimi sil | `DELETE /notifications/{id}` | gövde yok | null |
| Okunmuşları sil | `DELETE /notifications/read` | gövde yok | null. Silinecek bildirim yoksa da 200 |

## 7. Authentication ve authorization gereksinimleri

- Giriş yapmış herkes açabilir, yetki kodu yoktur. Yeni kayıt olan ve yönetici rolleri de zili görür.
- Bildirimler kişiseldir. Başkasının id'siyle gelen okundu ve silme isteğini backend 403 ile reddeder; mobil sadece kendi listesinden gelen id'leri kullanır (INV-07).
- Girişsiz ekranda sayı istenmez. İstenseydi 401 dönerdi.
- Çıkışta sayı ve liste bellekten silinir, sonraki kullanıcı öncekinin rozetini görmez (FR-MOB-07).

## 8. Hata yönetimi ve validasyon kuralları

Bu modülde form yoktur.

| Durum | Nerede görünür |
|---|---|
| Sayı okunamadı | Görünmez. İlk okumada rozet yoktur, sonrakilerde son sayı kalır. 30 saniye sonra yeniden denenir |
| Liste okunamadı | `ErrorView`, "Tekrar dene" |
| Aşağı çekince hata | Son liste kalır, "Bildirimler güncellenemiyor" |
| Sonraki sayfa okunamadı | Altta mesaj ve "Tekrar dene" |
| "Tümünü okundu yap" hatası | SnackBar, liste değişmez. Cevap gelmediyse "Sunucudan cevap gelmedi. İşlem yapılmış olabilir." |
| Tek bildirimi okundu yapma hatası | Mesaj yok, okunmamış kalır |
| Silme hatası (tek veya toplu) | SnackBar, liste değişmez. Cevap gelmediyse "Sunucudan cevap gelmedi. İşlem yapılmış olabilir.", istek kendiliğinden tekrarlanmaz |
| Tek silmede 404 | SnackBar'da "Bildirim bulunamadı", satır kalkar |
| 401, 403 | Oturum katmanı gösterir (user-management.md bölüm 8) |

## 9. Diğer modüllerle ilişkiler

| Modül | İlişki |
|---|---|
| Lig ([league.md](league.md)) | "Lig bitti" 9'u açar |
| Alarm ([watchlist-alerts.md](watchlist-alerts.md)) | "Fiyat alarmı" 18'i açar. Alarm silinse de bildirimi kalır |
| Emir ([trading.md](trading.md)) | Emir bildirimleri 7'yi açar |
| Bütün ekranlar | Zil `AppTopBar`'ın içindedir. Yeni form sayfası onu kapatır |

## 10. Beklenen test senaryoları

Test adı gereksinim numarasıyla başlar. Testler sahte repository kullanır, canlı API'ye gitmez.

| Gereksinim | Senaryo | Tür |
|---|---|---|
| FR-NTF-01 | Satırlar, kalın ve nokta, gün başlığı bir kez, boş durum | Widget |
| FR-NTF-02 | Dört tür doğru ekrana gider; satır okundu olur; okunmuşta istek yok; hatada mesaj yok; yetkisi olmayanda sayfa yerinde | Widget |
| FR-NTF-03 | Okunmamış yokken buton yok; başarıda liste ve rozet yenilenir; hatada mesaj | Widget |
| FR-NTF-04, FR-MOB-11 | 0, 3, 99, 100 için rozet ve `tooltip`; 30 sn'de bir istek; öne gelince; form sayfasında ve arkada istek yok; ilk okuma hata alsa da sonra gelir | Provider, widget |
| FR-NTF-05, 06, FR-ALR-03 | Dört simge ve ekran okuyucudaki adı; backend metni aynen | Widget |
| FR-MOB-07 | Kullanıcı değişince eski rozet hiçbir karede yok | Widget |
| FR-MOB-14 | Liste sayfalı; gün başlığı sayfa sınırında tekrarlanmaz | Widget |
| FR-NTF-07 | Kaydırınca ve menüden silinir; sayfa açılmaz, okundu isteği gitmez; istek sürerken ikinci istek yok; 404'te mesaj ve satır kalkar; diğer hatada satır kalır; gün başlığı kalan satıra geçer; sonraki sayfada satır atlanmaz | Provider, widget |
| FR-NTF-08 | Okunmuş yokken buton yok; vazgeçince istek yok; onayda liste ve rozet yenilenir; hatada mesaj; diğer toplu işlem sürerken kapalı | Provider, widget |
| NFR-API-03 | Bilinmeyen tür | Birim, widget |
| NFR-API-08 | Gün, zaman dönüştürülmeden gruplanır | Birim |
| NFR-MOB-01, 02 | 12 ve rozetli üst bant üç ölçüde ve 1,3 kat yazıda; yükleniyor, hata, boş | Widget |

**Emülatörde, canlı backend'le [İNSAN]:** alarm, bekleyen emir ve lig bitişi bildirimleri (P09 adım 6), silme (P09B adım 6).

## 11. Kodlama standartları ve mimari kurallar

- Yollar [07](../07-coding-standards.md) bölüm 3'e göredir: `INotificationRepository` ve `NotificationRepositoryImpl`, `lib/providers/notification_providers.dart`, `lib/screens/notifications/`, `lib/widgets/notification_bell.dart`.
- Okundu ve silme işlemleri `notificationActionsProvider`'dan geçer: sayfa kapansa da istek ve rozetin yenilenmesi tamamlanır.
- Silinen satır `PagedNotifier.removeItem` ile çıkarılır, ekran listeyi kendisi değiştirmez.
- Ekran türü yorumlamaz; simge ve hedef tek bir eşlemededir.
- Her Dart dosyasının ilk satırı `// P09 – …`. Silme için değişen dosyada başlığa `P09B – …` eklenir.
