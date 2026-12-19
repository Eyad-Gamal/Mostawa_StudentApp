import 'package:flutter/material.dart';

/// Exact Mostawa Figma color tokens (extracted directly from the component sheet SVG)
/// paired with accessible Dark Mode equivalents.
class AppColors {
  AppColors._();

  // Official Figma Brand Palette (#4ADEDE, #1CA7EC, #1AA7EC, #202E97)
  static const Color primaryAqua = Color(0xFF4ADEDE);
  static const Color primaryCyan = Color(0xFF1AA7EC);
  static const Color primarySky = Color(0xFF1CA7EC);
  static const Color primaryRoyal = Color(0xFF1F4FD8);
  static const Color primaryNavy = Color(0xFF202E97);
  static const Color primaryDeep = Color(0xFF202E97);

  // Light Mode Surfaces & Borders
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSoftSurface = Color(0xFFF4F7FE);
  static const Color lightTintSurface = Color(0xFFE6EEFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD2ECFA);
  static const Color lightInputBorder = Color(0xFF8DD3F5);
  static const Color lightHeading = Color(0xFF202E97);
  static const Color lightBody = Color(0xFF1E293B);
  static const Color lightMuted = Color(0xFF64748B);

  // Dark Mode Surfaces & Borders
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSoftSurface = Color(0xFF152036);
  static const Color darkTintSurface = Color(0xFF1B2A47);
  static const Color darkCard = Color(0xFF111A2E);
  static const Color darkBorder = Color(0xFF243656);
  static const Color darkInputBorder = Color(0xFF1CA7EC);
  static const Color darkHeading = Color(0xFFE2E8F0);
  static const Color darkBody = Color(0xFFCBD5E1);
  static const Color darkMuted = Color(0xFF94A3B8);

  // Semantic Colors — Light
  static const Color successBgLight = Color(0xFFE3FCEF);
  static const Color successFg = Color(0xFF18B86E);
  static const Color successBgDark = Color(0xFF123524);
  static const Color successFgDark = Color(0xFF4ADE80);

  static const Color warningBgLight = Color(0xFFFFF0E6);
  static const Color warningFg = Color(0xFFEA7B1C);
  static const Color warningBgDark = Color(0xFF3B2A10);
  static const Color warningFgDark = Color(0xFFFBBF24);

  static const Color infoBgLight = Color(0xFFE1EEFF);
  static const Color infoFg = Color(0xFF1CA7EC);
  static const Color infoBgDark = Color(0xFF172C4F);
  static const Color infoFgDark = Color(0xFF60A5FA);

  static const Color dangerBgLight = Color(0xFFFEECEF);
  static const Color dangerFg = Color(0xFFF34D48);
  static const Color dangerBgDark = Color(0xFF3D161A);
  static const Color dangerFgDark = Color(0xFFF87171);

  static const Color purpleBgLight = Color(0xFFECE5FF);
  static const Color purpleFg = Color(0xFF8656ED);
  static const Color purpleBgDark = Color(0xFF2B1D4A);
  static const Color purpleFgDark = Color(0xFFA78BFA);

  static const Color orangeBgLight = Color(0xFFFFECDC);
  static const Color orangeFg = Color(0xFFFF8C3D);
  static const Color orangeBgDark = Color(0xFF3C2012);
  static const Color orangeFgDark = Color(0xFFFB923C);

  /// Official Figma CTA button gradient (#1AA7EC -> #202E97)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryCyan, primarySky, primaryDeep],
    stops: [0.0, 0.35, 1.0],
  );

  /// Official Figma logo mark gradient (#4ADEDE -> #1CA7EC -> #202E97)
  static const LinearGradient logoMarkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryAqua, primarySky, primaryDeep],
    stops: [0.0, 0.45, 1.0],
  );

  /// Exact vertical soft lavender-periwinkle hero wash sampled from Home & Grades Figma frames
  static const LinearGradient heroCardLightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF8F8FD), Color(0xFFE2E4F8), Color(0xFFBFC5EF)],
  );

  static const LinearGradient heroCardDarkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF162442), Color(0xFF1C2D54), Color(0xFF22366B)],
  );
}
