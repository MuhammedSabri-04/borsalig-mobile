# P07 – Ligler

| Alan | Değer |
|---|---|
| ID | P07 |
| Modül | league |
| Bağımlılık | P06 |
| Girdi dokümanları | docs/modules/league.md, docs/modules/portfolio.md bölüm 9, docs/05-ui-ux-guidelines.md bölüm 5, 7, 8, docs/06-authentication-authorization.md bölüm 6–8, docs/07-coding-standards.md, docs/09-api-specification.md bölüm 5.8 |
| Hedef | Yatırımcı lig kurar veya kodla katılır, sıralamayı canlı izler, biten ligde kazananı görür; yetkisi olmayan ligleri sadece görür |

## 1. Amaç ve kapsam

Ekranlar: 9 Ligler, Koduyla katıl, 10 Lig oluştur / düzenle, 11 Lig detayı. Alt menüye "Ligler" sekmesi. Karşılanan gereksinimler: FR-LGE-01…14, 16, 20…25 · FR-MOB-08, 09, 10, 13, 14 · INV-03, 04, 05, 06, 07 (ekran 10 ve 11) · NFR-MOB-01, 02, 06.

P06'dan kalanlar da buradadır: üye çıkarma (FR-LGE-09), sabit sıralama (FR-LGE-16), lig silme (FR-LGE-21), ayrılma (FR-LGE-23), lig ekranlarında durum etiketi (FR-LGE-25).

**Bu prompt'ta yoktur:** "Lig bitti" bildirimi (P09) · ana sayfadaki lig sırası (P10) · geliştirici modunun anahtarı (P10) · tablet düzeni (M40).

**Öncekinden gelir (P04–P06):** `LeagueStatus`, `portfoliosProvider`, `portfolioProvider(id)`, `selectedPortfolioIdProvider`, `ordersProvider`, `orderActionsProvider` (kalıp), `marketsProvider`, `PeriodicRefresh`, `PagedNotifier`, `PagedState`, `PagedListView`, `RefreshBar`, `StaleBar`, `ActionBar`, `ButtonPair`, `ActionBarBody`, `AppTabs`, `AppTopBar`, `StatusBadge`, `ProfitLossText`, `SplitRow`, `InfoRow`, `InfoBox`, `AppTextField`, `SubmitButton`, `FieldErrorText` (`quantity_field.dart`), `PermissionGate`, `showConfirmDialog`, `Formatters`, `Validators`, `AppColors.medalColor`, `messageProvider`, `currentUserProvider`, `permissionsProvider`, `developerModeProvider`; testte `pumpSession`, `FakeBackend`, `FakeAuthRepository`, `test_users.dart`, `test_portfolio_data.dart`.
**Sonrakine kalır:** `Routes.leagues` (P09) · `RankRow`, `leagueDetailProvider`, `leaguesProvider` (P10) · `Formatters.date` (P09) · `parseDecimal`, `decimalInputFormatters` (P08) · `FakeLeagueRepository`.

P06 raporundaki adlar bu listeyle 31 Ara'da karşılaştırıldı. Kod yazılırken farklı bir ad görülürse koddaki geçerlidir (README 3.3, kural 10).

Bu prompt hedef durumu tarif eder. Hedefin bir parçası zaten varsa yeniden yazma; kabul kriterini çalıştır, uymuyorsa yalnızca farkı düzelt.

## 2. Girdi dokümanları

1. `docs/modules/league.md`: tamamı. Metinler, kurallar, neyin yenileneceği ve hata yerleri oradan alınır.
2. `docs/modules/portfolio.md`: bölüm 9 ("Portföyüm" bağlantısı).
3. `docs/05`: bölüm 5 (`RankRow`, `LeagueMembersSection`), 7 ve 8 (ekran 9–11).
4. `docs/06`: bölüm 6–8.
5. `docs/07`: bölüm 5.5–5.9, 7, 9. Bölüm 5.7'deki form örneği bu prompt'un `JoinLeagueScreen`'idir.
6. `docs/09`: bölüm 5.8.
7. `docs/prompts/raporlar/P06_rapor.md`: sapmalar.

