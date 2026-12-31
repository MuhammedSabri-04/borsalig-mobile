// P03 – Tema, P09 – bildirim rozeti
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Açık ve koyu tema. Renk, yazı ve ölçüler 05 bölüm 2–4'ten.
abstract final class AppTheme {
  static const _body = 'SofiaSans';
  static const _condensed = 'SofiaSansExtraCondensed';
  static const _radius = BorderRadius.all(Radius.circular(4));

  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B4A58),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF0B4A58),
      onSecondary: Color(0xFFFFFFFF),
      error: Color(0xFFA8231C),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0C2127),
      onSurfaceVariant: Color(0xFF4E656C),
      outline: Color(0xFF7F969C),
      outlineVariant: Color(0xFFCFDBDE),
    ),
    AppColors.light,
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8CC4D1),
      onPrimary: Color(0xFF07343F),
      secondary: Color(0xFF8CC4D1),
      onSecondary: Color(0xFF07343F),
      error: Color(0xFFFF9A91),
      onError: Color(0xFF0C1B20),
      surface: Color(0xFF0C1B20),
      onSurface: Color(0xFFE6EEF0),
      onSurfaceVariant: Color(0xFFA3B7BD),
      outline: Color(0xFF6F878E),
      outlineVariant: Color(0xFF2A424A),
    ),
    AppColors.dark,
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    final text = _textTheme;
    final buttonShape = const RoundedRectangleBorder(borderRadius: _radius);
    const buttonSize = Size(48, 52);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16);

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: _radius,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: _body,
      textTheme: text,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.band,
        foregroundColor: colors.onBand,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineMedium!.copyWith(color: colors.onBand),
        iconTheme: IconThemeData(color: colors.onBand, size: 26),
        actionsIconTheme: IconThemeData(color: colors.onBand, size: 26),
        // Bant koyu olduğu için durum çubuğunun simgeleri açık renktir.
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: colors.accent,
        textColor: colors.onAccent,
        textStyle: _text(12, FontWeight.w700),
        largeSize: 18,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        contentPadding: const EdgeInsets.all(14),
        hintStyle: text.bodyLarge!.copyWith(color: scheme.onSurfaceVariant),
        helperStyle: text.bodySmall!.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: text.bodySmall!.copyWith(color: scheme.error),
        helperMaxLines: 3,
        errorMaxLines: 3,
        enabledBorder: border(scheme.outline, 1.5),
        disabledBorder: border(scheme.outlineVariant, 1.5),
        focusedBorder: border(scheme.primary, 2),
        errorBorder: border(scheme.error, 1.5),
        focusedErrorBorder: border(scheme.error, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.surface,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) =>
              IconThemeData(size: 24, color: _menuColor(scheme, states)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: _menuColor(scheme, states),
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium!.copyWith(color: scheme.surface),
        shape: buttonShape,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: buttonShape,
        titleTextStyle: text.headlineMedium!.copyWith(color: scheme.onSurface),
        contentTextStyle: text.bodyLarge!.copyWith(color: scheme.onSurface),
      ),
    );
  }

  static Color _menuColor(ColorScheme scheme, Set<WidgetState> states) =>
      states.contains(WidgetState.selected)
      ? scheme.primary
      : scheme.onSurfaceVariant;

  static final TextTheme _textTheme = TextTheme(
    displayLarge: _title(50, FontWeight.w800),
    displayMedium: _title(40, FontWeight.w800),
    displaySmall: _title(32, FontWeight.w800),
    headlineMedium: _title(26, FontWeight.w800),
    headlineSmall: _title(24, FontWeight.w700),
    titleLarge: _title(20, FontWeight.w700),
    titleMedium: _text(18, FontWeight.w700),
    titleSmall: _text(16, FontWeight.w700),
    bodyLarge: _text(16, FontWeight.w400),
    bodyMedium: _text(15, FontWeight.w400),
    bodySmall: _text(14, FontWeight.w400),
    labelLarge: _text(16, FontWeight.w700),
    labelMedium: _text(14, FontWeight.w700),
    labelSmall: _text(13, FontWeight.w400),
  );

  static TextStyle _title(double size, FontWeight weight) =>
      _style(_condensed, size, weight, 1.05);

  static TextStyle _text(double size, FontWeight weight) =>
      _style(_body, size, weight, 1.35);

  static TextStyle _style(
    String family,
    double size,
    FontWeight weight,
    double height,
  ) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: 0,
    // Rakamlar eşit genişlikte: yenilenen fiyat ve tutar satırı oynatmaz.
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
