class LearningGap {
  const LearningGap({
    required this.id,
    required this.subject,
    required this.chapterTitle,
    required this.topicSubtitle,
    required this.incorrectCount,
    required this.totalCount,
    required this.whatToImprove,
    required this.studyPlanSteps,
    this.subjectId,
  });

  final String id;
  final String subject;
  final String chapterTitle;
  final String topicSubtitle;
  final int incorrectCount;
  final int totalCount;
  final List<String> whatToImprove;
  final List<String> studyPlanSteps;
  final String? subjectId;

  double get incorrectRatio =>
      totalCount > 0 ? (incorrectCount / totalCount).clamp(0.0, 1.0) : 0;
  int get incorrectPercent => (incorrectRatio * 100).round();

  factory LearningGap.fromJson(Map<String, dynamic> json) {
    return LearningGap(
      id: (json['id'] ?? '').toString(),
      subjectId: json['subject_id']?.toString(),
      subject: (json['subject'] ?? json['subject_name'] ?? '')
          .toString()
          .trim(),
      chapterTitle: (json['chapter_title'] ?? json['chapter'] ?? '').toString(),
      topicSubtitle:
          (json['topic_subtitle'] ?? json['lesson_title'] ?? '').toString(),
      incorrectCount: (json['incorrect_count'] as num?)?.toInt() ?? 0,
      totalCount: (json['total_count'] as num?)?.toInt() ?? 10,
      whatToImprove: (json['what_to_improve'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      studyPlanSteps: (json['study_plan_steps'] as List<dynamic>? ??
              json['study_plan_3_steps'] as List<dynamic>? ??
              [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  /// Parses the live Laravel `GET /api/v1/student/learning-gaps` and
  /// `GET /api/v1/student/learning-gaps/subjects/{subjectId}` payloads
  /// (`{ has_gap, total_incorrect_count, subjects: [{ subject_id, subject_name,
  /// chapters: [{ chapter, incorrect_count, has_gap, concepts: [...] }] }],
  /// study_plan_3_steps: [...] }`), as well as flat list payloads.
  static List<LearningGap> parseResponse(dynamic body) {
    if (body is List) {
      return body
          .whereType<Map<String, dynamic>>()
          .map(LearningGap.fromJson)
          .toList();
    }
    if (body is! Map<String, dynamic>) {
      return const <LearningGap>[];
    }

    final root = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;

    if (body['data'] is List) {
      return (body['data'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(LearningGap.fromJson)
          .toList();
    }

    if (root['has_gap'] == false) {
      return const <LearningGap>[];
    }

    final totalIncorrect =
        (root['total_incorrect_count'] as num?)?.toInt() ?? 0;
    final studyPlan = (root['study_plan_3_steps'] as List<dynamic>? ??
            root['study_plan_steps'] as List<dynamic>? ??
            const <dynamic>[])
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final subjects = (root['subjects'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();

    final gaps = <LearningGap>[];
    for (final subj in subjects) {
      final subjectId = (subj['subject_id'] ?? '').toString();
      final subjectName =
          (subj['subject_name'] ?? subj['subject'] ?? '').toString().trim();
      final subjIncorrect = (subj['incorrect_count'] as num?)?.toInt() ?? 0;
      final chapters =
          (subj['chapters'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .toList();

      final weakChapters = chapters.where((c) => c['has_gap'] == true).toList();
      final targetChapters =
          weakChapters.isNotEmpty ? weakChapters : chapters;

      for (var i = 0; i < targetChapters.length; i++) {
        final ch = targetChapters[i];
        final chapterName = (ch['chapter'] ?? 'General').toString();
        final chIncorrect = (ch['incorrect_count'] as num?)?.toInt() ?? 0;
        final concepts =
            (ch['concepts'] as List<dynamic>? ?? const <dynamic>[])
                .whereType<Map<String, dynamic>>()
                .toList();

        final weakConcepts =
            concepts.where((c) => c['has_gap'] == true).toList();
        final displayConcepts =
            weakConcepts.isNotEmpty ? weakConcepts : concepts;

        final lessonTitles = displayConcepts
            .map((c) => (c['lesson_title'] ?? '').toString().trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();

        final whatToImprove = displayConcepts
            .map((c) {
              final summary = (c['review_summary'] ?? '').toString().trim();
              final lesson = (c['lesson_title'] ?? '').toString().trim();
              return summary.isNotEmpty ? summary : lesson;
            })
            .where((s) => s.isNotEmpty)
            .toList();

        final denominator = totalIncorrect > 0
            ? totalIncorrect
            : (subjIncorrect > 0 ? subjIncorrect : (chIncorrect > 0 ? chIncorrect : 1));

        gaps.add(
          LearningGap(
            id: 'gap_${subjectId}_$i',
            subjectId: subjectId.isNotEmpty ? subjectId : null,
            subject: subjectName,
            chapterTitle: subjectName.isNotEmpty
                ? '$subjectName - $chapterName'
                : chapterName,
            topicSubtitle: lessonTitles.isNotEmpty
                ? lessonTitles.join(', ')
                : chapterName,
            incorrectCount: chIncorrect,
            totalCount: denominator < chIncorrect ? chIncorrect : denominator,
            whatToImprove: whatToImprove.isNotEmpty
                ? whatToImprove
                : [lessonTitles.isNotEmpty ? lessonTitles.first : chapterName],
            studyPlanSteps: studyPlan,
          ),
        );
      }
    }

    return gaps;
  }
}
