import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../providers/grades_provider.dart';
import 'grades_screen.dart';

/// Screen 37: Subject Grades Detail filtered specifically to the selected subject.
class SubjectGradesScreen extends ConsumerWidget {
  const SubjectGradesScreen({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedGradePeriodProvider);
    final detailAsync = ref.watch(subjectGradesProvider(subjectId));

    return detailAsync.when(
      loading: () => const Scaffold(
        appBar: MostawaAppBar(title: ''),
        body: MostawaLoadingList(itemCount: 3),
      ),
      error: (err, _) => Scaffold(
        appBar: MostawaAppBar(title: context.tr('myGrades')),
        body: MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(subjectGradesProvider(subjectId)),
        ),
      ),
      data: (detail) {
        return Scaffold(
          appBar: MostawaAppBar(title: detail.subjectName),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              // Subject Progress Hero Card
              GradesHeroBanner(
                title: context.tr(
                  'subjectProgressTitle',
                  {'subject': detail.subjectName},
                ),
                percentage: detail.percentage,
                trendLabel: detail.trendLabel,
                letterGrade: detail.letterGrade,
              ),
              const SizedBox(height: 22),

              // Performance Breakdown + Timeframe Dropdown + 3 Donut Rings
              PerformanceBreakdownSection(
                selectedPeriod: selectedPeriod,
                breakdown: detail.breakdown,
                onPeriodChanged: (val) {
                  ref.read(selectedGradePeriodProvider.notifier).state = val;
                },
              ),
              const SizedBox(height: 22),

              // Subject-Specific Recent Activity
              Text(
                context.tr('recentActivity'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              if (detail.activities.isEmpty)
                MostawaEmptyView(
                  icon: Icons.assignment_outlined,
                  title: context.tr('noRecentActivity'),
                )
              else
                ...detail.activities.map(
                  (activity) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: GradedActivityTile(activity: activity),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
