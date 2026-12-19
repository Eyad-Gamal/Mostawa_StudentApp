import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/mostawa_theme_extension.dart';
import 'mostawa_icon.dart';

/// 5-tab Mostawa Bottom Navigation Bar with crisp active underline indicator.
class MostawaBottomNav extends StatelessWidget {
  const MostawaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      (MostawaIcons.navHomeOutline, MostawaIcons.navHomeFilled, context.tr('navHome')),
      (MostawaIcons.navScheduleOutline, MostawaIcons.navScheduleFilled, context.tr('navSchedule')),
      (MostawaIcons.navGradesOutline, MostawaIcons.navGradesFilled, context.tr('navGrades')),
      (MostawaIcons.navAttendanceOutline, MostawaIcons.navAttendanceFilled, context.tr('navAttendance')),
      (MostawaIcons.navProfileOutline, MostawaIcons.navProfileFilled, context.tr('navProfile')),
    ];

    return Container(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? ext.cardBorder : ext.cardBorder.withAlpha(90),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: ext.cardShadowColor,
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final itemColor = isSelected
                  ? ext.headingColor
                  : (isDark
                      ? ext.bodyColor.withAlpha(195)
                      : ext.headingColor);

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MostawaIcon(
                        isSelected ? item.$2 : item.$1,
                        size: 22,
                        color: itemColor,
                      ),
                      const SizedBox(height: 4),
                      IntrinsicWidth(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              item.$3,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: itemColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 2,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? ext.headingColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
