import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/mostawa_theme_extension.dart';

enum OnboardingSlideKind { progress, notifications, aiInsights }

/// Onboarding hero illustration with clean built-in vector art and graceful asset override.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.kind,
    this.size = 250,
  });

  final OnboardingSlideKind kind;
  final double size;

  String get _assetPath => switch (kind) {
        OnboardingSlideKind.progress => 'assets/illustrations/onboarding_progress.png',
        OnboardingSlideKind.notifications => 'assets/illustrations/onboarding_notifications.png',
        OnboardingSlideKind.aiInsights => 'assets/illustrations/onboarding_ai.png',
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        _assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _VectorOnboardingCard(kind: kind, size: size),
      ),
    );
  }
}

class _VectorOnboardingCard extends StatelessWidget {
  const _VectorOnboardingCard({required this.kind, required this.size});

  final OnboardingSlideKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final (IconData mainIcon, IconData badge1, IconData badge2, Color accent) =
        switch (kind) {
      OnboardingSlideKind.progress => (
          Icons.school_rounded,
          Icons.calendar_month_rounded,
          Icons.check_circle_rounded,
          AppColors.primaryRoyal,
        ),
      OnboardingSlideKind.notifications => (
          Icons.notifications_active_rounded,
          Icons.grade_rounded,
          Icons.schedule_rounded,
          AppColors.primarySky,
        ),
      OnboardingSlideKind.aiInsights => (
          Icons.psychology_rounded,
          Icons.auto_graph_rounded,
          Icons.star_rounded,
          AppColors.primaryDeep,
        ),
    };

    return Stack(
      alignment: Alignment.center,
      children: [
        // Soft ambient radial backdrop
        Container(
          width: size * 0.86,
          height: size * 0.86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                ext.infoBg.withAlpha(220),
                ext.softSurface.withAlpha(110),
                Colors.transparent,
              ],
            ),
          ),
        ),
        // Floating tilted card behind
        Transform.rotate(
          angle: -0.1,
          child: Container(
            width: size * 0.56,
            height: size * 0.64,
            decoration: BoxDecoration(
              color: ext.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: ext.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: ext.cardShadowColor,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),
        ),
        // Center focal emblem
        Container(
          width: size * 0.42,
          height: size * 0.42,
          decoration: BoxDecoration(
            gradient: ext.primaryGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: accent.withAlpha(80),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(mainIcon, size: size * 0.22, color: Colors.white),
        ),
        // Top-right floating pill
        Positioned(
          top: size * 0.14,
          right: size * 0.12,
          child: _FloatingIconBubble(icon: badge1, color: AppColors.primaryCyan),
        ),
        // Bottom-left floating pill
        Positioned(
          bottom: size * 0.16,
          left: size * 0.12,
          child: _FloatingIconBubble(icon: badge2, color: AppColors.primaryRoyal),
        ),
        // Decorative dots
        Positioned(
          top: size * 0.24,
          left: size * 0.18,
          child: _Dot(size: 12, color: AppColors.primarySky.withAlpha(160)),
        ),
        Positioned(
          bottom: size * 0.22,
          right: size * 0.18,
          child: _Dot(size: 10, color: AppColors.primaryRoyal.withAlpha(150)),
        ),
      ],
    );
  }
}

class _FloatingIconBubble extends StatelessWidget {
  const _FloatingIconBubble({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: ext.cardSurface,
        shape: BoxShape.circle,
        border: Border.all(color: ext.cardBorder),
        boxShadow: [
          BoxShadow(
            color: ext.cardShadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Adorable Cloud-Brain Mascot used in Quiz Result & AI Learning Gap Insights (Happy or Alert state).
class LearningMascotIllustration extends StatelessWidget {
  const LearningMascotIllustration({
    super.key,
    required this.isHappy,
    this.size = 165,
  });

  final bool isHappy;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = isHappy
        ? 'assets/illustrations/mascot_happy.png'
        : 'assets/illustrations/mascot_alert.png';

    return SizedBox(
      width: size,
      height: size * 0.86,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => CustomPaint(
          painter: _CloudBrainMascotPainter(isHappy: isHappy),
        ),
      ),
    );
  }
}

class _CloudBrainMascotPainter extends CustomPainter {
  _CloudBrainMascotPainter({required this.isHappy});

  final bool isHappy;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft lavender-sky halo blob
    final haloPaint = Paint()..color = const Color(0xFFE8EEFF);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.55), width: w * 0.86, height: h * 0.72),
      haloPaint,
    );

