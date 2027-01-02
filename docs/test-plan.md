---
tags: [borsalig, mobil, pdd, test]
---

# Test planı: elle yapılan denemeler

Prompt: `prompts/02-documentation.md` (P-2.20). Otomatik testler burada yazmaz; her gereksinimin testi [10-traceability.md](10-traceability.md) tablosundadır. Bu dosya sadece canlı sunucuyla, telefonda veya emülatörde elle yapılan denemeleri tutar.

## 1. Kurallar

- **Sonuç** üç değerden biridir: **geçti**, **kaldı**, **denenmedi**. "Geçti" sadece kullanıcının denediğini söylediği ve raporda yazan maddeye yazılır.
- **Kaynak** sütunu, adımın yazıldığı prompt'un bitiş raporuna bağlantı verir. Yanındaki numara prompt'taki adımdır: "P05 9.1", P05'in 9. adımının 1. maddesidir.
- Kullanıcı P05, P06, P08–P14 ve P15'te bütün maddeler için toplu cevap verdi ("hepsi çalıştı"), maddelere ayrı not yazmadı.
- "Kaldı" yazılırsa sebebi ve düzeltmesi P15 veya P16 raporuna girer, düzeltmeden sonra madde yeniden denenir.
- E-posta, şifre ve davet kodu bu dosyaya yazılmaz.
- Roller: **Y** Yatırımcı, **İ** İzleyici, **PY** Piyasa Yöneticisi, **A** Admin. "—" rolün önemi yok demektir.

**Özet (2 Oca 2027):** 113 senaryo. 112'si geçti, 1'i denenmedi (isteğe bağlı yerel backend). Demo provasının 11 maddesi bu sayının dışındadır, hiçbiri denenmedi.

## 2. Kurulum ve iskelet

Cihaz: `Pixel_8` emülatörü.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Emülatörde çalıştırma | NFR-MOB-07 | — | Emülatörü aç, uygulamayı canlı adresle çalıştır | Derlenir ve açılır | geçti | 30 Ara | [P03](prompts/raporlar/P03_rapor.md) 11.1 |
| Açılış ekranı | NFR-MOB-07 | — | Uygulamayı aç | Petrol zeminde "BorsaLig", konsolda hata yok | geçti | 30 Ara | [P03](prompts/raporlar/P03_rapor.md) 11.2 |
| Uygulamanın adı | NFR-MOB-07 | — | Cihazın uygulama listesine bak | Simgenin altında "BorsaLig" | geçti | 30 Ara | [P03](prompts/raporlar/P03_rapor.md) 11.3 |
| Adres verilmeden çalıştırma | NFR-MOB-05 | — | `flutter run` komutunu `--dart-define` olmadan çalıştır | "API adresi verilmedi" hata sayfası | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, P03 11.4 |

## 3. Kimlik doğrulama

