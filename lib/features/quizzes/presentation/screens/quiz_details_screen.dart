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
import '../../../../core/widgets/subject_icon_box.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quizzes_provider.dart';

/// Screens 17–19: Quiz Details with Section 6 fixes (accurate Questions count,
/// Duration, Attempts count, Teacher row, Date row) and 3+ CTA states.
class QuizDetailsScreen extends ConsumerWidget {
  const QuizDetailsScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final quizAsync = ref.watch(quizDetailProvider(quizId));

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('quizDetails')),
      body: quizAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 2),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(quizDetailProvider(quizId)),
        ),
        data: (quiz) {
          final isStartable = quiz.status == QuizStatus.available ||
              quiz.status == QuizStatus.inProgress;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    Row(
                      children: [
                        SubjectIconBox(
                          subject: quiz.subject,
                          size: 54,
                          iconSize: 26,
                          borderRadius: 14,
                          monochromeBlue: true,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            quiz.subject.trim().isNotEmpty
                                ? '${quiz.subject} Quiz'
                                : quiz.title,
                            style:
                                Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    MostawaCard(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                      child: Column(
                        children: [
                          Text(
                            quiz.unitTitle,
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                          const SizedBox(height: 20),
                          _InfoRow(
                            svgIcon: MostawaIcons.helpCircle,
                            label: context.tr('questions'),
                            value:
                                '${quiz.questionCount} ${context.tr('questions')}',
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            svgIcon: MostawaIcons.clockSky,
                            label: context.tr('duration'),
                            value: '${quiz.durationMinutes} Minutes',
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            materialIcon: Icons.replay_rounded,
                            label: context.tr('attempts'),
                            value: quiz.attemptsLabel,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            svgIcon: MostawaIcons.teacherSky,
                            label: context.tr('teacher'),
                            value: quiz.teacherName,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            svgIcon: MostawaIcons.calendarAttendance,
                            label: context.tr('date'),
                            value: quiz.scheduleDateLabel,
                          ),
                        ],
                      ),
                    ),
                    if (isStartable) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: ext.softSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            MostawaIcon(
                              MostawaIcons.infoFilled,
                              color: ext.infoFg,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.tr('timerWarning'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: ext.headingColor,
                                      height: 1.4,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: _buildBottomCta(context, quiz),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomCta(BuildContext context, Quiz quiz) {
    final ext = context.mostawaTheme;

    return switch (quiz.status) {
      QuizStatus.available || QuizStatus.inProgress => PrimaryGradientButton(
          label: context.tr('startQuiz'),
          height: 50,
          borderRadius: 14,
          onPressed: () => context.push(AppRoutes.activeQuizPath(quiz.id)),
        ),
      QuizStatus.overdue => SoftActionButton(
          label: context.tr('statusOverdue'),
          backgroundColor: ext.dangerBg,
          foregroundColor: ext.dangerFg,
          height: 50,
          borderRadius: 14,
          onPressed: null,
        ),
      QuizStatus.lockedCheating => SoftActionButton(
          label: context.tr('statusLocked'),
          leadingSvg: MostawaIcons.lockSky,
          backgroundColor: ext.dangerBg,
          foregroundColor: ext.dangerFg,
          height: 50,
          borderRadius: 14,
          onPressed: null,
        ),
      QuizStatus.upcoming => SoftActionButton(
          label: context.tr('statusUpcoming'),
          backgroundColor: Color.lerp(ext.tintSurface, ext.infoBg, 0.45),
          foregroundColor: ext.headingColor,
          height: 50,
          borderRadius: 14,
          onPressed: null,
        ),
      QuizStatus.completed => PrimaryGradientButton(
          label: context.tr('viewResults'),
          height: 50,
          borderRadius: 14,
          onPressed: () => context.push(AppRoutes.quizResultPath(quiz.id)),
        ),
    };
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    this.svgIcon,
    this.materialIcon,
    required this.label,
    required this.value,
  });

  final String? svgIcon;
  final IconData? materialIcon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Row(
      children: [
        if (svgIcon != null)
          MostawaIcon(svgIcon!, size: 21, color: ext.infoFg)
        else if (materialIcon != null)
          Icon(materialIcon, size: 21, color: ext.infoFg),
        const SizedBox(width: 12),
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: ext.headingColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  color: ext.headingColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