    // Legs
    final legPaint = Paint()
      ..color = AppColors.primaryDeep
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.43, h * 0.72), Offset(w * 0.41, h * 0.88), legPaint);
    canvas.drawLine(Offset(w * 0.57, h * 0.72), Offset(w * 0.59, h * 0.88), legPaint);
    // Feet
    canvas.drawLine(Offset(w * 0.36, h * 0.88), Offset(w * 0.42, h * 0.88), legPaint);
    canvas.drawLine(Offset(w * 0.58, h * 0.88), Offset(w * 0.64, h * 0.88), legPaint);

    // Cloud-brain body
    final cloudPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFDCEBFF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final cloudOutline = Paint()
      ..color = AppColors.primaryRoyal
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022;

    final cloudPath = Path()
      ..addOval(Rect.fromCircle(center: Offset(w * 0.36, h * 0.48), radius: w * 0.14))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.50, h * 0.38), radius: w * 0.16))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.64, h * 0.48), radius: w * 0.14))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.43, h * 0.58), radius: w * 0.13))
      ..addOval(Rect.fromCircle(center: Offset(w * 0.57, h * 0.58), radius: w * 0.13));

    canvas.drawPath(cloudPath, cloudOutline);
    canvas.drawPath(cloudPath, cloudPaint);

    // Facial expression
    final facePaint = Paint()
      ..color = AppColors.primaryDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.024
      ..strokeCap = StrokeCap.round;

    if (isHappy) {
      // Happy curved eyes
      canvas.drawArc(
        Rect.fromCenter(center: Offset(w * 0.43, h * 0.49), width: w * 0.07, height: w * 0.05),
        3.14,
        3.14,
        false,
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(w * 0.57, h * 0.49), width: w * 0.07, height: w * 0.05),
        3.14,
        3.14,
        false,
        facePaint,
      );
      // Big smile
      canvas.drawArc(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.53), width: w * 0.12, height: w * 0.09),
        0.2,
        2.74,
        false,
        facePaint,
      );

      // Green checkmark badge on right
      final badgeCenter = Offset(w * 0.74, h * 0.62);
      canvas.drawCircle(badgeCenter, w * 0.13, Paint()..color = const Color(0xFF14B8A6));
      final checkPath = Path()
        ..moveTo(badgeCenter.dx - w * 0.055, badgeCenter.dy)
        ..lineTo(badgeCenter.dx - w * 0.012, badgeCenter.dy + w * 0.045)
        ..lineTo(badgeCenter.dx + w * 0.06, badgeCenter.dy - w * 0.045);
      canvas.drawPath(
        checkPath,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.032
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Sparkle accents
      final starPaint = Paint()..color = const Color(0xFFF59E0B);
      canvas.drawCircle(Offset(w * 0.74, h * 0.28), w * 0.028, starPaint);
      canvas.drawCircle(Offset(w * 0.24, h * 0.66), w * 0.022, starPaint);
    } else {
      // Worried dot eyes + frown
      final eyeFill = Paint()..color = AppColors.primaryDeep;
      canvas.drawCircle(Offset(w * 0.44, h * 0.50), w * 0.022, eyeFill);
      canvas.drawCircle(Offset(w * 0.55, h * 0.50), w * 0.022, eyeFill);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(w * 0.495, h * 0.61), width: w * 0.10, height: w * 0.07),
        3.5,
        2.4,
        false,
        facePaint,
      );

      // Red warning triangle on right
      final triPath = Path()
        ..moveTo(w * 0.75, h * 0.34)
        ..lineTo(w * 0.89, h * 0.62)
        ..lineTo(w * 0.61, h * 0.62)
        ..close();
      canvas.drawPath(triPath, Paint()..color = const Color(0xFFEF4444));
      final exclPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = w * 0.028
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * 0.75, h * 0.44), Offset(w * 0.75, h * 0.53), exclPaint);
      canvas.drawCircle(Offset(w * 0.75, h * 0.575), w * 0.015, Paint()..color = Colors.white);

      // Floating question marks accent circles
      canvas.drawCircle(Offset(w * 0.26, h * 0.26), w * 0.025, Paint()..color = AppColors.primaryCyan);
      canvas.drawCircle(Offset(w * 0.34, h * 0.20), w * 0.02, Paint()..color = AppColors.primaryRoyal);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudBrainMascotPainter oldDelegate) =>
      oldDelegate.isHappy != isHappy;
}

/// Decorative clock badge shown on the Home "Due Today" hero card.
class HeroClockGraphic extends StatelessWidget {
  const HeroClockGraphic({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/illustrations/hero_clock.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Center(
          child: Container(
            width: size * 0.82,
            height: size * 0.82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.primaryCyan, width: 4.5),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: AppColors.primaryDeep,
              size: 36,
            ),
          ),
        ),
      ),
    );
  }
}

/// Decorative 3D academic graduation cap & stacked books graphic for the Grades hero card.
class HeroGradesGraphic extends StatelessWidget {
  const HeroGradesGraphic({super.key, this.size = 84});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.9,
      child: Image.asset(
        'assets/illustrations/hero_grades.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(185),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryRoyal.withAlpha(45),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.school_rounded,
            size: 42,
            color: AppColors.primaryDeep,
          ),
        ),
      ),
    );
  }
}
