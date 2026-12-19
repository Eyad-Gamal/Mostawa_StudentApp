import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_illustrations.dart';
import '../../../../core/widgets/mostawa_logo.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/home_dashboard.dart';
import '../providers/home_provider.dart';

/// Screen 09: Home Dashboard — Top bar, Greeting, Hero Due-Today Card, Upcoming Tasks, Quick Access.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final dashboardAsync = ref.watch(homeDashboardProvider);
    final authUser = ref.watch(authProvider).user;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(homeDashboardProvider.notifier).refresh(),
          child: dashboardAsync.when(
            loading: () => const MostawaLoadingList(itemCount: 4),
            error: (err, _) => MostawaErrorView(
              message: err.toString(),
              onRetry: () => ref.read(homeDashboardProvider.notifier).refresh(),
            ),
            data: (dashboard) {
              final authFirst = authUser?.firstName.trim() ?? '';
              final dashFirst = dashboard.studentFirstName.trim();
              final firstName = authFirst.isNotEmpty
                  ? authFirst
                  : (dashFirst.isNotEmpty
                      ? dashFirst
                      : (context.l10n.isArabic ? 'طالب' : 'Student'));

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  // Top Bar: Logo + Notifications + Quick QR Scan + AI Insights
                  Row(
                    children: [
                      const MostawaLogo(markSize: 28, fontSize: 18),
                      const Spacer(),
                      _TopIconAction(
                        svgIcon: MostawaIcons.bellOutline,
                        showDot: dashboard.unreadNotificationsCount > 0,
                        tooltip: context.tr('notifications'),
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                      const SizedBox(width: 4),
                      _TopIconAction(
                        svgIcon: MostawaIcons.qrScanFrame,
                        tooltip: context.tr('quickScan'),
                        onTap: () => context.push(AppRoutes.qrScanner),
                      ),
                      const SizedBox(width: 4),
                      _TopIconAction(
                        svgIcon: MostawaIcons.brainAi,
                        showDot: dashboard.learningGapAlertCount > 0,
                        tooltip: context.tr('learningGapInsights'),
                        onTap: () => context.push(AppRoutes.learningGaps),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Greeting
                  Text(
                    '${context.tr('helloStudent', {'name': firstName})} 👋',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('homeSubtitle'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ext.headingColor.withAlpha(165),
                        ),
                  ),
                  const SizedBox(height: 18),

                  // Hero Due-Today Card (or clean caught-up empty state)
                  if (dashboard.dueToday != null)
                    _DueTodayHeroCard(assignment: dashboard.dueToday!)
                  else
                    const _NoDueTodayCard(),

                  const SizedBox(height: 22),

                  // Upcoming Tasks
                  Text(
                    context.tr('upcomingTasks'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (dashboard.upcomingTasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: _EmptyUpcomingTasksCard(),
                    )
                  else
                    ...dashboard.upcomingTasks.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _UpcomingTaskTile(task: task),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // Quick Access Grid (Assignments & Quizzes)
                  Text(
                    context.tr('quickAccess'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAccessCard(
                          svgIcon: MostawaIcons.clipboardGradient,
                          label: context.tr('assignments'),
                          onTap: () => context.push(AppRoutes.assignments),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _QuickAccessCard(
                          svgIcon: MostawaIcons.calendarGradient,
                          label: context.tr('quizzes'),
                          onTap: () => context.push(AppRoutes.quizzes),
                        ),
                      ),
                    ],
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

class _TopIconAction extends StatelessWidget {
  const _TopIconAction({
    required this.svgIcon,
    required this.onTap,
    required this.tooltip,
    this.showDot = false,
  });

  final String svgIcon;
  final VoidCallback onTap;
  final String tooltip;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              MostawaIcon(svgIcon, size: 23, color: ext.headingColor),
              if (showDot)
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: ext.dangerFg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueTodayHeroCard extends StatelessWidget {
  const _DueTodayHeroCard({required this.assignment});

  final DueTodayAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      gradient: ext.heroCardGradient,
      borderColor: Colors.transparent,
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(
            label: context.tr('dueToday'),
            tone: BadgeTone.danger,
            svgIcon: MostawaIcons.clockFilledRed,
            compact: true,
          ),
          const SizedBox(height: 10),
          Text(
            assignment.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (assignment.dueTime.trim().isNotEmpty) ...[
                      Row(
                        children: [
                          const MostawaIcon(
                            MostawaIcons.calendarGradient,
                            size: 19,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              context.tr('dueBy', {'time': assignment.dueTime}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      assignment.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(210),
                            height: 1.35,
                          ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 192,
                      child: PrimaryGradientButton(
                        label: context.tr('viewAssignment'),
                        trailingSvg: MostawaIcons.arrowForward,
                        height: 38,
                        borderRadius: 22,
                        onPressed: () => context.push(
                          AppRoutes.assignmentDetailsPath(assignment.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const HeroClockGraphic(size: 104),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpcomingTaskTile extends StatelessWidget {
  const _UpcomingTaskTile({required this.task});

  final UpcomingTask task;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () {
        if (task.type == UpcomingTaskType.assignment) {
          context.push(AppRoutes.assignmentDetailsPath(task.id));
        } else {
          context.push(AppRoutes.quizDetailsPath(task.id));
        }
      },
      child: Row(
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: Center(
              child: MostawaIcon(
                task.type == UpcomingTaskType.assignment
                    ? MostawaIcons.document
                    : MostawaIcons.quizBubble,
                color: ext.headingColor,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  task.dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ext.headingColor.withAlpha(185),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(
            label: task.badgeLabel,
            tone: task.isUrgent ? BadgeTone.danger : BadgeTone.info,
            compact: true,
          ),
          const SizedBox(width: 6),
          MostawaIcon(
            MostawaIcons.chevronRight,
            color: ext.infoFg,
            size: 16,
            matchTextDirection: true,
          ),
        ],
      ),
    );
  }
}

class _NoDueTodayCard extends StatelessWidget {
  const _NoDueTodayCard();

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      gradient: ext.heroCardGradient,
      borderColor: Colors.transparent,
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: ext.successBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: MostawaIcon(
                MostawaIcons.checkCircleGreen,
                color: ext.successFg,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('noDueToday'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('noDueTodayDesc'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ext.headingColor.withAlpha(205),
                        height: 1.35,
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

class _EmptyUpcomingTasksCard extends StatelessWidget {
  const _EmptyUpcomingTasksCard();

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ext.infoBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.event_available_rounded,
              color: ext.infoFg,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('noUpcomingTasks'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  context.tr('noUpcomingTasksDesc'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: ext.headingColor.withAlpha(185),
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

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.svgIcon,
    required this.label,
    required this.onTap,
  });

  final String svgIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MostawaCard(
      borderRadius: 16,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        children: [
          MostawaIcon(svgIcon, size: 34),
          const SizedBox(height: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