Modül: [user-management](modules/user-management.md). Cihaz: `Pixel_8` emülatörü; 2 Oca satırları gerçek telefon (Android 13), release APK.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Kayıt | FR-AUTH-01, 02 | Y | Yeni bir örnek e-postayla kayıt ol | Ana sayfada adın ve "Yatırımcı" | geçti | 30 Ara | [P04](prompts/raporlar/P04_rapor.md) 9.1 |
| Uyuyan sunucu | FR-MOB-03 | — | Sunucu 15 dakikadan uzun süre kullanılmamışken giriş yap | 10 saniye sonra "Sunucu uyanıyor…" | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, P04 9.2 |
| Oturum sürer | FR-MOB-02 | Y | Uygulamayı tamamen kapat, aç | Login görünmeden ana sayfa | geçti | 30 Ara | [P04](prompts/raporlar/P04_rapor.md) 9.3 |
| Açılışta internet yok | FR-MOB-02 | Y | Uçak modunda aç. Modu kapat, "Tekrar dene"ye bas | Önce "Tekrar dene" ve "Çıkış yap", sonra ana sayfa | geçti | 30 Ara | [P04](prompts/raporlar/P04_rapor.md) 9.4 |
| Hatalı giriş ve aynı e-posta | FR-AUTH-03, 06, 15 | Y | Çıkış yap, yanlış şifreyle gir, aynı e-postayla kayıt dene | "E-posta veya şifre hatalı", e-posta yerinde, şifre boş; "Bu e-posta kayıtlı" | geçti | 30 Ara | [P04](prompts/raporlar/P04_rapor.md) 9.5 |
| Pasifleşen hesap | FR-AUTH-11 | Y | Girişliyken Admin hesabı webden pasifleştirsin, uygulamayı arkaya alıp öne getir. Sonra hesabı aktifleştir | Login açılır, "Hesabınız pasif" | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, P04 9.6 |
| Klavye, Türkçe menü, koyu tema | NFR-MOB-01, 06 | — | Kayıt formunda klavye açıkken kaydır, e-postaya uzun bas, koyu temaya geç | Butona ulaşılır, menü Türkçe, yazılar okunur | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, P04 9.7 |
| Dört rolle giriş | FR-MOB-09 | Hepsi | Dört demo hesabıyla sırayla gir | Her birinde doğru rol adı ve kendi menüsü | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, P04 9.8 |
| Release APK ile giriş | NFR-MOB-05, 07 | Y | Release APK'yı derle, `flutter install --release` ile kur, giriş yap | Giriş yapılır, veriler gelir | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 6.1, P04 9.9 |
| Yerel backend (isteğe bağlı) | NFR-MOB-05 | Y | Debug uygulamayı `http://10.0.2.2:8080/api/v1` ile çalıştır | Giriş yapılır | denenmedi | — | [P04](prompts/raporlar/P04_rapor.md) 9.10 |

Pasifleşen hesabın bir kısmı P11 7.5'te de görüldü (hesap sıradaki istekte çıktı, yeniden giremedi). Dört rol P10–P14'ün denemelerinde de kullanıldı.

## 4. Piyasa ve varlık detayı

Modül: [market](modules/market.md). Cihaz: emülatör.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Piyasalar listesi | FR-MKT-01, 03, FR-SIM-01 | Y | "Piyasalar" sekmesini aç, web ile karşılaştır | 14 varlık, piyasa durumları web ile aynı | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.1 |
| Arama ve süzgeç | FR-MKT-02, 03 | Y | "tür" yaz; BIST ve sektör seç; eşleşmeyen bir şey yaz | Liste daralır, "Filtreleri temizle" hepsini geri getirir | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.2 |
| Fiyat yenileme | FR-MOB-10, 15 | Y | CRYPTO'yu seçip bekle | 5 saniyede bir değişir, değişenler renkli ve oklu | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.3 |
| Detay ve grafik | FR-MKT-04, 05 | Y | Varlığa dokun, üç aralığı dene, grafiğe dokun | Fiyat ve grafik gelir, dokununca fiyat ve zaman | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.4 |
| Bağlantı kopar | FR-MOB-10 | Y | Uçak modunu aç, sonra kapat | Fiyatlar kalır, "Fiyatlar güncellenemiyor"; sonra şerit kalkar | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.5 |
| Arka plandan dönüş | FR-MOB-10 | Y | Uygulamayı arkaya al, bir dakika sonra aç | Fiyatlar hemen yenilenir | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.6 |
| Aşağı çekme ve geri | FR-MOB-14 | Y | Listeyi aşağı çek; detaydan geri dön | "Fiyatlar yenileniyor"; liste aynı yerde | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.7 |
| Yatay ekran ve koyu tema | NFR-MOB-01 | Y | Telefonu yan çevir, koyu temaya geç | İki ekran da okunur | geçti | 31 Ara | [P05](prompts/raporlar/P05_rapor.md) 9.8 |

## 5. Emir ve portföy

