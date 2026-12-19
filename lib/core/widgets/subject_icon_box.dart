import 'package:flutter/material.dart';

import '../theme/mostawa_theme_extension.dart';
import 'mostawa_icon.dart';

/// Rounded soft-tinted subject icon tile matching the visual identity of every subject.
class SubjectIconBox extends StatelessWidget {
  const SubjectIconBox({
    super.key,
    required this.subject,
    this.size = 56,
    this.iconSize = 26,
    this.borderRadius = 14,
    this.monochromeBlue = false,
    this.backgroundColor,
    this.iconColor,
  });

  final String subject;
  final double size;
  final double iconSize;
  final double borderRadius;
  final bool monochromeBlue;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final key = subject.toLowerCase();

    final (String svgIcon, Color defaultBg, Color defaultFg) = switch (key) {
      final s when s.contains('math') => (
          MostawaIcons.subjectMath,
          ext.infoBg,
          ext.infoFg,
        ),
      final s when s.contains('chem') || s.contains('sci') => (
          MostawaIcons.subjectScience,
          ext.successBg,
          ext.successFg,
        ),
      final s when s.contains('eng') || s.contains('arab') => (
          MostawaIcons.subjectEnglish,
          ext.purpleBg,
          ext.purpleFg,
        ),
      final s when s.contains('phys') => (
          MostawaIcons.subjectPhysics,
          ext.infoBg,
          ext.infoFg,
        ),
      final s when s.contains('social') || s.contains('hist') => (
          MostawaIcons.subjectSocial,
          ext.orangeBg,
          ext.orangeFg,
        ),
      _ => (
          MostawaIcons.bookCheck,
          ext.infoBg,
          ext.infoFg,
        ),
    };

    final bg = backgroundColor ?? (monochromeBlue ? ext.infoBg : defaultBg);
    final fg = iconColor ?? (monochromeBlue ? ext.infoFg : defaultFg);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: MostawaIcon(
          svgIcon,
          color: fg,
          size: iconSize,
        ),
      ),
    );
  }
}
