import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_provider.dart';

/// Screen 43: Settings — Notifications toggle, Appearance (Dark Mode + Text Size),
/// Live EN/AR Language switch with RTL support, and About Mostawa.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(settingsProvider.notifier).syncFromServer(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          // Notifications Toggle Card
          MostawaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: MostawaIcon(
                      MostawaIcons.bellFilled,
                      color: isDark ? ext.infoFg : const Color(0xFF3979ED),
                      size: 23,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('notifications'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.tr('manageNotifications'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              height: 1.3,
                              color: ext.mutedColor,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _MostawaSwitch(
                  value: settings.notificationsEnabled,
                  onChanged: notifier.setNotificationsEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Appearance Section
          Text(
            context.tr('appearance'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),

          // Dark Mode Toggle
          MostawaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: MostawaIcon(
                      MostawaIcons.moonStars,
                      color: ext.infoFg,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    context.tr('darkMode'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                _MostawaSwitch(
                  value: settings.isDarkMode,
                  onChanged: notifier.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Text Size Dropdown
          MostawaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Aa',
                    style: TextStyle(
                      color: ext.infoFg,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    context.tr('textSize'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<AppTextSize>(
                    value: settings.textSize,
                    isDense: true,
                    dropdownColor: ext.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    icon: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: MostawaIcon(
                        MostawaIcons.chevronDown,
                        color: ext.infoFg,
                        size: 14,
                      ),
                    ),
                    style: TextStyle(
                      color: ext.infoFg,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: AppTextSize.small,
                        child: Text(context.tr('textSmall')),
                      ),
                      DropdownMenuItem(
                        value: AppTextSize.medium,
                        child: Text(context.tr('textMedium')),
                      ),
                      DropdownMenuItem(
                        value: AppTextSize.large,
                        child: Text(context.tr('textLarge')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) notifier.setTextSize(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Language Section
          Text(
            context.tr('language'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          MostawaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: MostawaIcon(
                      MostawaIcons.globeLanguage,
                      color: ext.infoFg,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    context.tr('appLanguage'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: settings.languageCode,
                    isDense: true,
                    dropdownColor: ext.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    icon: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: MostawaIcon(
                        MostawaIcons.chevronDown,
                        color: ext.infoFg,
                        size: 14,
                      ),
                    ),
                    style: TextStyle(
                      color: ext.infoFg,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ar', child: Text('العربية')),
                    ],
                    onChanged: (code) {
                      if (code != null) notifier.setLanguage(code);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // About Section
          Text(
            context.tr('about'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          MostawaCard(
            onTap: () => context.push(AppRoutes.aboutMostawa),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: MostawaIcon(
                      MostawaIcons.aboutInfo,
                      color: isDark ? ext.infoFg : AppColors.primaryRoyal,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    context.tr('aboutMostawa'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                MostawaIcon(
                  MostawaIcons.chevronRight,
                  color: ext.infoFg,
                  size: 15,
                  matchTextDirection: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sleek iOS-style pill toggle matching Figma Screen 43 (solid royal-blue track when ON,
/// soft pale-blue track + elevated white thumb when OFF, RTL-aware).
class _MostawaSwitch extends StatelessWidget {
  const _MostawaSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final offTrack = isDark ? ext.softSurface : const Color(0xFFF0F4FC);

    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 50,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: value ? AppColors.primaryRoyal : offTrack,
            border: value
                ? null
                : Border.all(
                    color: ext.cardBorder.withAlpha(isDark ? 160 : 120),
                    width: 1,
                  ),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(value ? 32 : 24),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
