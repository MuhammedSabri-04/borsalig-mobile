# P07 raporu

Tarih: 31 Ara 2026 · Prompt sürümü: v1 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `e3766a1` (kod), `054d61a` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller, yardımcılar, repository | geçti | |
| 2 Provider'lar | geçti | Sapma 1 |
| 3 Route'lar ve sekme | geçti | |
| 4 Ligler (9) | geçti | Sapma 4–6 |
| 5 Katılma ve form (10) | geçti | Sapma 7, 8 |
| 6 Lig detayı (11) | geçti | Sapma 3 |
| 7 Doküman eşitliği | geçti | 07 bölüm 5.8'deki örnek, koddaki dosyayla birebir karşılaştırıldı |
| 8 Uçtan uca ve ölçü | geçti | Uçtan uca test bir hata buldu, sapma 2. Sahte veriyle çizilen dört sayfaya açık ve koyu temada, dikeyde ve yatayda; tarih, saat ve silme pencerelerine iki temada bakıldı, kusur görülmedi |
| 9 [İNSAN] Emülatör denemesi | geçti | Kullanıcı canlı sunucuyla, gerçek telefonda denedi, aşağıdaki tablo |
| 10 Doğrulama | geçti | |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | 614 test geçti, başarısız 0 (P06 sonunda 428, yeni 186). Dört parça hâlinde aynı anda çalıştırıldı: 289 + 222 + 37 + 66 | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep` sıralama ve hesap | Boş | Boş | ✅ |
| K5 | `grep` lig durumu ve rolü | Boş | Boş | ✅ |
| K6 | `grep -c` `RouteMeta.anyOf:` | `9` | `9` | ✅ |
| K7 | `grep` `toIso8601String` | Tek dosya: `league_request.dart` | `lib/models/league_request.dart` | ✅ |
| K8 | P05'teki K5 ve K6 | Boş | Boş | ✅ |
| K9 | Gereksinim numaraları | Hepsi "var" | 32 numaranın hepsi "var". İlk denemede üçü eksikti: test adları döngüyle üretiliyordu, açık yazıldı | ✅ |
| K10 | P03'teki K11 komutu | Boş | Boş (ilk denemede aynı sebeple bir satır) | ✅ |
| K11 | [İNSAN] adım 9 | On madde görüldü | Kullanıcı: "diğer adımlar çalışıyordu", 5–7 ayrıca yazıldı | ✅ |

Ek kontrol: 16 kritik satır, projenin geçici kopyalarında tek tek bozuldu. İlk 15'in 14'ünü testler yakaladı: kendi satırının id ile bulunması, silmeden sonra portföy listesinin, ayrılmadan sonra emirlerin, üye çıkarınca detayın yenilenmesi, başlamamış ligde istek olmaması, bitişten sonraki 10 saniye, kesinleşen sonucun geri alınmaması, silinen portföyün istenmemesi, sekmenin değişmemesi, ligde olmayan pasif piyasanın sunulmaması, bakiyenin düzenlemede gitmemesi, başlamış ligde yönetim butonları, süren ligden ayrılınca ekranda kalma, İzleyicide portföy isteği olmaması. Kaçan satır, lig formunda aynı kare içindeki ikinci dokunuşu engelleyen kilitti: buton bir sonraki karede kapandığı için o satır olmasa iki lig kurulabilirdi. Test iki dokunuşu aynı karede yapacak biçimde güçlendirildi, aynısı katılma formuna da eklendi. Son hâlde 16'sı da yakalanıyor.

## Adım 9'da görülenler

Kullanıcı 31 Ara'da canlı sunucuyla, iki hesapla, bilgisayara bağlı gerçek telefonda denedi. 5, 6 ve 7 için ayrı sonuç yazdı, kalanlar için "diğer adımlar çalışıyordu" dedi. Hesap bilgisi ve davet kodu yazılmaz.

| Madde | Sonuç |
|---|---|
| 1 Lig kurma, davet kodu, "Kopyala" | ✅ |
| 2 Küçük harfli kodla katılma, eşit bakiyeler, lig portföyü | ✅ |
| 3 Yazarken üye çıkarma, kodun değişmesi, "Kaydet" | ✅ |
| 4 Eski kodla ret, yenisiyle katılma | ✅ |
| 5 Başlayan ligde butonların kalkması, alım, sıralamanın değişmesi | ✅ "doğru çalıştı" |
| 6 Süren ligden ayrılma | ✅ Ayrılan üye kurucunun sıralamasından çıktı |
| 7 "Sonuçlar hesaplanıyor" ve kazanan | ✅ Bitiş saatinde ikisi de sırayla göründü |
| 8 Lig silme | ✅ |
| 9 Geri tuşu | ✅ |
| 10 İzleyici | ✅ |

Deneme sırasında iki soru çıktı, ikisi de kod hatası değildi:

- "Düzenle" görünmedi. Lig o sırada başlamıştı, buton kural gereği kalkmıştı (FR-LGE-08). 15 dakikalık başlangıç, iki hesapla 1–4. maddelere yetmiyor.
- İlk alımdan sonra sıralama 100.000,00 ₺'de kaldı. Emir formu, portföy seçilmemişse kişisel portföyle açılır; sıralama ise sadece lig portföyüne bakar. Kullanıcıya "Portföyüm" üzerinden lig portföyüyle alması anlatıldı, sonra "doğru çalıştı" dedi.

## Değişen ve oluşan dosyalar

- Değişen: `lib/core/router/` (`app_router`, `routes`), `lib/core/utils/` (`formatters`, `validators`), `lib/providers/periodic_refresh.dart`, `lib/widgets/` (`app_shell`, `app_text_field`, `permission_gate`), yedi test ve yardımcı dosyası
- Oluşan: `lib/` altında 21, `test/` altında 12 dosya. `screens/leagues/` klasörü ilk kez bu prompt'ta oluştu
- Doküman: 05 bölüm 5, 07 bölüm 5.8, `modules/league.md` bölüm 4
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. **Notifier nesnesi yeniden okumada korunuyor.** İşe başlamadan önce kullanıcıya "`invalidate` nesneyi baştan kurar" denmişti, yanlıştı. Riverpod 3.5'te nesne kalır, sadece `build` yeniden çalışır. Bitişten sonraki 10 saniyelik bekleme bu yüzden `build` içinde sıfırlanır; sıfırlanmasaydı yarıda kesilen bekleme bir daha başlamaz, kazanan görünmezdi. Testi var.
2. **`periodic_refresh.dart`'a ikinci bir kural eklendi** (`shouldPoll` dışında). Silinen ligin portföyü seçiliyken Portföy sekmesine dönünce ekran kişisel portföye geçiyor, ama eski portföy için de bir istek gidiyor ve 404 alıyordu. Artık ekrana dönüşteki okuma, veriyi hâlâ izleyen varsa yapılır. 07 bölüm 5.8 güncellendi.
3. `RankRow`'un `large` parametresi yazılmadı: sadece ana sayfada gerekir, P10'da eklenecek. 05 bölüm 5'e not düşüldü.
4. league.md'de olmayan üç davranış eklendi ve oraya yazıldı: "Lig yenileniyor", "Ligler güncellenemiyor" metinleri ve alçak ekranda (yatay telefon) butonların içerikle kayması. Sabit çubuk yatayda listeye bir satır yer bırakıyordu.
5. `DeveloperBadge` sardığı butonun genişliğini koruyor. Önceden geliştirici modunda tam genişlikteki buton daralıyordu.
6. Lig satırında durum ve "Ayrıldın" rozetleri alt alta durur, uzun lig adına yer kalsın diye.
7. `AppTextField`'a üç seçenek eklendi: `suffixText` ("Değiştirilemez"), `inputFormatters` (virgüllü sayı), `autocorrect` (davet kodunda kapalı). 05 bölüm 5'te yazılı.
8. Katılmada sadece kodla ilgili hatalar (404, 409, 422 ve alanın 400'ü) alanın altındadır. Diğerleri (5xx, cevap gelmedi) butonun üstündeki kutuda görünür.
9. Tabloda olmayan `test/support/test_users.dart` değişti: Admin ve Piyasa Yöneticisi örnekleri eklendi, dört rolde sekme testi bunları istiyor.
10. Hazır kontrast denetimi, petrol banttaki ince sekme yazısının yumuşatılmış kenarını yazı rengi sanıp düşüyordu (P05'te piyasa süzgecinde de olmuştu). Sekmelerin ve sıralama satırının kontrastı renklerden hesaplanır, sayfaların diğer yazıları hazır denetimde kalır.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **İç içe route:** Bir sayfanın route'u başka bir route'un altına yazılır: `/leagues` altında `:id`. Doğrudan `/leagues/12`'ye gidilse bile altta Ligler durur, geri tuşu ona döner ve alt menü görünür kalır.
- **`Future.wait`:** Birkaç isteği aynı anda başlatır, hepsi bitince sonuçları liste olarak verir. Biri hata alırsa bütünü hata sayılır; lig ve sıralama bu yüzden hep aynı ana aittir.
- **`showDatePicker`:** Flutter'ın hazır takvim penceresini açar ve seçilen günü `Future` olarak döndürür, kapatılırsa null verir. `showTimePicker` aynısını saat için yapar; ikisi de Türkçe metinleri uygulamanın dil ayarından alır.
- **`TextInputFormatter`:** Kullanıcı yazarken her tuştan sonra metni değiştirebilen süzgeç. Bakiye alanında harfi kabul etmez ve noktayı virgüle çevirir.
- **`Clipboard`:** Cihazın panosuna yazıp okuyan sınıf. "Kopyala" davet kodunu `Clipboard.setData` ile panoya koyar.

## Açık sorular ve sorunlar

- Yok. Yeni backend isteği çıkmadı.
