// P05 – Periyodik yenileme kalıbı, P06 – provider'dan provider'a izleme, P07 – koşullu yenileme,
// P10 – eskiyen okuma
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ekran görünürken veriyi belirli aralıkla yeniden okur (FR-MOB-10).
mixin PeriodicRefresh<T> on AsyncNotifier<T> {
  /// Bundan kısa kesinti ekranın gizlenmesi sayılmaz. Bu veriyi izleyen bir
  /// provider yeniden kurulurken dinleme bir kare kesilir; o sırada istek
  /// atılsaydı cevabı yeni kuruluma, o da yeni isteğe yol açardı.
  static const _hiddenAfter = Duration(seconds: 1);

  Timer? _timer;
  Future<void>? _running;

  /// Ekrandaki verinin yeni hâlini okur.
  Future<T> fetch();

  /// Sırası gelen okuma yapılsın mı? Sadece zamanlayıcı bakar: aşağı çekme,
  /// ekrana dönüş ve uygulamanın öne gelmesi her durumda okur.
  bool get shouldPoll => true;

  /// `build` içinden bir kez çağrılır.
  void refreshEvery(Duration interval) {
    void start() {
      _timer?.cancel();
      _timer = Timer.periodic(interval, (_) {
        if (shouldPoll) refresh();
      });
    }

    var isHidden = false;
    Timer? hiding;
    start();
    ref.onDispose(() {
      _timer?.cancel();
      hiding?.cancel();
    });
    // Ekran görünmüyor (başka sekme veya üstte başka sayfa): istek atılmaz.
    ref.onCancel(() {
      _timer?.cancel();
      hiding = Timer(_hiddenAfter, () => isHidden = true);
    });
    ref.onResume(() {
      hiding?.cancel();
      start();
      if (isHidden) {
        // Ekran dönerken başka bir kayda geçmişse (ör. portföy silindiyse)
        // bu veriyi artık izleyen yoktur, okunmaz.
        Future.microtask(() {
          if (ref.mounted && !ref.isPaused) refresh();
        });
      }
      isHidden = false;
    });
    // Uygulama öne gelince bir kez hemen yenilenir.
    ref.listen(appActiveProvider, (_, active) {
      if (active) refresh();
    });
  }

  /// Süren bir yenileme varsa ikinci istek atılmaz, onun bitmesi beklenir.
  Future<void> refresh() =>
      _running ??= _refresh().whenComplete(() => _running = null);

  Future<void> _refresh() async {
    // `ref` her `build`'de yenilenir. Okuma sürerken `invalidate` edilirse
    // eldeki eskir ve cevap atılır, yoksa yeni verinin üstüne eskisi yazılırdı.
    final ref = this.ref;
    // İlk yükleme bitmediyse veya hata aldıysa kendiliğinden denenmez.
    if (!ref.mounted || !state.hasValue || !ref.read(appActiveProvider)) return;
    try {
      final fresh = await fetch();
      if (ref.mounted) state = AsyncData(fresh);
    } on ApiException catch (e, stack) {
      if (!ref.mounted) return;
      // Yetki kalkmış veya kayıt silinmiş: her turda aynı hata gelirdi.
      if (e.status == 403 || e.status == 404) _timer?.cancel();
      // Riverpod eski değeri saklar: `hasValue` ve `hasError` birlikte doğru.
      state = AsyncError(e, stack);
    }
  }
}