Modüller: [trading](modules/trading.md), [portfolio](modules/portfolio.md).

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Kişisel portföy | FR-PRT-01, 02, 03 | Y | "Portföy" sekmesini aç | Kişisel portföy ve nakit | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.1 |
| Alım | FR-TRD-02, 03 | Y | CRYPTO'dan varlık al, "Portföye git" | "Emir gerçekleşti", fiyat ve komisyon; pozisyon var, nakit azalmış | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.2 |
| Hepsini satma | FR-TRD-05, 06 | Y | Aynı varlığı "Tümünü sat" ile sat | Pozisyon kalkar | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.3 |
| Yetersiz bakiye | FR-TRD-01 | Y | Çok büyük adetle al, "Emirlerim'de gör" | "Yetersiz bakiye…", reddedilen emir nedeniyle listede | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.4 |
| Kapalı piyasada emir | FR-TRD-10, 25 | Y | Akşam BIST varlığı al | Sarı uyarı, "Emrin kuyruğa alındı", "Bloke" artar | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.5 |
| Emir iptali | FR-TRD-22 | Y | Emirlerim'de o emri iptal et | "İptal edildi", "Bloke" düşer | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.6 |
| Emir süzgeci ve işlemler | FR-TRD-18, FR-PRT-07 | Y | Beş süzgeci ve "İşlemler" sekmesini dene | Her süzgeç kendi emirlerini, sekme işlemleri gösterir | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.7 |
| Eldekinden fazla satış | FR-TRD-07 | Y | Satımda elindekinden fazla adet yaz | "En fazla … adet satabilirsin", istek gitmez | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.8 |
| Web ile aynı değerler | FR-PRT-03 | Y | Aynı hesabın portföyüne webden bak | Değerler aynı | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.9 |
| İzleyici'de emir yok | FR-TRD-17, FR-PRT-08 | İ | İzleyici ile gir | "Al", "Sat", "Portföy", "Emirlerim" yok | geçti | 31 Ara | [P06](prompts/raporlar/P06_rapor.md) 9.10 |

## 6. Ligler

Modül: [league](modules/league.md). Cihaz: gerçek telefon, kabloyla. İki Yatırımcı hesabı: A ve B.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Lig kurma | FR-LGE-01, 11 | Y | A: CRYPTO ligi kur, davet kodunu kopyala | "Lig oluşturuldu", davet kodu üstte, kopyalanır | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.1 |
| Kodla katılma | FR-LGE-03, 14 | Y | B: kodu küçük harfle yaz, katıl | İkisi sıralamada, bakiyeler eşit, B'nin lig portföyü var | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.2 |
| Düzenleme ve üye çıkarma | FR-LGE-07, 09 | Y | A: adı değiştir, kaydetmeden B'yi çıkar, sonra kaydet | Yazılan ad durur, kod değişir | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.3 |
| Eski kod | FR-LGE-04 | Y | B: eski kodla, sonra yeni kodla katıl | "Bu davet koduyla bir lig bulunamadı", yenisiyle katılır | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.4 |
| Süren lig | FR-LGE-08, 12, 13 | Y | Lig başlayınca B lig portföyüyle alım yapar | A'da "Düzenle" ve "Ligi sil" yok, sıralama değişir | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.5 |
| Süren ligden ayrılma | FR-LGE-23 | Y | B: ligden ayrıl | "Ayrıldın"; sıralamadan çıkar, portföy okunur, emir verilemez | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.6 |
| Lig biter | FR-LGE-16, 25 | Y | Bitişi lig detayı açıkken bekle | "Sonuçlar hesaplanıyor", sonra kazanan; değerler değişmez | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.7 |
| Lig silme | FR-LGE-21 | Y | A: başka bir lig kur ve sil | Listeden ve portföylerden kalkar | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.8 |
| Geri tuşu | FR-MOB-08 | Y | Lig detayında geri tuşuna bas | Ligler, oradan Ana sayfa | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.9 |
| İzleyici'de ligler | FR-LGE-10, 20 | İ | İzleyici ile gir, bir ligi aç | Sadece bütün ligler, kurma ve katılma butonu yok | geçti | 31 Ara | [P07](prompts/raporlar/P07_rapor.md) 9.10 |

