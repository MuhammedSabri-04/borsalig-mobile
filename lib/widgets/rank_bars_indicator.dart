// P03 – Yükleme göstergesi
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Uygulamanın tek göstergesi: sırası değişen üç çubuk (NFR-MOB-11).
///
/// Süs olduğu için ekran okuyucudan gizlidir, yükleme metnini kullanan yer
/// yazar. Cihazda animasyonlar kapalıysa çubuklar hareketsiz durur.
class RankBarsIndicator extends StatefulWidget {
  const RankBarsIndicator({super.key, this.onBand = false});

  /// Petrol bant veya dolu buton üstündeyse çubuklar açık renktir.
  final bool onBand;

  @override
  State<RankBarsIndicator> createState() => _RankBarsIndicatorState();
}

class _RankBarsIndicatorState extends State<RankBarsIndicator>
    with SingleTickerProviderStateMixin {
  static const _width = 24.0;
  static const _barHeight = 5.0;
  static const _step = 8.0;
  static const _widthFactors = [1.0, 0.72, 0.44];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final barColors = widget.onBand
        ? [colors.onBand, colors.accent, colors.onBand]
        : [scheme.primary, colors.accentOnSurface, scheme.primary];

    return ExcludeSemantics(
      child: SizedBox(
        width: _width,
        height: _step * 2 + _barHeight,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Stack(
            children: [
              for (final (index, color) in barColors.indexed)
                _bar(index, color),
            ],
          ),
        ),
      ),
    );
  }

  /// Bir tur üç adımdır. Her adımda çubuk bir alt sıraya iner, sondaki başa
  /// çıkar; genişliği bulunduğu sıraya göre değişir.
  Widget _bar(int index, Color color) {
    final progress = _controller.value * 3;
    final step = progress.floor();
    final t = Curves.easeInOut.transform(
      ((progress - step) / 0.8).clamp(0.0, 1.0),
    );
    final from = (index + step) % 3;
    final to = (from + 1) % 3;
    final row = from + (to - from) * t;
    final factor =
        _widthFactors[from] + (_widthFactors[to] - _widthFactors[from]) * t;
    return Positioned(
      top: row * _step,
      left: 0,
      width: _width * factor,
      height: _barHeight,
      child: ColoredBox(color: color),
    );
  }
}
