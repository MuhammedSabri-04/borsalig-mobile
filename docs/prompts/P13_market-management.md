# P13 – Piyasa ve varlık yönetimi

| Alan | Değer |
|---|---|
| ID | P13 |
| Modül | market (yönetim kısmı) |
| Bağımlılık | P05, P09B (`removeItem`), P10 (duyurular, ana sayfa kısayolu) |
| Girdi dokümanları | docs/modules/market.md ("Yönetim (P13)" kısımları), docs/05-ui-ux-guidelines.md bölüm 5, 7, 8, 14, docs/06-authentication-authorization.md bölüm 6 ve 7, docs/07-coding-standards.md bölüm 5.8 ve 5.9, docs/09-api-specification.md bölüm 5.4, 5.5, 5.12, 7 |
| Hedef | Yetkili kullanıcı varlıkları, fiyat olayını, simülatörü ve duyuruları telefondan yönetir |

## 1. Amaç ve kapsam

Ekranlar: 16 Piyasa yönetimi (üç sekme), Varlık ekle, Varlık düzenle, Duyuru yaz ve düzenle. Karşılanan gereksinimler: FR-MKT-10…13 · FR-SIM-08…11 · FR-ANN-02…05 · FR-MOB-08, 09, 13, 14 · NFR-MOB-01, 02, 06.

**Bu prompt'ta yoktur:** piyasa ve sektör ekleme, düzenleme, silme (web arayüzünde, M26; backend'deki altı uç mobilde bilerek çağrılmaz) · duyuru okuma (P10) · yönetim listesinde arama (02 istemez, süzgeç yeter).

**Öncekinden gelir (P05–P11):** `instrumentsProvider`, `PricedInstrument`, `InstrumentFilter`, `IInstrumentRepository`, `MarketFilter`, `marketsProvider`, `sectorsProvider`, `InstrumentRow` (`trailing`, `isPassive`), `InstrumentSummary`, `RowMenu`, `AppTabs`, `SelectMenu(framed:)`, `decimalInputFormatters`, `parseDecimal`, `Validators`, `PagedListView`, `removeItem`, `PermissionGate`, `ActionBar`, `ActionBarBody`, `AppTextField`, `SubmitButton`, `InfoBox`, `showConfirmDialog`, `messageProvider`, `menuItems`, `alert_form_screen.dart` (form kalıbı), `alerts_screen.dart` (silme kalıbı); P10'dan `Announcement`, `IAnnouncementRepository`, `announcementsProvider`, `latestAnnouncementsProvider`, `AnnouncementRow`, ana sayfanın duyuru bölümü; testte `pumpSession`, `FakeBackend`, `FakeInstrumentRepository`, `FakeMarketRepository`, `FakeAnnouncementRepository`.
**Sonrakine kalır:** `AppTextField`'ın çok satırlı hâli · P15 için 4 rolün yönetim menüsü.