## 7. İzleme listesi ve alarmlar

Modül: [watchlist-alerts](modules/watchlist-alerts.md). Cihaz: telefon.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| İlk liste | FR-WCH-01 | Y | Menü → "Takip ettiklerim" → "Liste oluştur" | Önce "Henüz listen yok", sonra "Favoriler" | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.1 |
| Listeye ekleme | FR-WCH-05 | Y | Varlık detayında "Takip listesine ekle" | Varlık listede görünür | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.2 |
| İkinci kez ekleme | FR-WCH-05 | Y | Aynı varlıkta sayfayı yeniden aç | "Favoriler" seçilemez, "Listede var" | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.3 |
| Çıkarma ve geri alma | FR-WCH-06 | Y | Kaydırarak çıkar, "Geri al"; yeniden çıkar | Geri gelir; ikincide mesaj kendiliğinden kapanır | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.4 |
| Aynı ad, ad değiştirme, silme | FR-WCH-01, 03, 04 | Y | İkinci listeye aynı adı ver, yeniden adlandır, sil | "Bu adla bir listeniz var" alanın altında; liste kalkar | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.5 |
| Alarm tetiklenir | FR-ALR-01, 03 | Y | Güncel fiyatın hemen üstüne ve altına alarm kur, bir dakika sonra aşağı çek | En az biri "Tetiklendi" ve zamanı | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.6 |
| Kapalı piyasada alarm | FR-ALR-01 | Y | Kapalı piyasanın varlığında "Alarm kur" | İki not birlikte görünür | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.7 |
| Alarm silme | FR-ALR-07 | Y | Bir alarmı sil, tetiklenen alarma bak | Satır kalkar; tetiklenende "Düzenle" yok | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.8 |
| İzleyici'de yok | FR-WCH-08, FR-ALR-09 | İ | İzleyici ile gir | Menüde iki öğe, detayda iki bağlantı ve kısayollar yok | geçti | 31 Ara | [P08](prompts/raporlar/P08_rapor.md) 8.9 |

## 8. Bildirimler

Modül: [notification](modules/notification.md).

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Rozet | FR-MOB-11, FR-NTF-04 | Y | Güncel fiyata yakın alarm kur, tetiklenmesini bekle | En geç 30 saniyede zilde "1" | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.1 |
| Alarm bildirimi | FR-ALR-03, FR-NTF-02 | Y | Zile bas, bildirime dokun, geri dön | Alarmlar açılır; satır okunmuş, rozet kalkmış | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.2 |
| Emir bildirimi | FR-NTF-06 | Y | Kapalı piyasada emir ver, açılışı bekle, dokun | "Emriniz gerçekleşti", Emirlerim açılır | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.3 |
| Lig bildirimi | FR-NTF-05 | Y | Biten ligin bildirimine dokun | "Lig bitti", Ligler açılır | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.4 |
| Hepsini okundu yapma | FR-NTF-03 | Y | İki okunmamış varken "Tümünü okundu yap" | Noktalar ve rozet kalkar | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.5 |
| Öne gelince rozet | FR-MOB-11 | Y | Uygulama arkadayken alarm tetiklensin, geri dön | Rozet hemen güncellenir | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.6 |
| Formlarda zil yok | FR-MOB-11 | Y | Emir formu, "Lig oluştur", "Alarm kur" ve varlık detayına bak | Üç formda zil yok, detayda var | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.7 |
| Boş liste | FR-NTF-01, NFR-MOB-02 | Y | Yeni kayıt olan hesapta zile bas | "Bildirimin yok" | geçti | 31 Ara | [P09](prompts/raporlar/P09_rapor.md) 6.8 |
| Kaydırarak silme | FR-NTF-07 | Y | Okunmamış bildirimi sola kaydır | "Bildirim silindi", sayı bir azalır, sayfa açılmaz | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.1 |
| Menüden silme | FR-NTF-07 | Y | "⋮" → "Sil" | Aynı sonuç | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.2 |
| Toplu silmeden vazgeçme | FR-NTF-08 | Y | "Okunmuşları sil" → "Vazgeç" | Hiçbir şey değişmez | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.3 |
| Okunmuşları silme | FR-NTF-08 | Y | "Okunmuşları sil" → onayla | Sadece okunmamışlar kalır, rozet aynı | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.4 |
| İnternetsiz silme | FR-NTF-07 | Y | Uçak modunda bir satırı kaydır | "Sunucudan cevap gelmedi. İşlem yapılmış olabilir.", satır döner | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.5 |
| Webde silinmiş bildirim | FR-NTF-07 | Y | Webde sil, telefonda aynı satırı sil | "Bildirim bulunamadı", satır kalkar | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.6 |
| Hepsi silinince | NFR-MOB-02 | Y | Kalanların hepsini sil | "Bildirimin yok", rozet yok | geçti | 1 Oca | [P09B](prompts/raporlar/P09B_rapor.md) 6.7 |

