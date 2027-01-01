// P10 – Girişten ana sayfaya geçiş
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Uygulamanın üstündeki karşılama örtüsü (FR-MOB-16): kullanıcının kehribar
/// çubuğu ekranı kaplar, adını yazar ve ana sayfadaki yerine iner. Ana sayfa
/// altında açılır, istekleri beklemez.
class WelcomeTransition extends ConsumerStatefulWidget {
  const WelcomeTransition({super.key, required this.child});

  /// Testlerin örtünün yerini okuması için.
  @visibleForTesting
  static const coverKey = ValueKey('welcome-cover');

  /// Uygulamanın sayfaları.
  final Widget child;

  @override
  ConsumerState<WelcomeTransition> createState() => _WelcomeTransitionState();
}

/// `AnimationController` verilen sürede 0'dan 1'e giden bir sayaçtır, her
/// karede dinleyenleri çağırır. `vsync` ekran görünmüyorken onu durdurur.
class _WelcomeTransitionState extends ConsumerState<WelcomeTransition>
    with SingleTickerProviderStateMixin {
  static const _curve = Cubic(.6, 0, .15, 1);

  // Saniye: kaplama 0–0,5, bekleme 0,5–1,7, iniş 1,7–2,3.
  static const _total = 2.3;
  static const _cover = Interval(0, 0.5 / _total, curve: _curve);
  static const _landing = Interval(1.7 / _total, 1, curve: _curve);
  static const _textIn = Interval(0.3 / _total, 0.5 / _total);
  static const _textOut = Interval(1.7 / _total, 1.85 / _total);

  /// İnişin sonunda örtü solar, altındaki satır görünür.
  static const _coverOut = Interval(2.1 / _total, 1);

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2300),
  );

  Rect _start = Rect.zero;

  /// İniş başlayınca okunur, ana sayfanın bölümleri o zamana kadar gelir.
  Rect? _end;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(() {
        if (_end == null && _controller.value >= _landing.begin) {
          _end = _landingRect();
        }
      })
      ..addStatusListener((status) {
        if (status.isCompleted) _clear();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() => ref.read(welcomeProvider.notifier).clear();

  /// Durum değişmeden önce çağrılır: Login daha ekrandadır.
  void _onWelcome(String? name) {
    if (name == null) {
      _controller.stop();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _clear();
      return;
    }
    _start = _loginBarRect();
    _end = null;
    _controller.forward(from: 0);
  }

  Rect _loginBarRect() {
    final bar = ref.read(welcomeAnchorsProvider).loginBar.currentContext;
    // Kayıt açıkken Login altında durur ama görünmez.
    final isVisible = bar != null && (ModalRoute.of(bar)?.isCurrent ?? false);
    return isVisible
        ? _rectOf(bar)
        : Rect.fromLTWH(0, 0, MediaQuery.sizeOf(context).width, 0);
  }

  Rect _landingRect() {
    final anchors = ref.read(welcomeAnchorsProvider);
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    for (final anchor in [anchors.rankRow, anchors.portfolio]) {
      final target = anchor.currentContext;
      if (target == null) continue;
      final rect = _rectOf(target).intersect(screen);
      if (rect.width > 0 && rect.height > 0) return rect;
    }
    return Rect.fromLTWH(
      0,
      0,
      screen.width,
      MediaQuery.paddingOf(context).top + AppTopBar.height,
    );
  }

  /// Widget'ın ekrandaki yeri.
  Rect _rectOf(BuildContext target) {
    final box = target.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(welcomeProvider, (_, name) => _onWelcome(name))
      // Geçiş sürerken oturum biterse Login görünmeli.
      ..listen(currentUserProvider, (_, user) {
        if (user == null && ref.read(welcomeProvider) != null) _clear();
      });
    final name = ref.watch(welcomeProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (name != null)
          // Altındaki sayfa örtü kalkana kadar okunmaz ve dokunulmaz.
          BlockSemantics(
            child: Semantics(
              label: 'Hoş geldin, $name',
              liveRegion: true,
              excludeSemantics: true,
              child: AbsorbPointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _overlay(context, name),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _overlay(BuildContext context, String name) {
    final colors = AppColors.of(context);
    final now = _controller.value;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final end = _end;
    final rect = end == null
        ? Rect.lerp(_start, screen, _cover.transform(now))!
        : Rect.lerp(screen, end, _landing.transform(now))!;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: rect,
          child: ColoredBox(
            key: WelcomeTransition.coverKey,
            color: colors.accent.withValues(
              alpha: 1 - _coverOut.transform(now),
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: _textIn.transform(now) * (1 - _textOut.transform(now)),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Align(
                  alignment: Alignment.centerLeft,
                  // `Scaffold` dışında yazı biçimini `Material` verir.
                  child: Material(
                    type: MaterialType.transparency,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: screen.width - 56,
                        ),
                        child: Text(
                          'Hoş geldin, $name',
                          style: Theme.of(context).textTheme.displayMedium!
                              .copyWith(color: colors.onAccent),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
