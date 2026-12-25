# CLAUDE.md

@AGENTS.md

## Claude Code için ek notlar

### Oturum akışı
1. `docs/PLAN.md`'de "Şu an" satırına ve sıradaki işaretsiz göreve bak. Kullanıcı başka bir şey istemedikçe oradan devam et.
2. **PDD kontrolü:** Kod yazmadan önce o işin `docs/modules/` ve `docs/prompts/` dosyası var mı ve commit'lenmiş mi bak. Yoksa önce onu yaz, kullanıcıya göster, commit'lenmesini öner.
3. Görev `#birlikte` ise kod yazmadan önce 3–5 maddelik bir plan sun ve onay al.
4. Görev bitince:
   - `flutter analyze` ve `flutter test` çalıştır, sonucu olduğu gibi söyle.
   - Bitiş raporunu `docs/prompts/raporlar/P<nn>_rapor.md`'ye yaz, `docs/prompts/README.md` indeksinde durumu güncelle. Doküman prompt'larında bunun yerine `02-documentation.md`'nin kullanım kaydına satır ekle (ana prompt tam metin, düzeltmeler tek satır).
   - `docs/10-traceability.md`'ye satır ekle.
   - `PLAN.md`'de kutuyu işaretle. Faz bittiyse "Şu an" satırını güncelle.
5. Backend'de eksik bir şey bulursan web reposuna dokunma. `PLAN.md` "Backend istekleri"ne ekle ve kullanıcıya söyle.
6. Commit ve push sadece kullanıcı isteyince yapılır. Doküman ve kod ayrı commit'lenir, önce doküman. Commit mesajları Türkçe ve kısa olur (mevcut geçmiş gibi).

### Ortam
- Windows 11. Komutlar için PowerShell aracını kullan (`flutter`, `dart`). Bash aracı da var, ama yollar ve tırnaklar farklıdır.
- Flutter 3.47 stable kurulu. Emülatör `flutter emulators --launch <id>` ile açılır, uygulama `flutter run --dart-define=API_BASE_URL=...` ile çalışır.
- Bir paket API'sinden emin değilsen `$env:LOCALAPPDATA\Pub\Cache\hosted\pub.dev\` altındaki kaynağa bak, tahmin etme.
- Backend kodu ve dokümanları için `c:\borsalig-web` okunabilir, ama değiştirilmez.

### Bağlam ve kota
- Her faz için yeni oturum açılır. Bağlam: bu dosya + `PLAN.md` + ilgili modül ve prompt dokümanı + `docs/09-api-specification.md`. `BorsaLig.md`'nin tamamını okuma, sadece ilgili bölümü.
- Zor işler (ApiClient ve interceptor, auth akışı, router koruması, inatçı hatalar) yüksek effort ister. Rutin işler (benzer liste/detay ekranları, modeller, doküman taslakları) düşük effort ile yapılabilir.
- Hata ayıklarken önce gerçek hata mesajını oku (`flutter run` çıktısı, `flutter analyze`).