## 9. Ana sayfa, profil ve ayarlar

Modüller: [dashboard](modules/dashboard.md), [user-management](modules/user-management.md).

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Giriş geçişi | FR-MOB-16 | Y | Giriş yap; uygulamayı kapatıp aç | Çubuk ekranı kaplar, lig satırına oturur; ikinci açılışta oynamaz | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.1 |
| Web ile aynı değerler | FR-LGE-12, FR-PRT-03 | Y | Sıra, toplam ve kâr/zararı web ile karşılaştır, kendi satırına dokun | Değerler aynı, lig detayı açılır | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.2 |
| Bölüm bağlantıları | FR-ANN-01, FR-WCH-02 | Y | Ana sayfadaki beş bağlantıya bas | Her biri doğru sayfayı açar | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.3 |
| İnternetsiz yenileme | FR-MOB-10 | Y | Uçak modunda aşağı çek; modu kapatıp yeniden çek | Veriler kalır, ince şerit; sonra şerit kalkar | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.4 |
| Ad ve şifre değiştirme | FR-AUTH-13, 14 | Y | Adı değiştir; şifreyi önce yanlış, sonra doğru eski şifreyle değiştir | Yeni ad menüde; yanlışta mesaj alanın altında, oturum açık; yeni şifreyle girilir | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.5 |
| Ayarlar kalıcı | FR-MOB-12 | Y | "Koyu" ve "3 saniye" seç, uygulamayı kapatıp aç | İkisi de durur | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.6 |
| İzleyici'nin ana sayfası | FR-MOB-09 | İ | İzleyici ile gir | Lig sırası, portföy ve takip yok; son ligler, piyasalar, duyurular var | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.7 |
| Geliştirici moduyla 403 | FR-MOB-13, INV-08 | İ | Geliştirici modunu aç, "Al", emri gönder; modu kapat | "Bu işlem için yetkiniz yok"; sonra "Al" kaybolur | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.8 |
| Yönetim özeti | FR-RPT-01 | PY, A | Ana sayfaya bak | Bugünkü işlem ve hacim | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.9 |
| Animasyon kapalı | FR-MOB-16 | Y | Cihazın animasyonlarını kapat, giriş yap | Geçiş oynamadan ana sayfa | geçti | 1 Oca | [P10](prompts/raporlar/P10_rapor.md) 9.10 |
| Ekran okuyucu | — | Y | TalkBack açıkken Piyasalar, Emir ver ve Portföy'ü dolaş | Satırlar tek cümle okunur, butonların adı söylenir | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, [05](05-ui-ux-guidelines.md) bölüm 13 |

## 10. Kullanıcı yönetimi