Adlar 1 Oca'da koddan alındı; P10 ve P11 çalıştırılınca onlardan gelenler koddakiyle karşılaştırılır.

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/market.md`: "Yönetim (P13)" ve "16 …" başlıklı kısımlar. Metinler, kurallar, mesajlar oradan alınır.
2. `docs/05`: bölüm 5, 7, 8 (16'nın beş satırı), 14 (4. satır).
3. `docs/06`: bölüm 6 ve 7. `docs/07`: bölüm 5.8, 5.9, 7, 9.
4. `docs/09`: bölüm 5.4, 5.5, 5.12, 7.
5. `docs/prompts/raporlar/P10_rapor.md`: duyuru tarafının gerçek adları.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Yönetim listesi ekran 4 ile aynı aralıkta yenilenir. Yazma isteklerinin zaman aşımı 30 saniyedir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Sekmeler | `ManagementTab` enum'u: ad ve `anyOf` kümesi. Görünen sekmeler `Permissions.matches` ile. Geliştirici modunda izinsiz sekme de vardır, adı "(geliştirici)" ile biter. Sekizlik küme `ManagementTab.allCodes` + `MARKET_MANAGE`; menü öğesi ve route aynı sabiti kullanır |
| Sekme içeriği | Her sekme ayrı widget. Açılmayan sekme kurulmaz, isteği gitmez |
| Yönetim listesi | Aynı `instrumentsProvider`, süzgecinde `includeInactive: true`. `InstrumentFilter`'ın varsayılanı `false`; `withMarket`, `withSector`, `withQuery` değeri korur; `==` ve `hashCode` onu da içerir. Repository parametreyi sadece doğruyken gönderir |
| Yazma | `instrumentActionsProvider` → `InstrumentActions`: `create`, `update`, `delete`. `IInstrumentRepository`'ye üç metot |
| Listenin güncellenmesi | Formdan dönünce `PeriodicRefresh` kendisi okur. Silinen veya 404 alan satır `removeItem` ile kalkar. "Pasifleştir" önerisinden sonra liste hemen bir kez okunur, ağ hatasında da |
| Satır menüsü | `RowMenu`: kodu olan seçenekler. Geliştirici modunda izinsiz seçenek de vardır, metni "(geliştirici)" ile biter |
| Silinemeyen varlık | `delete` 422 verirse `showInstrumentInUseDialog(context, message, canDeactivate)` → `bool`. `canDeactivate`: varlık aktif ve `INSTRUMENT_UPDATE` var |
| Formların kaydı | Düzenleme route'ları `extra` alır (`Instrument`, `Announcement`). `redirect`: nesne yoksa `Routes.marketManagement` |
| Sembol alanı | `symbolInputFormatters`: küçük harfi `toUpperCase()` ile büyütür, `[A-Z0-9]` dışını ve 20'den sonrasını yazdırmaz. "i" harfi "I" olur, Türkçe "İ" yazılmaz |
| Başlangıç fiyatı | `decimalInputFormatters` ve `Validators.initialPrice`, hedef fiyattaki gibi |
| Simülatör ve olay | `ISimulatorRepository`: `getStatus`, `pause`, `resume`, `triggerEvent`. `simulatorProvider` (`autoDispose`), cevap provider'a yazılır, yeniden okunmaz |
| Yüzde | "Artış" / "Düşüş" `AppTabs`'ı ve işaretsiz ondalık alan. Gönderilen değer düşüşte eksidir. Onay cümlesi "%−5" veya "%+2,5" biçimindedir, `Formatters.percentChange` yazar |
| Hedef değişimi | Piyasa / Sektör değişince hedef seçimi sıfırlanır, yüzde kalır |
| Olay isteği | Onaydan sonra bir kez gider. Ağ hatasında `writeMessage` gösterilir, form dolu kalır, kendiliğinden yinelenmez |
| Çok satırlı alan | `AppTextField`'a `minLines`, `maxLines` eklenir. Çok satırlıyken klavye `multiline`, `textInputAction` `newline` |
| Hatalı alana kaydırma | Gönderince hata çıkarsa ekran kayar, çünkü buton altta sabittir ve hatalı alan görünmeyebilir. Varlık formlarında ilk hatalı alana, Piyasa olayı'nda hedefe veya yüzdeye, duyuru formunda formun başına kayar. Varlık ve duyuru formlarında backend'in alan hatasında da kayar |
| Sayaç | `2000 - metin.trim().length`, binlik ayraçla. `ValueListenableBuilder` ile sadece sayaç yeniden çizilir |
| Duyuru işlemleri | `announcementActionsProvider`: `create`, `update`, `delete`. Sonra `announcementsProvider` (`exists` ise `reload` veya `removeItem`) ve `latestAnnouncementsProvider` yenilenir |
| Ana sayfa | Duyuru bölümünün altında `PermissionGate(ANNOUNCEMENT_CREATE)` içinde "Yeni duyuru" |
| Route'lar | `/market-management` (sekiz koddan biri) · `/market-management/instruments/new` · `/market-management/instruments/edit` · `/announcements/new` · `/announcements/edit`. Çerçevenin dışında |
| Menü | Yönetim: "Piyasa yönetimi", `Icons.tune`. "Roller ve yetkiler"den sonra |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/instrument_request.dart`, `simulator_status.dart`, `market_event.dart`, `announcement_request.dart` | yeni | market.md bölüm 2 |
| `lib/models/instrument_filter.dart` | değişir | `includeInactive` |
| `lib/repositories/instrument_repository.dart`, `announcement_repository.dart` ve `impl/` | değişir | Üçer yazma metodu, liste parametresi |
| `lib/repositories/simulator_repository.dart` ve `impl/` | yeni | `ISimulatorRepository` |
| `lib/providers/instrument_providers.dart`, `announcement_providers.dart` | değişir | İşlem sınıfları |
| `lib/providers/simulator_providers.dart` | yeni | `simulatorProvider` |
| `lib/core/utils/validators.dart`, `lib/core/utils/symbol_input.dart` | değişir, yeni | Altı kural · sembol biçimleyici |
| `lib/core/utils/formatters.dart` | değişir | `percentChange`. Eski biçimler aynı kalır |
| `lib/core/router/routes.dart`, `app_router.dart`, `lib/screens/menu/menu_items.dart` | değişir | Beş route, bir öğe |
| `lib/widgets/app_text_field.dart` | değişir | `minLines`, `maxLines` |
| `lib/widgets/announcement_row.dart` | değişir | İsteğe bağlı `actions`: metnin altında, satırın alt çizgisinden önce. Verilmezse satır eskisi gibidir |
| `lib/screens/management/` | yeni | `management_tab`, `market_management_screen`, `instruments_tab`, `market_event_tab`, `announcements_tab`, `instrument_form_screen`, `announcement_form_screen`, `instrument_in_use_dialog` |
| `lib/screens/dashboard/` (duyuru bölümü) | değişir | "Yeni duyuru" |
| `test/support/` | değişir, yeni | `fake_instrument_repository`, `fake_announcement_repository`, `fake_backend` · `fake_simulator_repository.dart` |
| `test/screens/layout_test.dart` | değişir | Üç sekme, dört form (duyuru yaz ve düzenle ayrı) |
| `test/…` | yeni | Adım 1–6'daki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| Sadece `INSTRUMENT_CREATE` var | Tek sekme, şerit yok; satırda "⋮" yok; pasifler gelmez | Test, adım 3 |
| Sadece `MARKET_MANAGE` var | Açıklama metni, istek yok | Test, adım 3 |
| Açık sekmenin yetkisi kalkar | Kalan ilk sekme açılır, hiçbiri yoksa Dashboard | Test, adım 3 |
| Aynı satır iki kez silinmek istenir | Tek istek, satırın menüsü kapalı | Test, adım 3 |
| 422 ve varlık zaten pasif | Diyalogda öneri yok | Test, adım 3 |
| "Pasifleştir" önerisi kabul edilir | Liste hemen bir kez okunur, satırda "Pasif" görünür | Test, adım 3 |
| Silme sürerken periyodik yenileme gelir | Silinen satır geri gelmez | Test, adım 3 |
| Sembol "thyao", "İŞ", "A-1" | "THYAO", yazılmaz, "A1" | Test, adım 2 |
| Fiyat 0,0001 · 0,00001 · 9.999.999.999,9999 · 11 hane | Geçer · hata · geçer · hata | Test, adım 2 |
| Yüzde 50 · 50,01 · 0 · 2,345 | Geçer · hata · hata · hata | Test, adım 2 |
| Hedefte aktif varlık yok | "Hedefte aktif varlık yok, fiyat değişmedi" | Test, adım 5 |
| "Uygula" isteğine cevap gelmez | Ağ mesajı, ikinci istek yok | Test, adım 5 |
| Simülatör durumu okunamaz | Satırda "Tekrar dene", form çalışır | Test, adım 5 |
| Başlık 2, 3, 100, 101 karakter; sadece boşluk | Hata, geçer, geçer, hata; hata | Test, adım 2 |
| 2.000 karakter ve emojiler | Sayaç backend gibi sayar, 2.001'de gönderilmez | Test, adım 2 ve 6 |
| Düzenlenen duyuru başkası tarafından silinmiş | Formda 404 mesajı, liste yenilenir | Test, adım 6 |
| 360 dp, 1,3 kat yazı, 100 karakterlik ad, klavye açık | Taşma yok, buton görünür veya kayar | Test, adım 7 |
| Alçak ekranda yüzde boşken "Uygula"ya basılır | Ekran kayar, hata butonun arkasında kalmaz | Test, adım 5 |
| Alçak ekranda varlık formu aşağı kaymışken hata çıkar (form kuralı veya backend) | İlk hatalı alan ve mesajı görünür | Test, adım 4 |
| Alçak ekranda duyuru formu aşağı kaymışken başlıkta hata çıkar (form kuralı veya backend) | Başlık ve mesajı görünür | Test, adım 6 |

