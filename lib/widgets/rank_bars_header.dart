// P04 – Çubuklu petrol bant, P10 – kullanıcı çubuğunun anahtarı
import 'dart:async';

import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Açılış ve girişin üst bandı: beş çubukluk sıralama ve uygulama adı.
///
/// Sayfa açılınca kullanıcının kehribar çubuğu üçüncü sıraya çıkar. [busy]
/// iken çubuklar yer değiştirmeyi sürdürür. Cihazda animasyon kapalıysa son
/// hâlinde durur.
class RankBarsHeader extends StatefulWidget {
  const RankBarsHeader({
    super.key,
    this.busy = false,
    this.compact = false,
    this.userBarKey,
  });

  final bool busy;

  /// Yatay telefon: çubuklar çizilmez, sadece uygulama adı kalır.
  final bool compact;

  /// Giriş geçişi kullanıcının çubuğunun yerini bununla bulur.
  final Key? userBarKey;

  @override
  State<RankBarsHeader> createState() => _RankBarsHeaderState();
}

class _RankBarsHeaderState extends State<RankBarsHeader> {
  // Yukarıdan aşağı hangi çubuğun durduğu. 0–3 rakipler, 4 kullanıcı.
  static const _opening = [
    [2, 0, 1, 3, 4],
    [2, 0, 1, 4, 3],
    [0, 2, 1, 4, 3],
    [0, 1, 4, 2, 3],
  ];
  static const _waiting = [
    [1, 0, 2, 4, 3],
    [1, 2, 0, 3, 4],
    [2, 1, 0, 4, 3],
    [0, 1, 4, 2, 3],
  ];
  static const _stepDuration = Duration(milliseconds: 600);

  Timer? _timer;
  int _step = 0;
  List<int> _order = _opening.last;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _stop();
    } else if (_timer == null && _step == 0) {
      _order = _opening.first;
      _start();
    }
  }

  @override
  void didUpdateWidget(RankBarsHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy == oldWidget.busy) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _step = 0;
    if (widget.busy) {
      _start();
    } else {
      _stop();
    }
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(_stepDuration, (_) => setState(_advance));
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _order = _opening.last;
  }

  void _advance() {
    if (widget.busy) {
      _order = _waiting[_step++ % _waiting.length];
    } else {
      _order = _opening[++_step];
      if (_step == _opening.length - 1) _stop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    // AppBar olmadığı için durum çubuğunun rengi burada verilir.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: colors.band,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.compact)
                _RankBars(order: _order, userBarKey: widget.userBarKey),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  28,
                  widget.compact ? 12 : 20,
                  28,
                  widget.compact ? 12 : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BorsaLig',
                      style:
                          (widget.compact
                                  ? text.displaySmall!
                                  : text.displayLarge!)
                              .copyWith(color: colors.onBand),
                    ),
                    if (!widget.compact) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Sanal parayla al sat, arkadaşlarını geç.',
                        style: text.bodyLarge!.copyWith(color: colors.onBand),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Süs olduğu için ekran okuyucudan gizlidir ve yazıları büyümez.
class _RankBars extends StatelessWidget {
  const _RankBars({required this.order, required this.userBarKey});

  static const _user = 4;
  static const _top = 12.0;
  static const _gap = 7.0;
  static const _barHeight = 26.0;
  static const _userHeight = 46.0;

  /// Çubuk genişlikleri, 390 dp'lik ekrana oranla (05 bölüm 11).
  static const _widths = [
    350 / 390,
    306 / 390,
    262 / 390,
    212 / 390,
    164 / 390,
  ];

  final List<int> order;
  final Key? userBarKey;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.withNoTextScaling(
      child: SizedBox(
        height: _top + 4 * _barHeight + _userHeight + 4 * _gap,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              for (var bar = 0; bar < order.length; bar++)
                _positioned(context, bar, constraints.maxWidth),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _positioned(BuildContext context, int bar, double maxWidth) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final row = order.indexOf(bar);
    final isUser = bar == _user;
    // Kullanıcının çubuğu daha yüksektir, altındakileri aşağı iter.
    final isBelowUser = row > order.indexOf(_user);
    final color = isUser ? colors.onAccent : colors.onBand;
    return AnimatedPositioned(
      key: ValueKey(bar),
      duration: const Duration(milliseconds: 450),
      curve: const Cubic(.5, 0, .2, 1),
      top:
          _top +
          row * (_barHeight + _gap) +
          (isBelowUser ? _userHeight - _barHeight : 0),
      left: 0,
      width: maxWidth * _widths[row],
      height: isUser ? _userHeight : _barHeight,
      child: Container(
        key: isUser ? userBarKey : null,
        color: isUser ? colors.accent : colors.rankBars[bar],
        padding: const EdgeInsets.only(left: 28, right: 14),
        child: Row(
          children: [
            Text(
              '${row + 1}',
              style: (isUser ? text.displaySmall! : text.titleLarge!).copyWith(
                color: color,
              ),
            ),
            const Spacer(),
            if (isUser)
              Text('Sen', style: text.labelLarge!.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