Modül: [user-management](modules/user-management.md). Deneme için açılan hesap kullanıldı.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Kimde görünür | FR-USR-08 | Hepsi | Ana sayfa ve Menü'ye dört rolle bak | "Kullanıcılar" sadece Admin'de | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.1 |
| Arama ve süzgeç | FR-USR-01 | A | Ada göre ara, rol süzgeci, sonuçsuz arama | "Aramana uyan kullanıcı yok" | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.2 |
| Kullanıcı ekleme | FR-USR-03 | A | İzleyici hesabı aç, aynı e-postayla yeniden dene | En üstte görünür; ikincide mesaj alanın altında | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.3 |
| Rol değiştirme | FR-USR-04, FR-MOB-06 | A | Deneme hesabının rolünü Yatırımcı yap | Hesap öne alınınca menüsü değişir | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.4 |
| Pasifleştirme | FR-USR-05 | A | Hesabı pasifleştir, sonra aktifleştir | Sıradaki istekte çıkar, giremez; sonra girer | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.5 |
| Silme | FR-USR-07 | A | Deneme hesabını sil | Satır kalkar | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.6 |
| Geçmişi olan silinmez | FR-USR-07 | A | Emri olan hesabı silmeyi dene | Backend'in mesajı, satır durur | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.7 |
| Kendi hesabı | FR-USR-06 | A | Kendi detayını aç | Üç buton yok | geçti | 1 Oca | [P11](prompts/raporlar/P11_rapor.md) 7.8 |

## 11. Roller ve yetkiler

Modül: [role-management](modules/role-management.md).

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Başlangıç sayıları | FR-ROLE-01, 05 | A | Dört sekmeye bak | 15, 10, 8, 1; Admin'de `ROLE_MANAGE` kilitli | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.1 |
| Yetki kaldırma | FR-ROLE-03 | A | Yatırımcı'dan "Emir verme"yi kaldır, geri bas, "Vazgeç", "Kaydet" | Uyarı; sonra "Yetkiler güncellendi", 7 | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.2 |
| Açık oturumda etkisi | FR-ROLE-04, FR-MOB-05 | Y | Açık duran emir formunu gönder | "Bu işlem için yetkiniz yok", "Al" ve "Sat" kaybolur | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.3 |
| Yetkiyi geri verme | FR-ROLE-04, FR-MOB-06 | A, Y | Yetkiyi geri ver, uygulamayı öne getir | "Al" geri gelir | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.4 |
| Kendi yetkisi | FR-MOB-06 | A | Admin'den "Raporları görüntüleme"yi kaldır, geri ver | Kendi menüsünden ve ana sayfadan kalkar | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.5 |
| Yatırımcı'da yok | FR-ROLE-06 | Y | Menü'ye bak | "Roller ve yetkiler" yok | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.6 |
| İlk hâline dönme | FR-ROLE-03 | A | Dört sekmeye yeniden bak | 15, 10, 8, 1 | geçti | 1 Oca | [P12](prompts/raporlar/P12_rapor.md) 5.7 |

## 12. Piyasa yönetimi

Modül: [market](modules/market.md), yönetim kısmı.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Kimde görünür | FR-MKT-13 | PY, Y, İ | Menü ve ana sayfaya bak | PY'de üç sekme, diğerlerinde yok | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.1 |
| Varlık ekleme | FR-MKT-10 | PY | Deneme varlığı ekle, aynı sembolle yeniden dene | Piyasalar'da görünür; ikincide mesaj alanın altında | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.2 |
| Düzenleme ve pasifleştirme | FR-MKT-11 | PY | Adını değiştir, pasifleştir, aktifleştir | "Pasif", Piyasalar'da yok; sonra geri gelir | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.3 |
| Varlık silme | FR-MKT-12 | PY | Deneme varlığını sil; emri olanı silmeyi dene | İlki kalkar; ikincide mesaj ve "Pasifleştir" | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.4 |
| Piyasa olayı | FR-SIM-08, FR-ALR-03 | PY, Y | Yatırımcı alarm kursun, sektöre +5 olay uygula | Fiyat değişir, Yatırımcı'ya bildirim gelir | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.5 |
| Simülatör | FR-SIM-09, 10 | PY | Durdur, Piyasalar'a bak, başlat | Fiyatlar durur, sonra değişir | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.6 |
| Duyuru | FR-ANN-02, 03, 04 | PY | Satır sonu ve emojiyle duyuru yaz, düzenle, sil | Yatırımcı'da görünür, "düzenlendi", sonra kalkar | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.7 |
| İzleyici'nin denemesi | FR-SIM-11, FR-MOB-13 | İ | Geliştirici moduyla olay uygula | "Bu işlem için yetkiniz yok", fiyat değişmez | geçti | 1 Oca | [P13](prompts/raporlar/P13_rapor.md) 8.8 |

