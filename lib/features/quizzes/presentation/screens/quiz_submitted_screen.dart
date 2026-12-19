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
import '../providers/quizzes_provider.dart';

/// Screen 23: Quiz Submitted Confirmation Screen.
class QuizSubmittedScreen extends ConsumerWidget {
  const QuizSubmittedScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ext = context.mostawaTheme;
    final resultAsync = ref.watch(quizResultProvider(quizId));

    return Scaffold(
      appBar: MostawaAppBar(
        title: '',
        onBack: () => context.go(AppRoutes.quizzes),
      ),
      body: resultAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 2),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(quizResultProvider(quizId)),
        ),
        data: (result) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    children: [
                      Container(
                        width: 118,
                        height: 118,
                        decoration: BoxDecoration(
                          color: ext.successBg,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: MostawaIcon(
                            MostawaIcons.checkSimple,
                            size: 54,
                            color: ext.successFg,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        context.tr('quizSubmittedTitle'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 265),
                        child: Text(
                          context.tr('quizSubmittedSubtitle'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: ext.headingColor.withAlpha(210),
                                height: 1.45,
                              ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      MostawaCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SubjectIconBox(
                                  subject: result.subject,
                                  size: 54,
                                  iconSize: 26,
                                  borderRadius: 14,
                                  monochromeBlue: true,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    result.subject.trim().isNotEmpty
                                        ? '${result.subject} Quiz'
                                        : result.quizTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _SummaryRow(
                              svgIcon: MostawaIcons.calendarAttendance,
                              label: context.tr('submittedOnLabel'),
                              value: result.submittedAtLabel,
                            ),
                            const SizedBox(height: 14),
                            _SummaryRow(
                              svgIcon: MostawaIcons.clockSky,
                              label: context.tr('timeTaken'),
                              value: result.timeTakenLabel,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: PrimaryGradientButton(
                    label: context.tr('viewResult'),
                    height: 50,
                    borderRadius: 14,
                    onPressed: () =>
                        context.pushReplacement(AppRoutes.quizResultPath(quizId)),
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.svgIcon,
    required this.label,
    required this.value,
  });

  final String svgIcon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Row(
      children: [
        MostawaIcon(svgIcon, size: 19, color: ext.infoFg),
        const SizedBox(width: 10),
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ext.headingColor.withAlpha(205),
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ext.headingColor,
                ),
          ),
        ),
      ],
    );
  }
}
