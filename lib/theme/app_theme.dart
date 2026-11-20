import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // SinPlay Dark Fantasy Theme (Obsidian Black & Velvet Smoke)
  static const Color night = Color(0xFF08060E);
  static const Color nightSoft = Color(0xFF0F0B18);
  static const Color panel = Color(0xFF150E22);
  static const Color panelElevated = Color(0xFF1D142E);
  static const Color cardDark = Color(0xFF120C1C);

  // Royal Champagne Gold (Buttons, Highlights, Borders, Badges)
  static const Color gold = Color(0xFFF3B368);
  static const Color goldSoft = Color(0xFFFBE4BA);
  static const Color goldBright = Color(0xFFF8CB88);
  static const Color goldDark = Color(0xFFC77E2A);
  static const Color goldText = Color(0xFF1E0F02);

  // Seductive Magenta & Crimson Accents
  static const Color crimson = Color(0xFFFF2A66);
  static const Color crimsonDeep = Color(0xFF9E0B38);
  static const Color crimsonBright = Color(0xFFFF4D85);

  // Dark Fantasy Violet & Velvet Ambiance
  static const Color violet = Color(0xFF8E2DE2);
  static const Color violetGlow = Color(0xFFA855F7);
  static const Color violetDark = Color(0xFF240B36);

  // Clean Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFA69EB2);
  static const Color textDim = Color(0xFF6B627A);

  // Signature Gradients
  static const LinearGradient sinPlayGold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFCE1AF), Color(0xFFE59840), Color(0xFFC77E2A)],
  );

  static const LinearGradient sinPlayPurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF3B1252), Color(0xFF1D0929)],
  );

  static const LinearGradient flameDating = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFF2A66), Color(0xFFE59840)],
  );

  static const LinearGradient royalGold = sinPlayGold;
  static const LinearGradient velvetCrimson = flameDating;
  static const LinearGradient nightNeon = sinPlayPurple;
  static const LinearGradient goldChampagne = sinPlayGold;
  static const LinearGradient goldGradient = sinPlayGold;
}

class AppTheme {
  static String get fontFamily => GoogleFonts.plusJakartaSans().fontFamily!;

  /// Editorial Serif Display Typography for high-end luxury romance titles
  static TextStyle displayHeading(double size, {Color? color, FontWeight? weight, double? letterSpacing}) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        color: color ?? AppColors.goldSoft,
        fontWeight: weight ?? FontWeight.w700,
        letterSpacing: letterSpacing ?? 1.2,
        height: 1.1,
      );

  static TextStyle heading(double size, {Color? color, FontWeight? weight, double? letterSpacing}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        fontWeight: weight ?? FontWeight.w700,
        letterSpacing: letterSpacing ?? -0.3,
      );

  static TextStyle body(double size, {Color? color, FontWeight? weight, double? height}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        fontWeight: weight ?? FontWeight.w400,
        height: height ?? 1.45,
        letterSpacing: 0.1,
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
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: heading(18, color: AppColors.textPrimary),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panelElevated,
        labelStyle: body(14, color: AppColors.textMuted),
        hintStyle: body(14, color: AppColors.textDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
      ),
    );
  }
}
