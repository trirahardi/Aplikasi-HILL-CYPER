import 'package:flutter/material.dart';

/// Color tokens and Material 3 theme for the "Cyber Emerald Glass" design system.
class CyberEmeraldColors {
  CyberEmeraldColors._();

  // Deep Navy-Emerald Canvas
  static const Color bgTop = Color(0xFF06131F);
  static const Color bgMid = Color(0xFF0A192F);
  static const Color bgBottom = Color(0xFF071A1E);

  // Ambient Orbs
  static const Color orbEmerald = Color(0xFF10B981);
  static const Color orbCyan = Color(0xFF38BDF8);
  static const Color orbTeal = Color(0xFF14B8A6);

  // Glass Surfaces
  static const Color glassFill = Color(0x14FFFFFF); // ~8% white
  static const Color glassFillStrong = Color(0x1FFFFFFF); // ~12% white
  static const Color glassBorder = Color(0x29FFFFFF); // ~16% white
  static const Color glassInnerCell = Color(0x66020617); // dark frosted cell

  // Brand Accents
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldLight = Color(0xFF6EE7B7);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color onPrimary = Color(0xFF022C22);

  // Semantic Status
  static const Color validBg = Color(0x3310B981);
  static const Color validText = Color(0xFF6EE7B7);
  static const Color errorBg = Color(0x33F43F5E);
  static const Color errorText = Color(0xFFFDA4AF);
  static const Color warningBg = Color(0x33F59E0B);
  static const Color warningText = Color(0xFFFCD34D);

  // Text
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xB8E2E8F0);
  static const Color textMuted = Color(0xFF94A3B8);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgTop, bgMid, bgBottom],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald, cyan],
  );
}

class CyberEmeraldTheme {
  CyberEmeraldTheme._();

  static const TextStyle monoStyle = TextStyle(
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData get themeData {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: CyberEmeraldColors.bgTop,
      colorScheme: const ColorScheme.dark(
        primary: CyberEmeraldColors.emerald,
        onPrimary: CyberEmeraldColors.onPrimary,
        secondary: CyberEmeraldColors.cyan,
        onSecondary: CyberEmeraldColors.onPrimary,
        surface: CyberEmeraldColors.bgMid,
        onSurface: CyberEmeraldColors.textPrimary,
        error: Color(0xFFFB7185),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: CyberEmeraldColors.textPrimary,
        displayColor: CyberEmeraldColors.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF0F2937),
        contentTextStyle: const TextStyle(
          color: CyberEmeraldColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: CyberEmeraldColors.glassBorder),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
