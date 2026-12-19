import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quizzes_provider.dart';
import '../widgets/unanswered_confirm_dialog.dart';

/// Screens 20–21: Active Quiz with live countdown timer, MCQ radio cards,
/// Previous/Next controls, unanswered confirmation dialog, and anti-cheat lifecycle hook.
class ActiveQuizScreen extends ConsumerStatefulWidget {
  const ActiveQuizScreen({super.key, required this.quizId});

  final String quizId;

  @override
  ConsumerState<ActiveQuizScreen> createState() => _ActiveQuizScreenState();
}

class _ActiveQuizScreenState extends ConsumerState<ActiveQuizScreen>
    with WidgetsBindingObserver {
  Quiz? _quiz;
  String? _attemptId;
  DateTime? _expiresAt;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isLockedCheating = false;
  String? _error;

  int _currentIndex = 0;
  final Map<String, String> _answers = {};
  int _remainingSeconds = 900;
  int _totalSeconds = 900;
  int _backgroundSwitchCount = 0;
  Timer? _timer;
  Timer? _autosaveDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startQuiz();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _autosaveDebounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Reports focus-lost to POST /student/quiz-attempts/{attemptId}/focus-lost.
    if (state == AppLifecycleState.paused && _attemptId != null && !_isSubmitting) {
      _backgroundSwitchCount++;
      ref
          .read(quizzesRepositoryProvider)
          .reportFocusLost(attemptId: _attemptId!)
          .then((locked) {
        if (locked && mounted) {
          _timer?.cancel();
          setState(() => _isLockedCheating = true);
        }
      });
    }
  }

  Future<void> _startQuiz() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fingerprint =
          await ref.read(secureStorageProvider).getOrCreateDeviceFingerprint();
      final session = await ref.read(quizzesRepositoryProvider).startQuiz(
            quizId: widget.quizId,
            deviceFingerprint: fingerprint,
          );
      if (!mounted) return;
      final durationSec = session.secondsLeft.clamp(1, 7200);
      setState(() {
        _quiz = session.quiz;
        _attemptId = session.attemptId;
        _expiresAt = session.expiresAt;
        _totalSeconds = durationSec;
        _remainingSeconds = durationSec;
        _isLoading = false;
      });
      _startTimer();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _scheduleAutosave() {
    _autosaveDebounce?.cancel();
    _autosaveDebounce = Timer(const Duration(seconds: 2), () {
      final quiz = _quiz;
      if (quiz == null || _isSubmitting) return;
      ref.read(quizzesRepositoryProvider).autosaveAnswers(
            quizId: quiz.id,
            answers: Map<String, String>.from(_answers),
          );
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final nextRemaining = _expiresAt != null
          ? _expiresAt!.difference(DateTime.now()).inSeconds
          : _remainingSeconds - 1;
      if (nextRemaining <= 0) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        _submitQuiz(force: true);
      } else {
        setState(() => _remainingSeconds = nextRemaining);
      }
    });
  }

  String _formatTimer(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _handleSubmitTap() async {
    final quiz = _quiz;
    if (quiz == null || _isSubmitting) return;

    final unanswered = quiz.questions.length - _answers.length;
    if (unanswered > 0) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => UnansweredConfirmDialog(
          unansweredCount: unanswered,
          onGoBack: () => Navigator.of(dialogContext).pop(),
          onConfirmSubmit: () {
            Navigator.of(dialogContext).pop();
            _submitQuiz(force: true);
          },
        ),
      );
      return;
    }

    await _submitQuiz(force: true);
  }

  Future<void> _submitQuiz({required bool force}) async {
    final quiz = _quiz;
    if (quiz == null || _isSubmitting) return;
    _timer?.cancel();
    setState(() => _isSubmitting = true);

    try {
      final elapsed = (_totalSeconds - _remainingSeconds).clamp(1, _totalSeconds);
      await ref.read(quizzesRepositoryProvider).submitQuiz(
            quizId: quiz.id,
            answers: Map<String, String>.from(_answers),
            elapsedSeconds: elapsed,
            backgroundSwitchCount: _backgroundSwitchCount,
          );
      ref.invalidate(quizzesListProvider);
      ref.invalidate(quizDetailProvider(quiz.id));
      ref.invalidate(quizResultProvider(quiz.id));
      ref.invalidate(learningGapsProvider);

      if (mounted) {
        context.go(AppRoutes.quizSubmittedPath(quiz.id));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    if (_isLoading) {
      return Scaffold(
        appBar: MostawaAppBar(title: context.tr('quizzes')),
        body: const MostawaLoadingList(itemCount: 3),
      );
    }

    if (_isLockedCheating) {
      return Scaffold(
        appBar: MostawaAppBar(title: context.tr('quizLockedCheatingTitle')),
        body: MostawaEmptyView(
          icon: Icons.gpp_bad_outlined,
          title: context.tr('quizLockedCheatingTitle'),
          subtitle: context.tr('quizLockedCheatingDesc'),
        ),
      );
    }

    if (_error != null || _quiz == null) {
      return Scaffold(
        appBar: MostawaAppBar(title: context.tr('quizzes')),
        body: MostawaErrorView(
          message: _error ?? 'Unable to load quiz.',
          onRetry: _startQuiz,
        ),
      );
    }

    final quiz = _quiz!;
    final questions = quiz.questions;
    if (questions.isEmpty) {
      return Scaffold(
        appBar: MostawaAppBar(title: '${quiz.title} : ${quiz.subject}'),
        body: MostawaErrorView(
          message: 'No questions available for this quiz.',
          onRetry: _startQuiz,
        ),
      );
    }
    final question = questions[_currentIndex];
    final selectedOptionId = _answers[question.id];
    final progressRatio = (_currentIndex + 1) / questions.length;
    final progressPercent = (progressRatio * 100).round();
    final isLowTime = _remainingSeconds <= 60;

    return Scaffold(
      appBar: MostawaAppBar(title: '${quiz.title} : ${quiz.subject}'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Live Countdown Timer Pill
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isLowTime ? ext.dangerBg : ext.tintSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MostawaIcon(
                        MostawaIcons.clockOutline,
                        size: 17,
                        color: isLowTime ? ext.dangerFg : ext.headingColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatTimer(_remainingSeconds),
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isLowTime ? ext.dangerFg : ext.headingColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Question progress header + bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('questionOf', {
                      'current': '${_currentIndex + 1}',
                      'total': '${questions.length}',
                    }),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    '$progressPercent%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              MostawaProgressBar(value: progressRatio, height: 10),
              const SizedBox(height: 28),

              // Question Prompt + MCQ Options
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      question.prompt,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                    ),
                    const SizedBox(height: 18),
                    if (question.options.isEmpty)
                      TextFormField(
                        key: ValueKey('short_${question.id}'),
                        initialValue: _answers[question.id] ?? '',
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText:
                              Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'اكتب إجابتك هنا...'
                                  : 'Type your answer here...',
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val.trim().isEmpty) {
                              _answers.remove(question.id);
                            } else {
                              _answers[question.id] = val;
                            }
                          });
                          _scheduleAutosave();
                        },
                      )
                    else
                      ...question.options.map((option) {
                      final isSelected = selectedOptionId == option.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: InkWell(
                          onTap: () {
                            setState(() => _answers[question.id] = option.id);
                            _scheduleAutosave();
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? ext.tintSurface
                                  : ext.cardSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? ext.infoFg.withAlpha(115)
                                    : ext.cardBorder,
                                width: 1.1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ext.infoFg,
                                      width: 1.7,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(3.5),
                                  child: isSelected
                                      ? DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: ext.infoFg,
                                            shape: BoxShape.circle,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    option.text,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? ext.infoFg
                                          : ext.headingColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // Previous / Next Row
              Row(
                children: [
                  if (_currentIndex > 0) ...[
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: ext.cardShadowColor,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: SoftActionButton(
                          label: context.tr('previous'),
                          leadingSvg: MostawaIcons.chevronBack,
                          backgroundColor: ext.cardSurface,
                          borderColor: ext.cardBorder,
                          foregroundColor: ext.headingColor,
                          height: 46,
                          borderRadius: 13,
                          onPressed: () => setState(() => _currentIndex--),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                  ] else ...[
                    const Spacer(),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: PrimaryGradientButton(
                      label: context.tr('next'),
                      trailingSvg: MostawaIcons.chevronRight,
                      height: 46,
                      borderRadius: 13,
                      onPressed: _currentIndex < questions.length - 1
                          ? () => setState(() => _currentIndex++)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryGradientButton(
                label: context.tr('submitQuiz'),
                height: 50,
                borderRadius: 14,
                isLoading: _isSubmitting,
                onPressed: _handleSubmitTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
