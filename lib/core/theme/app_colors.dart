// P03 – Uygulama renkleri
import 'package:flutter/material.dart';

/// `ColorScheme`'e sığmayan renkler (05 bölüm 2).
///
/// `ThemeExtension`, temaya kendi alanlarımızı ekleme yoludur. Widget içinde
/// `AppColors.of(context)` ile okunur, açık ve koyu tema kendi değerini verir.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.band,
    required this.accentOnSurface,
    required this.surfaceSoft,
    required this.skeleton,
    required this.choiceLine,
    required this.profit,
    required this.loss,
    required this.badgeGreen,
    required this.onBadgeGreen,
    required this.badgeYellow,
    required this.onBadgeYellow,
    required this.badgeRed,
    required this.onBadgeRed,
    required this.badgeGray,
    required this.onBadgeGray,
    required this.marketBist,
    required this.marketNasdaq,
    required this.marketCrypto,
    required this.marketFx,
  });

  static const light = AppColors(
    band: Color(0xFF0B4A58),
    accentOnSurface: Color(0xFFD9820F),
    surfaceSoft: Color(0xFFE9F0F1),
    skeleton: Color(0xFFD5E1E3),
    choiceLine: Color(0xFFA9BCC1),
    profit: Color(0xFF0A6B3D),
    loss: Color(0xFFA8231C),
    badgeGreen: Color(0xFFDDF1E5),
    onBadgeGreen: Color(0xFF0A6B3D),
    badgeYellow: Color(0xFFFFEBCB),
    onBadgeYellow: Color(0xFF7A4A00),
    badgeRed: Color(0xFFFBE3E1),
    onBadgeRed: Color(0xFFA8231C),
    badgeGray: Color(0xFFE9F0F1),
    onBadgeGray: Color(0xFF4E656C),
    marketBist: Color(0xFF0B4A58),
    marketNasdaq: Color(0xFF8A5A1F),
    marketCrypto: Color(0xFFE08A1E),
    marketFx: Color(0xFF8FB6BE),
  );

  static const dark = AppColors(
    band: Color(0xFF07343F),
    accentOnSurface: Color(0xFFFFC36B),
    surfaceSoft: Color(0xFF152A31),
    skeleton: Color(0xFF213B43),
    choiceLine: Color(0xFF3B555E),
    profit: Color(0xFF6FCF97),
    loss: Color(0xFFFF9A91),
    badgeGreen: Color(0xFF123A27),
    onBadgeGreen: Color(0xFF8FE0B2),
    badgeYellow: Color(0xFF43300F),
    onBadgeYellow: Color(0xFFFFD08A),
    badgeRed: Color(0xFF4A1F1C),
    onBadgeRed: Color(0xFFFFB4AD),
    badgeGray: Color(0xFF1D343B),
    onBadgeGray: Color(0xFFA3B7BD),
    marketBist: Color(0xFF4C93A5),
    marketNasdaq: Color(0xFFB9834A),
    marketCrypto: Color(0xFFE08A1E),
    marketFx: Color(0xFFC9DEE2),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  final Color band;
  final Color accentOnSurface;
  final Color surfaceSoft;
  final Color skeleton;
  final Color choiceLine;
  final Color profit;
  final Color loss;
  final Color badgeGreen;
  final Color onBadgeGreen;
  final Color badgeYellow;
  final Color onBadgeYellow;
  final Color badgeRed;
  final Color onBadgeRed;
  final Color badgeGray;
  final Color onBadgeGray;
  final Color marketBist;
  final Color marketNasdaq;
  final Color marketCrypto;
  final Color marketFx;

  // Aşağıdakiler iki temada aynıdır.
  Color get onBand => const Color(0xFFFFFFFF);
  Color get onBandSoft => const Color(0xFFC9DEE2);
  Color get accent => const Color(0xFFFFC36B);
  Color get onAccent => const Color(0xFF0C2127);
  Color get profitOnAccent => const Color(0xFF075431);
  Color get lossOnAccent => const Color(0xFFA8231C);

  /// Giriş ekranındaki 1., 2., 4. ve 5. çubuk. 3. çubuk [accent].
  List<Color> get rankBars => const [
    Color(0xFF2E6C7A),
    Color(0xFF3A7A88),
    Color(0xFF245E6B),
    Color(0xFF33717F),
  ];

  /// Hacim grafiğinde piyasanın rengi. Bilinmeyen kod gri görünür.
  Color marketColor(String code) => switch (code) {
    'BIST' => marketBist,
    'NASDAQ' => marketNasdaq,
    'CRYPTO' => marketCrypto,
    'FX' => marketFx,
    _ => onBadgeGray,
  };

  /// Sıralamada ilk üçün madalya rengi, diğer sıralarda null.
  Color? medalColor(int rank) => switch (rank) {
    1 => const Color(0xFFE3B341),
    2 => const Color(0xFFC3CCD0),
    3 => const Color(0xFFD19A66),
    _ => null,
  };

  // İki hazır palet dışında renk üretilmez, bu yüzden değiştirilecek alan yok.
  @override
  AppColors copyWith() => this;

  // Tema değişirken ara renk hesaplanmaz, yarı yolda diğer palete geçilir.
  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
