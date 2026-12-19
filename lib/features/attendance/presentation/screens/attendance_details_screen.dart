import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/subject_icon_box.dart';
import '../../domain/entities/attendance_models.dart';
import '../providers/attendance_provider.dart';

/// Screens 39–40: Attendance Details with Subject Filter Chips, Interactive Monthly Calendar,
/// Legend, and Selected-Day Session Detail Card with realistic AM/PM times.
class AttendanceDetailsScreen extends ConsumerStatefulWidget {
  const AttendanceDetailsScreen({super.key});

  @override
  ConsumerState<AttendanceDetailsScreen> createState() =>
      _AttendanceDetailsScreenState();
}

class _AttendanceDetailsScreenState
    extends ConsumerState<AttendanceDetailsScreen> {
  DateTime? _selectedDate = DateTime.now();

  static const _weekdaysEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _weekdaysAr = ['أحد', 'اثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت'];

  void _shiftMonth(int delta) {
    final current = ref.read(selectedAttendanceMonthProvider);
    final next = DateTime(current.year, current.month + delta, 1);
    ref.read(selectedAttendanceMonthProvider.notifier).state = next;
    setState(() => _selectedDate = null);
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final selectedSubject = ref.watch(selectedAttendanceSubjectProvider);
    final currentMonth = ref.watch(selectedAttendanceMonthProvider);
    final recordsAsync = ref.watch(attendanceDetailsProvider);
    final subjectsAsync = ref.watch(attendanceBySubjectProvider);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode == 'ar';
    final weekdays = isArabic ? _weekdaysAr : _weekdaysEn;

    final seenNames = <String>{'all'};
    final filterEntries = <({String name, String? id})>[
      (name: 'All', id: null),
    ];

    void addSubjectChip(String rawName, String? id) {
      final trimmed = rawName.trim();
      if (trimmed.isEmpty) return;
      if (seenNames.add(trimmed.toLowerCase())) {
        filterEntries.add((name: trimmed, id: id));
      }
    }

    subjectsAsync.whenData((list) {
      for (final s in list) {
        addSubjectChip(s.subject, s.subjectId.isNotEmpty ? s.subjectId : null);
      }
    });

    if (filterEntries.length == 1) {
      recordsAsync.whenData((records) {
        for (final r in records) {
          addSubjectChip(
            r.subject,
            (r.subjectId != null && r.subjectId!.isNotEmpty)
                ? r.subjectId
                : null,
          );
        }
      });
    }

    return Scaffold(
      appBar: MostawaAppBar(
        title: context.tr('attendanceDetails'),
      ),
      body: Column(
        children: [
          // Subject Filter Chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: filterEntries.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final entry = filterEntries[index];
                final label =
                    entry.name == 'All' ? context.tr('all') : entry.name;
                return Center(
                  child: MostawaFilterChip(
                    label: label,
                    selected: selectedSubject == entry.name,
                    onTap: () {
                      ref
                          .read(selectedAttendanceSubjectProvider.notifier)
                          .state = entry.name;
                      ref
                          .read(selectedAttendanceSubjectIdProvider.notifier)
                          .state = entry.id;
                      setState(() => _selectedDate = null);
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: recordsAsync.when(
              loading: () => const MostawaLoadingList(itemCount: 3),
              error: (err, _) => MostawaErrorView(
                message: err.toString(),
                onRetry: () => ref.invalidate(attendanceDetailsProvider),
              ),
              data: (records) {
                final recordsByDay = <int, List<AttendanceSessionRecord>>{};
                for (final r in records) {
                  recordsByDay.putIfAbsent(r.date.day, () => []).add(r);
                }

                final selectedRecords = _selectedDate != null &&
                        _selectedDate!.year == currentMonth.year &&
                        _selectedDate!.month == currentMonth.month
                    ? (recordsByDay[_selectedDate!.day] ??
                        const <AttendanceSessionRecord>[])
                    : const <AttendanceSessionRecord>[];

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  children: [
                    // Month Navigation Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: MostawaIcon(
                            MostawaIcons.calendarPrev,
                            color: ext.infoFg,
                            size: 20,
                            matchTextDirection: true,
                          ),
                          onPressed: () => _shiftMonth(-1),
                        ),
                        Text(
                          DateFormat.yMMMM().format(currentMonth),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: MostawaIcon(
                            MostawaIcons.calendarNext,
                            color: ext.infoFg,
                            size: 20,
                            matchTextDirection: true,
                          ),
                          onPressed: () => _shiftMonth(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Weekday Labels
                    Row(
                      children: weekdays
                          .map(
                            (d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 12,
                                        color: ext.headingColor.withAlpha(185),
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),

                    // Interactive Month Calendar Grid
                    _buildCalendarGrid(context, currentMonth, recordsByDay),

                    const SizedBox(height: 18),

                    // Present / Absent Legend Pill
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: ext.softSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ext.cardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LegendDot(
                              fillColor: ext.successBg,
                              borderColor: ext.successFg.withAlpha(80),
                              label: context.tr('statusPresent'),
                            ),
                            const SizedBox(width: 26),
                            _LegendDot(
                              fillColor: ext.dangerBg,
                              borderColor: ext.dangerFg.withAlpha(80),
                              label: context.tr('statusAbsent'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Selected Day Detail Card (Screen 40)
                    if (_selectedDate != null)
                      _buildSelectedDaySection(
                        context,
                        _selectedDate!,
                        selectedRecords,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    DateTime month,
    Map<int, List<AttendanceSessionRecord>> recordsByDay,
  ) {
    final ext = context.mostawaTheme;
    final firstDay = DateTime(month.year, month.month, 1);
    final leadingBlanks = firstDay.weekday % 7; // Sunday = 0
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final prevMonthLastDay = DateTime(month.year, month.month, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final dayNum = index - leadingBlanks + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          final overflowDay = dayNum < 1
              ? prevMonthLastDay + dayNum
              : dayNum - daysInMonth;
          return Center(
            child: GestureDetector(
              onTap: () => _shiftMonth(dayNum < 1 ? -1 : 1),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ext.softSurface.withAlpha(140),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$overflowDay',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: ext.mutedColor.withAlpha(155),
                  ),
                ),
              ),
            ),
          );
        }

        final cellDate = DateTime(month.year, month.month, dayNum);
        final dayRecords = recordsByDay[dayNum] ?? const [];
        final isSelected = _selectedDate != null &&
            _selectedDate!.year == cellDate.year &&
            _selectedDate!.month == cellDate.month &&
            _selectedDate!.day == cellDate.day;

        Color bg = ext.softSurface;
        Color fg = ext.headingColor;

        if (dayRecords.isNotEmpty) {
          final hasAbsent =
              dayRecords.any((r) => r.status == AttendanceRecordStatus.absent);
          final hasAttended = dayRecords.any((r) => r.status.isAttended);
          final isMixed = hasAbsent && hasAttended;
          if (isSelected) {
            bg = isMixed
                ? ext.warningFg
                : (hasAttended ? ext.successFg : ext.dangerFg);
            fg = Colors.white;
          } else {
            bg = isMixed
                ? ext.warningBg
                : (hasAttended ? ext.successBg : ext.dangerBg);
            fg = ext.headingColor;
          }
        } else if (isSelected) {
          bg = ext.infoFg;
          fg = Colors.white;
        }

        return Center(
          child: GestureDetector(
            onTap: () => setState(() => _selectedDate = cellDate),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$dayNum',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedDaySection(
    BuildContext context,
    DateTime date,
    List<AttendanceSessionRecord> records,
  ) {
    final ext = context.mostawaTheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final formattedDate = DateFormat.yMMMd().format(date);

    if (records.isEmpty) {
      return MostawaCard(
        backgroundColor: ext.softSurface,
        elevated: false,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            MostawaIcon(
              MostawaIcons.calendarQuiz,
              color: ext.mutedColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$formattedDate — ${context.tr('noSessionOnDate')}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: ext.mutedColor),
              ),
            ),
          ],
        ),
      );
    }

    Widget badgeForRecord(AttendanceSessionRecord record) {
      return switch (record.status) {
        AttendanceRecordStatus.present => StatusBadge(
            label: context.tr('statusPresent'),
            tone: BadgeTone.success,
            svgIcon: MostawaIcons.presentCircle,
            tintSvg: false,
          ),
        AttendanceRecordStatus.late => StatusBadge(
            label: isArabic ? 'متأخر' : 'Late',
            tone: BadgeTone.warning,
          ),
        AttendanceRecordStatus.excused => StatusBadge(
            label: isArabic ? 'بعذر' : 'Excused',
            tone: BadgeTone.info,
          ),
        AttendanceRecordStatus.absent => StatusBadge(
            label: context.tr('statusAbsent'),
            tone: BadgeTone.danger,
            svgIcon: MostawaIcons.absentCircle,
            tintSvg: false,
          ),
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < records.length; i++) ...[
          if (i > 0) const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                i == 0 ? formattedDate : records[i].subject,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              badgeForRecord(records[i]),
            ],
          ),
          const SizedBox(height: 14),
          MostawaCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                SubjectIconBox(
                  subject: records[i].subject,
                  size: 44,
                  iconSize: 22,
                  borderRadius: 12,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        records[i].subject,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        records[i].classLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
          const SizedBox(height: 12),
          MostawaCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: ext.tintSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: MostawaIcon(
                      MostawaIcons.clockSky,
                      color: ext.infoFg,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  records[i].timeRange,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.fillColor,
    required this.borderColor,
    required this.label,
  });

  final Color fillColor;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: fillColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
