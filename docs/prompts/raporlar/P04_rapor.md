# P04 raporu

Tarih: 30 Ara 2026 · Prompt sürümü: v3 · Model / araç: Claude Code (masaüstü), Claude Opus 5.6 · Commit: `0e25f21` (kod), `4d429e6` (doküman)

## Adım sonuçları

| Adım | Sonuç | Not |
|---|---|---|
| 1 Modeller ve repository | geçti | |
| 2 Uygulama geneli provider'lar | geçti | |
| 3 Oturum | geçti | |
| 4 Yönlendirme | geçti | |
| 5 Çerçeve | geçti | |
| 6 Formlar ve açılış | geçti | |
| 7 Uçtan uca oturum testi | geçti | |
| 8 Ölçü testleri | geçti | Sahte veriyle çizilen ekran görüntülerine iki temada ve yatayda ayrıca bakıldı |
| 9 [İNSAN] Emülatör denemesi | kısmen | Kullanıcı 30 Ara'da canlı sunucuyla denedi, aşağıdaki tablo. Ajanın ön denemesi: debug APK `Pixel_8`'de açıldı, token olmadığı için Giriş geldi, çubuklar hareket etti, Kayıt açıldı, boş form üç alanda da mesaj verdi. Hesap açılmadı, sunucuya istek gitmedi |
| 10 Doğrulama | geçti | K10 dışında |

## Kabul kriterleri

| K | Komut | Beklenen | Gerçekleşen | Sonuç |
|---|---|---|---|---|
| K1 | `flutter analyze` | `No issues found!` | `No issues found!` | ✅ |
| K2 | `flutter test` | Başarısız 0 | `+180: All tests passed!` (P03 sonunda 67) | ✅ |
| K3 | README 3.5 ortak denetim | 1, 3–7 boş. 2: sadece `role_name.dart` | 1, 3–7 boş. 2: `lib/models/role_name.dart` (4 satır) | ✅ |
| K4 | `grep` giriş ve çıkış yönlendirmesi | Boş | Boş | ✅ |
| K5 | `grep` `showSnackBar` | Sadece `lib/app.dart` | `lib/app.dart` | ✅ |
| K6 | `grep` `TokenStorage` | Dört dosya | `auth_providers.dart`, `core_providers.dart`, `api_client.dart`, `token_storage.dart` | ✅ |
| K7 | `grep` `expiresAt`, `role` | Boş | Boş | ✅ |
| K8 | Gereksinim numaraları | Hepsi "var" | Hepsi "var". İlk çalıştırmada FR-AUTH-07 "YOK" çıktı: test adı döngüde değişkenle yazılmıştı, düz yazıya çevrildi | ✅ |
| K9 | P03'teki K11 komutu | Boş | Boş | ✅ |
| K10 | [İNSAN] adım 9 | İlk dokuz madde görüldü | 1, 3, 4 ve 5 görüldü (30 Ara). 2, 6, 7, 8 ve 9 telefonda görüldü (2 Oca, P16 adım 7) | ✅ |

Ek kontrol: üç kritik satır geçici olarak bozuldu. `push` ile açık sayfanın denetimi ve 401'de şifrenin silinmesi testlerde yakalandı. Yatay yan menünün dokunma alanı önce yakalanmadı, testine ölçüm eklendi, sonra yakalandı. Satırlar geri alındı.

## Adım 9'da görülenler

E-posta ve şifre yazılmaz. Kullanıcının bildirdiği sonuç: canlı sunucuda kayıt ve giriş oluyor, uygulama kapanıp açılınca oturum sürüyor, çıkışta token siliniyor, süresi dolmuş token Giriş'e atıyor; "gerekli hataları aldım". 4 ve 5 bu son söze dayanır, tek tek yazılmadı.

