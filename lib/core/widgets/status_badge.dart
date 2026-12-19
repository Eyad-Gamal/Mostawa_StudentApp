import 'package:flutter/material.dart';

import '../theme/mostawa_theme_extension.dart';
import 'mostawa_icon.dart';

enum BadgeTone { success, warning, info, danger, neutral, purple }

/// Semantic rounded pill status badge used across Assignments, Quizzes, Schedule, and Attendance.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.svgIcon,
    this.tintSvg = true,
    this.compact = false,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;
  final String? svgIcon;
  final bool tintSvg;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.success => (ext.successBg, ext.successFg),
      BadgeTone.warning => (ext.warningBg, ext.warningFg),
      BadgeTone.info => (ext.infoBg, ext.infoFg),
      BadgeTone.danger => (ext.dangerBg, ext.dangerFg),
      BadgeTone.purple => (ext.purpleBg, ext.purpleFg),
      BadgeTone.neutral => (ext.softSurface, ext.mutedColor),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (svgIcon != null) ...[
            MostawaIcon(
              svgIcon!,
              size: compact ? 13 : 14.5,
              color: tintSvg ? fg : null,
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: compact ? 13 : 14.5, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 11.5 : 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
