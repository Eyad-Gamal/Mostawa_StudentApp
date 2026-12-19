import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/subject_icon_box.dart';
import '../../domain/entities/schedule_class.dart';
import '../providers/schedule_provider.dart';

/// Screens 33–35: Class Detail Bottom Sheet with 3 Attendance CTA states:
/// Attendance Not Open Yet (disabled), Attendance Recorded (confirmed), Scan to Attend (QR).
class ClassDetailBottomSheet extends ConsumerWidget {
  const ClassDetailBottomSheet({super.key, required this.session});

  final ScheduleClass session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final softBorder = isDark ? ext.cardBorder : Colors.transparent;
    final dividerColor = ext.cardBorder.withAlpha(180);

    return Container(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ext.cardBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Subject Header + Close Button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SubjectIconBox(
                    subject: session.subject,
                    size: 64,
                    iconSize: 30,
                    borderRadius: 18,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.subject,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            session.lessonTitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: ext.mutedColor,
                                  fontSize: 13.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: ext.softSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: MostawaIcon(
                          MostawaIcons.closeX,
                          size: 13,
                          color: ext.headingColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 3 Info Tiles: Date | Time | Location
              MostawaCard(
                backgroundColor: ext.softSurface,
                borderColor: softBorder,
                borderRadius: 16,
                elevated: false,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                child: Row(
                  children: [
                    _MiniInfoColumn(
                      svgIcon: MostawaIcons.calendarNavy,
                      value: session.dateLabel,
                      label: context.tr('date'),
                    ),
                    _VerticalSeparator(color: dividerColor),
                    _MiniInfoColumn(
                      svgIcon: MostawaIcons.clockSky,
                      value: session.timeRange.split('–').first.trim(),
                      label: context.tr('time'),
                    ),
                    _VerticalSeparator(color: dividerColor),
                    _MiniInfoColumn(
                      svgIcon: MostawaIcons.usersGroup,
                      value: session.room,
                      label: context.tr('location'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Teacher & Mode Row
              MostawaCard(
                backgroundColor: ext.softSurface,
                borderColor: softBorder,
                borderRadius: 16,
                elevated: false,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          MostawaIcon(
                            MostawaIcons.teacherSky,
                            size: 19,
                            color: ext.infoFg,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              session.teacherName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 22,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: dividerColor,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          MostawaIcon(
                            MostawaIcons.locationSky,
                            size: 19,
                            color: ext.infoFg,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              session.modeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // About This Lesson Card
              MostawaCard(
                backgroundColor: ext.softSurface,
                borderColor: softBorder,
                borderRadius: 16,
                elevated: false,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const MostawaIcon(
                      MostawaIcons.infoFilled,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('aboutThisLesson'),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            session.lessonDescription,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: ext.mutedColor,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 3 Attendance Action Button States (Screens 33, 34, 35)
              _buildAttendanceAction(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceAction(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;

    return switch (session.attendanceState) {
      ClassAttendanceState.notOpenYet => _AttendanceOutlineButton(
          label: context.tr('attendanceNotOpenYet'),
          leading: Icon(
            Icons.watch_later_rounded,
            size: 20,
            color: ext.headingColor,
          ),
          onPressed: null,
        ),
      ClassAttendanceState.attended => _AttendanceOutlineButton(
          label: context.tr('attendanceRecorded'),
          leading: Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: ext.headingColor,
          ),
          onPressed: null,
        ),
      ClassAttendanceState.scanOpen => _AttendanceOutlineButton(
          label: context.tr('scanToAttend'),
          leading: MostawaIcon(
            MostawaIcons.qrCode,
            size: 20,
            color: ext.headingColor,
          ),
          onPressed: () async {
            Navigator.of(context).pop();
            final scanned = await context.push<bool>(
              AppRoutes.qrScanner,
              extra: session.attendanceSessionId ?? session.id,
            );
            if (scanned == true) {
              await ref
                  .read(scheduleRepositoryProvider)
                  .markClassAttendedLocally(session.id);
              ref.invalidate(scheduleClassesProvider);
            }
          },
        ),
    };
  }
}

/// Outlined white-surface button with sky-blue hairline border, soft glow shadow,
/// and bold navy icon + label matching reference Screens 33, 34, and 35.
class _AttendanceOutlineButton extends StatelessWidget {
  const _AttendanceOutlineButton({
    required this.label,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ext.infoFg.withAlpha(125),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: ext.infoFg.withAlpha(32),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 50,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  leading,
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ext.headingColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class _MiniInfoColumn extends StatelessWidget {
  const _MiniInfoColumn({
    required this.svgIcon,
    required this.value,
    required this.label,
  });

  final String svgIcon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Expanded(
      child: Column(
        children: [
          MostawaIcon(svgIcon, size: 20, color: ext.infoFg),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ext.mutedColor,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}

class _VerticalSeparator extends StatelessWidget {
  const _VerticalSeparator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 38, color: color);
  }
}
