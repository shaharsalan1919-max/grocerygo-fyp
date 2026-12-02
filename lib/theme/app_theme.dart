import 'package:flutter/material.dart';

/// App-wide color palette (60% warm cream, 30% white/stone cards, 10% orange & green).
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFFFBF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF5ECE6);
  static const Color surfaceTint = Color(0xFFFBF1EB);

  static const Color primary = Color(0xFFE84C22);
  static const Color primaryDeep = Color(0xFFC43814);
  static const Color primarySoft = Color(0xFFFDE6DE);

  static const Color success = Color(0xFF1E8E5A);
  static const Color successDeep = Color(0xFF156D43);
  static const Color successSoft = Color(0xFFE5F6ED);

  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFC62828);

  static const Color border = Color(0xFFEBE0D7);
  static const Color borderStrong = Color(0xFFD8C6B8);

  static const Color textPrimary = Color(0xFF1C1815);
  static const Color textSecondary = Color(0xFF574E47);
  static const Color textMuted = Color(0xFF695F57);

  static const Color ratingAmber = Color(0xFFD97706);
  static const Color mapBase = Color(0xFFF5ECE4);
  static const Color mapPark = Color(0xFFDFEFE1);
  static const Color mapWater = Color(0xFFD9EAF5);
  static const Color mapRoad = Color(0xFFFFFFFF);
}

class AppRadii {
  AppRadii._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0D2C1608),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> floatingNav = [
    BoxShadow(
      color: Color(0x1F2C1608),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x40E84C22),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

class AppTextStyles {
  AppTextStyles._();

  static const List<String> _fontFallback = [
    'Plus Jakarta Sans',
    'DM Sans',
    'Inter',
    'SF Pro Display',
    'Segoe UI',
    'Roboto',
  ];

  static const TextStyle eyebrow = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.3,
    height: 1.2,
    color: AppColors.primaryDeep,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.9,
    height: 1.12,
    color: AppColors.textPrimary,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.textPrimary,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.25,
    height: 1.25,
    color: AppColors.textPrimary,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w500,
    height: 1.48,
    color: AppColors.textSecondary,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.42,
    color: AppColors.textSecondary,
    fontFamilyFallback: _fontFallback,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.textPrimary,
    fontFamilyFallback: _fontFallback,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.success,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    ),
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
    ),
  );
}
