// P10 – Girişten ana sayfaya geçişin durumu
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Karşılanacak kullanıcının adı, geçiş oynamıyorken null. Sadece giriş ve
/// kayıt başlatır, otomatik giriş başlatmaz (FR-MOB-16).
final welcomeProvider = NotifierProvider<WelcomeNotifier, String?>(
  WelcomeNotifier.new,
);

class WelcomeNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void start(String displayName) => state = displayName;

  void clear() => state = null;
}

/// Örtünün başladığı ve indiği yerler.
final welcomeAnchorsProvider = Provider<WelcomeAnchors>(
  (ref) => WelcomeAnchors(),
);

/// `GlobalKey`, widget'ı uygulamanın her yerinden buldurur. Ekrandaki yeri
/// böyle okunur. Aynı anahtar aynı anda iki widget'a verilemez.
class WelcomeAnchors {
  /// Login'deki kullanıcı çubuğu.
  final loginBar = GlobalKey();

  /// Ana sayfada lig sırasındaki kendi satırı.
  final rankRow = GlobalKey();

  /// Ana sayfada okunmuş kişisel portföy bölümü.
  final portfolio = GlobalKey();
}
