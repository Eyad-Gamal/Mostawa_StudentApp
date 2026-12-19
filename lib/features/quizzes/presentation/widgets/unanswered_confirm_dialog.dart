import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';

/// Screen 22: Unanswered Questions Confirmation Modal.
class UnansweredConfirmDialog extends StatelessWidget {
  const UnansweredConfirmDialog({
    super.key,
    required this.unansweredCount,
    required this.onGoBack,
    required this.onConfirmSubmit,
  });

  final int unansweredCount;
  final VoidCallback onGoBack;
  final VoidCallback onConfirmSubmit;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Dialog(
      backgroundColor: ext.cardSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: ext.cardBorder, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MostawaIcon(
              MostawaIcons.infoOutline,
              color: ext.infoFg,
              size: 56,
            ),
            const SizedBox(height: 18),
            Text(
              context.tr('unansweredTitle', {'count': '$unansweredCount'}),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('unansweredSubtitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ext.headingColor.withAlpha(200),
                  ),
            ),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: ext.cardShadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: SoftActionButton(
                label: context.tr('goBack'),
                backgroundColor: ext.cardSurface,
                borderColor: ext.cardBorder,
                foregroundColor: ext.headingColor,
                height: 48,
                borderRadius: 14,
                onPressed: onGoBack,
              ),
            ),
            const SizedBox(height: 12),
            PrimaryGradientButton(
              label: context.tr('submit'),
              height: 48,
              borderRadius: 14,
              onPressed: onConfirmSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
