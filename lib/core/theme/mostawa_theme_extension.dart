import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Custom ThemeExtension exposing Mostawa semantic tokens and gradients for Light & Dark modes.
@immutable
class MostawaThemeExtension extends ThemeExtension<MostawaThemeExtension> {
  const MostawaThemeExtension({
    required this.primaryGradient,
    required this.heroCardGradient,
    required this.softSurface,
    required this.tintSurface,
    required this.cardSurface,
    required this.cardBorder,
    required this.cardShadowColor,
    required this.headingColor,
    required this.bodyColor,
    required this.mutedColor,
    required this.successBg,
    required this.successFg,
    required this.warningBg,
    required this.warningFg,
    required this.infoBg,
    required this.infoFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.purpleBg,
    required this.purpleFg,
    required this.orangeBg,
    required this.orangeFg,
  });

  final LinearGradient primaryGradient;
  final LinearGradient heroCardGradient;
  final Color softSurface;
  final Color tintSurface;
  final Color cardSurface;
  final Color cardBorder;
  final Color cardShadowColor;
  final Color headingColor;
  final Color bodyColor;
  final Color mutedColor;
  final Color successBg;
  final Color successFg;
  final Color warningBg;
  final Color warningFg;
  final Color infoBg;
  final Color infoFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color purpleBg;
  final Color purpleFg;
  final Color orangeBg;
  final Color orangeFg;

  static const light = MostawaThemeExtension(
    primaryGradient: AppColors.brandGradient,
    heroCardGradient: AppColors.heroCardLightGradient,
    softSurface: AppColors.lightSoftSurface,
    tintSurface: AppColors.lightTintSurface,
    cardSurface: AppColors.lightCard,
    cardBorder: AppColors.lightBorder,
    cardShadowColor: Color(0x161E64D8),
    headingColor: AppColors.lightHeading,
    bodyColor: AppColors.lightBody,
    mutedColor: AppColors.lightMuted,
    successBg: AppColors.successBgLight,
    successFg: AppColors.successFg,
    warningBg: AppColors.warningBgLight,
    warningFg: AppColors.warningFg,
    infoBg: AppColors.infoBgLight,
    infoFg: AppColors.infoFg,
    dangerBg: AppColors.dangerBgLight,
    dangerFg: AppColors.dangerFg,
    purpleBg: AppColors.purpleBgLight,
    purpleFg: AppColors.purpleFg,
    orangeBg: AppColors.orangeBgLight,
    orangeFg: AppColors.orangeFg,
  );

  static const dark = MostawaThemeExtension(
    primaryGradient: AppColors.brandGradient,
    heroCardGradient: AppColors.heroCardDarkGradient,
    softSurface: AppColors.darkSoftSurface,
    tintSurface: AppColors.darkTintSurface,
    cardSurface: AppColors.darkCard,
    cardBorder: AppColors.darkBorder,
    cardShadowColor: Color(0x33000000),
    headingColor: AppColors.darkHeading,
    bodyColor: AppColors.darkBody,
    mutedColor: AppColors.darkMuted,
    successBg: AppColors.successBgDark,
    successFg: AppColors.successFgDark,
    warningBg: AppColors.warningBgDark,
    warningFg: AppColors.warningFgDark,
    infoBg: AppColors.infoBgDark,
    infoFg: AppColors.infoFgDark,
    dangerBg: AppColors.dangerBgDark,
    dangerFg: AppColors.dangerFgDark,
    purpleBg: AppColors.purpleBgDark,
    purpleFg: AppColors.purpleFgDark,
    orangeBg: AppColors.orangeBgDark,
    orangeFg: AppColors.orangeFgDark,
  );

  @override
  MostawaThemeExtension copyWith({
    LinearGradient? primaryGradient,
    LinearGradient? heroCardGradient,
    Color? softSurface,
    Color? tintSurface,
    Color? cardSurface,
    Color? cardBorder,
    Color? cardShadowColor,
    Color? headingColor,
    Color? bodyColor,
    Color? mutedColor,
    Color? successBg,
    Color? successFg,
    Color? warningBg,
    Color? warningFg,
    Color? infoBg,
    Color? infoFg,
    Color? dangerBg,
    Color? dangerFg,
    Color? purpleBg,
    Color? purpleFg,
    Color? orangeBg,
    Color? orangeFg,
  }) {
    return MostawaThemeExtension(
      primaryGradient: primaryGradient ?? this.primaryGradient,
      heroCardGradient: heroCardGradient ?? this.heroCardGradient,
      softSurface: softSurface ?? this.softSurface,
      tintSurface: tintSurface ?? this.tintSurface,
      cardSurface: cardSurface ?? this.cardSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadowColor: cardShadowColor ?? this.cardShadowColor,
      headingColor: headingColor ?? this.headingColor,
      bodyColor: bodyColor ?? this.bodyColor,
      mutedColor: mutedColor ?? this.mutedColor,
      successBg: successBg ?? this.successBg,
      successFg: successFg ?? this.successFg,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      infoBg: infoBg ?? this.infoBg,
      infoFg: infoFg ?? this.infoFg,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerFg: dangerFg ?? this.dangerFg,
      purpleBg: purpleBg ?? this.purpleBg,
      purpleFg: purpleFg ?? this.purpleFg,
      orangeBg: orangeBg ?? this.orangeBg,
      orangeFg: orangeFg ?? this.orangeFg,
    );
  }

  @override
  MostawaThemeExtension lerp(
    covariant ThemeExtension<MostawaThemeExtension>? other,
    double t,
  ) {
    if (other is! MostawaThemeExtension) return this;
    return MostawaThemeExtension(
      primaryGradient: LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      heroCardGradient: LinearGradient.lerp(heroCardGradient, other.heroCardGradient, t)!,
      softSurface: Color.lerp(softSurface, other.softSurface, t)!,
      tintSurface: Color.lerp(tintSurface, other.tintSurface, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadowColor: Color.lerp(cardShadowColor, other.cardShadowColor, t)!,
      headingColor: Color.lerp(headingColor, other.headingColor, t)!,
      bodyColor: Color.lerp(bodyColor, other.bodyColor, t)!,
      mutedColor: Color.lerp(mutedColor, other.mutedColor, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      purpleBg: Color.lerp(purpleBg, other.purpleBg, t)!,
      purpleFg: Color.lerp(purpleFg, other.purpleFg, t)!,
      orangeBg: Color.lerp(orangeBg, other.orangeBg, t)!,
      orangeFg: Color.lerp(orangeFg, other.orangeFg, t)!,
    );
  }
}

extension MostawaThemeContext on BuildContext {
  MostawaThemeExtension get mostawaTheme =>
      Theme.of(this).extension<MostawaThemeExtension>() ??
      MostawaThemeExtension.light;
}
