import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_logo.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../providers/auth_provider.dart';

/// Screen 06: Forgot Password — Egyptian +20 Mobile Number input (typos fixed per Section 6).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      final phone = _phoneController.text.trim();
      await ref.read(authRepositoryProvider).sendForgotPasswordOtp(phone: phone);
      ref.read(pendingResetPhoneProvider.notifier).state = phone;
      if (mounted) {
        context.push(AppRoutes.otpVerification, extra: phone);
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),
                        const Center(
                          child: MostawaLogo(markSize: 38, showWordmark: false),
                        ),
                        const SizedBox(height: 48),
                        Text(
                          context.tr('forgotPasswordTitle'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            context.tr('forgotPasswordSubtitle'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: ext.headingColor.withAlpha(215),
                                  height: 1.45,
                                ),
                          ),
                        ),
                        const SizedBox(height: 44),
                        if (_error != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ext.dangerBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(color: ext.dangerFg, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Text(
                          context.tr('mobileNumber'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            hintText: context.tr('mobileHint'),
                            prefixIcon: Icon(
                              Icons.phone_in_talk_outlined,
                              color: ext.headingColor,
                              size: 21,
                            ),
                          ),
                          validator: (value) {
                            final digits =
                                (value ?? '').replaceAll(RegExp(r'\D'), '');
                            final isValidEgyptian =
                                (digits.startsWith('01') && digits.length == 11) ||
                                (digits.startsWith('201') && digits.length == 12) ||
                                (digits.startsWith('00201') && digits.length == 14);
                            if (!isValidEgyptian) {
                              return context.tr('invalidPhone');
                            }
                            return null;
                          },
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        PrimaryGradientButton(
                          label: context.tr('send'),
                          height: 50,
                          borderRadius: 14,
                          isLoading: _isLoading,
                          onPressed: _sendOtp,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              context.tr('rememberPassword'),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                    color: ext.headingColor.withAlpha(200),
                                  ),
                            ),
                            TextButton(
                              onPressed: () => context.go(AppRoutes.login),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: Text(
                                context.tr('login'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: ext.headingColor,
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
              ),
            );
          },
        ),
      ),
    );
  }
}
