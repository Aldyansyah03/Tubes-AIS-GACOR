import 'package:flutter/material.dart';

// ── Taste-Skill v2: Brief read ──────────────────────────────────────────────
// Brief: Telkomsel carrier app · B2C · Indonesian audience
// Vibe: Operational, trustworthy, slightly premium
// Direction: Dark hero panels + clean white card surfaces
// Accent: Single accent — Telkomsel red (#D90818)
// Shape: All-soft (radius 12-16), no pill-CTA except status badges
// Motion: Subtle fade + slide, no bounce, no scroll listeners
// Anti-slop applied: no purple gradients, no mesh blobs, no version footers

class AppColors {
  // Primary accent — one color, used consistently
  static const primary = Color(0xFFD90818);
  static const primaryDark = Color(0xFFAA0612);
  static const primaryLight = Color(0xFFFF2233);
  static const primarySoft = Color(0xFFFFF0F1);

  // Ink (hero panels, dark surfaces)
  static const ink = Color(0xFF0F1520);
  static const ink2 = Color(0xFF162032);
  static const inkCard = Color(0xFF1A2840);

  static const white = Colors.white;

  // Neutral scale — warm-leaning grey, not pure
  static const n50 = Color(0xFFF7F8FA);
  static const n100 = Color(0xFFEEF0F4);
  static const n200 = Color(0xFFDDE1E8);
  static const n300 = Color(0xFFC4CAD4);
  static const n400 = Color(0xFF8E98A8);
  static const n500 = Color(0xFF68768A);
  static const n600 = Color(0xFF4A5568);
  static const n700 = Color(0xFF323D4E);
  static const n800 = Color(0xFF1E2736);
  static const n900 = Color(0xFF111827);

  // Semantic — desaturated, not loud
  static const success = Color(0xFF0D9966);
  static const warning = Color(0xFFCA7F0A);
  static const error = Color(0xFFCC2222);
  static const info = Color(0xFF1D64C8);

  // Health status — only used for signal/network indicators
  static const excellent = Color(0xFF0D9966);
  static const good = Color(0xFF4A9B0C);
  static const fair = Color(0xFFCA7F0A);
  static const poor = Color(0xFFD95A1A);
  static const critical = Color(0xFFCC2222);

  // Page background + surfaces — off-white, not pure #FFF
  static const background = Color(0xFFF4F6F9);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E7EF);
  static const borderStrong = Color(0xFFC8D0DC);

  static Color healthColor(String status) {
    switch (status) {
      case 'excellent': return excellent;
      case 'good': return good;
      case 'fair': return fair;
      case 'poor': return poor;
      case 'critical': return critical;
      default: return n400;
    }
  }

  // Compatibility aliases (used in existing screens)
  static const gray50 = n50;
  static const gray100 = n100;
  static const gray200 = n200;
  static const gray300 = n300;
  static const gray400 = n400;
  static const gray500 = n500;
  static const gray600 = n600;
  static const gray700 = n700;
  static const gray800 = n800;
  static const gray900 = n900;
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.ink,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
      // Typography: use system font, tight line-heights
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
        displayMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        headlineLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(height: 1.5),
        bodySmall: TextStyle(height: 1.4),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.n900,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Color(0x14000000),
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.n900,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: AppColors.n700, size: 22),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.n800,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          side: const BorderSide(color: AppColors.border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.n50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: const TextStyle(color: AppColors.n400, fontSize: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.n400,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
