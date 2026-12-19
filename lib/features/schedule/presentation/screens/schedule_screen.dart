import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/subject_icon_box.dart';
import '../../domain/entities/schedule_class.dart';
import '../providers/schedule_provider.dart';
import '../widgets/class_detail_bottom_sheet.dart';

/// Screen 32: Schedule with Sun–Thu selector, class count badge, class cards, and Pro Tip banner.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekDays = ref.watch(activeScheduleWeekDaysProvider);
    final selectedIdx =
        ref.watch(selectedScheduleDayIndexProvider).clamp(0, weekDays.length - 1);
    final selectedDay = weekDays[selectedIdx];
    final classesAsync = ref.watch(scheduleClassesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(scheduleClassesProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text(
                context.tr('schedule'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('scheduleSubtitle'),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: ext.mutedColor),
              ),
              const SizedBox(height: 18),

              // Sun - Thu Horizontal Day Selector
              Row(
                children: List.generate(weekDays.length, (index) {
                  final day = weekDays[index];
                  final isSelected = index == selectedIdx;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: index < weekDays.length - 1 ? 8 : 0,
                      ),
                      child: GestureDetector(
                        onTap: () => ref
                            .read(selectedScheduleDayIndexProvider.notifier)
                            .state = index,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primaryAqua,
                                      AppColors.primarySky,
                                    ],
                                  )
                                : null,
                            color: isSelected ? null : ext.cardSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: isDark
                                        ? ext.cardBorder
                                        : ext.cardBorder.withAlpha(150),
                                    width: 1,
                                  ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: AppColors.primarySky.withAlpha(70),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                )
                              else
                                BoxShadow(
                                  color: ext.cardShadowColor,
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                day.dayShort,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white.withAlpha(235)
                                      : ext.headingColor.withAlpha(190),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                day.dayNumber,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : ext.headingColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),

              // Date Header + Class Count Pill
              classesAsync.when(
                loading: () => const MostawaLoadingList(itemCount: 3),
                error: (err, _) => MostawaErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(scheduleClassesProvider),
                ),
                data: (classes) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          MostawaIcon(
                            MostawaIcons.calendarNavy,
                            size: 19,
                            color: ext.headingColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedDay.fullDateLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: ext.primaryGradient,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: ext.cardShadowColor.withAlpha(55),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              context.tr(
                                'classesCount',
                                {'count': '${classes.length}'},
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (classes.isEmpty)
                        MostawaEmptyView(
                          icon: Icons.event_available_outlined,
                          title: context.tr('noClassesToday'),
                        )
                      else
                        ...classes.map(
                          (session) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _ScheduleClassCard(
                              session: session,
                              onTap: () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) =>
                                      ClassDetailBottomSheet(session: session),
                                );
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      // Pro Tip! Banner
                      MostawaCard(
                        backgroundColor: ext.softSurface,
                        borderColor:
                            isDark ? ext.cardBorder : Colors.transparent,
                        borderRadius: 18,
                        elevated: false,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const MostawaIcon(
                                  MostawaIcons.lightbulb,
                                  size: 42,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.tr('proTip'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        context.tr('proTipDesc'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: ext.mutedColor,
                                              fontSize: 12,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            PrimaryGradientButton(
                              label: context.tr('goToAssignments'),
                              trailingSvg: MostawaIcons.arrowForward,
                              height: 46,
                              borderRadius: 14,
                              onPressed: () =>
                                  context.push(AppRoutes.assignments),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleClassCard extends StatelessWidget {
  const _ScheduleClassCard({
    required this.session,
    required this.onTap,
  });

  final ScheduleClass session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final Widget badge = session.isCancelled
        ? StatusBadge(
            label: isArabic ? 'ملغاة' : 'Cancelled',
            tone: BadgeTone.danger,
            compact: true,
          )
        : session.isHoliday
            ? StatusBadge(
                label: isArabic ? 'إجازة' : 'Holiday',
                tone: BadgeTone.purple,
                compact: true,
              )
            : switch (session.status) {
                ScheduleClassStatus.attended => StatusBadge(
                    label: context.tr('statusAttended'),
                    tone: BadgeTone.success,
                    compact: true,
                  ),
                ScheduleClassStatus.inProgress => StatusBadge(
                    label: context.tr('statusInProgress'),
                    tone: BadgeTone.info,
                    compact: true,
                  ),
                ScheduleClassStatus.upcoming => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: ext.softSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.tr('statusUpcoming'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: ext.headingColor,
                      ),
                    ),
                  ),
                ScheduleClassStatus.notAvailable => StatusBadge(
                    label: context.tr('statusNotAvailable'),
                    tone: BadgeTone.purple,
                    compact: true,
                  ),
              };

    return MostawaCard(
      onTap: onTap,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: ext.cardShadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SubjectIconBox(
              subject: session.subject,
              size: 60,
              iconSize: 27,
              borderRadius: 16,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                _MetaRow(
                  svgIcon: MostawaIcons.clockOutline,
                  text: session.timeRange,
                ),
                const SizedBox(height: 3.5),
                _MetaRow(
                  svgIcon: MostawaIcons.personOutline,
                  text: session.teacherName,
                ),
                const SizedBox(height: 3.5),
                _MetaRow(
                  svgIcon: MostawaIcons.locationPin,
                  text: session.room,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          badge,
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.svgIcon, required this.text});

  final String svgIcon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Row(
      children: [
        MostawaIcon(svgIcon, size: 14, color: ext.mutedColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ext.mutedColor,
                  fontSize: 12,
                ),
          ),
        ),
      ],
    );
  }
}
