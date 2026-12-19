enum AssignmentStatus { toDo, underReview, submitted, overdue }

const List<String> _asgnMonths = [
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

DateTime? _parseAsgnDate(dynamic raw) {
  if (raw == null) return null;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
}

String _formatAsgnTime12h(DateTime dt) {
  final local = dt.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$minute $period';
}

String _formatDueShort(dynamic raw) {
  final dt = _parseAsgnDate(raw);
  if (dt == null) return (raw ?? '').toString();
  final local = dt.toLocal();
  final month = _asgnMonths[(local.month - 1).clamp(0, 11)];
  return 'Due: $month ${local.day} · ${_formatAsgnTime12h(local)}';
}

String _formatDueFull(dynamic raw) {
  final dt = _parseAsgnDate(raw);
  if (dt == null) return (raw ?? '').toString();
  final local = dt.toLocal();
  final month = _asgnMonths[(local.month - 1).clamp(0, 11)];
  return '$month ${local.day}, ${local.year} · ${_formatAsgnTime12h(local)}';
}

String _formatSubmittedAt(dynamic raw) {
  final dt = _parseAsgnDate(raw);
  if (dt == null) return (raw ?? '').toString();
  final local = dt.toLocal();
  final month = _asgnMonths[(local.month - 1).clamp(0, 11)];
  return '$month ${local.day}, ${local.year} at ${_formatAsgnTime12h(local)}';
}

String _formatAssignedRange(dynamic createdRaw, dynamic dueRaw) {
  final created = _parseAsgnDate(createdRaw);
  final due = _parseAsgnDate(dueRaw);
  if (created != null && due != null) {
    final c = created.toLocal();
    final d = due.toLocal();
    final cm = _asgnMonths[(c.month - 1).clamp(0, 11)];
    final dm = _asgnMonths[(d.month - 1).clamp(0, 11)];
    return '$cm ${c.day} – $dm ${d.day}';
  }
  if (due != null) {
    final d = due.toLocal();
    final dm = _asgnMonths[(d.month - 1).clamp(0, 11)];
    return 'Due $dm ${d.day}';
  }
  return '';
}

String _remarkForRatio(double ratio) {
  if (ratio >= 0.85) return 'Excellent work!';
  if (ratio >= 0.70) return 'Good job!';
  if (ratio >= 0.50) return 'Fair effort!';
  return 'Needs review';
}

String _letterForRatio(double ratio) {
  final pct = ratio * 100;
  if (pct >= 95) return 'A+';
  if (pct >= 90) return 'A';
  if (pct >= 80) return 'B+';
  if (pct >= 70) return 'B';
  if (pct >= 60) return 'C';
  if (pct >= 50) return 'D';
  return 'F';
}

class AssignmentAttachment {
  const AssignmentAttachment({
    required this.name,
    required this.sizeLabel,
    this.url,
  });

  final String name;
  final String sizeLabel;
  final String? url;

  factory AssignmentAttachment.fromJson(Map<String, dynamic> json) {
    final name =
        (json['file_name'] ?? json['name'] ?? 'Attachment.pdf').toString();
    final size = (json['size_label'] ?? '').toString().trim();
    return AssignmentAttachment(
      name: name,
      sizeLabel: size.isNotEmpty ? size : 'Attached File',
      url: (json['download_url'] ?? json['url'])?.toString(),
    );
  }
}

class AssignmentGradeResult {
  const AssignmentGradeResult({
    required this.score,
    required this.maxScore,
    required this.gradeLetter,
    required this.remark,
    required this.totalQuestions,
    required this.correctQuestions,
    required this.needsReviewQuestions,
    required this.teacherFeedback,
    required this.teacherName,
  });

  final int score;
  final int maxScore;
  final String gradeLetter;
  final String remark;
  final int totalQuestions;
  final int correctQuestions;
  final int needsReviewQuestions;
  final String teacherFeedback;
  final String teacherName;

  double get ratio => maxScore > 0 ? (score / maxScore).clamp(0.0, 1.0) : 0;

  factory AssignmentGradeResult.fromJson(Map<String, dynamic> json) {
    final score = (json['score'] as num?)?.round() ?? 0;
    final maxScore = (json['max_score'] as num?)?.round() ?? 100;
    final ratio = maxScore > 0 ? score / maxScore : 0.0;
    final rawLetter =
        (json['grade_letter'] ?? json['letter_grade'] ?? '').toString().trim();
    final formattedLetter = rawLetter.isEmpty
        ? 'Grade ${_letterForRatio(ratio)}'
        : (rawLetter.toLowerCase().startsWith('grade')
            ? rawLetter
            : 'Grade $rawLetter');

    return AssignmentGradeResult(
      score: score,
      maxScore: maxScore,
      gradeLetter: formattedLetter,
      remark: (json['remark'] ?? _remarkForRatio(ratio)).toString(),
      totalQuestions: (json['total_questions'] as num?)?.toInt() ?? 0,
      correctQuestions: (json['correct_questions'] as num?)?.toInt() ?? 0,
      needsReviewQuestions:
          (json['needs_review_questions'] as num?)?.toInt() ?? 0,
      teacherFeedback:
          (json['teacher_feedback'] ?? json['feedback'] ?? '').toString(),
      teacherName:
          (json['teacher_name'] ?? json['graded_by'] ?? '').toString(),
    );
  }
}

class Assignment {
  const Assignment({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subject,
    required this.assignedRange,
    required this.dueDateLabel,
    required this.deadlineFullLabel,
    required this.instructions,
    required this.status,
    required this.teacherName,
    this.isDueToday = false,
    this.isHistory = false,
    this.attachment,
    this.submittedAtLabel,
    this.submittedFileName,
    this.submittedFileSize,
    this.submittedFileUrl,
    this.gradeResult,
  });

  final String id;
  final String title;
  final String subtitle;
  final String subject;
  final String assignedRange;
  final String dueDateLabel;
  final String deadlineFullLabel;
  final String instructions;
  final AssignmentStatus status;
  final String teacherName;
  final bool isDueToday;
  final bool isHistory;
  final AssignmentAttachment? attachment;
  final String? submittedAtLabel;
  final String? submittedFileName;
  final String? submittedFileSize;
  final String? submittedFileUrl;
  final AssignmentGradeResult? gradeResult;

  Assignment copyWith({
    AssignmentStatus? status,
    String? submittedAtLabel,
    String? submittedFileName,
    String? submittedFileSize,
    String? submittedFileUrl,
  }) {
    return Assignment(
      id: id,
      title: title,
      subtitle: subtitle,
      subject: subject,
      assignedRange: assignedRange,
      dueDateLabel: dueDateLabel,
      deadlineFullLabel: deadlineFullLabel,
      instructions: instructions,
      status: status ?? this.status,
      teacherName: teacherName,
      isDueToday: isDueToday,
      isHistory: isHistory,
      attachment: attachment,
      submittedAtLabel: submittedAtLabel ?? this.submittedAtLabel,
      submittedFileName: submittedFileName ?? this.submittedFileName,
      submittedFileSize: submittedFileSize ?? this.submittedFileSize,
      submittedFileUrl: submittedFileUrl ?? this.submittedFileUrl,
      gradeResult: gradeResult,
    );
  }

  /// Defensively parses both `GET /api/v1/student/assignments` list items and
  /// `GET /api/v1/student/assignments/{id}` full detail payloads (including nested
  /// `attachment`, `submission`, `questions`, and `question_breakdown`).
  factory Assignment.fromJson(Map<String, dynamic> json) {
    final submission = json['submission'] is Map<String, dynamic>
        ? json['submission'] as Map<String, dynamic>
        : null;

    final rawStatus = (submission?['status'] ??
            json['state'] ??
            json['status'] ??
            'pending')
        .toString()
        .toLowerCase();

    final rawScore = submission?['score'] ?? json['score'];
    final hasScore = rawScore != null || json['grade_result'] != null;

    final status = switch (rawStatus) {
      'overdue' => AssignmentStatus.overdue,
      'on_time' || 'late' || 'under_review' =>
        hasScore ? AssignmentStatus.submitted : AssignmentStatus.underReview,
      'submitted' || 'graded' => AssignmentStatus.submitted,
      _ => hasScore ? AssignmentStatus.submitted : AssignmentStatus.toDo,
    };

    final teacherName = (json['teacher_name'] ??
            submission?['graded_by'] ??
            json['graded_by'] ??
            'Teacher')
        .toString();

    AssignmentAttachment? attachment;
    if (json['attachment'] is Map<String, dynamic>) {
      attachment = AssignmentAttachment.fromJson(
        json['attachment'] as Map<String, dynamic>,
      );
    } else if (json['attachment_name'] != null &&
        json['attachment_name'].toString().trim().isNotEmpty) {
      attachment = AssignmentAttachment(
        name: json['attachment_name'].toString(),
        sizeLabel: 'Attached File',
        url: json['attachment_download_url']?.toString(),
      );
    }

    AssignmentGradeResult? gradeResult;
    if (json['grade_result'] is Map<String, dynamic>) {
      gradeResult = AssignmentGradeResult.fromJson(
        json['grade_result'] as Map<String, dynamic>,
      );
    } else if (hasScore || rawStatus == 'graded') {
      final breakdown = (submission?['question_breakdown'] ??
              submission?['question_grades'] ??
              json['question_grades'] ??
              const <dynamic>[])
          as List<dynamic>;
      final breakdownMaps =
          breakdown.whereType<Map<String, dynamic>>().toList();
      final questionsList =
          (json['questions'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .toList();

      final totalQ = breakdownMaps.isNotEmpty
          ? breakdownMaps.length
          : questionsList.length;
      final correctQ =
          breakdownMaps.where((q) => q['is_correct'] == true).length;
      final needsReviewQ = breakdownMaps
          .where((q) => q['is_correct'] == false)
          .length;

      final scoreVal = (rawScore as num?)?.round() ?? 0;
      final maxVal = (json['max_score'] as num?)?.round() ?? 100;
      final ratio = maxVal > 0 ? scoreVal / maxVal : 0.0;
      final rawLetter =
          (submission?['letter_grade'] ?? json['letter_grade'] ?? '')
              .toString()
              .trim();
      final gradeLetter = rawLetter.isEmpty
          ? 'Grade ${_letterForRatio(ratio)}'
          : (rawLetter.toLowerCase().startsWith('grade')
              ? rawLetter
              : 'Grade $rawLetter');

      gradeResult = AssignmentGradeResult(
        score: scoreVal,
        maxScore: maxVal,
        gradeLetter: gradeLetter,
        remark: _remarkForRatio(ratio),
        totalQuestions: totalQ,
        correctQuestions: correctQ,
        needsReviewQuestions: needsReviewQ,
        teacherFeedback:
            (submission?['feedback'] ?? json['feedback'] ?? '').toString(),
        teacherName: (submission?['graded_by'] ??
                json['graded_by'] ??
                teacherName)
            .toString(),
      );
    }

    final dueDt = _parseAsgnDate(json['due_at']);
    final now = DateTime.now();
    final computedDueToday = dueDt != null &&
        dueDt.toLocal().year == now.year &&
        dueDt.toLocal().month == now.month &&
        dueDt.toLocal().day == now.day;

    final rawSubmittedAt = json['submitted_at_label'] ??
        submission?['submitted_at'] ??
        json['submitted_at'];
    final submittedAtLabel = rawSubmittedAt != null &&
            rawSubmittedAt.toString().trim().isNotEmpty
        ? (json['submitted_at_label'] != null
            ? json['submitted_at_label'].toString()
            : _formatSubmittedAt(rawSubmittedAt))
        : null;

    final explicitDueLabel = json['due_date_label']?.toString().trim();
    final explicitDeadlineLabel =
        json['deadline_full_label']?.toString().trim();
    final explicitRange = json['assigned_range']?.toString().trim();
    final rawType = (json['type'] ?? '').toString().trim();
    final subject = (json['subject'] ?? '').toString().trim();

    return Assignment(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ??
              (rawType.isNotEmpty
                  ? '${rawType[0].toUpperCase()}${rawType.substring(1)}'
                  : subject))
          .toString(),
      subject: subject,
      assignedRange: (explicitRange != null && explicitRange.isNotEmpty)
          ? explicitRange
          : _formatAssignedRange(json['created_at'], json['due_at']),
      dueDateLabel: (explicitDueLabel != null && explicitDueLabel.isNotEmpty)
          ? explicitDueLabel
          : _formatDueShort(json['due_at']),
      deadlineFullLabel:
          (explicitDeadlineLabel != null && explicitDeadlineLabel.isNotEmpty)
              ? explicitDeadlineLabel
              : _formatDueFull(json['due_at']),
      instructions: (json['instructions'] ??
              json['description'] ??
              'Complete the assignment and submit before the deadline.')
          .toString(),
      status: status,
      teacherName: teacherName,
      isDueToday: json['is_due_today'] == true ||
          (json['is_due_today'] == null &&
              status == AssignmentStatus.toDo &&
              computedDueToday),
      isHistory: json['is_history'] == true ||
          status == AssignmentStatus.submitted ||
          status == AssignmentStatus.overdue,
      attachment: attachment,
      submittedAtLabel: submittedAtLabel,
      submittedFileName:
          (json['submitted_file_name'] ?? submission?['file_name'])?.toString(),
      submittedFileSize: json['submitted_file_size']?.toString(),
      submittedFileUrl: (submission?['download_url'] ??
              json['submission_download_url'])
          ?.toString(),
      gradeResult: gradeResult,
    );
  }
}