| Madde | Sonuç |
|---|---|
| 1 Kayıt | ✅ |
| 2 Sunucu uyanıyor metni | ✅ 2 Oca |
| 3 Kapatıp açma | ✅ |
| 4 Uçak modu | ✅ |
| 5 Yanlış şifre, kayıtlı e-posta | ✅ |
| 6 Pasifleştirme | ✅ 2 Oca |
| 7 Klavye, Türkçe menü, koyu tema | ✅ 2 Oca |
| 8 Dört rol | ✅ 2 Oca |
| 9 Release APK | ✅ 2 Oca |
| 10 Yerel backend (isteğe bağlı) | ⏳ |

## Değişen ve oluşan dosyalar

- Değişen: `lib/app.dart`, `lib/core/router/` (`app_router`, `routes`), `lib/providers/permission_providers.dart`, `lib/screens/auth/splash_screen.dart`, `lib/widgets/permission_gate.dart`, `test/app_test.dart`, `test/widgets/layout_test.dart`
- Oluşan: `lib/` altında 24, `test/` altında 17 dosya. `repositories/` ve `repositories/impl/` klasörleri ilk kez bu prompt'ta oluştu
- `pubspec.yaml` ve `android/` değişmedi

## Prompt'tan sapmalar ve sebepleri

1. `lib/widgets/permission_gate.dart` 3.3'teki tabloda yoktu. "Geliştirici" işareti Menü satırında da gerektiği için aynı dosyada `DeveloperBadge` adıyla ayrıldı, kopyası yazılmadı (README 3.3 kural 11).
2. `test/support/test_users.dart` ve `pump_session.dart` eklendi: bütün uygulamayı sahte oturumla açan kod dokuz test dosyasında ortaktır.
3. P03'ün `SplashScreen` ölçü testi `test/screens/layout_test.dart`'a taşındı, çünkü ekran artık oturuma bağlı.
4. Açılış ekranının uzun bekleme metninde Flutter'ın hazır kontrast denetimi kullanılmadı: ince yazıda harfin yumuşatılmış kenarını yazı rengi sanıp 2,78 ölçtü. Gerçek renklerin oranı (7,04 ve 9,56) aynı dosyada doğrudan hesaplanıyor.
5. `test/screens/layout_test.dart` tablodaki beş ekranın hata ve diyalog hâllerini de açar.

## Düzeltme istekleri ve elle yapılan düzeltmeler

- Yok.

## Kavramlar

- **`Notifier`:** Durumu ve onu değiştiren metotları bir arada tutan sınıf, Spring'deki servis gibi. `AuthNotifier`'ın `state`'i değişince onu izleyen ekranlar kendiliğinden yeniden çizilir.
- **`ref.watch` ve `ref.listen`:** `watch` değer değişince ekranı (veya provider'ı) yeniden kurar. `listen` yeniden kurmaz, sadece bir iş yaptırır: SnackBar göstermek, router'a haber vermek. Router `watch` kullansaydı her giriş ve çıkışta sayfa geçmişi sıfırlanırdı.
- **`redirect`:** go_router'ın her sayfa açılışından önce çağırdığı fonksiyon, Spring Security'deki filtre gibi. `null` dönerse sayfa açılır, bir yol dönerse oraya gidilir.
- **`StatefulShellRoute`:** Alt menülü çerçeve. Her sekme kendi sayfa geçmişini saklar, sekme değişince diğeri kaybolmaz.
- **`mounted`:** İstek sürerken ekran kapanmış olabilir. `await`'ten sonra `mounted` false ise ekran artık yoktur, `setState` çağrılmaz.

## Açık sorular ve sorunlar

- P03'ün açık sorusu kapandı: `₺` emülatörde Android'in kendi yazı tipinden düzgün çiziliyor.
- Dart dosyasının ilk satırında çelişki var: README bölüm 6 "dosya birden çok prompt'tan geliyorsa hepsi yazılır" der, 07 bölüm 10 ilk satırın değişmemesini önerir. README uygulandı. 07'nin README'ye uydurulması önerilir.
- Menü bu aşamada boştur ve "Menü henüz boş" yazar; ilk öğesi sonraki prompt'larda gelir.
