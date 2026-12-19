enum QuizStatus {
  available,
  upcoming,
  inProgress,
  completed,
  overdue,
  lockedCheating,
}

const List<String> _quizMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime? _parseQuizDate(dynamic raw) {
  if (raw == null) return null;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
}

String _formatQuizTime12h(DateTime dt) {
  final local = dt.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$minute $period';
}

String _formatQuizScheduleDate(dynamic raw) {
  final dt = _parseQuizDate(raw);
  if (dt == null) return (raw ?? '').toString();
  final local = dt.toLocal();
  final month = _quizMonths[(local.month - 1).clamp(0, 11)];
  return '$month ${local.day} · ${_formatQuizTime12h(local)}';
}

String _formatQuizFullDate(dynamic raw) {
  final dt = _parseQuizDate(raw);
  if (dt == null) return (raw ?? '').toString();
  final local = dt.toLocal();
  final month = _quizMonths[(local.month - 1).clamp(0, 11)];
  return '$month ${local.day}, ${local.year} · ${_formatQuizTime12h(local)}';
}

class QuizOption {
  const QuizOption({required this.id, required this.label, required this.text});

  final String id;
  final String label; // A, B, C, D
  final String text;

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    final keyOrLabel =
        (json['label'] ?? json['key'] ?? json['option_key'] ?? 'A').toString();
    return QuizOption(
      id: (json['id'] ?? json['key'] ?? json['option_key'] ?? '').toString(),
      label: keyOrLabel,
      text: (json['text'] ?? json['option_text'] ?? json['value'] ?? '')
          .toString(),
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    this.points = 1,
    this.questionType = 'mcq',
  });

  final String id;
  final String prompt;
  final List<QuizOption> options;
  final String correctOptionId;
  final int points;
  final String questionType;

  /// Normalizes both `options` shapes returned by Laravel:
  /// - List of objects: `[{"id": 101, "key": "A", "text": "..."}]`
  /// - Keyed map: `{"A": "...", "B": "...", "C": "...", "D": "..."}`
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOpts = json['options'];
    final opts = <QuizOption>[];

    if (rawOpts is List) {
      for (var i = 0; i < rawOpts.length; i++) {
        final item = rawOpts[i];
        if (item is Map<String, dynamic>) {
          opts.add(QuizOption.fromJson(item));
        } else {
          final letter = String.fromCharCode(65 + i);
          opts.add(
            QuizOption(id: letter, label: letter, text: item.toString()),
          );
        }
      }
    } else if (rawOpts is Map) {
      rawOpts.forEach((key, value) {
        final k = key.toString();
        opts.add(QuizOption(id: k, label: k, text: value.toString()));
      });
    }

    return QuizQuestion(
      id: (json['id'] ?? json['question_id'] ?? '').toString(),
      prompt: (json['prompt'] ?? json['text'] ?? json['question_text'] ?? '')
          .toString(),
      options: opts,
      correctOptionId: (json['correct_option_id'] ?? '').toString(),
      points: (json['points'] as num?)?.round() ?? 1,
      questionType:
          (json['type'] ?? json['question_type'] ?? 'mcq').toString(),
    );
  }
}

class Quiz {
  const Quiz({
    required this.id,
    required this.subject,
    required this.title,
    required this.unitTitle,
    required this.dueDateLabel,
    required this.scheduleDateLabel,
    required this.status,
    required this.questionCount,
    required this.durationMinutes,
    required this.attemptsUsed,
    required this.maxAttempts,
    required this.teacherName,
    required this.questions,
    this.passMark = 50.0,
    this.remainingAttempts,
    this.canStart,
  });

  final String id;
  final String subject;
  final String title;
  final String unitTitle;
  final String dueDateLabel;
  final String scheduleDateLabel;
  final QuizStatus status;
  final int questionCount;
  final int durationMinutes;
  final int attemptsUsed;
  final int maxAttempts;
  final String teacherName;
  final List<QuizQuestion> questions;
  final double passMark;
  final int? remainingAttempts;
  final bool? canStart;

  int get effectiveRemainingAttempts =>
      remainingAttempts ?? (maxAttempts - attemptsUsed).clamp(0, maxAttempts);

  String get attemptsLabel => '$attemptsUsed / $maxAttempts';

  Quiz copyWith({
    String? subject,
    String? title,
    String? unitTitle,
    String? dueDateLabel,
    String? scheduleDateLabel,
    QuizStatus? status,
    int? questionCount,
    int? durationMinutes,
    int? attemptsUsed,
    int? maxAttempts,
    String? teacherName,
    List<QuizQuestion>? questions,
    double? passMark,
    int? remainingAttempts,
    bool? canStart,
  }) {
    return Quiz(
      id: id,
      subject: subject ?? this.subject,
      title: title ?? this.title,
      unitTitle: unitTitle ?? this.unitTitle,
      dueDateLabel: dueDateLabel ?? this.dueDateLabel,
      scheduleDateLabel: scheduleDateLabel ?? this.scheduleDateLabel,
      status: status ?? this.status,
      questionCount: questionCount ?? this.questionCount,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      attemptsUsed: attemptsUsed ?? this.attemptsUsed,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      teacherName: teacherName ?? this.teacherName,
      questions: questions ?? this.questions,
      passMark: passMark ?? this.passMark,
      remainingAttempts: remainingAttempts ?? this.remainingAttempts,
      canStart: canStart ?? this.canStart,
    );
  }

