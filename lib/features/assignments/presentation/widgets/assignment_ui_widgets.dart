import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../domain/entities/assignment.dart';

/// Unified icy-blue rounded subject icon tile matching Screens 10–15 in `pic/`.
class AssignmentSubjectTile extends StatelessWidget {
  const AssignmentSubjectTile({
    super.key,
    required this.subject,
    this.size = 70,
    this.iconSize = 32,
    this.borderRadius = 16,
  });

  final String subject;
  final double size;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final key = subject.toLowerCase();

    final String svgIcon = switch (key) {
      final s when s.contains('math') => MostawaIcons.subjectMath,
      final s when s.contains('chem') || s.contains('sci') =>
        MostawaIcons.subjectScience,
      final s when s.contains('eng') || s.contains('arab') =>
        MostawaIcons.subjectEnglish,
      final s when s.contains('phys') => MostawaIcons.subjectPhysics,
      final s when s.contains('social') || s.contains('hist') =>
        MostawaIcons.subjectSocial,
      _ => MostawaIcons.bookCheck,
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? ext.infoBg : const Color(0xFFE4EEFF),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: MostawaIcon(
          svgIcon,
          color: ext.infoFg,
          size: iconSize,
        ),
      ),
    );
  }
}

/// Exact Figma-matched status pill badge for Assignment screens (Screens 10–15).
class AssignmentStatusBadge extends StatelessWidget {
  const AssignmentStatusBadge({
    super.key,
    required this.status,
    this.useOutlineSubmittedIcon = false,
  });

  final AssignmentStatus status;
  final bool useOutlineSubmittedIcon;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (String label, Color bg, Color fg, String svgIcon) = switch (status) {
      AssignmentStatus.toDo => (
          context.tr('statusToDo'),
          isDark ? ext.orangeBg : const Color(0xFFFFF2E6),
          isDark ? ext.orangeFg : const Color(0xFFFF8C3D),
          MostawaIcons.clockAmber,
        ),
      AssignmentStatus.underReview => (
          context.tr('statusUnderReview'),
          isDark ? ext.warningBg : const Color(0xFFFEF5D9),
          isDark ? ext.warningFg : const Color(0xFFAD7700),
          MostawaIcons.hourglassAmber,
        ),
      AssignmentStatus.submitted => (
          context.tr('statusSubmitted'),
          isDark ? ext.successBg : const Color(0xFFE6FAF0),
          isDark ? ext.successFg : const Color(0xFF18B86E),
          useOutlineSubmittedIcon
              ? MostawaIcons.checkCircleGreen
              : MostawaIcons.checkFilledGreen,
        ),
      AssignmentStatus.overdue => (
          context.tr('statusOverdue'),
          isDark ? ext.dangerBg : const Color(0xFFFEECEE),
          isDark ? ext.dangerFg : const Color(0xFFF34D48),
          MostawaIcons.hourglassRed,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MostawaIcon(
            svgIcon,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp solid-red folded-corner PDF document badge matching Screens 12–15 (`Exercises.pdf` & `My Solution.pdf`).
class PdfDocumentIcon extends StatelessWidget {
  const PdfDocumentIcon({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 0.84,
      height: size,
      child: CustomPaint(
        painter: _PdfDocumentPainter(),
      ),
    );
  }
}

class _PdfDocumentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fold = w * 0.30;
    final radius = w * 0.12;

    // Main red document body with top-right folded corner
    final bodyPath = Path()
      ..moveTo(radius, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - radius)
      ..quadraticBezierTo(w, h, w - radius, h)
      ..lineTo(radius, h)
      ..quadraticBezierTo(0, h, 0, h - radius)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..close();

    final bodyPaint = Paint()
      ..color = const Color(0xFFD92D20)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bodyPath, bodyPaint);

    // Subtle folded corner triangle
    final foldPath = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w - fold, fold)
      ..lineTo(w, fold)
      ..close();

    final foldPaint = Paint()
      ..color = const Color(0xFFB42318)
      ..style = PaintingStyle.fill;
    canvas.drawPath(foldPath, foldPaint);

    // White PDF trefoil emblem centered in lower document area
    final emblemPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = w * 0.48;
    final topY = h * 0.38;
    final botY = h * 0.74;
    final leftX = w * 0.27;
    final rightX = w * 0.72;

    final emblem = Path()
      ..moveTo(cx, topY)
      ..quadraticBezierTo(cx - w * 0.04, h * 0.62, leftX, botY)
      ..quadraticBezierTo(w * 0.46, h * 0.61, rightX, h * 0.65)
      ..quadraticBezierTo(cx + w * 0.06, h * 0.56, cx, topY);

    canvas.drawPath(emblem, emblemPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
