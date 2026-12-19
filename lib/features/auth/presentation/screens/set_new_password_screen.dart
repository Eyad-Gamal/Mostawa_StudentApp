import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_logo.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../providers/auth_provider.dart';

/// Screen 08: Set New Password with visibility toggles, match validation, and fixed CTA copy.
class SetNewPasswordScreen extends ConsumerStatefulWidget {
  const SetNewPasswordScreen({super.key, required this.resetToken});

  final String resetToken;

  @override
  ConsumerState<SetNewPasswordScreen> createState() =>
      _SetNewPasswordScreenState();
}

class _SetNewPasswordScreenState extends ConsumerState<SetNewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final phone = ref.read(pendingResetPhoneProvider) ?? '';
      await ref.read(authRepositoryProvider).resetPassword(
            phone: phone,
            resetToken: widget.resetToken,
            newPassword: _newPasswordController.text,
            confirmPassword: _confirmController.text,
          );
      ref.read(pendingResetPhoneProvider.notifier).state = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('passwordResetSuccess'))),
        );
        context.go(AppRoutes.login);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), ''),
            ),
          ),
        );
      }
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
                          context.tr('setNewPassword'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 48),
                        Text(
                          context.tr('newPassword'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: _obscureNew,
                          decoration: InputDecoration(
                            hintText: context.tr('createNewPassword'),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscureNew = !_obscureNew),
                              icon: _obscureNew
                                  ? MostawaIcon(
                                      MostawaIcons.eye,
                                      color: ext.headingColor,
                                      size: 20,
                                    )
                                  : Icon(
                                      Icons.visibility_off_outlined,
                                      color: ext.headingColor,
                                      size: 20,
                                    ),
                            ),
                          ),
                          validator: (v) {
                            if ((v ?? '').length < 10) {
                              return context.tr('passwordMinLength');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          context.tr('confirmPassword'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                            hintText: context.tr('reenterPassword'),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                              icon: _obscureConfirm
                                  ? MostawaIcon(
                                      MostawaIcons.eye,
                                      color: ext.headingColor,
                                      size: 20,
                                    )
                                  : Icon(
                                      Icons.visibility_off_outlined,
                                      color: ext.headingColor,
                                      size: 20,
                                    ),
                            ),
                          ),
                          validator: (v) {
                            if (v != _newPasswordController.text) {
                              return context.tr('passwordsDoNotMatch');
                            }
                            return null;
                          },
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        PrimaryGradientButton(
                          label: context.tr('resetPassword'),
                          height: 50,
                          borderRadius: 14,
                          isLoading: _isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 20),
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
