---
tags: [borsalig, mobil, pdd, ui, ux, tasarim]
---

# 05 – Arayüz kuralları

Ekranların nasıl görüneceğinin kesin tanımı: renk, yazı, ölçü, ortak widget'lar, ekran durumları, gezinme ve tablet düzeni. Modül dokümanlarının "Ekranlar" bölümü ve kod prompt'ları buradan okur.

**Kaynaklar:** [Tasarım tuvali](https://claude.ai/artifact/ReQpQggME1qpWu5WB4ydyu) "A Puan Durumu" sayfası, 48 ekran (M29, okunan sürüm `1798639154-e077`). Diğer iki yön (B, C) seçilmedi, kullanılmaz. Web ile ortak tasarım dili: `borsalig-web: docs/prompts/11-react-arayuzu.md` (web K11). Tuvalde olmayan her değer **(öneri)** diye işaretlidir.

**Diğer dosyalarla sınır:** Ekranda ne olduğu ve nasıl davrandığı [02](02-functional-requirements.md)'dedir. Hangi öğenin hangi yetki koduyla göründüğü [06](06-authentication-authorization.md) bölüm 6 ve 7'dedir. Çağrılan endpoint'ler [09](09-api-specification.md) bölüm 4'tedir.

## 1. Tasarım ilkeleri

1. **Puan durumu:** Uygulama bir lig tablosu gibi okunur. Büyük sıra numarası, isim, sağda tutar.
2. **Kehribarın tek anlamı "sen buradasın":** sıralamada kendi satırın, petrol zeminde seçili sekme. Bir de bildirim rozeti ve yükleme göstergesinin orta çubuğu. Buton, uyarı veya süs için kullanılmaz.
3. **Yeşil ve kırmızı** sadece kâr/zarar, fiyat yönü, durum ve geri alınamayan işlem (silme, iptal) içindir.
4. **Gölge ve kart ızgarası yok.** Bölümler 1 dp çizgiyle veya 12 dp soluk bantla ayrılır. `Card` ve `elevation` kullanılmaz.
5. **Liste satırı temel öğedir:** solda kimlik, ortada açıklama, sağda sayı. Sayılar sağa yaslıdır.
6. **Tek birincil eylem:** bir ekranda en fazla bir dolu buton olur, ekranın altında durur.

## 2. Renkler

Renkler `lib/core/theme/` altındadır. Ekran ve widget kodunda `Color(0x…)` veya `Colors.…` yazılmaz (README 3.5 denetimi).

### Açık tema

**`ColorScheme`'e girenler:**

| Değer | Nerede | Dart |
|---|---|---|
| `#0B4A58` | Üst bant, dolu buton, bağlantı, seçili menü öğesi | `colorScheme.primary` |
| `#FFFFFF` | Petrol zemin üstünde metin ve ikon | `colorScheme.onPrimary` |
| `#FFFFFF` | Sayfa zemini | `colorScheme.surface` |
| `#0C2127` | Ana metin | `colorScheme.onSurface` |
| `#4E656C` | İkincil metin, pasif menü öğesi | `colorScheme.onSurfaceVariant` |
| `#7F969C` | Form alanı kenarı | `colorScheme.outline` |
| `#CFDBDE` | Satır çizgisi | `colorScheme.outlineVariant` |
| `#A8231C` | Hata metni, silme ve iptal butonu | `colorScheme.error` |

**`AppColors` (`ThemeExtension`) içindekiler:**

| Değer | Nerede | Dart |
|---|---|---|
| `#0B4A58` | Üst bandın zemini (koyu temada `primary`'den ayrılır) | `band` |
| `#C9DEE2` | Bant üstünde ikincil metin | `onBandSoft` |
| `#FFC36B` | Kendi satırın, bantta seçili sekme çizgisi, bildirim rozeti | `accent` |
| `#0C2127` | Kehribar üstünde metin | `onAccent` |
| `#075431` | Kehribar üstünde kâr | `profitOnAccent` |
| `#D9820F` | Beyaz zeminde yükleme göstergesinin orta çubuğu | `accentOnSurface` |
| `#E9F0F1` | Soluk zemin: bölüm bandı, seçili süzgeç, bilgi kutusu | `surfaceSoft` |
| `#D5E1E3` | İskelet satır kutuları | `skeleton` |
| `#A9BCC1` | Yönetim kısayollarının ve seçeneklerin kenarı | `choiceLine` |
| `#0A6B3D` | Kâr, "Açık", yukarı yön | `profit` |
| `#A8231C` | Zarar, aşağı yön | `loss` |
| `#DDF1E5` / `#0A6B3D` | Yeşil rozet (zemin / yazı): Gerçekleşti, Devam ediyor, Aktif | `badgeGreen` / `onBadgeGreen` |
| `#FFEBCB` / `#7A4A00` | Sarı rozet: Bekliyor, Başlamadı | `badgeYellow` / `onBadgeYellow` |
| `#FBE3E1` / `#A8231C` | Kırmızı rozet: Reddedildi | `badgeRed` / `onBadgeRed` |
| `#E9F0F1` / `#4E656C` | Gri rozet: İptal edildi, Bitti, Pasif, Ayrıldın | `badgeGray` / `onBadgeGray` |
| `#2E6C7A` · `#3A7A88` · `#245E6B` · `#33717F` | Giriş ekranındaki 1., 2., 4. ve 5. çubuk (3. çubuk `accent`) | `rankBars` (liste) |
| `#0B4A58` · `#E08A1E` · `#8FB6BE` | Hacim grafiğinde BIST · CRYPTO · FX | `marketColor(code)` |
| `#8A5A1F` | Hacim grafiğinde NASDAQ. Tuvalde yok, web'in değeri | `marketColor(code)` |
| `#E3B341` · `#C3CCD0` · `#D19A66` | Sıralamada 1., 2. ve 3. madalya (M38; renkler öneri, tuvalde yok). Kenarı ve içindeki numara `#0C2127`, iki temada aynı | `medalColor(rank)` |

`#07343F` web'de üstüne gelince kullanılır. Mobilde fare yoktur, sadece koyu temanın bandı olur.

### Koyu tema (öneri)

Tuvalde koyu ekran yoktur. Aşağıdaki değerlerin **tamamı (öneri)**'dir, aynı ad ve anlamla açık temadan türetildi. Kehribar değişmez.

| Ad | Değer | Ad | Değer |
|---|---|---|---|
| `surface` | `#0C1B20` | `accentOnSurface` | `#FFC36B` |
| `surfaceSoft` | `#152A31` | `skeleton` | `#213B43` |
| `onSurface` | `#E6EEF0` | `choiceLine` | `#3B555E` |
| `onSurfaceVariant` | `#A3B7BD` | `profit` | `#6FCF97` |
| `primary` | `#8CC4D1` | `loss`, `error` | `#FF9A91` |
| `onPrimary` | `#07343F` | `badgeGreen` / `onBadgeGreen` | `#123A27` / `#8FE0B2` |
| `band` | `#07343F` | `badgeYellow` / `onBadgeYellow` | `#43300F` / `#FFD08A` |
| `onBandSoft` | `#C9DEE2` | `badgeRed` / `onBadgeRed` | `#4A1F1C` / `#FFB4AD` |
| `outline` | `#6F878E` | `badgeGray` / `onBadgeGray` | `#1D343B` / `#A3B7BD` |
| `outlineVariant` | `#2A424A` | `marketColor` BIST · NASDAQ · CRYPTO · FX | `#4C93A5` · `#B9834A` · `#E08A1E` · `#C9DEE2` |

Koyu temada bandın rengi `primary` değil `band`'dır. Üst bant her iki temada petrol, üstündeki metin beyaz kalır. Giriş ekranındaki çubuklar ve kehribar satır (`accent`, `onAccent`, `profitOnAccent`) iki temada aynıdır.

### Kontrast

WCAG formülüyle hesaplandı. Metin için sınır 4,5, form kenarı ve grafik için 3.

| Çift | Açık | Koyu |
|---|---|---|
| Ana metin / zemin | 16,63 | 14,96 |
| Ana metin / soluk zemin | 14,42 | 12,68 |
| İkincil metin / zemin | 6,17 | 8,44 |
| İkincil metin / soluk zemin | 5,35 | 7,15 |
| Buton metni / `primary` | 9,84 | 6,95 |
| `primary` (bağlantı) / zemin | 9,84 | 9,16 |
| Bant metni / `band` | 9,84 | 13,36 |
| Bantta ikincil metin / `band` | 7,04 | 9,56 |
| `onAccent` / `accent` | 10,51 | 10,51 |
| `profitOnAccent` / `accent` | 5,72 | 5,72 |
| `#A8231C` (zarar) / `accent` | 4,54 | 4,54 |
| Kâr / zemin · soluk zemin | 6,60 · 5,72 | 9,26 · 7,85 |
| Zarar / zemin · soluk zemin | 7,19 · 6,23 | 8,62 · 7,31 |
| Rozet yeşil · sarı · kırmızı · gri | 5,59 · 6,41 · 5,88 · 5,35 | 8,12 · 8,78 · 8,23 · 6,27 |
| Form kenarı / zemin | 3,11 | 4,64 |
| Madalya numarası / altın · gümüş · bronz | 8,55 · 10,19 · 6,75 | aynı |
| En açık giriş çubuğu (`#3A7A88`) / beyaz | 4,86 | 4,86 |

- Kendi satırında zarar, iki temada da `#A8231C` ile yazılır (`lossOnAccent`, öneri). Koyu temanın açık kırmızısı kehribarda okunmaz.
- Madalya beyaz zeminde ve kehribar satırda dolgusuyla değil, `#0C2127` kenarıyla ayrılır (16,63 ve 10,51). Sıra bilgisi zaten içindeki numaradadır.
- Sınırın altında kalanlar metin değildir ve tek bilgi taşımaz: göstergenin orta çubuğu `#D9820F` (2,94; yanında metin var), grafikte CRYPTO `#E08A1E` (2,68) ve FX `#8FB6BE` (2,19; her dilimin adı ve tutarı yanında yazar).

### Uygulama simgesi (M43)

Yükleme göstergesinin (`RankBarsIndicator`) durağan hâlidir: petrol zeminde, sola hizalı, aşağı doğru kısalan üç çubuk. Yazı ve harf yoktur. Tuvalde simge yoktu, 1 Oca'da kararlaştırıldı.

| Parça | Renk | Genişlik oranı |
|---|---|---|
| Zemin | `#0B4A58` (`band`) | — |
| 1. çubuk | `#FFFFFF` (`onBand`) | 1 |
| 2. çubuk | `#FFC36B` (`accent`) | 0,72 |
| 3. çubuk | `#FFFFFF` (`onBand`) | 0,44 |

- Açık ve koyu temada aynıdır.
- Android 8 ve üstünde uyarlanabilir simgedir: telefon kenarları yuvarlak da kare de kesse çubuklar tam görünür. Android 7'de köşeleri yuvarlatılmış resim kullanılır.
- Ölçüleri ve dosyaları [P16](prompts/P16_release.md) bölüm 3.2 ve 3.4'tedir.

## 3. Yazı

| Aile | Nerede | Kalınlık |
|---|---|---|
| Sofia Sans | Gövde, buton, etiket, form | 400, 600, 700 |
| Sofia Sans Extra Condensed | Ekran başlığı, varlık sembolü, sıra numarası, büyük tutar | 700, 800 |

- Dosyalar `assets/fonts/` altına girer ve `pubspec.yaml`'da tanımlanır. `google_fonts` paketi eklenmez. İndirme P03'te kullanıcı onayıyla yapılır (lisans: SIL OFL; lisans dosyası da eklenir).
- Sayı içeren her metinde rakamlar eşit genişliktedir: `FontFeature.tabularFigures()`. Gövde ve başlık stillerinin tümüne temada verilir.
- Ekran kodunda `fontSize` yazılmaz, `Theme.of(context).textTheme` kullanılır.

| `textTheme` | Aile | Boy / kalınlık | Nerede |
|---|---|---|---|
| `displayLarge` | Condensed | 50 / 800 | Uygulama adı, ana sayfada kendi sıran |
| `displayMedium` | Condensed | 40 / 800 | Portföy toplamı, varlık fiyatı, "Hoş geldin" |
| `displaySmall` | Condensed | 32 / 800 | Adet alanı, emir sonucu, kazanan, rapor sayıları |
| `headlineMedium` | Condensed | 26 / 800 | Ekran başlığı, boş ve hata başlığı |
| `headlineSmall` | Condensed | 24 / 700 | Kendi satırındaki tutar |
| `titleLarge` | Condensed | 20 / 700 | Varlık sembolü, lig adı, sıralamadaki numara |
| `titleMedium` | Sofia Sans | 18 / 700 | Bölüm başlığı |
| `titleSmall` | Sofia Sans | 16 / 700 | Menü bölüm başlığı, satırdaki vurgulu tutar |
| `bodyLarge` | Sofia Sans | 16 / 400 | Ana metin, satır metni, form alanı |
| `bodyMedium` | Sofia Sans | 15 / 400 | Satırın ikinci metni, form açıklaması |
| `bodySmall` | Sofia Sans | 14 / 400 | Zaman, yardımcı metin |
| `labelLarge` | Sofia Sans | 16 / 700 | Buton |
| `labelMedium` | Sofia Sans | 14 / 700 | Durum rozeti |
| `labelSmall` | Sofia Sans | 13 / 400 (seçiliyken 700) | Alt menü, süzgeç altındaki "Açık" / "Kapalı" |

Form etiketi 15 / 600'dür (`bodyMedium`, `w600`). Alan içi ipucu metni `onSurfaceVariant` rengindedir (tuvaldeki `#54656C` ile gözle ayırt edilmez, ayrı renk tanımlanmaz). Bildirim rozetinin rakamı 12 / 700'dür (`labelSmall`, 12). Tuvalde birer ikişer kez geçen ara boylar (17, 21, 22, 30, 34, 42) en yakın satıra yuvarlanır (öneri). Satır yüksekliği gövdede 1,35, başlıkta 1,05'tir.

## 4. Ölçüler

| Öğe | Değer (dp) |
|---|---|
| Sayfanın yan boşluğu | 20. Giriş ekranında 28 |
| Bölümler arası | 12 yüksekliğinde soluk bant (`surfaceSoft`) veya 1 çizgi |
| Bölüm iç boşluğu | üst 16, alt 24 |
| Öğeler arası | 4, 8, 12, 16, 24. Form alanları arası 14 |
| Köşe | 4 (buton, form alanı, kutu). Durum rozeti ve iskelet kutusu 3. Bildirim rozeti 9 |
| Çizgi | satır 1 · form alanı 1,5 · çerçeveli buton 2 (satır içi butonda 1,5) |
| Üst bant | satırı en az 48, iç boşluk 10 / 20 / 16 |
| Alt menü | 72 yüksek, üstte 1 çizgi. Seçili öğenin üstünde 3 `primary` çizgi, Material'ın oval göstergesi yok (`indicatorColor` saydam) |
| Sekme | en az 48 yüksek. Seçili olanın altında 4 çizgi: bant üstünde `accent`, beyaz zeminde `primary` |
| Piyasa süzgeci | 5 eşit sütun, 60 yüksek (üstte kod, altta "Açık" / "Kapalı") |
| Liste satırı | en az 56. İki satırlı içerikte 60–72 |
| Kendi satırın (ana sayfa) | 76 yüksek; sütunlar 56 sıra · ad · tutar |
| Varlık satırı | sütunlar 82 sembol · ad ve piyasa · fiyat, ara 10 |
| Dolu ve çerçeveli buton | 52 yüksek, yan boşluk 16 |
| Form alanı | 50 yüksek, yan boşluk 14. Arama 48 |
| Alt eylem çubuğu | üstte 1 çizgi, iç boşluk 12 / 20 / 20, butonlar arası 12 |
| İkon | üst bantta 26, menüde ve satırda 24, ok 18, çizgi kalınlığı 1,8 |
| Bildirim rozeti | 18 yüksek, en az 18 geniş. Zilin sağ üstünde, 48'lik dokunma alanından taşmaz. Yazısı en fazla 1,3 kat büyür |

**Dokunma alanı:** Tıklanan her şey en az 48×48'dir. Tuvalde bazı ikon ve satır içi butonlar 44'tür; görünen boy aynı kalır, dokunma alanı 48'e çıkarılır (M38).

**İkonlar:** Tuvaldeki ince çizgi ikonlara en yakın Material simgeleri (`Icons.…_outlined`) kullanılır, ikon paketi eklenmez (öneri).

## 5. Ortak widget'lar

Hepsi `lib/widgets/` altındadır. Bir ekran bunlardan birinin işini kendisi yapmaz. `LoadingView`, `ErrorView` ve `EmptyState` bütün veri ekranlarında olduğu için bölüm 8'deki tabloda tekrar yazılmaz.

| Widget | Dosya | Aldığı | Nerede |
|---|---|---|---|
| `RankBarsIndicator` | `rank_bars_indicator.dart` | `onBand` (bant veya beyaz zemin) | Buton, açılış, yenileme. Uygulamanın tek göstergesi (NFR-MOB-11) |
| `LoadingView` | `loading_view.dart` | `message` (isteğe bağlı), `skeleton` (satır sayısı, isteğe bağlı) | Bütün veri ekranlarının ilk yüklemesi |
| `SkeletonRow` | `skeleton_row.dart` | — | `LoadingView`'ın liste hâli |
| `ErrorView` | `error_view.dart` | `error` (`Object`; `ApiException` değilse genel mesaj, 07 bölüm 6), `onRetry` | Bütün veri ekranları |
| `EmptyState` | `empty_state.dart` | `title`, `message` (isteğe bağlı), `actions` (en fazla iki) | Boş listeler |
| `RefreshBar`, `StaleBar` | `refresh_bar.dart` | `message` | Aşağı çekince üstte açılan şerit · "Fiyatlar güncellenemiyor" şeridi |
| `PagedListView` | `paged_list_view.dart` | sayfalı durum, `itemBuilder`, `onLoadMore`, `onRefresh`, `empty` | 3 (duyurular), 4, 7, 9, 12, 14, 18 (FR-MOB-14) |
| `PermissionGate` | `permission_gate.dart` | `permission` (yetki kodu), `child` | Yetkili buton ve menü öğeleri (06 bölüm 7) |
| `AppTopBar` | `app_top_bar.dart` | `title`, `subtitle`, `showBack`, `actions`, `showBell` (varsayılan açık), `bottom` (bandın altındaki ek satır, ör. arama kutusu) | Girişli bütün ekranlar ve 2 Kayıt ol. Zil içindedir; Kayıt ol, form sayfaları ve 12 `showBell: false` verir |
| `NotificationBell` | `notification_bell.dart` | — | `AppTopBar` ve yatay telefonda 8'in kendi bandı: zil, okunmamış rozeti (0 ise yok, en çok "99+"), dokununca 12 (FR-MOB-11) |
| `AppShell` | `app_shell.dart` | go_router'ın dalı | Alt menü veya yan menü |
| `StatusBadge` | `status_badge.dart` | `label`, `tone` (`green`, `yellow`, `red`, `gray`) | Emir, lig, alarm, kullanıcı ve varlık durumu |
| `LeagueStatusBadge` | `league_status_badge.dart` | `status` (null olabilir), `label` | 9 (P07). `StatusBadge`'in lig hâli: "Başlamadı" sarı, "Devam ediyor" yeşil, "Bitti" ve bilinmeyen durum gri |
| `PriceText` | `price_text.dart` | `price`, `direction` (yukarı, aşağı, yok) | 3, 4, 5, 6, 17 (FR-MOB-15) |
| `ProfitLossText` | `profit_loss_text.dart` | `amount`, `percent` (isteğe bağlı), `onAccent`, `style`, `withWord` (başına "Kâr" veya "Zarar" yazar) | 3, 8, 11 |
| `RankRow` | `rank_row.dart` | `rank`, `name`, `totalValue`, `profitLoss`, `isMe`, `medal` (sadece 11'de açık), `large` ve `onTap` (ana sayfadaki kendi satırı: büyük sıra numarası, adın yerinde "Sen") | 3, 11 |
| `LeagueMembersSection` | `league_members_section.dart` | `league`, `onRemove`, `showInviteCode` | 10 (sadece düzenlemede), 11: davet kodu, "Kopyala", üyeler ve "Çıkar" |
| `InstrumentRow` | `instrument_row.dart` | `symbol`, `name`, `price`, `note` (piyasa kodu, isteğe bağlı), `isPassive` ("Pasif" rozeti), `direction`, `trailing` (dokunma alanının dışındaki menü), `onTap` | 3, 4, 16, 17 |
| `InstrumentSummary` | `instrument_summary.dart` | `instrument` | 5 Takip listesine ekle, Alarm kur: üstte sembol, ad, güncel fiyat |
| `RowMenu` | `row_menu.dart` | `tooltip`, `options` (metin ve iş), `enabled`, `child` (simge yerine) | 8, 12, 17, 18: satırın "⋮" menüsü ve "Listeyi düzenle" |
| `LinkRow` | `link_row.dart` | `label`, `onTap`, `icon` (isteğe bağlı) | 5, 8, 11, 13: başka sayfayı açan satır |
| `AnnouncementRow`, `AnnouncementByline` | `announcement_row.dart` | `announcement`, `onTap`; P13'te `actions` (metnin altında) · `announcement` | 3 ve Duyurular: başlık, iki satır metin, yazan ve zaman · yazan ve zaman satırı, detayda da |
| `WatchlistShortcut`, `AlertsShortcut` | `top_bar_shortcuts.dart` | — | Üst bant: takip 4'te, alarm 3, 4, 8 ve 17'de. Yetkisi olmayanda çizilmez |
| `InfoRow` | `info_row.dart` | `label`, `value`, `tone` (isteğe bağlı: değer `StatusBadge` olarak çizilir, 14'teki "Durum") | 5, 6, 8, 11, 14, 19 |
| `SearchField` | `search_field.dart` | `controller`, `hint`, `onSearch` (yazma 400 ms durunca, klavyede "ara"ya veya "Aramayı temizle"ye basınca) | 4, 14: `AppTopBar.bottom` içindeki arama kutusu |
| `SelectMenu` | `select_menu.dart` | seçenekler (`note` satır sonu etiketi), seçili değer (null olabilir), `onChanged`, `framed`, `onBand`, `enabled`, `hasError` | 4 (sektör), 14 (rol) ve `PortfolioPicker` |
| `PortfolioPicker` | `portfolio_picker.dart` | portföyler, seçili id, `onChanged`, `onBand`, `enabled`, `hasError` | 6, 7, 8 |
| `ActionBar`, `ButtonPair`, `ActionBarBody` | `action_bar.dart` | çubuğun içi · iki buton · içerik ve çubuk | 5, 6, emir sonucu, P08'in iki formu ve 14 Kullanıcı ekle. Yükseklik 400 dp'den azsa çubuk içerikle kayar. Liste ekranlarında (9, 14, 17, 18) `ActionBar.isPinned`: pencere 480 dp'den alçaksa butonlar listenin üstündedir |
| `SymbolLine` | `symbol_line.dart` | `symbol`, `text`, `color` (soluk satırda) | 7, 8 ve 18'in satırları: "THYAO  Alım, 10 adet" |
| `SplitRow` | `split_row.dart` | `left`, `right`, `minWidth` (varsayılan 240) | 7 (işlemler), 8 ve `RankRow`. Genişlik `minWidth`'ten azsa sağdaki alta iner; sınır yazıyla birlikte büyür |
| `AppTabs` | `app_tabs.dart` | `labels`, `selected`, `onChanged`, `onBand`, `equalWidth` (17'de kapalı: sekmeler adları kadar geniş, şerit yana kayar), `counts` (verilirse sayı adın üstünde büyük, şerit 72 dp), `semanticLabels` (ekran okuyucunun okuduğu cümle) | 5 (grafik aralığı), 6, 7, 9, 11, 15 (sayılı), 16, 17, Alarm kur |
| `EqualColumns` | `equal_columns.dart` | `children`, `minColumnWidth` | `AppTabs` ve 4'teki piyasa süzgeci: sığarsa eşit sütunlar, sığmazsa yana kayar |
| `AppTextField` | `app_text_field.dart` | `label`, `helper`, `errorText`, `obscure`, `enabled`; P07'de `suffixText`, `inputFormatters`, `autocorrect`; P13'te `minLines`, `maxLines` (çok satırlı) | Bütün formlar |
| `SubmitButton` | `submit_button.dart` | `label`, `busyLabel`, `busy`, `onPressed` (null: ekranda başka işlem sürüyor veya kaydedilecek değişiklik yok, kilitli ve soluk), `danger`, `outlined` (birincil olmayan işlem, çerçeveli) | Bütün formlar, 13'te çıkış, 14'te detayın üç butonu, 15 |
| `InfoBox` | `info_box.dart` | `message`, `tone` | 1 ve 2 (form hatası, kırmızı), 6 (kapalı piyasa), 8 (biten lig), 11 |
| `RankBarsHeader` | `rank_bars_header.dart` | `busy`, `compact`, `userBarKey` (sadece 1 verir, geçiş oradan başlar) | Açılış, 1. Beş çubuklu petrol bant (bölüm 11) |
| `WelcomeTransition` | `welcome_transition.dart` | `child` | `app.dart`: girişten ana sayfaya geçiş, router'ın üstünde (bölüm 11) |
| `WakeUpHint` | `wake_up_hint.dart` | `active` | Açılış, 1, 2. 10 saniye sonra uyanma metni (FR-MOB-03) |
| `showConfirmDialog` | `confirm_dialog.dart` | `title`, `message`, `confirmLabel`, `danger` | Geri alınamayan işlemler (02 "Onay diyaloğu") |

Kullanıcı satırı (`UserRow`), rol seçenekleri (`RoleOptions`) ve rol diyaloğu (`showRoleDialog`) sadece 14'tedir, `screens/users/` altında durur. Sadece ana sayfada kullanılan parçalar `screens/dashboard/` altındadır. Her bölüm ortak `HomeSection` çerçevesini kullanır: başlık, bağlantı, iskelet, hata.

Hazır Flutter parçaları (`FilledButton`, `OutlinedButton`, `TextField`, `NavigationBar`) temadan biçim alır, her ekranda yeniden biçimlenmez. Bir widget ilk ihtiyaç duyulduğu prompt'ta yazılır, önceden topluca yazılmaz.

## 6. Ekran durumları

| Durum | Görünüş | Metin |
|---|---|---|
| İlk yükleme, liste | Üst bant ve süzgeçler yerinde, altta gri `SkeletonRow`'lar. Ekran okuyucuya "Yükleniyor" | — |
| İlk yükleme, tek kayıt | Ortada `RankBarsIndicator` ve metin (öneri) | "Yükleniyor" |
| Elle yenileme | Listenin üstünde 64 dp soluk şerit, gösterge ve metin. Eski veri ekranda kalır | "Fiyatlar yenileniyor" |
| Periyodik yenileme | Gösterge yok, değerler yerinde değişir | — |
| Periyodik yenileme hatası | Son veri kalır, listenin üstünde ince soluk şerit çıkar, ilk başarılı yenilemede kalkar (öneri) | "Fiyatlar güncellenemiyor" |
| Boş | Ortada başlık (`headlineMedium`), tek cümle ve varsa en fazla iki buton | "Henüz listen yok" · "Liste oluştur" |
| Hata | Ortada uyarı ikonu, başlık, açıklama, dolu buton | "Sunucuya ulaşılamadı" · "İnternet bağlantını kontrol et. Sunucu uyuyorsa açılması 1–2 dakika sürebilir." · "Tekrar dene" |
| Yazma sürüyor | Butonun içinde gösterge ve metin, buton ve form alanları kilitli. İkinci dokunuş istek göndermez | "Giriş yapılıyor", "Emir gönderiliyor" |
| 10 saniyeyi aşan açılış, giriş, kayıt | Göstergenin altında ek metin (FR-MOB-03) | "Sunucu uyanıyor, bu 1–2 dakika sürebilir." |
| Form hatası | Alan hatası alanın altında, genel hata butonun üstünde; ikisi de `error` renginde | Backend mesajı aynen |
| İşlem sonucu | `SnackBar` (başarı ve hata). Emir sonucu ayrı sayfadır | "Alarm kuruldu" |

Hata ekranının başlığı duruma göredir (öneri): cevap yoksa "Sunucuya ulaşılamadı", 404'te "Kayıt bulunamadı", 5xx'te "Sunucuda bir hata oluştu", diğerlerinde backend mesajı.

## 7. Gezinme

```mermaid
flowchart TD
    A[Açılış] -->|token yok veya 401| L[1 Login]
    A -->|200| D
    L <--> R[2 Register]
    L -->|geçiş| D
    R -->|geçiş| D
    subgraph Alt menü
        D[3 Ana sayfa]
        P[4 Piyasalar]
        PF[8 Portföy]
        LG[9 Ligler]
        M[Menü]
    end
    D --> DY[Duyurular] --> DD[Duyuru detayı]
    D --> LD
    P --> V[5 Varlık detayı]
    PF --> V
    V --> E[6 Emir ver] --> ES[Emir sonucu]
    V --> TE[Takip listesine ekle]
    V --> AK[Alarm kur]
    ES --> PF
    ES --> EM
    LG --> LO[10 Lig oluştur]
    LG --> KK[Koduyla katıl]
    LG --> LD[11 Lig detayı] --> LO
    M --> EM[7 Emirlerim]
    M --> TK[17 Takip ettiklerim] --> V
    M --> AL[18 Fiyat alarmları]
    M --> PR[13 Profil] --> SD[Şifre değiştir]
    M --> AY[19 Ayarlar]
    M --> KU[14 Kullanıcılar] --> KD[Kullanıcı detayı]
    KU --> KE[Kullanıcı ekle]
    M --> RO[15 Roller]
    M --> PY[16 Piyasa yönetimi] --> VE[Varlık ekle veya düzenle]
    PY --> DZ[Duyuru yaz veya düzenle]
    M --> RA[20 Raporlar]
    B[12 Bildirimler]
```

Bildirimler her ekranın üst bandındaki zilden açılır. Menü öğeleri yetki koduna göre görünür (06 bölüm 6).

- **Alt menü** beş ana ekranda ve lig detayında görünür (tuvaldeki gibi). Geri oku olan diğer sayfalarda yoktur. Her sekme kendi gezinme geçmişini korur (`StatefulShellRoute`). Açık olan sekmeye yeniden dokununca o sekmenin ilk sayfasına dönülür (öneri).
- **Üst bant:** ana sekmelerde başlık solda, sağda ekrana özel ikonlar (takip, alarm) ve zil. Alt sayfalarda solda geri oku. Kısa form sayfalarında (kayıt, katıl, alarm kur, ekleme formları) zil yoktur.
- **Ana sayfanın başlığı:** Devam eden ligi varsa lig adı, altında bitiş günü ve üye sayısı. Yoksa "Ana sayfa" (öneri). Ligi ve portföyü olmayan yönetici rollerinde "Bugün".
- **Geri tuşu:** Alt sayfada bir önceki sayfaya gider. Ana sekmelerde önce Ana sayfa'ya, oradan uygulamadan çıkar (öneri). Emir sonucunda geri tuşu emir formuna değil varlık detayına döner (öneri): aynı emir yanlışlıkla iki kez gönderilmesin.
- Dolu formda geri dönünce onay istenmez (öneri).

## 8. Ekranlar

"Tuval" sütunu dosya adıdır (`A-` ön eki ve `.dc.html` yazılmadı).

| Ekran | Tuval | Düzen | Ortak widget'lar | Birincil eylem |
|---|---|---|---|---|
| Açılış | Acilis | Petrol zemin, sırası değişen beş çubuk, uygulama adı, gösterge | `RankBarsIndicator` | "Tekrar dene" (sadece hatada) |
| 1 Login | Login, GirisYukleniyor, GirisHata | Üstte çubuklu bant (350 dp), altta form | `AppTextField`, `SubmitButton` | Giriş yap |
| 2 Register | Register | Geri oklu bant, form | `AppTextField`, `SubmitButton` | Kayıt ol |
| 3 Dashboard | Main, AnaSayfaAlt | Kaydırmalı (M31): lig sırası (üstünde ve altında birer rakip), kişisel portföy, takip ettikleri, diğer ligleri, piyasalar, duyurular | `AppTopBar`, `RankRow`, `ProfitLossText`, `InstrumentRow` | — |
| 3 Dashboard, yönetici rolleri | AnaSayfaYonetici | Bugünkü işlem ve hacim, piyasalar, yönetim kısayolları (2 sütun), duyurular | `AppTopBar`, `PermissionGate` | — |
| 3 Duyurular | Duyurular | Sayfalı liste: başlık, metnin başı, yazan ve zaman | `PagedListView` | — |
| 3 Duyuru detayı | DuyuruDetayi | Başlık, yazan ve zaman, metin | `AppTopBar` | — |
| 4 Piyasalar | Piyasalar, Yukleniyor, Yenileniyor, Hata | Bantta arama, altında piyasa süzgeci, sektör seçici, varlık listesi | `InstrumentRow`, `PriceText`, `PagedListView`, `RefreshBar` | — |
| 5 Varlık detayı | VarlikDetayi | Bantta ad, büyük fiyat ve piyasa durumu; aralık seçici, çizgi grafik, pozisyon, sektör, iki bağlantı | `PriceText`, `InfoRow`, `AppTabs` | Al (yanında çerçeveli Sat) |
| 5 Takip listesine ekle | ListeyeEkle | Varlık özeti, liste seçenekleri, "Yeni liste" | `InstrumentSummary`, `InfoBox`, `SubmitButton` | "<Liste> listesine ekle" |
| 5, 18 Alarm kur | AlarmKur | Varlık özeti, iki koşul seçeneği, hedef fiyat, notlar | `InstrumentSummary`, `AppTabs`, `AppTextField`, `InfoBox`, `SubmitButton` | Alarm kur |
| 6 Emir ver | EmirVer, EmirKapali | Alım / Satım, portföy, adet (azalt, artır), kullanılabilir, yaklaşık tutar, piyasa bilgisi | `AppTabs`, `PortfolioPicker`, `InfoRow`, `InfoBox`, `SubmitButton` | Emri gönder |
| 6 Emir sonucu | EmirSonuc | Petrol başlık, dört bilgi satırı | `InfoRow` | Portföye git (yanında Emirlerim) |
| 7 Emirlerim | Emirlerim | Sekme, portföy, durum süzgeci, emir satırları | `AppTabs`, `PortfolioPicker`, `StatusBadge`, `PagedListView` | — (satırda İptal et) |
| 7 İşlem geçmişi | Islemler | Aynı sayfanın ikinci sekmesi | `AppTabs`, `PagedListView` | — |
| 8 Portföy | Portfoy | Bantta portföy ve toplam; bilgi satırları; pozisyonlar | `PortfolioPicker`, `ProfitLossText`, `InfoRow`, `InfoBox` | — |
| 9 Ligler | Ligler | Sekme (Liglerim / Tüm ligler), lig satırları, altta iki buton | `AppTabs`, `StatusBadge`, `PagedListView`, `PermissionGate` | Lig oluştur (yanında Koduyla katıl) |
| 9 Koduyla katıl | KoduylaKatil | Açıklama, kod alanı | `AppTextField`, `SubmitButton` | Lige katıl |
| 10 Lig oluştur / düzenle | LigOlustur | Form: ad, bakiye, tarihler, piyasalar. Düzenlemede butonun altında davet kodu ve üyeler | `AppTextField`, `SubmitButton`, `LeagueMembersSection` | Lig oluştur / Kaydet |
| 11 Lig detayı | LigDetayi | Bantta ad ve durum, sekme (Sıralama / Bilgi) | `AppTabs`, `RankRow`, `InfoRow` | — |
| 11 Başlamamış lig | LigBaslamadi | Davet kodu üstte, bilgiler, üyeler | `LeagueMembersSection`, `InfoRow`, `showConfirmDialog` | Düzenle (yanında Ligi sil) |
| 11 Biten lig | LigBitti | Kazanan bandı, sabit sıralama | `RankRow`, `InfoBox` | — |
| 12 Bildirimler | Bildirimler | Güne göre gruplu; okunmamış satırda nokta; satır menüsü ve sola kaydırınca "Sil" | `PagedListView`, `RowMenu`, `showConfirmDialog` | Tümünü okundu yap, Okunmuşları sil (metin butonlar) |
| Menü | Menu, MenuAdmin | Bantta ad ve rol; bölümlü menü satırları | `PermissionGate` | — |
| 13 Profil | Profil | Ad alanı, e-posta, rol, şifre satırı, çıkış | `AppTextField`, `InfoRow`, `showConfirmDialog` | Kaydet |
| 13 Şifre değiştir | SifreDegistir | Üç şifre alanı | `AppTextField`, `SubmitButton` | Şifreyi değiştir |
| 14 Kullanıcılar | Kullanicilar | Arama, rol süzgeci, kullanıcı satırları | `SearchField`, `SelectMenu`, `PagedListView`, `StatusBadge`, `PermissionGate` | Kullanıcı ekle |
| 14 Kullanıcı detayı | KullaniciDetayi | Bilgi satırları, rol ve pasifleştirme | `InfoRow`, `SubmitButton`, `PermissionGate`, `showConfirmDialog` | Kullanıcıyı sil (kırmızı çerçeveli) |
| 14 Kullanıcı ekle | KullaniciEkle | Form, açıklamalı dört rol seçeneği | `AppTextField`, `ActionBarBody`, `SubmitButton` | Kullanıcıyı ekle |
| 15 Roller ve yetkiler | Roller | Dört rol sekmesi (üstte yetki sayısı), gruplu onay kutuları (FR-ROLE-02) | `AppTabs`, `SubmitButton` | Kaydet |
| 16 Varlıklar | VarlikYonetimi | Sekme, piyasa ve sektör süzgeci, varlık satırları | `AppTabs`, `InstrumentRow`, `StatusBadge` | Varlık ekle |
| 16 Varlık ekle / düzenle | VarlikEkle | Form | `AppTextField`, `SubmitButton` | Varlığı ekle / Kaydet |
| 16 Piyasa olayı | PiyasaYonetimi | Simülatör durumu, olay formu | `AppTabs`, `InfoBox`, `showConfirmDialog` | Uygula |
| 16 Duyurular | DuyuruYonetimi | Duyuru satırları, satırda Düzenle ve Sil | `PagedListView`, `showConfirmDialog` | Yeni duyuru |
| 16 Duyuru yaz / düzenle | DuyuruYaz | Başlık, metin, kalan karakter | `AppTextField`, `SubmitButton` | Duyuruyu yayınla / Kaydet |
| 17 İzleme listesi | Izleme, Bos | Liste sekmeleri, varlık sayısı ve "Listeyi düzenle", varlık satırları (sola kaydırınca veya satır menüsünden "Çıkar") | `AppTabs`, `InstrumentRow`, `EmptyState`, `showConfirmDialog` | Varlık ekle (yanında Yeni liste). Boşken Liste oluştur |
| 18 Fiyat alarmları | Alarmlar | Alarm satırları, durum rozeti, satır menüsü | `StatusBadge`, `RowMenu`, `PagedListView` | Yeni alarm |
| 19 Ayarlar | Ayarlar | Tema, yenileme aralığı, geliştirici modu, sürüm ve sunucu | `InfoRow` | — |
| 20 Raporlar | Raporlar | Dört sayı (2×2), çubuk grafik, pasta grafik ve açıklaması | Yok: grafikler ve açıklama `report_charts.dart`'ta | — |

## 9. Responsive

Genişlik `LayoutBuilder` veya `MediaQuery.sizeOf(context)` ile okunur, cihaz türüne bakılmaz.

| Pencere genişliği | Gezinme | Düzen |
|---|---|---|
| 600 dp'den dar | Alt menü | Tek sütun |
| 600–719 dp | Yan menü (`NavigationRail`, 80 dp, etiketli) | Tek sütun |
| 720 dp ve üstü | Yan menü | Liste ve detay yan yana: 4 → 5, 9 → 11, 14 → kullanıcı detayı. Yapılmadı (M41), tek sütun kalır |

**Karar M41 (1 Oca):** Uygulama telefon içindir. 600 dp'deki yan menü vardır ve kalır. Aşağıda 720 dp için yazılan yan yana ve çok sütunlu düzenler yapılmadı, tarifleri kayıt olarak durur. Formların 560 dp sınırı bunun dışındadır, kodda vardır.

- **720 dp (öneri):** 600 dp'lik ekranda yan menüden sonra 520 dp kalır, ikiye bölününce iki taraf da en küçük telefondan (360 dp) dar olur. Bu yüzden yan menü 600'de, yan yana düzen 720'de başlar.
- **Yan yana düzen (öneri):** Sol 4, sağ 5 pay. Arada 1 dp çizgi. Hiçbir satır seçili değilken sağda "Listeden bir kayıt seç" yazar. Seçili satır `surfaceSoft` zeminlidir. Dar pencereye dönünce seçili kaydın detayı açılır.
- **Diğer ekranlar, 720 dp ve üstü (öneri):** 8 Portföy'de özet solda, pozisyonlar sağda. 20 Raporlar'da dört sayı yan yana, iki grafik yan yana. 3 Ana sayfa'da lig sırası tam genişlik, altındaki bölümler iki sütun. Formlar ve metin sayfaları en fazla 560 dp genişlikte, ortada.
- **Yatay telefon (öneri):** Yükseklik 480 dp'den azsa yan menüde etiket yazılmaz. Giriş ekranında çubuklu bant küçülür ve sadece uygulama adı kalır. Bütün formlar kaydırılabilir, klavye açıkken gönder butonuna ulaşılır.
- **360 dp:** Sayılar kesilmez. Yer kalmazsa ad kısalır (`TextOverflow.ellipsis`), sembol ve tutar tam yazılır. Yan yana iki buton metni sığmazsa alt alta geçer.

## 10. Metin

- **Hitap "sen" (M34):** "Hesabın yok mu?", "Sıralamadan çıkarsın". Backend'den gelen mesaj değiştirilmeden gösterilir ve "siz" kalabilir ("Hesabınız pasif", "Emriniz gerçekleşti").
- **Buton:** Ne yapacağını söyler: "Emri gönder", "Lige katıl". "Tamam", "Gönder" ve "Evet" tek başına kullanılmaz. Sayfayı açan buton ile o sayfadaki buton aynı fiili kullanır ("Koduyla katıl" → "Lige katıl").
- **Onay diyaloğu:** Başlık soru ("Lig silinsin mi?"), metin sonuç ("Lig, bütün üyelikler ve lig portföyleri silinir. Bu işlem geri alınamaz."), butonlar "Vazgeç" ve işlemin adı ("Ligi sil").
- **Boş durum:** Ne olmadığını ve ne yapılabileceğini söyler. Metinler 02'deki modül tablolarındadır.
- **Hata:** Ne olduğu ve ne yapılacağı. Özür, ünlem ve teknik kod yazılmaz.
- **Yazım:** Sadece ilk harf büyük ("Takip ettiklerim"). Başlık ve butonda nokta yoktur. Sayı, para, zaman biçimleri ve etiketler 02 "Mobilde ortak kurallar" bölümündedir.
- Ekran 17'nin arayüzdeki adı "Takip ettiklerim"dir (M32).

## 11. Hareket

Hepsi Flutter'ın kendi animasyonlarıyla yapılır, paket eklenmez (M33). Süreler tuvaldendir.

| Hareket | Tanım |
|---|---|
| `RankBarsIndicator` | 24×21 dp, 5 dp yüksek üç çubuk (genişlik %100, %72, %44). Çubuklar sırayla yer değiştirir, tur 1,5 saniye, sürekli |
| Açılış ve giriş çubukları | Beş çubuk; genişlikler 350, 306, 262, 212, 164 dp (390 dp ekranda, genişliğe oranlanır). Yer değiştirme 0,45 saniye, `Cubic(.5, 0, .2, 1)`. Girişte üç kez, istek sürerken tekrarlı |
| Girişten ana sayfaya (FR-MOB-16) | Kullanıcının çubuğu 0,5 saniyede ekranı kaplar, "Hoş geldin, <ad>" yaklaşık 1,2 saniye görünür, 0,6 saniyede ana sayfadaki satırına iner. Toplam 2,3 saniye; eğri `Cubic(.6, 0, .15, 1)` |
| Fiyat yönü (FR-MOB-15) | Fiyat değişince renk ve ok hemen gelir, bir sonraki yenilemeye kadar kalır. Yanıp sönme yok |
| Sayfa geçişi | Android'in varsayılanı |

**Animasyonu kapalı cihaz:** `MediaQuery.disableAnimationsOf(context)` doğruysa gösterge ve çubuklar hareketsiz durur, metin kalır. Giriş geçişi oynamaz, doğrudan ana sayfa açılır.

## 12. Erişilebilirlik

- Sadece ikondan oluşan her butonun `tooltip`'i vardır: "Geri", "Bildirimler, 3 okunmamış", "Şifreyi göster", "THYAO seçenekleri".
- Renk tek başına bilgi taşımaz: kâr/zararda `+` ve `−` işareti, fiyat yönünde ok, durumda metin, grafikte ad ve değer vardır.
- Süs olan çubuklar ekran okuyucudan gizlenir (`ExcludeSemantics`). Yükleme durumu `Semantics(liveRegion: true)` ile okunur.
- Sıralama satırı tek cümle okunur: "3. sıra, sen, 104.285,40 lira, kâr 4.285,40 lira" (öneri).
- Yazı boyu cihaz ayarına uyar, sabitlenmez. 1,3 katında hiçbir ekranda taşma olmaz: satır yükseklikleri en az değerdir, sabit değildir.
- Form alanının etiketi her zaman görünür, sadece `placeholder` ile yetinilmez. Hata metni alanla birlikte okunur (`errorText`).

## 13. Test beklentileri

| Kural | Nasıl |
|---|---|
| 360×640, 390×844, 800×1280 ve 844×390 boyutlarında taşma yok (NFR-MOB-01) | Widget testi, her ekran için |
| Yazı 1,3 katında 360 dp'de taşma yok | Widget testi |
| 600 dp'de yan menü (720 dp'deki yan yana düzen yapılmadı, M41) | Widget testi |
| Loading, Error, Empty ve veri görünüşleri (NFR-MOB-02) | Widget testi, sahte repository ile |
| Yazma sürerken buton kilitli, ikinci dokunuş istek göndermez | Widget testi |
| Tıklanan öğeler 48 dp, metin kontrastı | Widget testi: `androidTapTargetGuideline`, `textContrastGuideline` |
| Rozet, kâr/zarar ve fiyat biçimleri; madalya sadece ilk üç sırada | Widget testi |
| Düzenleme formunda üye çıkarılınca kod yenilenir, yazılan alanlar silinmez | Widget testi |
| Animasyon kapalıyken geçişsiz açılış | Widget testi |
| Koyu tema, giriş geçişinin akıcılığı, klavye açıkken form, ekran okuyucu | Emülatörde elle (`docs/test-plan.md`) |

## 14. Tuvalden ayrılan yerler ve açık noktalar

**Tuval ile 02 veya 06 arasında fark olanlar.** Kararları kullanıcı 30 Ara'da verdi (M38). Tuval düzeltilmedi, kod "Karar" sütununa göre yazılır.

| # | Tuvalde | Dokümanda | Karar |
|---|---|---|---|
| 1 | Emir süzgeci: Tümü, Bekleyen, Gerçekleşen, Red | Dört durum var, "İptal edildi" süzgeçte yok (FR-TRD-18) | Beş seçenek: Tümü, Bekleyen, Gerçekleşen, Reddedilen, İptal. Sığmazsa yatay kayar |
| 2 | Sıralamada madalya yok | 02 ekran 11: ilk üç madalyalı (öneri) | İlk üç sıraya madalya konur (ekran 11). Numara madalyanın içindedir, kendi satırın yine kehribardır. Ana sayfadaki sırada madalya yoktur (öneri) |
| 3 | Pasta grafikte "%53" yazıyor | API yüzde göndermez, mobil değer hesaplamaz | Yüzde yazılmaz, piyasa adı ve tutar yazılır |
| 4 | Piyasa olayında etkilenecek varlıklar sembolle sayılıyor (AKBNK, GARAN) | 02 FR-SIM-08'de sadece "sektöründeki bütün varlıkların fiyatı" var | Semboller yazılmaz, genel cümle kullanılır: ek istek gerektirir ve liste sayfalıdır |
| 5 | Geliştirici modunda "Sadece test sürümünde görünür" | "Debug derleme" (FR-MOB-13) | Metin aynen kalır, kural 02'deki gibidir |
| 6 | Bazı dokunma alanları 44 dp | NFR yok, Android önerisi 48 dp | 48 dp |
| 7 | Davet kodu, lig bilgileri ve "Çıkar"lı üye listesi "Lig oluştur" ekranında (`LigOlustur`), "Başlamamış lig" ekranının gövdesi boş (`LigBaslamadi`) | Bunlar lig detayındadır, oluşturma formunda yoktur (02 ekran 10 ve 11, FR-LGE-09) | Davet kodu ve üyeler hem "Başlamamış lig"de hem **düzenleme** formunda, "Kaydet"in altında görünür. Yeni lig formunda yoktur: lig kurulmadan kod ve üye olmaz |
| 8 | Lig formunun butonu "Oluştur" | Bölüm 10: sayfayı açan buton ile aynı fiil ve ad | "Lig oluştur" |

**Diğer:**

- Koyu tema değerleri türetildi. Emülatörde görülünce değişebilir, o zaman önce bu dosya güncellenir.
- NASDAQ'ın grafik rengi tuvalde yok, web'deki değer kullanıldı.
- Web ile ortak renkler aynıdır. Fark bulunmadı.
