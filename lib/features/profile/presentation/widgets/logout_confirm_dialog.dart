import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';

/// Screen 42: Logout Confirmation Modal with red alert octagon icon,
/// Cancel and Log out buttons.
class LogoutConfirmDialog extends StatelessWidget {
  const LogoutConfirmDialog({
    super.key,
    required this.onCancel,
    required this.onConfirmLogout,
  });

  final VoidCallback onCancel;
  final VoidCallback onConfirmLogout;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Dialog(
      backgroundColor: ext.cardSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: CustomPaint(
                painter: _AlertOctagonPainter(
                  fillColor: ext.dangerBg,
                  strokeColor: ext.dangerFg,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.tr('logoutConfirmTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('logoutConfirmDesc'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    color: ext.mutedColor,
                  ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: ext.dangerFg,
                      side: BorderSide(
                        color: ext.dangerFg.withAlpha(115),
                        width: 1.1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      context.tr('cancel'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirmLogout,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      backgroundColor: ext.dangerFg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      context.tr('logOut'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertOctagonPainter extends CustomPainter {
  const _AlertOctagonPainter({
    required this.fillColor,
    required this.strokeColor,
  });

  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const inset = 2.0;
    final cut = (w - inset * 2) * 0.2929;

    final path = Path()
      ..moveTo(inset + cut, inset)
      ..lineTo(w - inset - cut, inset)
      ..lineTo(w - inset, inset + cut)
      ..lineTo(w - inset, h - inset - cut)
      ..lineTo(w - inset - cut, h - inset)
      ..lineTo(inset + cut, h - inset)
      ..lineTo(inset, h - inset - cut)
      ..lineTo(inset, inset + cut)
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor.withAlpha(180)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Exclamation vertical stem
    final stemPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.28),
      Offset(w * 0.5, h * 0.55),
      stemPaint,
    );

    // Exclamation dot
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.70),
      2.7,
      Paint()..color = strokeColor,
    );
  }

  @override
  bool shouldRepaint(covariant _AlertOctagonPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor;
}
