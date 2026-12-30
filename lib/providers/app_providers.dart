// P04 – Uygulama geneli provider'lar
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ekranın altında kısa süre görünen mesaj.
///
/// Bilerek `const` değildir: aynı metin art arda iki kez gelirse ikisi de
/// yeni mesaj sayılır ve gösterilir.
class AppMessage {
  AppMessage(this.text);

  final String text;
}

/// Provider'lar SnackBar açamaz. Mesajı buraya yazar, `BorsaLigApp` gösterir.
final messageProvider = NotifierProvider<MessageNotifier, AppMessage?>(
  MessageNotifier.new,
);

class MessageNotifier extends Notifier<AppMessage?> {
  @override
  AppMessage? build() => null;

  void show(String text) => state = AppMessage(text);
}

/// Uygulama önde mi? Arkadayken periyodik istek atılmaz (P05), öne gelince
/// yetkiler yenilenir.
final appActiveProvider = NotifierProvider<AppActiveNotifier, bool>(
  AppActiveNotifier.new,
);

class AppActiveNotifier extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(
      onStateChange: (lifecycle) => state =
          lifecycle != AppLifecycleState.paused &&
          lifecycle != AppLifecycleState.hidden,
    );
    ref.onDispose(listener.dispose);
    return true;
  }
}
