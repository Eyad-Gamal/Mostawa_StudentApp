import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_illustrations.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/learning_gap.dart';
import '../providers/quizzes_provider.dart';

/// Screens 27–28: AI Learning Gap Insights (Needs Attention & All Clear states).
class LearningGapInsightsScreen extends ConsumerWidget {
  const LearningGapInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final gapsAsync = ref.watch(learningGapsProvider);

    return Scaffold(
      appBar: MostawaAppBar(
        title: context.tr('learningGapInsights'),
      ),
      body: gapsAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 2),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(learningGapsProvider),
        ),
        data: (gaps) {
          if (gaps.isEmpty) {
            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LearningMascotIllustration(isHappy: true, size: 205),
                    const SizedBox(height: 24),
                    Text(
                      context.tr('youreDoingGreat'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('noLearningGaps'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(210),
                            height: 1.5,
                          ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              const Center(
                child: LearningMascotIllustration(isHappy: false, size: 176),
              ),
              const SizedBox(height: 14),
              Text(
                context.tr('performanceNeedsAttention'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 295),
                  child: Text(
                    context.tr(
                        'recentActivityGapDesc', {'subject': gaps.first.subject}),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ext.headingColor.withAlpha(205),
                          height: 1.45,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                context.tr('learningGap'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              ...gaps.map(
                (gap) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _LearningGapCard(gap: gap),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LearningGapCard extends StatelessWidget {
  const _LearningGapCard({required this.gap});

  final LearningGap gap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ext.softSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: ext.infoBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: MostawaIcon(
                          MostawaIcons.bookCheck,
                          color: ext.infoFg,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            gap.chapterTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            gap.topicSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: ext.headingColor.withAlpha(220),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                StatusBadge(
                  label: context.tr('statusNeedsAttention'),
                  tone: BadgeTone.danger,
                  svgIcon: MostawaIcons.warningTriangleRed,
                  compact: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Row(
              children: [
                MostawaIcon(
                  MostawaIcons.brainAi,
                  color: ext.headingColor,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('noticedLearningGap'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('incorrectAnswers'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ext.headingColor,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${gap.incorrectCount}/${gap.totalCount}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '${gap.incorrectPercent}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          MostawaProgressBar(value: gap.incorrectRatio, height: 8),
          const SizedBox(height: 18),
          Text(
            context.tr('whatToImprove'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          ...gap.whatToImprove.map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: ext.headingColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(210),
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('suggestedStudyPlan'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          ...gap.studyPlanSteps.asMap().entries.map((entry) {
            final isLast = entry.key == gap.studyPlanSteps.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: ext.tintSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.key + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ext.infoFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(210),
                          ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
