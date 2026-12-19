import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/mostawa_illustrations.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../providers/quizzes_provider.dart';

/// Screens 24–25: Quiz Result (Learning Gap Detected vs Quiz Confirmed).
/// Applies Section 6 Fix #3: warning/brain icon inside the red View Learning Gap button.
class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final resultAsync = ref.watch(quizResultProvider(quizId));

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('quizResult')),
      body: resultAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 2),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(quizResultProvider(quizId)),
        ),
        data: (result) {
          final hasGap = result.hasLearningGap;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: LearningMascotIllustration(
                          isHappy: !hasGap,
                          size: 192,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        hasGap
                            ? context.tr('learningGapDetected')
                            : context.tr('quizConfirmed'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasGap
                            ? context.tr('learningGapDetectedDesc')
                            : context.tr('quizConfirmedDesc'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: ext.headingColor.withAlpha(200),
                              height: 1.45,
                            ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        context.tr('yourResult'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${result.score}/${result.totalQuestions}',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 8),
                      MostawaProgressBar(
                        value: result.ratio,
                        height: 11,
                        useBrandGradient: false,
                        color: hasGap ? ext.dangerFg : ext.successFg,
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasGap) ...[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: ext.cardShadowColor,
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: SoftActionButton(
                            label: context.tr('viewLearningGap'),
                            leadingSvg: MostawaIcons.brainAi,
                            backgroundColor: ext.dangerBg,
                            foregroundColor: ext.dangerFg,
                            height: 48,
                            borderRadius: 13,
                            onPressed: () =>
                                context.push(AppRoutes.learningGaps),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: ext.cardShadowColor,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: SoftActionButton(
                          label: context.tr('reviewAnswers'),
                          backgroundColor: ext.cardSurface,
                          borderColor: ext.cardBorder,
                          foregroundColor: ext.headingColor,
                          height: 48,
                          borderRadius: 13,
                          onPressed: () =>
                              context.push(AppRoutes.quizReviewPath(quizId)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
