import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../providers/profile_provider.dart';

/// Change Password Screen accessible from Profile menu (`PUT /api/v1/profile/password`).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  static const int _minPasswordLength = 10;

  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(profileRepositoryProvider).changePassword(
            currentPassword: _currentCtrl.text,
            newPassword: _newCtrl.text,
            confirmPassword: _confirmCtrl.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('passwordChangedSuccess'))),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final message = e is ApiException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final minLengthMessage = context.tr('passwordMinLength');
    final currentRequiredMessage = context.tr('currentPasswordRequired');

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('changePassword')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(context.tr('currentPassword'),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _currentCtrl,
              obscureText: _obscureCurrent,
              decoration: InputDecoration(
                hintText: context.tr('passwordHint'),
                suffixIcon: IconButton(
                  icon: _obscureCurrent
                      ? MostawaIcon(MostawaIcons.eye,
                          color: ext.headingColor, size: 20)
                      : Icon(Icons.visibility_off_outlined,
                          color: ext.headingColor),
                  onPressed: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                ),
              ),
              validator: (v) =>
                  (v ?? '').isEmpty ? currentRequiredMessage : null,
            ),
            const SizedBox(height: 18),
            Text(context.tr('newPassword'),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _newCtrl,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                hintText: context.tr('createNewPassword'),
                helperText: minLengthMessage,
                suffixIcon: IconButton(
                  icon: _obscureNew
                      ? MostawaIcon(MostawaIcons.eye,
                          color: ext.headingColor, size: 20)
                      : Icon(Icons.visibility_off_outlined,
                          color: ext.headingColor),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
              validator: (v) =>
                  (v ?? '').length < _minPasswordLength
                      ? minLengthMessage
                      : null,
            ),
            const SizedBox(height: 18),
            Text(context.tr('confirmPassword'),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: _obscureConfirm,
              decoration: InputDecoration(
                hintText: context.tr('reenterPassword'),
                suffixIcon: IconButton(
                  icon: _obscureConfirm
                      ? MostawaIcon(MostawaIcons.eye,
                          color: ext.headingColor, size: 20)
                      : Icon(Icons.visibility_off_outlined,
                          color: ext.headingColor),
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
              validator: (v) =>
                  v != _newCtrl.text ? context.tr('passwordsDoNotMatch') : null,
            ),
            const SizedBox(height: 30),
            PrimaryGradientButton(
              label: context.tr('updatePassword'),
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