## 13. Raporlar

Modül: [reporting](modules/reporting.md).

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Açılış yolları | FR-RPT-01, FR-MOB-09 | PY | Menü'den ve ana sayfadaki "Bugün"den aç | Aynı sayfa | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.1 |
| Web ile aynı değerler | FR-RPT-01 | PY | Dört sayı, çubuklar ve tutarları web ile karşılaştır | Aynı | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.2 |
| Yeni işlem | FR-RPT-01 | PY, Y | Başka oturumda küçük alım yap, aşağı çek | İşlem sayısı bir artar | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.3 |
| İnternetsiz yenileme | FR-MOB-10 | PY | Uçak modunda aşağı çek | Veriler kalır, ince şerit | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.4 |
| Yatay ekran ve koyu tema | NFR-MOB-01 | PY | Yan çevir, koyu temaya geç | Grafikler ve yazılar okunur | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.5 |
| Yetkisiz roller | FR-RPT-04, FR-MOB-13 | Y, İ | Menü'ye bak; İzleyici'de geliştirici moduyla aç | "Raporlar" yok; açınca 403 mesajı | geçti | 1 Oca | [P14](prompts/raporlar/P14_rapor.md) 4.6 |

## 14. Backend yetkisi, dört rolle

Yetkinin backend'de de uygulandığını gösterir. Swagger'da yapılır, adımları [09](09-api-specification.md) bölüm 10'dadır.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Admin'in izinleri | INV-08 | A | `GET /users/me`, `GET /admin/roles`, `GET /portfolios` | 15 yetki; 200; 403 | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, [09](09-api-specification.md) bölüm 10 |
| Piyasa Yöneticisi'nin izinleri | INV-08 | PY | `GET /users/me`, `GET /admin/simulator`, `GET /admin/users` | 10 yetki; 200; 403 | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, [09](09-api-specification.md) bölüm 10 |
| Yatırımcı'nın izinleri | INV-08 | Y | `GET /users/me`, `GET /portfolios`, `GET /admin/reports` | 8 yetki; 200; 403 | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, [09](09-api-specification.md) bölüm 10 |
| İzleyici'nin izinleri | INV-08 | İ | `GET /users/me`, `GET /leagues?scope=all`, `GET /watchlists` | 1 yetki; 200; 403 | geçti | 2 Oca | [P16](prompts/raporlar/P16_rapor.md) adım 7, [09](09-api-specification.md) bölüm 10 |

## 15. Telefon ölçüleri

P15'in adım 11'idir. Cihazın yazı boyutu en büyüğe alınır, her sayfa dik ve yatay denenir.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| Piyasalar | NFR-MOB-01 | Y | Listeyi kaydır, telefonu yan çevir | Yazılar kesilmez, fiyatlar sağda hizalı | geçti | 2 Oca | [P15](prompts/raporlar/P15_rapor.md) 11.1 |
| Varlık detayı | NFR-MOB-01 | Y | Bir varlığı aç, telefonu yan çevir | Grafik, butonlar ve iki bağlantı görünür | geçti | 2 Oca | [P15](prompts/raporlar/P15_rapor.md) 11.2 |
| Portföy | NFR-MOB-01 | Y | Portföyü aç, telefonu yan çevir | Özet ve pozisyonlar okunur | geçti | 2 Oca | [P15](prompts/raporlar/P15_rapor.md) 11.3 |

