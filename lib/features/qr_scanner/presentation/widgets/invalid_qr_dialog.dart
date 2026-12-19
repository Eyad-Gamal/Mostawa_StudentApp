import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';

/// Screen 31: Invalid / Expired QR Code Error Modal.
class InvalidQrDialog extends StatelessWidget {
  const InvalidQrDialog({
    super.key,
    this.customMessage,
    required this.onScanAgain,
    required this.onCancel,
  });

  final String? customMessage;
  final VoidCallback onScanAgain;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Dialog(
      backgroundColor: ext.cardSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: ext.dangerBg.withAlpha(110),
                shape: BoxShape.circle,
                border: Border.all(color: ext.dangerBg, width: 4),
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MostawaIcon(
                      MostawaIcons.qrCode,
                      color: ext.dangerFg,
                      size: 32,
                    ),
                    CustomPaint(
                      size: const Size(42, 42),
                      painter: _DiagonalSlashPainter(
                        color: ext.dangerFg,
                        outlineColor: ext.cardSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('invalidQrTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    color: ext.dangerFg,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              customMessage ?? context.tr('invalidQrDesc'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: ext.headingColor.withAlpha(190),
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 24),
            PrimaryGradientButton(
              label: context.tr('scanAgain'),
              leadingSvg: MostawaIcons.qrScanFrame,
              height: 48,
              borderRadius: 14,
              onPressed: onScanAgain,
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: ext.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.cardBorder.withAlpha(140)),
                boxShadow: [
                  BoxShadow(
                    color: ext.cardShadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onCancel,
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        context.tr('cancel'),
                        style: TextStyle(
                          color: ext.headingColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagonalSlashPainter extends CustomPainter {
  const _DiagonalSlashPainter({
    required this.color,
    required this.outlineColor,
  });

  final Color color;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.14, size.height * 0.14);
    final end = Offset(size.width * 0.86, size.height * 0.86);

    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = outlineColor
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DiagonalSlashPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.outlineColor != outlineColor;
}
