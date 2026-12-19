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
import '../../../../core/widgets/subject_icon_box.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quizzes_provider.dart';

/// Screen 16: Quizzes List with All / Upcoming / Available / Completed filter chips.
class QuizzesListScreen extends ConsumerWidget {
  const QuizzesListScreen({super.key});

  static const List<String> _filters = [
    'All',
    'Upcoming',
    'Available',
    'Completed',
    'Overdue',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedQuizFilterProvider);
    final quizzesAsync = ref.watch(quizzesListProvider);

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('quizzes')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final label = switch (filter) {
                  'All' => context.tr('all'),
                  'Upcoming' => context.tr('upcoming'),
                  'Available' => context.tr('available'),
                  'Completed' => context.tr('completed'),
                  'Overdue' => context.tr('statusOverdue'),
                  _ => filter,
                };
                return Center(
                  child: MostawaFilterChip(
                    label: label,
                    selected: selected == filter,
                    onTap: () => ref
                        .read(selectedQuizFilterProvider.notifier)
                        .state = filter,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(quizzesListProvider),
              child: quizzesAsync.when(
                loading: () => const MostawaLoadingList(itemCount: 4),
                error: (err, _) => MostawaErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(quizzesListProvider),
                ),
                data: (quizzes) {
                  if (quizzes.isEmpty) {
                    return MostawaEmptyView(
                      icon: Icons.quiz_outlined,
                      title: context.tr('noQuizzes'),
                      subtitle: context.tr('noQuizzesDesc'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: quizzes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) => _QuizCard(quiz: quizzes[index]),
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

class _QuizCard extends StatelessWidget {
  const _QuizCard({required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final (String badgeText, BadgeTone tone) = switch (quiz.status) {
      QuizStatus.available => (context.tr('statusAvailable'), BadgeTone.info),
      QuizStatus.inProgress => (context.tr('statusInProgress'), BadgeTone.info),
      QuizStatus.upcoming => (context.tr('statusUpcoming'), BadgeTone.purple),
      QuizStatus.completed => (context.tr('statusCompleted'), BadgeTone.success),
      QuizStatus.overdue => (context.tr('statusOverdue'), BadgeTone.danger),
      QuizStatus.lockedCheating => (context.tr('statusLocked'), BadgeTone.danger),
    };

    final isCompleted = quiz.status == QuizStatus.completed;
    final hasActiveOutline = quiz.status == QuizStatus.available ||
        quiz.status == QuizStatus.inProgress ||
        quiz.status == QuizStatus.upcoming;

    return MostawaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SubjectIconBox(
                subject: quiz.subject,
                size: 64,
                iconSize: 30,
                borderRadius: 14,
                monochromeBlue: true,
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
                            quiz.subject,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(label: badgeText, tone: tone, compact: true),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      quiz.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: ext.headingColor,
                          ),
                    ),
                    const SizedBox(height: 7),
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
                            quiz.dueDateLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 11.5,
                                  color: ext.headingColor.withAlpha(220),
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
          const SizedBox(height: 16),
          SoftActionButton(
            label: isCompleted
                ? context.tr('viewResults')
                : context.tr('viewDetails'),
            backgroundColor: ext.cardSurface,
            borderColor:
                hasActiveOutline ? ext.infoFg.withAlpha(170) : ext.cardBorder,
            foregroundColor: ext.headingColor,
            height: 42,
            borderRadius: 12,
            onPressed: () {
              if (isCompleted) {
                context.push(AppRoutes.quizResultPath(quiz.id));
              } else {
                context.push(AppRoutes.quizDetailsPath(quiz.id));
              }
            },
          ),
        ],
      ),
    );
  }
}
