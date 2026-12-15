import 'package:flutter/material.dart';

/// Semantic color tokens for the Hill Cipher precision-utility design system.
/// Designed around tactile neutral surfaces, crisp 1px hairlines, and restrained
/// mathematical accents — avoiding neon gradients or glassmorphism clutter.
class AppPalette extends ThemeExtension<AppPalette> {
  final Color canvas;
  final Color surface;
  final Color surfaceRecessed;
  final Color border;
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color primaryActionBg;
  final Color primaryActionFg;
  final Color accent;
  final Color accentSubtle;

  final Color validBg;
  final Color validFg;
  final Color validBorder;

  final Color errorBg;
  final Color errorFg;
  final Color errorBorder;

  final Color warningBg;
  final Color warningFg;
  final Color warningBorder;

  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceRecessed,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryActionBg,
    required this.primaryActionFg,
    required this.accent,
    required this.accentSubtle,
    required this.validBg,
    required this.validFg,
    required this.validBorder,
    required this.errorBg,
    required this.errorFg,
    required this.errorBorder,
    required this.warningBg,
    required this.warningFg,
    required this.warningBorder,
  });

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF6F6F3),
    surface: Color(0xFFFFFFFF),
    surfaceRecessed: Color(0xFFF1F1EC),
    border: Color(0xFFE5E5DF),
    borderStrong: Color(0xFFD0D0C8),
    textPrimary: Color(0xFF141413),
    textSecondary: Color(0xFF4D4D48),
    textMuted: Color(0xFF82827B),
    primaryActionBg: Color(0xFF141413),
    primaryActionFg: Color(0xFFFFFFFF),
    accent: Color(0xFF1D4ED8),
    accentSubtle: Color(0xFFEFF4FF),
    validBg: Color(0xFFF2FBF5),
    validFg: Color(0xFF166534),
    validBorder: Color(0xFFBBF7D0),
    errorBg: Color(0xFFFEF2F2),
    errorFg: Color(0xFFB91C1C),
    errorBorder: Color(0xFFFECACA),
    warningBg: Color(0xFFFFFBEB),
    warningFg: Color(0xFF92400E),
    warningBorder: Color(0xFFFDE68A),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF0E0F11),
    surface: Color(0xFF16181C),
    surfaceRecessed: Color(0xFF101215),
    border: Color(0xFF262930),
    borderStrong: Color(0xFF383C46),
    textPrimary: Color(0xFFF4F4F2),
    textSecondary: Color(0xFFB4B6BC),
    textMuted: Color(0xFF7B7E87),
    primaryActionBg: Color(0xFFF4F4F2),
    primaryActionFg: Color(0xFF0E0F11),
    accent: Color(0xFF60A5FA),
    accentSubtle: Color(0xFF172133),
    validBg: Color(0xFF0F2418),
    validFg: Color(0xFF6EE7B7),
    validBorder: Color(0xFF1D4D33),
    errorBg: Color(0xFF2A1416),
    errorFg: Color(0xFFFCA5A5),
    errorBorder: Color(0xFF5C2328),
    warningBg: Color(0xFF291F0F),
    warningFg: Color(0xFFFCD34D),
    warningBorder: Color(0xFF574019),
  );

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRecessed,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primaryActionBg,
    Color? primaryActionFg,
    Color? accent,
    Color? accentSubtle,
    Color? validBg,
    Color? validFg,
    Color? validBorder,
    Color? errorBg,
    Color? errorFg,
    Color? errorBorder,
    Color? warningBg,
    Color? warningFg,
    Color? warningBorder,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRecessed: surfaceRecessed ?? this.surfaceRecessed,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primaryActionBg: primaryActionBg ?? this.primaryActionBg,
      primaryActionFg: primaryActionFg ?? this.primaryActionFg,
      accent: accent ?? this.accent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      validBg: validBg ?? this.validBg,
      validFg: validFg ?? this.validFg,
      validBorder: validBorder ?? this.validBorder,
      errorBg: errorBg ?? this.errorBg,
      errorFg: errorFg ?? this.errorFg,
      errorBorder: errorBorder ?? this.errorBorder,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      warningBorder: warningBorder ?? this.warningBorder,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRecessed: Color.lerp(surfaceRecessed, other.surfaceRecessed, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primaryActionBg: Color.lerp(primaryActionBg, other.primaryActionBg, t)!,
      primaryActionFg: Color.lerp(primaryActionFg, other.primaryActionFg, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
      validBg: Color.lerp(validBg, other.validBg, t)!,
      validFg: Color.lerp(validFg, other.validFg, t)!,
      validBorder: Color.lerp(validBorder, other.validBorder, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      errorFg: Color.lerp(errorFg, other.errorFg, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  AppTheme._();

  static const TextStyle mono = TextStyle(
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData get light => _build(AppPalette.light, Brightness.light);
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final base = brightness == Brightness.light
        ? ThemeData.light(useMaterial3: true)
        : ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: p.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: p.primaryActionBg,
        onPrimary: p.primaryActionFg,
        secondary: p.accent,
        onSecondary: Colors.white,
        error: p.errorFg,
        onError: Colors.white,
        surface: p.surface,
        onSurface: p.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: p.textPrimary,
        displayColor: p.textPrimary,
      ),
      dividerColor: p.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.textPrimary,
        contentTextStyle: TextStyle(
          color: p.primaryActionFg,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
      ),
      extensions: [p],
    );
  }
}
