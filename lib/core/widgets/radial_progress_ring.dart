import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/mostawa_theme_extension.dart';

/// Custom-painted smooth radial/donut progress ring for Grades & Attendance charts.
class RadialProgressRing extends StatelessWidget {
  const RadialProgressRing({
    super.key,
    required this.percentage,
    this.size = 86,
    this.strokeWidth = 9,
    this.activeColor,
    this.useBrandGradient = true,
    this.label,
    this.valueFontSize = 18,
    this.strokeCap = StrokeCap.butt,
  });

  final double percentage; // 0.0 to 100.0
  final double size;
  final double strokeWidth;
  final Color? activeColor;
  final bool useBrandGradient;
  final String? label;
  final double valueFontSize;
  final StrokeCap strokeCap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final clamped = percentage.clamp(0.0, 100.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: clamped / 100.0),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) {
            return SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: progress,
                  strokeWidth: strokeWidth,
                  trackColor: activeColor != null
                      ? activeColor!.withAlpha(32)
                      : ext.tintSurface,
                  activeColor: activeColor,
                  useBrandGradient: useBrandGradient && activeColor == null,
                  strokeCap: strokeCap,
                ),
                child: Center(
                  child: Text(
                    '${clamped.round()}%',
                    style: TextStyle(
                      fontSize: valueFontSize,
                      fontWeight: FontWeight.w800,
                      color: ext.headingColor,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (label != null) ...[
          const SizedBox(height: 8),
          Text(
            label!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ext.infoFg,
            ),
          ),
        ],
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.activeColor,
    required this.useBrandGradient,
    required this.strokeCap,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color? activeColor;
  final bool useBrandGradient;
  final StrokeCap strokeCap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * math.pi * progress;
    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap;

    if (useBrandGradient) {
      activePaint.shader = SweepGradient(
        startAngle: 0,
        endAngle: math.max(sweepAngle, 0.01),
        colors: const [
          AppColors.primaryCyan,
          AppColors.primarySky,
          AppColors.primaryRoyal,
          AppColors.primaryDeep,
        ],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      activePaint.color = activeColor ?? AppColors.primaryRoyal;
    }

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeCap != strokeCap;
}
