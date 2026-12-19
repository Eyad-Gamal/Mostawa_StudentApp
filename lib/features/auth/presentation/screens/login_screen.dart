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

/// Screen 05: Login Screen with validation, password toggle, forgot password link, and error banner.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await ref.read(authProvider.notifier).login(
          identifier: _emailController.text.trim(),
          password: _passwordController.text,
          studentOnlyErrorMessage: context.tr('studentOnlyRoleError'),
        );
    if (ok && mounted) {
      final mustChange = ref.read(authProvider).mustChangePassword;
      if (mustChange) {
        context.go(AppRoutes.changePassword);
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final authState = ref.watch(authProvider);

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
                          context.tr('welcomeBack'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr('loginSubtitle'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: ext.headingColor.withAlpha(215),
                              ),
                        ),
                        const SizedBox(height: 44),
                        if (authState.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ext.dangerBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ext.dangerFg.withAlpha(80)),
                            ),
                            child: Row(
                              children: [
                                MostawaIcon(
                                  MostawaIcons.warningFilledRed,
                                  color: ext.dangerFg,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: TextStyle(
                                      color: ext.dangerFg,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        Text(
                          context.tr('email'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: context.tr('emailHint'),
                            prefixIcon: Icon(
                              Icons.mail_outline_rounded,
                              color: ext.headingColor,
                              size: 21,
                            ),
                          ),
                          validator: (value) {
                            final v = value?.trim() ?? '';
                            if (v.length < 3) {
                              return context.tr('invalidIdentifier');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          context.tr('password'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: context.tr('passwordHint'),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(13),
                              child: MostawaIcon(
                                MostawaIcons.lockSky,
                                color: ext.headingColor,
                                size: 20,
                              ),
                            ),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                              icon: _obscurePassword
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
                          validator: (value) {
                            if ((value ?? '').length < 6) {
                              return context.tr('passwordTooShort');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () => context.push(AppRoutes.forgotPassword),
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 4,
                              ),
                            ),
                            child: Text(
                              context.tr('forgotPasswordLink'),
                              style: TextStyle(
                                fontSize: 12.5,
                                color: ext.headingColor,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: ext.headingColor,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        PrimaryGradientButton(
                          label: context.tr('login'),
                          height: 50,
                          borderRadius: 14,
                          isLoading: authState.isSubmitting,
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
