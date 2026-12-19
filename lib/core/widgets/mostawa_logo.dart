import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Official Mostawa geometric folded-ribbon brand mark (exact Figma SVG Bézier path)
/// paired with the official Cyan -> Deep Royal Navy gradient wordmark.
class MostawaLogo extends StatelessWidget {
  const MostawaLogo({
    super.key,
    this.markSize = 44,
    this.showWordmark = true,
    this.vertical = false,
    this.fontSize = 24,
  });

  final double markSize;
  final bool showWordmark;
  final bool vertical;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: markSize,
      height: markSize,
      child: CustomPaint(painter: _OfficialMostawaMarkPainter()),
    );

    if (!showWordmark) return mark;

    final wordmark = ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [AppColors.primaryCyan, AppColors.primarySky, AppColors.primaryDeep],
      ).createShader(bounds),
      child: Text(
        'Mostawa',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    );

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(height: markSize * 0.24),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 8),
        wordmark,
      ],
    );
  }
}

/// Renders the exact official Figma Mostawa mark path normalized from 200x200 viewBox
/// (`x: 2334..2534, y: 2148..2348`).
class _OfficialMostawaMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200.0;
    final sy = size.height / 200.0;

    double x(double raw) => (raw - 2334.0) * sx;
    double y(double raw) => (raw - 2148.0) * sy;

    final path = Path()
      ..moveTo(x(2452.12), y(2228.73))
      ..lineTo(x(2425.37), y(2217.58))
      ..cubicTo(
        x(2420.33),
        y(2215.48),
        x(2414.06),
        y(2218.14),
        x(2414.08),
        y(2222.36),
      )
      ..lineTo(x(2414.70), y(2344.85))
      ..cubicTo(
        x(2414.70),
        y(2346.01),
        x(2413.32),
        y(2347.38),
        x(2412.33),
        y(2347.73),
      )
      ..cubicTo(
        x(2411.28),
        y(2348.10),
        x(2409.00),
        y(2348.12),
        x(2407.75),
        y(2347.58),
      )
      ..lineTo(x(2336.99), y(2317.18))
      ..cubicTo(
        x(2335.79),
        y(2316.66),
        x(2334.67),
        y(2315.43),
        x(2334.66),
        y(2314.24),
      )
      ..lineTo(x(2334.00), y(2185.05))
      ..cubicTo(
        x(2333.99),
        y(2183.93),
        x(2335.16),
        y(2182.54),
        x(2336.08),
        y(2182.20),
      )
      ..cubicTo(
        x(2337.38),
        y(2181.95),
        x(2340.47),
        y(2182.09),
        x(2341.82),
        y(2182.65),
      )
      ..lineTo(x(2402.58), y(2207.94))
      ..cubicTo(
        x(2407.61),
        y(2210.04),
        x(2413.88),
        y(2207.39),
        x(2413.86),
        y(2203.16),
      )
      ..lineTo(x(2413.65), y(2151.24))
      ..cubicTo(
        x(2413.65),
        y(2150.41),
        x(2414.57),
        y(2149.16),
        x(2415.22),
        y(2148.73),
      )
      ..cubicTo(
        x(2415.97),
        y(2148.22),
        x(2418.57),
        y(2147.73),
        x(2419.65),
        y(2148.17),
      )
      ..lineTo(x(2527.82), y(2193.26))
      ..cubicTo(
        x(2531.03),
        y(2194.60),
        x(2533.67),
        y(2197.90),
        x(2533.69),
        y(2200.59),
      )
      ..lineTo(x(2534.00), y(2261.13))
      ..cubicTo(
        x(2534.00),
        y(2262.07),
        x(2532.56),
        y(2263.42),
        x(2531.51),
        y(2263.87),
      )
      ..lineTo(x(2461.27), y(2293.58))
      ..cubicTo(
        x(2460.00),
        y(2294.12),
        x(2457.73),
        y(2294.17),
        x(2456.75),
        y(2293.82),
      )
      ..cubicTo(
        x(2455.44),
        y(2293.35),
        x(2454.22),
        y(2291.94),
        x(2454.21),
        y(2290.61),
      )
      ..lineTo(x(2453.93), y(2232.10))
      ..cubicTo(
        x(2453.93),
        y(2230.89),
        x(2453.18),
        y(2229.64),
        x(2452.12),
        y(2228.73),
      )
      ..close();

    final paint = Paint()
      ..shader = AppColors.logoMarkGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      )
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
