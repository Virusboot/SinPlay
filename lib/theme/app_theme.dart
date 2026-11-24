import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Refined neutral palette with champagne gold accent (Unslopped & Quiet Chrome)
class AppColors {
  // Neutral Ramp (Warm Obsidian & Slate)
  static const Color night = Color(0xFF0A090D);
  static const Color nightSoft = Color(0xFF100E14);
  static const Color panel = Color(0xFF15131B);
  static const Color panelElevated = Color(0xFF1D1924);
  static const Color cardDark = Color(0xFF14121A);

  // Quiet Hairlines
  static const Color hairline = Color(0x18FFFFFF); // ~9% white opacity
  static const Color hairlineStrong = Color(0x28FFFFFF); // ~16% white opacity

  // Single Accent: Champagne Gold (Used sparingly for primary action & active states)
  static const Color gold = Color(0xFFD4AF7A);
  static const Color goldSoft = Color(0xFFE8CFAC);
  static const Color goldBright = Color(0xFFE6C495);
  static const Color goldDark = Color(0xFF9E7B47);
  static const Color goldText = Color(0xFF140F08);

  // Subtle Semantics (Muted, not neon)
  static const Color crimson = Color(0xFFD94868);
  static const Color crimsonDeep = Color(0xFF821F37);
  static const Color crimsonBright = Color(0xFFE65C7B);

  static const Color violet = Color(0xFF7C5C9E);
  static const Color violetGlow = Color(0xFF9B7BC2);
  static const Color violetDark = Color(0xFF1C1328);

  // Three Text Roles from Neutral Ramp
  static const Color textPrimary = Color(0xFFF0ECF4);
  static const Color textMuted = Color(0xFFA6A0AF);
  static const Color textDim = Color(0xFF767080);

  // Subtle tonal shift gradient (no hue jumps)
  static const LinearGradient sinPlayGold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFDEC196), Color(0xFFC79E66)],
  );

  static const LinearGradient sinPlayPurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF221A2E), Color(0xFF14101D)],
  );

  static const LinearGradient flameDating = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF8B2B43), Color(0xFF421526)],
  );

  static const LinearGradient royalGold = sinPlayGold;
  static const LinearGradient velvetCrimson = flameDating;
  static const LinearGradient nightNeon = sinPlayPurple;
  static const LinearGradient goldChampagne = sinPlayGold;
  static const LinearGradient goldGradient = sinPlayGold;
}

class AppTheme {
  static String get fontFamily => GoogleFonts.manrope().fontFamily!;

  /// Luxury Bodoni Moda Editorial Serif Display Typography for hero title (italic accents)
  static TextStyle displayHeading(double size, {Color? color, FontWeight? weight, double? letterSpacing, FontStyle? fontStyle}) =>
      GoogleFonts.bodoniModa(
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        fontWeight: weight ?? FontWeight.w400,
        fontStyle: fontStyle ?? FontStyle.italic,
        letterSpacing: letterSpacing ?? 0.2,
        height: 1.15,
      );

  static TextStyle heading(double size, {Color? color, FontWeight? weight, double? letterSpacing}) =>
      GoogleFonts.manrope(
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        fontWeight: weight ?? FontWeight.w700,
        letterSpacing: letterSpacing ?? -0.2,
      );

  static TextStyle body(double size, {Color? color, FontWeight? weight, double? height}) =>
      GoogleFonts.manrope(
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        fontWeight: weight ?? FontWeight.w400,
        height: height ?? 1.45,
        letterSpacing: 0.0,
      );

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.night,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.crimson,
        surface: AppColors.panel,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: heading(17, color: AppColors.textPrimary),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panelElevated,
        labelStyle: body(14, color: AppColors.textMuted),
        hintStyle: body(14, color: AppColors.textDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.goldText
              : AppColors.textDim,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.gold
              : AppColors.panelElevated,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.panelElevated,
        contentTextStyle: body(14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
    );
  }
}
