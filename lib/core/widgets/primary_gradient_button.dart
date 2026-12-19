import 'package:flutter/material.dart';

import '../theme/mostawa_theme_extension.dart';
import 'mostawa_icon.dart';

/// Full-width Cyan -> Deep Royal Blue CTA gradient button matching the Mostawa design system.
class PrimaryGradientButton extends StatelessWidget {
  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.leadingSvg,
    this.trailingSvg,
    this.matchTrailingDirection = true,
    this.height = 50,
    this.borderRadius = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final String? leadingSvg;
  final String? trailingSvg;
  final bool matchTrailingDirection;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final enabled = onPressed != null && !isLoading;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: enabled ? 1.0 : 0.55,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: ext.primaryGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: ext.cardShadowColor.withAlpha(65),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(borderRadius),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leadingSvg != null) ...[
                            MostawaIcon(
                              leadingSvg!,
                              color: Colors.white,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                          ] else if (leadingIcon != null) ...[
                            Icon(leadingIcon, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (trailingSvg != null) ...[
                            const SizedBox(width: 8),
                            MostawaIcon(
                              trailingSvg!,
                              color: Colors.white,
                              size: 18,
                              matchTextDirection: matchTrailingDirection,
                            ),
                          ] else if (trailingIcon != null) ...[
                            const SizedBox(width: 8),
                            Icon(trailingIcon, color: Colors.white, size: 19),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft-tinted secondary button (e.g., Assignment "View Details" / "Replace File" / "View Learning Gap").
class SoftActionButton extends StatelessWidget {
  const SoftActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.leadingSvg,
    this.trailingSvg,
    this.matchTrailingDirection = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.height = 46,
    this.borderRadius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final String? leadingSvg;
  final String? trailingSvg;
  final bool matchTrailingDirection;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final bg = backgroundColor ?? ext.tintSurface;
    final fg = foregroundColor ?? ext.headingColor;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: borderColor != null
            ? BorderSide(color: borderColor!, width: 1.2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingSvg != null) ...[
                  MostawaIcon(leadingSvg!, color: fg, size: 18),
                  const SizedBox(width: 8),
                ] else if (leadingIcon != null) ...[
                  Icon(leadingIcon, color: fg, size: 19),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (trailingSvg != null) ...[
                  const SizedBox(width: 8),
                  MostawaIcon(
                    trailingSvg!,
                    color: fg,
                    size: 16,
                    matchTextDirection: matchTrailingDirection,
                  ),
                ] else if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: fg, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
