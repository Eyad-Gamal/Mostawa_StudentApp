import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_logo.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../providers/auth_provider.dart';

/// Screen 07: 4-Digit OTP Verification with auto-advance, paste support, and resend cooldown timer.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  bool _isLoading = false;
  String? _error;
  int _resendSeconds = 45;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _resendSeconds = 45);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text.trim()).join();

  void _onBoxChanged(int index, String value) {
    setState(() => _error = null);
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    // Handle paste of full 4-digit OTP
    if (digits.length > 1) {
      for (var i = 0; i < 4; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length >= 4 ? 3 : digits.length;
      _focusNodes[nextIndex].requestFocus();
      return;
    }

    if (digits.isNotEmpty) {
      _controllers[index].text = digits;
      _controllers[index].selection = const TextSelection.collapsed(offset: 1);
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verify() async {
    final otp = _code;
    if (otp.length != 4) {
      setState(() => _error = context.tr('invalidOtp'));
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final resetToken = await ref
          .read(authRepositoryProvider)
          .verifyOtp(phone: widget.phone, code: otp);
      ref.read(pendingResetPhoneProvider.notifier).state = widget.phone;
      if (mounted) {
        context.push(AppRoutes.setNewPassword, extra: resetToken);
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    if (_resendSeconds > 0) return;
    await ref
        .read(authRepositoryProvider)
        .sendForgotPasswordOtp(phone: widget.phone);
    _startCooldown();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      const Center(
                        child: MostawaLogo(markSize: 38, showWordmark: false),
                      ),
                      const SizedBox(height: 48),
                      Text(
                        context.tr('enterVerificationCode'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '${context.tr('otpSubtitle')}\n${widget.phone}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: ext.headingColor.withAlpha(215),
                                height: 1.45,
                              ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(4, (index) {
                            return SizedBox(
                              width: 70,
                              height: 70,
                              child: TextFormField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: ext.headingColor,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: ext.softSurface,
                                  counterText: '',
                                  contentPadding: EdgeInsets.zero,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: isDark
                                        ? BorderSide(color: ext.cardBorder)
                                        : BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide:
                                        BorderSide(color: ext.infoFg, width: 1.8),
                                  ),
                                ),
                                onChanged: (val) => _onBoxChanged(index, val),
                              ),
                            );
                          }),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: ext.dangerFg,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: 24),
                      PrimaryGradientButton(
                        label: context.tr('continueBtn'),
                        height: 50,
                        borderRadius: 14,
                        isLoading: _isLoading,
                        onPressed: _verify,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            context.tr('didntReceiveCode'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                  color: ext.headingColor.withAlpha(200),
                                ),
                          ),
                          TextButton(
                            onPressed: _resendSeconds == 0 ? _resend : null,
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                            ),
                            child: Text(
                              _resendSeconds == 0
                                  ? context.tr('resendCode')
                                  : context.tr('resendIn', {'seconds': '$_resendSeconds'}),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _resendSeconds == 0
                                    ? ext.headingColor
                                    : ext.mutedColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
