import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_illustrations.dart';
import '../../../../core/widgets/radial_progress_ring.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/grade_models.dart';
import '../providers/grades_provider.dart';

/// Screen 36: My Grades — Overall hero banner, Subject Progress, 3 Donut Breakdown, Recent Activity.
class GradesScreen extends ConsumerStatefulWidget {
  const GradesScreen({super.key});

  @override
  ConsumerState<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends ConsumerState<GradesScreen> {
  bool _showAllActivity = false;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final selectedPeriod = ref.watch(selectedGradePeriodProvider);
    final gradesAsync = ref.watch(gradesOverviewProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(gradesOverviewProvider),
          child: gradesAsync.when(
            loading: () => const MostawaLoadingList(itemCount: 4),
            error: (err, _) => MostawaErrorView(
              message: err.toString(),
              onRetry: () => ref.invalidate(gradesOverviewProvider),
            ),
            data: (overview) {
              final visibleActivities = _showAllActivity
                  ? overview.recentActivities
                  : overview.recentActivities.take(3).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(
                    context.tr('myGrades'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('gradesSubtitle'),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: ext.mutedColor),
                  ),
                  const SizedBox(height: 18),

                  // Overall Performance Gradient Hero Card
                  GradesHeroBanner(
                    title: context.tr('overallPerformance'),
                    percentage: overview.overallPercentage,
                    trendLabel: overview.trendLabel,
                    letterGrade: overview.letterGrade,
                  ),
                  const SizedBox(height: 22),

                  // Subject Progress
                  Text(
                    context.tr('subjectProgress'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 14),
                  if (overview.subjects.isEmpty)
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
                            Icons.school_outlined,
                            color: ext.mutedColor,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('noGradesYet'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.tr('noGradesYetDesc'),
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
                    ...overview.subjects.map(
                      (subject) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SubjectProgressRow(
                          subject: subject,
                          onTap: () => context.push(
                            AppRoutes.subjectGradesPath(subject.id),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),

                  // Performance Breakdown Header + Timeframe Dropdown + 3 Donut Rings
                  PerformanceBreakdownSection(
                    selectedPeriod: selectedPeriod,
                    breakdown: overview.breakdown,
                    onPeriodChanged: (val) {
                      ref.read(selectedGradePeriodProvider.notifier).state =
                          val;
                    },
                  ),
                  const SizedBox(height: 22),

                  // Recent Activity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('recentActivity'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      if (overview.recentActivities.length > 3)
                        InkWell(
                          onTap: () => setState(
                            () => _showAllActivity = !_showAllActivity,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.tr('viewAll'),
                                  style: TextStyle(
                                    color: ext.infoFg,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                _showAllActivity
                                    ? Icon(
                                        Icons.keyboard_arrow_up_rounded,
                                        color: ext.infoFg,
                                        size: 17,
                                      )
                                    : MostawaIcon(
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
                  const SizedBox(height: 10),
                  if (visibleActivities.isEmpty)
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
                            Icons.assignment_outlined,
                            color: ext.mutedColor,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.tr('noRecentActivity'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: ext.mutedColor),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...visibleActivities.map(
                      (activity) => Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: GradedActivityTile(activity: activity),
                      ),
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

/// Shared gradient hero banner for both Screen 36 (My Grades) and Screen 37 (Subject Detail).
class GradesHeroBanner extends StatelessWidget {
  const GradesHeroBanner({
    super.key,
    required this.title,
    required this.percentage,
    required this.trendLabel,
    this.letterGrade,
  });

  final String title;
  final int percentage;
  final String trendLabel;
  final String? letterGrade;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNegativeTrend = trendLabel.trim().startsWith('-');
    final displayScore = (letterGrade != null && letterGrade!.isNotEmpty)
        ? '$percentage%  $letterGrade'
        : '$percentage%';

    return MostawaCard(
      gradient: ext.heroCardGradient,
      borderColor: isDark ? ext.cardBorder : Colors.transparent,
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const MostawaIcon(MostawaIcons.trendUp, size: 42),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: ext.headingColor.withAlpha(215),
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayScore,
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StatusBadge(
                  label: trendLabel,
                  tone: isNegativeTrend ? BadgeTone.danger : BadgeTone.success,
                  icon: isNegativeTrend
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const HeroGradesGraphic(size: 86),
        ],
      ),
    );
  }
}

/// Shared Performance Breakdown header, timeframe dropdown, and 3 donut rings card
/// matching Screens 36 & 37.
class PerformanceBreakdownSection extends StatelessWidget {
  const PerformanceBreakdownSection({
    super.key,
    required this.selectedPeriod,
    required this.breakdown,
    required this.onPeriodChanged,
  });

  final String selectedPeriod;
  final GradeBreakdown breakdown;
  final ValueChanged<String> onPeriodChanged;

  static const _periods = ['This Month', 'This Term', 'All'];

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = ext.cardBorder.withAlpha(110);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.tr('performanceBreakdown'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedPeriod,
                isDense: true,
                icon: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: MostawaIcon(
                    MostawaIcons.chevronDown,
                    color: ext.infoFg,
                    size: 13,
                  ),
                ),
                style: TextStyle(
                  color: ext.infoFg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                items: _periods.map((period) {
                  final label = switch (period) {
                    'This Month' => context.tr('thisMonth'),
                    'This Term' => context.tr('thisTerm'),
                    _ => context.tr('all'),
                  };
                  return DropdownMenuItem(
                    value: period,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    onPeriodChanged(val);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MostawaCard(
          borderRadius: 16,
          borderColor: isDark ? ext.cardBorder : ext.infoFg.withAlpha(90),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: RadialProgressRing(
                  percentage: breakdown.assignmentsPercent.toDouble(),
                  size: 80,
                  strokeWidth: 9,
                  valueFontSize: 17,
                  label: context.tr('assignments'),
                ),
              ),
              Container(width: 1, height: 68, color: dividerColor),
              Expanded(
                child: RadialProgressRing(
                  percentage: breakdown.quizzesPercent.toDouble(),
                  size: 80,
                  strokeWidth: 9,
                  valueFontSize: 17,
                  label: context.tr('quizzes'),
                ),
              ),
              Container(width: 1, height: 68, color: dividerColor),
              Expanded(
                child: RadialProgressRing(
                  percentage: breakdown.examsPercent.toDouble(),
                  size: 80,
                  strokeWidth: 9,
                  valueFontSize: 17,
                  label: context.tr('exams'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubjectProgressRow extends StatelessWidget {
  const _SubjectProgressRow({
    required this.subject,
    required this.onTap,
  });

  final SubjectGradeSummary subject;
  final VoidCallback onTap;

  String _svgForSubject(String name) {
    final key = name.toLowerCase();
    if (key.contains('math')) return MostawaIcons.subjectMath;
    if (key.contains('eng') || key.contains('arab')) {
      return MostawaIcons.subjectEnglish;
    }
    if (key.contains('chem') || key.contains('sci')) {
      return MostawaIcons.subjectScience;
    }
    if (key.contains('phys')) return MostawaIcons.subjectPhysics;
    if (key.contains('social') || key.contains('hist')) {
      return MostawaIcons.subjectSocial;
    }
    return MostawaIcons.bookCheck;
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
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
                  _svgForSubject(subject.name),
                  color: ext.infoFg,
                  size: 21,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 7),
                  MostawaProgressBar(
                    value: subject.percentage / 100.0,
                    height: 7.5,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 56),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ext.tintSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${subject.percentage}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ext.infoFg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared graded activity row used on both My Grades & Subject Grades Detail.
class GradedActivityTile extends StatelessWidget {
  const GradedActivityTile({super.key, required this.activity});

  final GradedActivity activity;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final svgIcon = switch (activity.type) {
      GradeActivityType.quiz => MostawaIcons.fileDocSky,
      GradeActivityType.exam => MostawaIcons.medalSky,
      GradeActivityType.assignment => MostawaIcons.assignmentCheckSky,
    };

    return MostawaCard(
      borderRadius: 16,
      borderColor: isDark ? ext.cardBorder : ext.cardBorder.withAlpha(175),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ext.tintSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: MostawaIcon(svgIcon, color: ext.infoFg, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${activity.dateLabel} · ${activity.subject}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ext.mutedColor,
                        fontSize: 11.5,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 70),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: ext.tintSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                activity.scoreLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ext.infoFg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