  /// Maps all real Laravel server states (`upcoming`, `open`, `in_progress`,
  /// `missed`, `submitted`, `expired`, `locked_cheating`) and `display_state`
  /// into typed UI states.
  factory Quiz.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        (json['state'] ?? json['status'] ?? 'open').toString().toLowerCase();
    final displayState = (json['display_state'] ?? '').toString().toLowerCase();
    final attemptsUsed = (json['attempts_used'] as num?)?.toInt() ?? 0;
    final maxAttempts = (json['max_attempts'] as num?)?.toInt() ?? 1;
    final hasScore = json['score'] != null || json['best_score'] != null;

    final status = switch (rawStatus) {
      'upcoming' => QuizStatus.upcoming,
      'in_progress' => QuizStatus.inProgress,
      'submitted' || 'completed' => QuizStatus.completed,
      'expired' => (displayState == 'completed' || attemptsUsed > 0 || hasScore)
          ? QuizStatus.completed
          : QuizStatus.overdue,
      'missed' || 'overdue' => QuizStatus.overdue,
      'locked_cheating' => QuizStatus.lockedCheating,
      _ => QuizStatus.available,
    };

    final questions = (json['questions'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestion.fromJson)
        .toList();

    final explicitDue = json['due_date_label']?.toString().trim();
    final explicitSchedule = json['schedule_date_label']?.toString().trim();
    final formattedEnds = _formatQuizScheduleDate(json['ends_at']);
    final formattedStarts = _formatQuizScheduleDate(json['starts_at']);

    final dueDateLabel = (explicitDue != null && explicitDue.isNotEmpty)
        ? explicitDue
        : (formattedEnds.isNotEmpty
            ? (status == QuizStatus.completed
                ? 'Completed · $formattedEnds'
                : 'Due: $formattedEnds')
            : '');
    final scheduleDateLabel =
        (explicitSchedule != null && explicitSchedule.isNotEmpty)
            ? explicitSchedule
            : (formattedStarts.isNotEmpty ? formattedStarts : formattedEnds);

    final desc = (json['description'] ?? '').toString().trim();
    final unitTitleRaw = (json['unit_title'] ?? '').toString().trim();
    final title = (json['title'] ?? '').toString();

    return Quiz(
      id: (json['id'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString().trim(),
      title: title,
      unitTitle: unitTitleRaw.isNotEmpty
          ? unitTitleRaw
          : (desc.isNotEmpty ? desc : title),
      dueDateLabel: dueDateLabel,
      scheduleDateLabel: scheduleDateLabel,
      status: status,
      questionCount: (json['questions_count'] as num?)?.toInt() ??
          (json['question_count'] as num?)?.toInt() ??
          questions.length,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 15,
      attemptsUsed: attemptsUsed,
      maxAttempts: maxAttempts,
      teacherName:
          (json['teacher_name'] ?? json['instructor'] ?? 'Teacher').toString(),
      questions: questions,
      passMark: (json['pass_mark'] as num?)?.toDouble() ?? 50.0,
      remainingAttempts: (json['remaining_attempts'] as num?)?.toInt() ??
          (json['attempts_remaining'] as num?)?.toInt(),
      canStart: json['can_start'] as bool?,
    );
  }
}

/// Active attempt session returned by `POST /api/v1/student/quizzes/{id}/start`.
class QuizAttemptSession {
  const QuizAttemptSession({
    required this.attemptId,
    required this.quiz,
    required this.secondsLeft,
    this.expiresAt,
    this.attemptNumber = 1,
    this.screenCaptureBlocked = true,
    this.deviceLocked = true,
  });

  final String attemptId;
  final Quiz quiz;
  final int secondsLeft;
  final DateTime? expiresAt;
  final int attemptNumber;
  final bool screenCaptureBlocked;
  final bool deviceLocked;
}

class QuizReviewItem {
  const QuizReviewItem({
    required this.questionNumber,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    this.selectedOptionId,
    bool? isCorrectOverride,
    this.studentAnswer,
    this.correctAnswer,
    this.pointsAwarded,
    this.questionType = 'mcq',
  }) : _isCorrectOverride = isCorrectOverride;

  final int questionNumber;
  final String prompt;
  final List<QuizOption> options;
  final String correctOptionId;
  final String? selectedOptionId;
  final bool? _isCorrectOverride;
  final String? studentAnswer;
  final String? correctAnswer;
  final double? pointsAwarded;
  final String questionType;

  bool get isCorrect =>
      _isCorrectOverride ??
      (selectedOptionId != null && selectedOptionId == correctOptionId);

  factory QuizReviewItem.fromJson(
    Map<String, dynamic> json, {
    int fallbackNumber = 1,
  }) {
    final q = QuizQuestion.fromJson(json);
    return QuizReviewItem(
      questionNumber:
          (json['question_number'] as num?)?.toInt() ?? fallbackNumber,
      prompt: q.prompt,
      options: q.options,
      correctOptionId: q.correctOptionId,
      selectedOptionId: json['selected_option_id']?.toString(),
      isCorrectOverride: json['is_correct'] is bool
          ? json['is_correct'] as bool
          : null,
      studentAnswer: json['student_answer']?.toString(),
      correctAnswer: json['correct_answer']?.toString(),
      pointsAwarded: (json['points_awarded'] as num?)?.toDouble(),
      questionType: q.questionType,
    );
  }
}

class QuizResult {
  const QuizResult({
    required this.quizId,
    required this.quizTitle,
    required this.subject,
    required this.score,
    required this.totalQuestions,
    required this.submittedAtLabel,
    required this.timeTakenLabel,
    required this.hasLearningGap,
    required this.reviewItems,
    this.percentage,
    this.passMark,
    this.passed,
    this.lessonsToReview = const [],
  });

  final String quizId;
  final String quizTitle;
  final String subject;
  final int score;
  final int totalQuestions;
  final String submittedAtLabel;
  final String timeTakenLabel;
  final bool hasLearningGap;
  final List<QuizReviewItem> reviewItems;
  final double? percentage;
  final double? passMark;
  final bool? passed;
  final List<String> lessonsToReview;

  double get ratio =>
      totalQuestions > 0 ? (score / totalQuestions).clamp(0.0, 1.0) : 0;

  /// Defensively parses both `POST /student/quizzes/{id}/submit` and
  /// `GET /student/quizzes/{id}/results` / `/review` responses.
  factory QuizResult.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['review_items'] ?? json['questions']) as List<dynamic>?;
    final items = <QuizReviewItem>[];
    if (rawItems != null) {
      var idx = 1;
      for (final raw in rawItems) {
        if (raw is Map<String, dynamic>) {
          items.add(QuizReviewItem.fromJson(raw, fallbackNumber: idx));
          idx++;
        }
      }
    }

    final score =
        ((json['score'] ?? json['total_score']) as num?)?.round() ?? 0;
    final totalQuestions =
        ((json['total_questions'] ?? json['max_score']) as num?)?.round() ??
            (items.isNotEmpty ? items.length : 10);
    final percentage = (json['percentage'] as num?)?.toDouble() ??
        (totalQuestions > 0 ? (score / totalQuestions) * 100 : 0.0);
    final passMark = (json['pass_mark'] as num?)?.toDouble() ?? 50.0;
    final passed = json['passed'] is bool ? json['passed'] as bool : null;

    final rawLessons = json['lessons_to_review'] as List<dynamic>? ?? const [];
    final lessons = rawLessons.map((e) {
      if (e is Map<String, dynamic>) {
        return (e['lesson_title'] ?? e['title'] ?? '').toString();
      }
      return e.toString();
    }).where((s) => s.trim().isNotEmpty).toList();

    final bool hasGap;
    if (json['has_learning_gap'] is bool) {
      hasGap = json['has_learning_gap'] as bool;
    } else if (json['has_gap'] is bool) {
      hasGap = json['has_gap'] as bool;
    } else if (lessons.isNotEmpty) {
      hasGap = true;
    } else if (passed != null) {
      hasGap = !passed;
    } else {
      hasGap = percentage < passMark;
    }

    final explicitSubmitted = json['submitted_at_label']?.toString().trim();
    final submittedAtLabel =
        (explicitSubmitted != null && explicitSubmitted.isNotEmpty)
            ? explicitSubmitted
            : _formatQuizFullDate(json['submitted_at']);

    var timeTakenLabel = (json['time_taken_label'] ?? '').toString().trim();
    if (timeTakenLabel.isEmpty) {
      final started = _parseQuizDate(json['started_at']);
      final submitted = _parseQuizDate(json['submitted_at']);
      if (started != null && submitted != null) {
        final mins = submitted.difference(started).inMinutes.clamp(1, 999);
        timeTakenLabel = '$mins min';
      } else {
        timeTakenLabel = '—';
      }
    }

    return QuizResult(
      quizId: (json['quiz_id'] ?? json['id'] ?? '').toString(),
      quizTitle: (json['quiz_title'] ?? json['title'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString().trim(),
      score: score,
      totalQuestions: totalQuestions,
      submittedAtLabel: submittedAtLabel,
      timeTakenLabel: timeTakenLabel,
      hasLearningGap: hasGap,
      reviewItems: items,
      percentage: percentage,
      passMark: passMark,
      passed: passed,
      lessonsToReview: lessons,
    );
  }
}
