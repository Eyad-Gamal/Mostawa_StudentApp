import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quizzes_provider.dart';

/// Screen 26: Review Answers showing Correct/Incorrect badges and green/red option highlights.
class ReviewAnswersScreen extends ConsumerWidget {
  const ReviewAnswersScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final resultAsync = ref.watch(quizResultProvider(quizId));

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('reviewAnswers')),
      body: resultAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 3),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(quizResultProvider(quizId)),
        ),
        data: (result) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  children: [
                    Text(
                      context.tr('yourResult'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${result.score}/${result.totalQuestions}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    MostawaProgressBar(
                      value: result.ratio,
                      height: 10,
                      useBrandGradient: false,
                      color:
                          result.hasLearningGap ? ext.dangerFg : ext.successFg,
                    ),
                    const SizedBox(height: 20),
                    ...result.reviewItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ReviewQuestionCard(item: item),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: PrimaryGradientButton(
                    label: context.tr('backToQuiz'),
                    height: 50,
                    borderRadius: 14,
                    onPressed: () => context.go(AppRoutes.quizzes),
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

class _ReviewQuestionCard extends StatelessWidget {
  const _ReviewQuestionCard({required this.item});

  final QuizReviewItem item;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return MostawaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              StatusBadge(
                label: item.isCorrect
                    ? context.tr('statusCorrect')
                    : context.tr('statusIncorrect'),
                tone: item.isCorrect ? BadgeTone.success : BadgeTone.danger,
                svgIcon: item.isCorrect
                    ? MostawaIcons.checkFilledGreen
                    : MostawaIcons.absentCircle,
                compact: true,
              ),
              const SizedBox(width: 10),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${item.questionNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.prompt,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 12),
          if (item.options.isEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: item.isCorrect ? ext.successBg : ext.dangerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.isCorrect ? ext.successFg : ext.dangerFg,
                  width: 1.15,
                ),
              ),
              child: Text(
                (item.studentAnswer?.isNotEmpty == true)
                    ? item.studentAnswer!
                    : '—',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: item.isCorrect ? ext.successFg : ext.dangerFg,
                ),
              ),
            ),
            if (!item.isCorrect &&
                item.correctAnswer != null &&
                item.correctAnswer!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: ext.successBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ext.successFg, width: 1.15),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.correctAnswer!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: ext.successFg,
                        ),
                      ),
                    ),
                    MostawaIcon(
                      MostawaIcons.checkFilledGreen,
                      size: 19,
                      color: ext.successFg,
                    ),
                  ],
                ),
              ),
            ],
          ] else
            ...item.options.asMap().entries.map((entry) {
            final isLast = entry.key == item.options.length - 1;
            final opt = entry.value;
            final isCorrectOption = opt.id == item.correctOptionId;
            final isWrongSelected =
                opt.id == item.selectedOptionId && !isCorrectOption;

            Color bg = ext.cardSurface;
            Color border = ext.cardBorder;
            Color letterColor = ext.headingColor;
            Color textColor = ext.headingColor.withAlpha(205);

            if (isCorrectOption) {
              bg = ext.successBg;
              border = ext.successFg;
              letterColor = ext.successFg;
              textColor = ext.successFg;
            } else if (isWrongSelected) {
              bg = ext.dangerBg;
              border = ext.dangerFg;
              letterColor = ext.dangerFg;
              textColor = ext.dangerFg;
            }

            return Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: border,
                  width: (isCorrectOption || isWrongSelected) ? 1.15 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    opt.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: letterColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      opt.text,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: (isCorrectOption || isWrongSelected)
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (isCorrectOption)
                    MostawaIcon(
                      MostawaIcons.checkFilledGreen,
                      size: 19,
                      color: ext.successFg,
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