## 3. Kısıtlar

### 3.1 Sabit sürümler ve ayarlar

Yeni paket yoktur, `pubspec.yaml` ve `android/` değişmez. Aralıklar: süren lig `refreshSecondsProvider`; bitişten sonraki son okuma 10 sn. Lig listeleri periyodik değildir.

### 3.2 Kararlar

| Konu | Karar |
|---|---|
| Lig ve sıralama | Tek provider: `leagueDetailProvider(id)`, durumu `LeagueDetail`. `fetch()` iki isteği birlikte atar (`Future.wait`), biri hata alırsa ikisi de alınmamış sayılır |
| Koşullu yenileme | `PeriodicRefresh`'e `bool get shouldPoll => true` eklenir, zamanlayıcı her turda önce ona bakar. `refresh()` bakmaz: aşağı çekme, ekrana dönüş ve öne gelme her durumda okur. Mevcut provider'ların davranışı değişmez |
| Biten lig | `FINISHED` ilk görüldüğünde 10 saniyelik `Timer` kurulur. Dolana kadar `shouldPoll` false, dolunca true olur; o zamandan sonra **başlayan** ilk başarılı okumayla yine false olur ve kalır. Böylece hata alan okuma sonraki turda yeniden denenir. `Timer`, `ref.onDispose`'da iptal edilir |
| `resultsReady` | İlk okumada lig zaten bitmişse true. Ekran açıkken bittiyse yukarıdaki son okumaya kadar false |
| Yazma işlemleri | `leagueActionsProvider` → `LeagueActions`: `create`, `update`, `join` (lig id'si döner), `delete`, `leave`, `removeMember`. Neyi yenilediği league.md bölüm 5'teki tablodur. Silme ve başlamadan ayrılma başarılıysa detay **yenilenmez**, artık olmayan lig 404 verirdi |
| Yollar | Sekme dalı: `/leagues` ve onun altında `:id` (alt menü görünür). Kökte, çerçeveden **önce**: `/leagues/join`, `/leagues/new`, `/leagues/:id/edit`. Sonra yazılırsa `join` ve `new` id sanılır |
| Sayfa geçişleri | 9 → 11 `go`. Formlar `push`. Kurma ve katılmadan sonra `go(Routes.league(id))`: geri tuşu Ligler'e döner. Düzenlemeden sonra `pop`. Silme ve başlamadan ayrılmadan sonra `go(Routes.leagues)` |
| Yetki | `/leagues`, `:id` `LEAGUE_READ`; `join` `LEAGUE_JOIN`; `new`, `edit` `LEAGUE_CREATE`. Beşine de `RouteMeta.anyOf` yazılır |
| 9'un alt çubuğu | Görünen butonlar `AppShell`'deki gibi `Permissions.matches` ve `developerModeProvider` ile sayılır: iki, bir (tam genişlik) veya hiç (çubuk yok). Buton yine `PermissionGate` içindedir |
| Ekran durumu yorumlamaz | `canManage`, `canLeave`, `hasLeft`, `isPending`… modeldedir. Rozetin rengi `LeagueStatusBadge`'dedir |
| Form | Tek ekran: `LeagueFormScreen(leagueId: null)` kurar, dolu ise düzenler. Alanlar ilk veriyle **bir kez** doldurulur, sonraki okumalar yazılanı değiştirmez |
| Tarih ve saat | `showDatePicker` (`firstDate` 2000, `lastDate` 2100, `initialDate` seçili gün veya null), ardından `showTimePicker` (seçili saat veya 10:00). Biri iptal edilirse alan değişmez. Bugünden öncesi kapatılmaz (M27) |
| Ondalık alan | `decimalInputFormatters`: rakam ve tek ayırıcı; `.` yazılınca `,` olur, çünkü bazı klavyelerde virgül yoktur. `parseDecimal('100000,50')` → `100000.5`, okunamazsa null. Binlik nokta yazılamaz |
| Üye çıkarma | Onay, istek ve mesaj `confirmRemoveMember(...)` içindedir, 10 ve 11 onu çağırır |
| "Portföyüm" | `portfoliosProvider` listesinde `leagueId`'si bu lig olan portföy. `selectedPortfolioIdProvider.notifier.select(id)`, sonra `go(Routes.portfolio)`. `PORTFOLIO_READ` yoksa provider'a dokunulmaz |

### 3.3 Dosyalar

| Yol | Yeni / değişir | İçerik |
|---|---|---|
| `lib/models/league_summary.dart`, `league.dart`, `league_rank.dart`, `league_detail.dart`, `league_request.dart` | yeni | league.md bölüm 2. `LeagueMarket` ve `LeagueMember` `league.dart` içinde |
| `lib/repositories/league_repository.dart` ve `impl/` | yeni | `ILeagueRepository`: `getLeagues`, `getLeague`, `getRanking`, `createLeague`, `updateLeague`, `deleteLeague`, `joinLeague`, `leaveLeague`, `removeMember` |
| `lib/providers/league_providers.dart` | yeni | `leagueRepositoryProvider`, `LeagueScope`, `leaguesProvider(scope)`, `leagueDetailProvider(id)`, `leagueActionsProvider` |
| `lib/providers/periodic_refresh.dart` | değişir | `shouldPoll` |
| `lib/core/utils/formatters.dart`, `validators.dart` | değişir | `Formatters.date` ("04.01.2027") · `leagueName`, `startingBalance`, `inviteCode` |
| `lib/core/utils/decimal_input.dart` | yeni | `decimalInputFormatters`, `parseDecimal` |
| `lib/core/router/routes.dart`, `app_router.dart` | değişir | Beş yol, dördüncü dal |
| `lib/widgets/app_shell.dart` | değişir | "Ligler" sekmesi, Portföy ile Menü arasında (`Icons.emoji_events_outlined`) |
| `lib/widgets/rank_row.dart`, `league_members_section.dart`, `league_status_badge.dart` | yeni | 05 bölüm 5 · davet kodu, üyeler, "Çıkar" · durum rozeti |
| `lib/screens/leagues/` | yeni | `leagues_screen`, `league_row`, `join_league_screen`, `league_form_screen`, `date_time_field`, `league_detail_screen`, `league_ranking_tab`, `league_info_tab`, `league_dialogs` |
| `test/support/fake_league_repository.dart`, `test_league_data.dart` | yeni | İstekleri kaydeder; `error`, `gate` |
| `test/support/fake_backend.dart` | değişir | `leagues` alanı |
| `test/widgets/app_shell_test.dart`, `test/core/router/app_router_test.dart`, `test/screens/layout_test.dart` | değişir | Beş sekme, beş yol, dört sayfa |
| `test/…` | yeni | Adım 1–8'deki testler |

### 3.4 Uç durumlar

| Durum | Beklenen davranış | Nasıl denenir |
|---|---|---|
| "Lig oluştur"a veya "Lige katıl"a iki kez basılır | Tek istek | Test, adım 5 |
| Kurma veya katılmaya cevap gelmez | Yinelenmez, belirsizlik mesajı, form dolu | Test, adım 5 |
| Kod boşlukla veya küçük harfle yapıştırılır | Boşluk atılır, harfler olduğu gibi gider | Test, adım 5 |
| Yazarken üye çıkarılır | Kod ve üyeler yenilenir, yazılan ad kalır | Test, adım 5 · [İNSAN] 9.3 |
| Başlangıç geçmişte seçilir | İstek gider, 400 mesajı "Başlangıç"ın altında | Test, adım 5 |
| Form açıkken lig başlar | 422 mesajı butonun üstünde, detay yenilenir | Test, adım 5 |
| Ekran açıkken lig başlar | "Düzenle" ve "Ligi sil" sonraki okumada kalkar | Test, adım 6 |
| Ekran açıkken lig biter | "Sonuçlar hesaplanıyor", son okumadan sonra kazanan, sonra istek yok | Test, adım 2 ve 6 · [İNSAN] 9.7 |
| Son okuma hata alır | Sonraki turda yeniden denenir | Test, adım 2 |
| Bitişten sonra ekran gizlenir | Gizliyken istek yok, dönünce son okuma yapılır | Test, adım 2 |
| Kullanıcı kurucu tarafından çıkarıldı | Kod ve "Ligden ayrıl" kalkar, lig okunmaya devam eder | Test, adım 6 |
| Lig silindi (404) | "Lig bulunamadı", Ligler açılır | Test, adım 6 |
| Seçili portföy silinen ligindi | Portföy ekranı kişisel portföye döner | Test, adım 8 |
| 11'de geri tuşu | Önce Ligler, sonra Ana sayfa | Test, adım 3 · [İNSAN] 9.9 |
| Ekran açıkken `LEAGUE_CREATE` kalkar | "Düzenle", "Çıkar" kaybolur; formdaysa Ana sayfa | Test, adım 6 |
| Bilinmeyen lig durumu veya rolü | Kod gri rozetle, hiçbir yönetim butonu yok | Test, adım 1 |
| 360 dp, 1,3 kat yazı, 50 karakterlik ad, `99.999.999,99 ₺` | Taşma yok, tutar tam | Test, adım 8 |

### 3.5 YAPMA listesi

1. Sıralamayı dizme; sırayı, toplamı, kâr/zararı veya kalan süreyi hesaplama.
2. Lig durumunu cihaz saatinden çıkarma. `DateTime.now()` yazma.
3. UTC `DateTime` gönderme.
4. Ekranda `leftAt`, `myRole` veya durum koduna bakma, modelin getter'ını kullan.
5. Davet kodu alanına uzunluk sınırı koyma, kodu büyük harfe çevirme.
6. Üye çıkarınca satırı elle silme. Detay yeniden okunur, yoksa ekranda eski kod kalır.
7. Kurma ve katılma isteğini kendiliğinden yeniden gönderme.
8. Lig listesine periyodik yenileme ekleme.
9. Sıralama satırından portföye bağlantı verme (INV-07).
10. 401 ve 403 mesajını ekranda yeniden gösterme (`handledBySession`).

## 4. Adımlar

1. **[AJAN] Modeller, yardımcılar, repository**: beş model, `Formatters.date`, üç doğrulama, `decimal_input.dart`, `ILeagueRepository` ve impl, sahte repository ve örnek veri. Testler: `test/models/league_test.dart` (FR-LGE-08, 21, 22, 24 için rol × durum × `leftAt` tablosu; FR-LGE-25 etiket; NFR-API-03 bilinmeyen durum ve rol), `test/core/utils/` (FR-LGE-02 sınırları, NFR-API-07 virgül ve nokta), `test/repositories/league_repository_impl_test.dart` (FR-LGE-02 gövdede `Z` yok; FR-LGE-07 `startingBalance` yok; FR-LGE-03, 09, 10, 22 yol ve metot).
   Kontrol: `flutter test test/models test/core/utils test/repositories` → hepsi geçer
2. **[AJAN] Provider'lar**: `shouldPoll`, lig provider'ları, `LeagueActions`. Testler `test/providers/league_providers_test.dart`: FR-LGE-13 (süren ligde her turda iki istek), FR-LGE-14 (başlamamışta istek yok), FR-LGE-16 (son okuma, hata, gizlenme, durma), FR-LGE-03, 09, 21, 22, 23 (yenilenen provider'lar; silmeden sonra detay istenmez), FR-MOB-10 (var olan provider'lar etkilenmez).
   Kontrol: `flutter test test/providers` → hepsi geçer
3. **[AJAN] Route'lar ve sekme**: beş yol, dördüncü dal, "Ligler". `app_shell_test.dart`'taki dört sekmeye göre yazılmış ölçüler beşe göre düzeltilir. Testler: FR-MOB-08 (beş yolun yetkisi, `/leagues/new` ve `/leagues/join` id sanılmaz), FR-MOB-09 (dört rolde sekme, İzleyicide Ana sayfa, Piyasalar, Ligler, Menü), geri tuşu sırası.
   Kontrol: `flutter test test/core/router test/widgets/app_shell_test.dart` → hepsi geçer
4. **[AJAN] Ligler (9)**: sekmeler, satır, alt çubuk. Testler `test/screens/leagues/leagues_screen_test.dart`: FR-LGE-10, FR-LGE-20, FR-LGE-25, FR-MOB-13, FR-MOB-14, NFR-MOB-02.
   Kontrol: `flutter test test/screens/leagues` → hepsi geçer
5. **[AJAN] Katılma ve form (10)**: iki ekran, `DateTimeField`, `LeagueMembersSection`, `league_dialogs`. Testler `join_league_screen_test.dart` (FR-LGE-03…06) ve `league_form_screen_test.dart` (FR-LGE-01, 02, 07, 08, 09, INV-04).
   Kontrol: `flutter test test/screens/leagues` → hepsi geçer
6. **[AJAN] Lig detayı (11)**: `RankRow`, iki sekme, alt çubuk, ayrılma, silme, "Portföyüm". Testler `league_detail_screen_test.dart`: league.md bölüm 10'daki FR-LGE-08, 09, 11…14, 16, 21…25 ve INV-03, 05, 06 satırları; `test/widgets/rank_row_test.dart`: FR-LGE-12 (madalya, kendi satırı, ekran okuyucu cümlesi).
   Kontrol: `flutter test test/screens/leagues test/widgets` → hepsi geçer
7. **[AJAN] Doküman eşitliği**: `docs/05` bölüm 5'e `LeagueStatusBadge`; `docs/07` bölüm 5.8'e `shouldPoll` eklenir.
   Kontrol: `grep -c "shouldPoll" docs/07-coding-standards.md` → en az 1
8. **[AJAN] Uçtan uca ve ölçü**: `test/league_flow_test.dart`: kodla katıl → detay → "Portföyüm" → lig portföyü seçili; ligi sil → portföy ekranı kişisel portföyde. Dört sayfa `test/screens/layout_test.dart`'a eklenir: üç ölçü, 1,3 kat yazı, iki tema, klavye açık iki form. Görüntülerine açık ve koyu temada, dikey ve yatayda bakılır.
   Kontrol: `flutter test test/league_flow_test.dart test/screens/layout_test.dart` → hepsi geçer
9. **[İNSAN] Emülatör denemesi**, canlı backend'le, iki Yatırımcı hesabıyla (A ve B). B web arayüzünden de kullanılabilir. Zamanlar İstanbul saatidir.
   1. A: lig kur, başlangıç yaklaşık 15, bitiş 30 dakika sonrası, piyasa CRYPTO. "Lig oluşturuldu", davet kodu üstte. "Kopyala" çalışır.
   2. B: kodu küçük harfle yaz, katıl. İkisi de sıralamada, bakiyeler eşit. B'nin portföy listesinde lig portföyü var.
   3. A: "Düzenle", adı değiştir ama kaydetme, B'yi çıkar. Yazdığın ad durur, kod değişir. "Kaydet".
   4. B: eski kodla katılamaz ("Bu davet koduyla bir lig bulunamadı"), yenisiyle katılır.
   5. Lig başlayınca A'da "Düzenle" ve "Ligi sil" kalkar. B "Portföyüm"den lig portföyüyle CRYPTO'dan alım yapar, sıralama birkaç saniyede bir değişir.
   6. B: süren ligden ayrıl. "Ayrıldın" yazar, A'nın sıralamasından çıkar; lig portföyü okunur, emir verilemez.
   7. Bitişi 11 açıkken bekle: "Sonuçlar hesaplanıyor", sonra kazanan kartı. Değerler artık değişmez.
   8. A: başka bir lig kur ve sil. Listeden ve portföylerden kalkar.
   9. 11'de geri tuşu Ligler'e, oradan Ana sayfa'ya gider.
   10. İzleyici ile gir: sadece bütün ligler, "Lig oluştur" ve "Koduyla katıl" yok, detay açılır.
10. **[AJAN] Doğrulama**: Bölüm 5'teki komutlar çalıştırılır, gerçek çıktı rapora yazılır.

## 5. Kabul kriterleri

Komutu uzun olan kriterlerin komutu tablonun altındadır. Bash aracında, proje kökünden çalıştırılır.

| K | Bağlı adım | Komut | Beklenen |
|---|---|---|---|
| K1 | 1–8 | `flutter analyze` | `No issues found!` |
| K2 | 1–8 | `flutter test` | Başarısız 0; toplam ve yeni test sayısı raporda |
| K3 | 1–8 | `docs/prompts/README.md` 3.5'teki ortak denetim | 1, 3–7 boş. 2: sadece `lib/models/role_name.dart` |
| K4 | 4–6 | Aşağıda | Boş: mobil sıralamaz ve hesaplamaz (INV-05, B11) |
| K5 | 4–6 | Aşağıda | Boş: ligi sadece model yorumlar |
| K6 | 3 | Aşağıda | `9` |
| K7 | 1, 5 | Aşağıda | Tek dosya: `lib/models/league_request.dart` |
| K8 | 1–8 | P05'teki K5 ve K6 komutları | Boş |
| K9 | 1–8 | Aşağıda | Listedeki her numara için "var" |
| K10 | 1–8 | P03'teki K11 komutu | Boş |
| K11 | 9 | [İNSAN] adım 9 | On madde görüldü |

```bash
# K4
grep -nE "\.sort\(|sortedBy|\.reversed|(totalValue|profitLoss|startingBalance|rank) [-+*/] " $(find lib -path "*league*" -name "*.dart") lib/widgets/rank_row.dart
# K5
grep -rnE "leagueStatus|leftAt|myRole|LeagueStatus\." lib/screens lib/widgets
# K6
grep -c "RouteMeta.anyOf:" lib/core/router/app_router.dart
# K7
grep -rl "toIso8601String" lib
# K9
for n in FR-LGE-0{1,2,3,4,5,6,7,8,9} FR-LGE-1{0,1,2,3,4,6} FR-LGE-2{0,1,2,3,4,5} INV-0{3,4,5,6} FR-MOB-{08,09,10,13,14} NFR-MOB-0{1,2}; do
  grep -rqE "'$n " test && echo "$n var" || echo "$n YOK"
done
```

INV-07'nin mobil testi yoktur: sıralamada portföy id'si gelmez, kontrol backend'dedir.

Çalıştırılamayan komut için "çalıştırılmadı" yaz.

## 6. Bitiş raporu

`docs/prompts/README.md` bölüm 4 şablonuyla `docs/prompts/raporlar/P07_rapor.md`. Ek olarak:

- Adım 9'un her maddesi için görülen sonuç. Hesap bilgisi ve davet kodu yazılmaz.
- İlk kez geçen kavramlar ikişer cümleyle: iç içe route (sekme dalında alt sayfa), `Future.wait`, `showDatePicker`, `TextInputFormatter`, `Clipboard`.
- `docs/10`'a LGE satırları ve FR-MOB-10, 14, INV-03, 04, 05, 06'nın P07 kısmı. "⏳ … P07" yazan hücreler dolar. Web tarafının prompt'u: borsalig-web `docs/prompts/08-ligler.md` (P-8.2 kurma, detay, düzenleme, silme · P-8.3 katılma, çıkarma, ayrılma · P-8.4 sıralama · P-8.5 bitiş).
- `docs/PLAN.md` Faz 5'in lig kutuları ve "Şu an" satırı, README indeksi.

## Sürüm notları

- v1 (31 Ara 2026): ilk yazım. Adlar P06'dan sonraki koddan, kurallar ve mesajlar backend kaynağından alındı. "Portföyüm" bağlantısı portfolio.md bölüm 9'da söz verilmişti, buraya alındı. Bitişten sonraki son okuma zamanlayıcının turuna bağlandı: tek atımlık bir istek hata alırsa kazanan hiç görünmezdi.
