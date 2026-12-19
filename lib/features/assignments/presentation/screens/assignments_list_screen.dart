import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/assignment.dart';
import '../providers/assignments_provider.dart';
import '../widgets/assignment_ui_widgets.dart';

/// Screens 10–11: Assignments List with dynamic subject filter chips and Recent/History sections.
class AssignmentsListScreen extends ConsumerWidget {
  const AssignmentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedAssignmentSubjectProvider);
    final allAssignmentsAsync = ref.watch(allAssignmentsProvider);

    final subjects = <String>['Recent'];
    final allItems = allAssignmentsAsync.valueOrNull;
    if (allItems != null) {
      final seenLower = <String>{};
      for (final item in allItems) {
        final subj = item.subject.trim();
        if (subj.isNotEmpty && seenLower.add(subj.toLowerCase())) {
          subjects.add(subj);
        }
      }
    }
    final activeSubject = subjects.contains(selected) ? selected : 'Recent';

    final title = activeSubject == 'Recent'
        ? context.tr('assignments')
        : '$activeSubject ${context.tr('assignments')}';

    return Scaffold(
      appBar: MostawaAppBar(title: title),
      body: Column(
        children: [
          // Horizontal filter chips built dynamically from the student's actual subjects
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: subjects.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final subject = subjects[index];
                final label =
                    subject == 'Recent' ? context.tr('recent') : subject;
                return Center(
                  child: MostawaFilterChip(
                    label: label,
                    selected: activeSubject == subject,
                    onTap: () => ref
                        .read(selectedAssignmentSubjectProvider.notifier)
                        .state = subject,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(allAssignmentsProvider);
                ref.invalidate(assignmentsListProvider);
              },
              child: allAssignmentsAsync.when(
                loading: () => const MostawaLoadingList(itemCount: 4),
                error: (err, _) => MostawaErrorView(
                  message: err.toString(),
                  onRetry: () {
                    ref.invalidate(allAssignmentsProvider);
                    ref.invalidate(assignmentsListProvider);
                  },
                ),
                data: (allAssignments) {
                  final assignments = activeSubject == 'Recent'
                      ? allAssignments
                      : allAssignments
                          .where(
                            (a) =>
                                a.subject.trim().toLowerCase() ==
                                activeSubject.toLowerCase(),
                          )
                          .toList();

                  if (assignments.isEmpty) {
                    return MostawaEmptyView(
                      icon: Icons.assignment_outlined,
                      title: context.tr('noAssignments'),
                      subtitle: context.tr('noAssignmentsDesc'),
                    );
                  }

                  if (activeSubject == 'Recent') {
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      itemCount: assignments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) => _AssignmentCard(
                        assignment: assignments[index],
                        showSubtitle: false,
                      ),
                    );
                  }

                  final recentItems =
                      assignments.where((a) => !a.isHistory).toList();
                  final historyItems =
                      assignments.where((a) => a.isHistory).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      if (recentItems.isNotEmpty) ...[
                        Text(
                          context.tr('recentAssignment'),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        ...recentItems.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _AssignmentCard(
                              assignment: a,
                              showSubtitle: true,
                            ),
                          ),
                        ),
                      ],
                      if (historyItems.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          context.tr('historyAssignment'),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        ...historyItems.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _AssignmentCard(
                              assignment: a,
                              showSubtitle: true,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({
    required this.assignment,
    required this.showSubtitle,
  });

  final Assignment assignment;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MostawaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssignmentSubjectTile(
                subject: assignment.subject,
                size: 70,
                iconSize: 32,
                borderRadius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            assignment.title,
                            style:
                                Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AssignmentStatusBadge(status: assignment.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      showSubtitle ? assignment.subtitle : assignment.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ext.headingColor,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        MostawaIcon(
                          MostawaIcons.calendarNavy,
                          size: 14,
                          color: ext.headingColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            assignment.dueDateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      color: ext.headingColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              thickness: 1,
              color: ext.cardBorder.withAlpha(isDark ? 90 : 120),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MostawaIcon(
                MostawaIcons.infoOutline,
                size: 19,
                color: ext.infoFg,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  assignment.instructions,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: ext.headingColor.withAlpha(220),
                        height: 1.35,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ViewDetailsButton(
            label: context.tr('viewDetails'),
            onPressed: () =>
                context.push(AppRoutes.assignmentDetailsPath(assignment.id)),
          ),
        ],
      ),
    );
  }
}

/// Soft-tinted View Details button with centered eye+label and right-aligned sky-blue chevron.
class _ViewDetailsButton extends StatelessWidget {
  const _ViewDetailsButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? ext.tintSurface : const Color(0xFFE6EEFF),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MostawaIcon(
                      MostawaIcons.eye,
                      size: 19,
                      color: ext.headingColor,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ext.headingColor,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                end: 16,
                child: MostawaIcon(
                  MostawaIcons.chevronRight,
                  size: 17,
                  color: ext.infoFg,
                  matchTextDirection: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
