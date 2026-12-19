import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../domain/entities/qr_scan_result.dart';
import '../providers/qr_provider.dart';
import '../widgets/invalid_qr_dialog.dart';

/// Screen 30: Quick QR Scan with mobile_scanner, animated scan line, lighting tip, and server validation.
class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key, this.classSessionId});

  final String? classSessionId;

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  late final AnimationController _scanLineController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleCode(String token) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final fingerprint =
          await ref.read(secureStorageProvider).getOrCreateDeviceFingerprint();
      final result = await ref.read(qrRepositoryProvider).submitQrAttendance(
            qrToken: token,
            deviceFingerprint: fingerprint,
            classSessionId: widget.classSessionId,
          );

      if (!mounted) return;

      if (result.isSuccess) {
        final subjectSuffix =
            (result.classTitle != null && result.classTitle!.isNotEmpty)
                ? ' (${result.classTitle})'
                : '';
        final baseSuccess = result.status == QrValidationStatus.alreadyRecorded
            ? context.tr('attendanceAlreadyRecorded')
            : context.tr('attendanceRecordedSuccess');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.mostawaTheme.successFg,
            content: Text('$baseSuccess$subjectSuffix'),
          ),
        );
        context.pop(true);
      } else {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        final fallbackCopy = switch (result.status) {
          QrValidationStatus.sessionClosed => context.tr('qrSessionClosed'),
          QrValidationStatus.expired => context.tr('qrExpiredCode'),
          QrValidationStatus.wrongClass => context.tr('wrongClassQr'),
          QrValidationStatus.deviceAlreadyUsed =>
            context.tr('qrDeviceAlreadyUsed'),
          QrValidationStatus.rateLimited => isArabic
              ? 'محاولات مسح كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مجدداً.'
              : 'Too many scan attempts. Please wait a moment and try again.',
          _ => context.tr('invalidQrDesc'),
        };
        final errorCopy = result.message.trim().isNotEmpty
            ? result.message.trim()
            : fallbackCopy;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => InvalidQrDialog(
            customMessage: errorCopy,
            onScanAgain: () {
              Navigator.of(dialogContext).pop();
              setState(() => _isProcessing = false);
            },
            onCancel: () {
              Navigator.of(dialogContext).pop();
              if (mounted) context.pop(false);
            },
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errorMsg = e is ApiException ? e.message : e.toString();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => InvalidQrDialog(
          customMessage: errorMsg,
          onScanAgain: () {
            Navigator.of(dialogContext).pop();
            setState(() => _isProcessing = false);
          },
          onCancel: () {
            Navigator.of(dialogContext).pop();
            if (mounted) context.pop(false);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Scaffold(
      appBar: MostawaAppBar(
        title: context.tr('quickScan'),
        actions: [
          IconButton(
            icon: Icon(Icons.flash_on_rounded, color: ext.headingColor),
            onPressed: () => _scannerController.toggleTorch(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(),
              // Framed Live Scanner with Corner Brackets, Sparkle Rays + Animated Cyan Scan Line
              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: 200,
                        height: 200,
                        child: MobileScanner(
                          controller: _scannerController,
                          errorBuilder: (_, __, ___) => Container(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            alignment: Alignment.center,
                            child: const MostawaIcon(
                              MostawaIcons.qrCode,
                              size: 138,
                              color: AppColors.primaryRoyal,
                            ),
                          ),
                          onDetect: (capture) {
                            final raw = capture.barcodes.firstOrNull?.rawValue;
                            if (raw != null && raw.isNotEmpty) {
                              _handleCode(raw);
                            }
                          },
                        ),
                      ),
                    ),
                    // Blue corner brackets + top-right sparkle rays
                    CustomPaint(
                      size: const Size(240, 240),
                      painter: _CornerBracketsPainter(
                        color: AppColors.primaryRoyal,
                        rayColor: AppColors.primarySky,
                      ),
                    ),
                    // Animated cyan scan line
                    AnimatedBuilder(
                      animation: _scanLineController,
                      builder: (context, _) {
                        final dy = -86 + (_scanLineController.value * 172);
                        return Transform.translate(
                          offset: Offset(0, dy),
                          child: Container(
                            width: 234,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: AppColors.primaryCyan,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryCyan.withAlpha(110),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (_isProcessing)
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 34),
              Text(
                context.tr('scanAttendanceCode'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 265),
                child: Text(
                  context.tr('scanAttendanceDesc'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        color: ext.headingColor.withAlpha(185),
                        height: 1.45,
                      ),
                ),
              ),
              const Spacer(),
              // Lighting Tip Banner
              MostawaCard(
                backgroundColor: ext.softSurface,
                borderColor: Colors.transparent,
                borderRadius: 16,
                elevated: false,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    const MostawaIcon(MostawaIcons.infoFilled, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('qrLightingTip'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                              color: ext.headingColor,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  _CornerBracketsPainter({required this.color, required this.rayColor});

  final Color color;
  final Color rayColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    const len = 38.0;
    const r = 16.0;
    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(len, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - len, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, len),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, h - len)
        ..lineTo(0, h - r)
        ..quadraticBezierTo(0, h, r, h)
        ..lineTo(len, h),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - len, h)
        ..lineTo(w - r, h)
        ..quadraticBezierTo(w, h, w, h - r)
        ..lineTo(w, h - len),
      paint,
    );

    // 3 decorative sparkle/burst rays radiating outside the top-right corner (Figma Screen 30)
    final rayPaint = Paint()
      ..color = rayColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w + 8, -22), Offset(w + 15, -36), rayPaint);
    canvas.drawLine(Offset(w + 18, -11), Offset(w + 33, -20), rayPaint);
    canvas.drawLine(Offset(w + 22, 3), Offset(w + 38, 4), rayPaint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.rayColor != rayColor;
}