### 3.5 YAPMA listesi

1. Piyasa veya sektör ekleme, düzenleme, silme ekranı yazma (M26).
2. Yeni fiyatı, etkilenecek varlık sayısını veya alarm sonucunu mobilde hesaplama ya da önceden gösterme.
3. Piyasa olayını onaysız veya ikinci kez kendiliğinden gönderme.
4. Ekran 4'ün davranışını değiştirme: orada `includeInactive` gönderilmez.
5. `MarketFilter`, `AnnouncementRow` veya liste provider'ının kopyasını yazma.
6. Sayaçta veya alanda `maxLength` kullanma.
7. Satır sonlarını duyuru metninden silme.
8. 422 mesajını değiştirme. "Pasifleştir" bir butondur, mesajın metni değildir.
9. Sekme veya butonu rol adına göre gösterme (M6).

## 4. Adımlar

1. **[AJAN] Model ve repository**: modeller, süzgeç, yazma metotları, sahteler. Testler: `test/models/market_management_test.dart` (gövdeler, `InstrumentFilter` eşitliği), `test/repositories/market_repository_impl_test.dart`, `simulator_repository_impl_test.dart`, `announcement_repository_impl_test.dart` (FR-MKT-10…12, FR-SIM-08…10, FR-ANN-02…04: yol, metot, gövde; `includeInactive` sadece doğruyken).
   Kontrol: `flutter test test/models test/repositories` → hepsi geçer
