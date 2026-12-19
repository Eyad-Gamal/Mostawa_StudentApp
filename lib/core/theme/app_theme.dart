import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'mostawa_theme_extension.dart';

/// Builds Light and Dark [ThemeData] paired with Plus Jakarta Sans (EN) and Cairo (AR).
class AppTheme {
  AppTheme._();

  static TextTheme _buildTextTheme({
    required TextTheme base,
    required bool isArabic,
    required Color headingColor,
    required Color bodyColor,
  }) {
    final fontTheme = isArabic
        ? GoogleFonts.cairoTextTheme(base)
        : GoogleFonts.plusJakartaSansTextTheme(base);

    return fontTheme.copyWith(
      headlineLarge: fontTheme.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.4,
      ),
      headlineMedium: fontTheme.headlineMedium?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.3,
      ),
      headlineSmall: fontTheme.headlineSmall?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: headingColor,
      ),
      titleLarge: fontTheme.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: headingColor,
      ),
      titleMedium: fontTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: headingColor,
      ),
      titleSmall: fontTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      bodyLarge: fontTheme.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: bodyColor,
      ),
      bodyMedium: fontTheme.bodyMedium?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: bodyColor,
      ),
      bodySmall: fontTheme.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: bodyColor,
      ),
      labelLarge: fontTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
    );
  }

  static ThemeData light(Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base: base.textTheme,
      isArabic: isArabic,
      headingColor: AppColors.lightHeading,
      bodyColor: AppColors.lightBody,
    );

    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      primaryColor: AppColors.primaryRoyal,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryRoyal,
        secondary: AppColors.primaryCyan,
        surface: AppColors.lightBackground,
        error: AppColors.dangerFg,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.lightBody,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightHeading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.lightHeading),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.lightMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightInputBorder, width: 1.15),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primarySky, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dangerFg, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dangerFg, width: 1.6),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      extensions: const [MostawaThemeExtension.light],
    );
  }

  static ThemeData dark(Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base: base.textTheme,
      isArabic: isArabic,
      headingColor: AppColors.darkHeading,
      bodyColor: AppColors.darkBody,
    );

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      primaryColor: AppColors.primarySky,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primarySky,
        secondary: AppColors.primaryCyan,
        surface: AppColors.darkCard,
        error: AppColors.dangerFgDark,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.darkBody,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkHeading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.darkHeading),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSoftSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryCyan, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dangerFgDark, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dangerFgDark, width: 1.6),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      extensions: const [MostawaThemeExtension.dark],
    );
  }
}
