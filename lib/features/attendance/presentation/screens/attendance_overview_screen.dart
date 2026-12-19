import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/radial_progress_ring.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../providers/attendance_provider.dart';

/// Screen 38: Attendance Overview — Radial Ring, Threshold Warning Card, Summary, Recent Activity.
class AttendanceOverviewScreen extends ConsumerWidget {
  const AttendanceOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final overviewAsync = ref.watch(attendanceOverviewProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(attendanceOverviewProvider),
          child: overviewAsync.when(
            loading: () => const MostawaLoadingList(itemCount: 3),
            error: (err, _) => MostawaErrorView(
              message: err.toString(),
              onRetry: () => ref.invalidate(attendanceOverviewProvider),
            ),
            data: (overview) {
              final isLow = overview.totalCount > 0 &&
                  overview.overallPercentage <
                      AppConfig.attendanceWarningThreshold;
              // Matches Figma Component Sheet: Red ring + warning card (<75%),
              // Brand Cyan->Navy gradient ring + soft blue card (>=75%).
              final statusColor = isLow ? ext.dangerFg : ext.infoFg;
              final statusBg = isLow ? ext.dangerBg : ext.tintSurface;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(
                    context.tr('attendance'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('attendanceSubtitle'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: ext.mutedColor,
                        ),
                  ),
                  const SizedBox(height: 18),

                  // Overall Attendance Radial Ring Card
                  MostawaCard(
                    borderRadius: 18,
                    borderColor: statusColor.withAlpha(isLow ? 55 : 65),
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: MostawaIcon(
                                  MostawaIcons.calendarAttendance,
                                  color: statusColor,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              context.tr('overallAttendance'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        RadialProgressRing(
                          percentage: overview.overallPercentage.toDouble(),
                          size: 136,
                          strokeWidth: 11.5,
                          useBrandGradient: !isLow,
                          activeColor: isLow ? ext.dangerFg : null,
                          valueFontSize: 28,
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              MostawaIcon(
                                isLow
                                    ? MostawaIcons.warningFilledRed
                                    : MostawaIcons.checkCircleGreen,
                                color: statusColor,
                                size: 36,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isLow
                                          ? context.tr('lowAttendanceTitle')
                                          : context.tr('goodAttendanceTitle'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      isLow
                                          ? context.tr('lowAttendanceDesc')
                                          : context.tr('goodAttendanceDesc'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12.5,
                                            height: 1.35,
                                            color: ext.bodyColor.withAlpha(210),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Summary Cards
                  Text(
                    context.tr('summary'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AttendanceSummaryBox(
                          label: context.tr('statusPresent'),
                          count: overview.presentCount,
                          svgIcon: MostawaIcons.presentCircle,
                          bg: ext.successBg,
                          fg: ext.successFg,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _AttendanceSummaryBox(
                          label: context.tr('statusAbsent'),
                          count: overview.absentCount,
                          svgIcon: MostawaIcons.absentCircle,
                          bg: ext.dangerBg,
                          fg: ext.dangerFg,
                        ),
                      ),
                    ],
                  ),
                  if (overview.lateCount > 0 || overview.excusedCount > 0) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _AttendanceSummaryBox(
                            label:
                                Localizations.localeOf(context).languageCode ==
                                        'ar'
                                    ? 'متأخر'
                                    : 'Late',
                            count: overview.lateCount,
                            svgIcon: MostawaIcons.clockSky,
                            bg: ext.warningBg,
                            fg: ext.warningFg,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _AttendanceSummaryBox(
                            label:
                                Localizations.localeOf(context).languageCode ==
                                        'ar'
                                    ? 'بعذر'
                                    : 'Excused',
                            count: overview.excusedCount,
                            svgIcon: MostawaIcons.checkCircleGreen,
                            bg: ext.tintSurface,
                            fg: ext.infoFg,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Recent Activity Header + View All -> Attendance Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        context.tr('recentActivity'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      InkWell(
                        onTap: () => context.push(AppRoutes.attendanceDetails),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.tr('viewAll'),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: ext.infoFg,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              MostawaIcon(
                                MostawaIcons.chevronRight,
                                color: ext.infoFg,
                                size: 13,
                                matchTextDirection: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (overview.recentRecords.isEmpty)
                    MostawaCard(
                      backgroundColor: ext.softSurface,
                      elevated: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event_note_outlined,
                            color: ext.mutedColor,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('noAttendanceRecords'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.tr('noAttendanceRecordsDesc'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: ext.mutedColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...overview.recentRecords.map(
                    (record) {
                      final isPresent = record.status.isAttended;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MostawaCard(
                          onTap: () => context.push(AppRoutes.attendanceDetails),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              MostawaIcon(
                                isPresent
                                    ? MostawaIcons.presentCircle
                                    : MostawaIcons.absentCircle,
                                color: isPresent ? ext.successFg : ext.dangerFg,
                                size: 30,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.subject,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${record.classLabel} · ${DateFormat.MMMd().format(record.date)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12.5,
                                            color: ext.mutedColor,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AttendanceSummaryBox extends StatelessWidget {
  const _AttendanceSummaryBox({
    required this.label,
    required this.count,
    required this.svgIcon,
    required this.bg,
    required this.fg,
  });

  final String label;
  final int count;
  final String svgIcon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          MostawaIcon(svgIcon, color: fg, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: ext.headingColor.withAlpha(200),
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