2. **[AJAN] Form kuralları**: altı `Validators`, sembol biçimleyici, çok satırlı alan. Testler `validators_test.dart`, `symbol_input_test.dart`: FR-MKT-10, FR-SIM-08, FR-ANN-02, sınır değerler.
   Kontrol: `flutter test test/core` → hepsi geçer
3. **[AJAN] Sayfa ve Varlıklar sekmesi**: sekmeler, liste, silme, öneri diyaloğu, route, menü. Testler `test/screens/management/market_management_screen_test.dart`, `instruments_tab_test.dart`: FR-MKT-11…13, FR-SIM-11, FR-ANN-05, FR-MOB-09, 13, 14.
   Kontrol: `flutter test test/screens/management test/screens/menu test/screens/markets` → hepsi geçer
4. **[AJAN] Varlık formları**: Testler `instrument_form_screen_test.dart`: FR-MKT-10, 11, NFR-MOB-01 (hatalı alana kaydırma).
   Kontrol: `flutter test test/screens/management` → hepsi geçer
5. **[AJAN] Piyasa olayı sekmesi**: Testler `market_event_tab_test.dart`: FR-SIM-08…10.
   Kontrol: `flutter test test/screens/management` → hepsi geçer
6. **[AJAN] Duyurular sekmesi, form ve ana sayfa bağlantısı**: Testler `announcements_tab_test.dart`, `announcement_form_screen_test.dart`: FR-ANN-02…05, NFR-MOB-01 (hatalı alana kaydırma).
   Kontrol: `flutter test test/screens/management test/screens/dashboard` → hepsi geçer
