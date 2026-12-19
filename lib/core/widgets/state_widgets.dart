import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/mostawa_theme_extension.dart';
import 'primary_gradient_button.dart';

/// Smooth animated linear progress bar with optional gradient or semantic solid fill.
class MostawaProgressBar extends StatelessWidget {
  const MostawaProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.useBrandGradient = true,
  });

  final double value; // 0.0 .. 1.0
  final double height;
  final Color? color;
  final bool useBrandGradient;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final clamped = value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: ext.tintSurface,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: clamped,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: (useBrandGradient && color == null)
                    ? ext.primaryGradient
                    : null,
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsing shimmer-like skeleton list shown while async providers load.
class MostawaLoadingList extends StatefulWidget {
  const MostawaLoadingList({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  State<MostawaLoadingList> createState() => _MostawaLoadingListState();
}

class _MostawaLoadingListState extends State<MostawaLoadingList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final opacity = 0.45 + (_controller.value * 0.45);
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, __) => Opacity(
            opacity: opacity,
            child: Container(
              height: 108,
              decoration: BoxDecoration(
                color: ext.softSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ext.cardBorder),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: ext.tintSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 14,
                          width: 140,
                          decoration: BoxDecoration(
                            color: ext.tintSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 12,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: ext.tintSurface,
                            borderRadius: BorderRadius.circular(8),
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
      },
    );
  }
}

/// Clean empty state widget.
class MostawaEmptyView extends StatelessWidget {
  const MostawaEmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: ext.tintSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: ext.infoFg),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: ext.mutedColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Clean error state with retry action.
class MostawaErrorView extends StatelessWidget {
  const MostawaErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: ext.dangerBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded, size: 34, color: ext.dangerFg),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('somethingWentWrong'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: ext.mutedColor),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 180,
              child: PrimaryGradientButton(
                label: context.tr('retry'),
                height: 44,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
