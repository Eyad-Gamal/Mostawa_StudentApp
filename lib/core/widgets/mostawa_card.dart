import 'package:flutter/material.dart';

import '../theme/mostawa_theme_extension.dart';

/// Rounded 16px Mostawa surface card with soft sky-blue hairline border and subtle depth.
class MostawaCard extends StatelessWidget {
  const MostawaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.gradient,
    this.borderRadius = 16,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final double borderRadius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final decoration = BoxDecoration(
      color: gradient == null ? (backgroundColor ?? ext.cardSurface) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? ext.cardBorder,
        width: 1,
      ),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: ext.cardShadowColor,
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );

    final content = Container(
      margin: margin,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );

    return content;
  }
}

/// Interactive pill filter chip matching Assignments, Quizzes, and Attendance screens.
class MostawaFilterChip extends StatelessWidget {
  const MostawaFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? ext.primaryGradient : null,
          color: selected ? null : ext.cardSurface,
          borderRadius: BorderRadius.circular(24),
          border: selected
              ? null
              : Border.all(color: ext.infoFg.withAlpha(190), width: 1.1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : ext.headingColor,
          ),
        ),
      ),
    );
  }
}