7. **[AJAN] Ölçü ve doküman eşitliği**: üç sekme ve dört form `layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema. `docs/05` bölüm 5'te `AppTextField` satırı güncellenir. Görüntülere açık ve koyu temada bakılır.
   Kontrol: `flutter test test/screens/layout_test.dart` → hepsi geçer
8. **[İNSAN] Emülatör denemesi**, canlı backend'le, Piyasa Yöneticisi hesabıyla. Deneme kayıtları sonunda silinir.
   1. Menü'de ve ana sayfada "Piyasa yönetimi" var, üç sekme açılıyor. Yatırımcı ve İzleyici'de yok.
   2. Bir deneme varlığı ekle (ör. DENEME1). Aynı sembolle yeniden dene: mesaj alanın altında. Piyasalar'da yeni varlık görünür.
   3. Varlığı düzenle: adını değiştir, pasifleştir. Listede "Pasif", Piyasalar'da yok. Yeniden aktifleştir.
   4. Deneme varlığını sil. Sonra emri olan bir varlığı silmeyi dene: mesaj ve "Pasifleştir" görünür, "Vazgeç"e bas.
   5. Yatırımcı'da hedefi yakın bir alarm kur. Piyasa Yöneticisi'nden o sektöre +5 olay uygula: fiyat değişir, Yatırımcı'ya bildirim gelir.
   6. Simülatörü durdur: Piyasalar'da fiyatlar durur. Başlat: yeniden değişir.
   7. Ana sayfadaki "Yeni duyuru" ile satır sonu ve emoji içeren bir duyuru yaz: Yatırımcı'nın ana sayfasında görünür. Düzenle: "düzenlendi" yazar. Sil.
   8. İzleyici'de geliştirici modunu aç, "Piyasa olayı (geliştirici)" sekmesine geç: simülatör satırında durum yerine hata görünür. Olay formunu doldur, "Uygula"ya bas ve onayla: "Bu işlem için yetkiniz yok", fiyat değişmez.
9. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–7 | `flutter analyze` | `No issues found!` |
| K2 | 1–7 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–7 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 3–6 | Aşağıda | `22` (P10–P12 çalıştırıldıktan sonra) |
| K5 | 1 | Aşağıda | Boş: piyasa ve sektör yazma ucu çağrılmıyor |
| K6 | 6 | Aşağıda | Boş |
| K7 | 1–7 | P05'teki K5 ve K6 komutları | Boş |
| K8 | 1–7 | Aşağıda | Listedeki her numara için "var" |
| K9 | 1–7 | P03'teki K11 komutu | Boş |
| K10 | 8 | [İNSAN] adım 8 | Sekiz madde görüldü, deneme kayıtları silindi |

```bash
# K4
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K5
grep -rnE "/admin/(markets|sectors)" lib
# K6
grep -rnE "maxLength:" lib/screens/management lib/widgets/app_text_field.dart
# K8
for n in FR-MKT-1{0,1,2,3} FR-SIM-08 FR-SIM-09 FR-SIM-1{0,1} FR-ANN-0{2,3,4,5} FR-MOB-{09,13,14} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P13_rapor.md`. Ek olarak:

- Adım 8'in her maddesi için görülen sonuç. Hesap bilgisi yazılmaz. Silinen deneme kayıtları belirtilir.
- İlk kez geçen kavramlar ikişer cümleyle: kendi `TextInputFormatter`'ın, `ValueListenableBuilder`.
- `docs/10`'a FR-MKT-10…13, FR-SIM-08…11, FR-ANN-02…05 satırları. Web tarafı: borsalig-web `docs/prompts/06-piyasa-ve-simulator.md` (P-6.3 fiyat değişikliği · P-6.4 varlık · P-6.5 simülatör ve olay) ve `10-duyuru-yonetim-rapor.md` (P-10.1 duyuru · P-10.5, P-10.6 testler).
- `docs/PLAN.md` Faz 6'nın "Piyasa ve varlık" kutusu, README indeksi.

## Sürüm notları

- v1 (1 Oca 2027): ilk yazım. Backend'den iki davranış alındı: `includeInactive` sadece düzenleme veya silme yetkisi olana işler, piyasa olayında 0 etkilenen varlık hata değildir. Yüzdenin işareti tuvaldekinden farklı olarak ayrı seçilir.
- v2 (1 Oca 2027): kod yazılmadan önce koda ve backend'e bakılarak düzeltildi, kararları kullanıcı verdi. (1) Adım 8'in 8. maddesi uygulanamazdı: `GET /admin/simulator` da `MARKET_EVENT_TRIGGER` ister, İzleyici "Durdur"u göremez. Deneme "Uygula" ile yapılır. (2) "Pasifleştir" önerisinden sonra liste hemen okunur; v1'de yazmıyordu, satır 5 saniyeye kadar eski kalırdı. (3) Geliştirici modunda izinsiz sekmenin adı "(geliştirici)" ile biter; v1 nasıl işaretleneceğini söylemiyordu. (4) Dosya tablosuna `announcement_row.dart` ve `formatters.dart` eklendi, form sayısı market.md gibi dört oldu.
- v3 (1 Oca 2027): "Hatalı alana kaydırma" kararı ve uç durumu eklendi. Davranış kodda vardı, prompt'ta yazmıyordu; kabul kriterleri tekrar kontrol edilirken bulundu. Kullanıcı kalmasını ve yazılmasını istedi, `lib/` değişmedi. Varlık ve duyuru formunda testi olmadığı görüldü; kullanıcının isteğiyle adım 4 ve 6'ya birer test yazıldı.