## 16. Demo provası

Demodan bir gün önce baştan sona, sırayla yapılır ([P16](prompts/P16_release.md)). Hazırlığın gerekçeleri [08](08-deployment.md) bölüm 7'dedir. Geliştirici modu release APK'da yoktur, bu yüzden 403 gösterimi (D8) emülatördeki debug uygulamayla yapılır.

| Senaryo | Gereksinim | Rol | Adımlar | Beklenen | Sonuç | Tarih | Kaynak |
|---|---|---|---|---|---|---|---|
| D1 Telefon hazır | NFR-MOB-07 | Hepsi | Bir gün önce release APK'yı kur, dört hesapla birer kez gir | Dördü de girer | denenmedi | — | [08](08-deployment.md) bölüm 7 |
| D2 Lig hazır | FR-LGE-01, 03 | Y | Bir gün önce CRYPTO ligi kur, ikinci hesap katılsın; başlangıç demodan önce, bitiş demodan sonra | Demo saatinde lig sürüyor, iki üye var | denenmedi | — | [P07](prompts/raporlar/P07_rapor.md) |
| D3 Yedek hazır | NFR-MOB-07 | — | APK bilgisayarda, emülatör açılıp denenmiş, ana akışın ekran kaydı alınmış | Üçü de elde | denenmedi | — | [08](08-deployment.md) bölüm 7 |
| D4 Sunucuyu uyandırma | FR-MOB-03 | — | En az 10 dakika önce sağlık adresini aç | `"status":"UP"` | denenmedi | — | [08](08-deployment.md) bölüm 7 |
| D5 Fiyatlar akıyor | FR-MOB-10 | Y | Uygulamayı aç, Piyasalar'da CRYPTO'ya bak | Fiyatlar değişiyor | denenmedi | — | [08](08-deployment.md) bölüm 7 |
| D6 Dört rol, dört menü | FR-MOB-09 | Hepsi | Dört hesapla sırayla gir, alt menüyü ve Menü'yü göster | Menüler [06](06-authentication-authorization.md) bölüm 6'daki tablo gibi | denenmedi | — | PLAN Faz 7 |
| D7 Alım → portföy → sıralama | FR-TRD-02, FR-PRT-03, FR-LGE-12, 13 | Y | Lig detayında "Portföyüm"den lig portföyüyle CRYPTO al; Portföy'ü ve sıralamayı aç | Pozisyon görünür, nakit azalır, sıralamadaki değer değişir | denenmedi | — | PLAN Faz 7 |
| D8 Geliştirici moduyla 403 | FR-MOB-13, INV-08 | İ | Debug uygulamada modu aç, "Al", emri gönder | "Bu işlem için yetkiniz yok" | denenmedi | — | PLAN Faz 7 |
| D9 Yetki değişikliği | FR-ROLE-03, 04, FR-MOB-05 | A, Y | Yatırımcı'dan "Emir verme"yi kaldır; Yatırımcı açık formu göndersin | Aynı oturumda 403, "Al" ve "Sat" kaybolur | denenmedi | — | PLAN Faz 7 |
| D10 Yetkiyi geri verme | FR-ROLE-03 | A | "Emir verme"yi geri ver, dört sekmeye bak | 15, 10, 8, 1 | denenmedi | — | PLAN Faz 7 |
| D11 Süre | NFR-MOB-07 | — | D4–D10'u süre tutarak bir kez daha yap | Takılan yer yok, süre yazıldı | denenmedi | — | PLAN Faz 7 |

Sıralama sadece lig portföyüyle yapılan işlemden etkilenir. D7'de kişisel portföy seçili kalırsa sıralama değişmez (P07 raporunda da görüldü).
