enum UpcomingTaskType { assignment, quiz }

const List<String> _shortMonths = [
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

DateTime? _parseApiDateTime(dynamic raw) {
  if (raw == null) return null;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
}

String _formatTime12h(DateTime dt) {
  final local = dt.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$minute $period';
}

String _formatDateTimeNice(dynamic raw, {String fallback = ''}) {
  final dt = _parseApiDateTime(raw);
  if (dt == null) {
    final s = (raw ?? '').toString().trim();
    return s.isNotEmpty ? s : fallback;
  }
  final local = dt.toLocal();
  final month = _shortMonths[(local.month - 1).clamp(0, 11)];
  return '$month ${local.day}, ${local.year} · ${_formatTime12h(local)}';
}

String _formatTimeOnlyNice(dynamic raw, {String fallback = ''}) {
  final dt = _parseApiDateTime(raw);
  if (dt == null) {
    final s = (raw ?? '').toString().trim();
    return s.isNotEmpty ? s : fallback;
  }
  return _formatTime12h(dt);
}

String _computeRelativeBadge(dynamic rawDate, String? rawState) {
  final state = (rawState ?? '').toLowerCase();
  if (state == 'overdue' || state == 'missed') return 'Overdue';
  final dt = _parseApiDateTime(rawDate);
  if (dt == null) {
    return switch (state) {
      'open' || 'available' => 'Available',
      'in_progress' => 'In Progress',
      _ => 'Upcoming',
    };
  }
  final now = DateTime.now();
  final local = dt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final dueDay = DateTime(local.year, local.month, local.day);
  final diffDays = dueDay.difference(today).inDays;
  if (diffDays < 0) return 'Overdue';
  if (diffDays == 0) return 'Due Today';
  if (diffDays == 1) return '1 Day Left';
  return '$diffDays Days Left';
}

class DueTodayAssignment {
  const DueTodayAssignment({
    required this.id,
    required this.title,
    required this.dueTime,
    required this.description,
  });

  final String id;
  final String title;
  final String dueTime;
  final String description;

  factory DueTodayAssignment.fromJson(Map<String, dynamic> json) {
    final rawDueTime = json['due_time'];
    final dueTime = rawDueTime != null && rawDueTime.toString().trim().isNotEmpty
        ? rawDueTime.toString()
        : _formatTimeOnlyNice(json['due_at']);
    final desc = (json['description'] ?? '').toString().trim();
    final subject = (json['subject'] ?? '').toString().trim();
    final teacher = (json['teacher_name'] ?? '').toString().trim();
    final resolvedDesc = desc.isNotEmpty
        ? desc
        : [subject, teacher].where((s) => s.isNotEmpty).join(' · ');

    return DueTodayAssignment(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      dueTime: dueTime,
      description: resolvedDesc,
    );
  }
}

class UpcomingTask {
  const UpcomingTask({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.badgeLabel,
    required this.isUrgent,
    required this.type,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String badgeLabel;
  final bool isUrgent;
  final UpcomingTaskType type;

  factory UpcomingTask.fromJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? 'assignment').toString().toLowerCase();
    final isQuiz = typeStr == 'quiz';
    final rawDate = json['due_at'] ?? json['ends_at'] ?? json['starts_at'];
    final explicitDateLabel = json['date_label']?.toString().trim();
    final dateLabel =
        (explicitDateLabel != null && explicitDateLabel.isNotEmpty)
            ? explicitDateLabel
            : _formatDateTimeNice(rawDate);

    final rawState = (json['state'] ?? json['display_state'] ?? '').toString();
    final explicitBadge = json['badge_label']?.toString().trim();
    final badgeLabel = (explicitBadge != null && explicitBadge.isNotEmpty)
        ? explicitBadge
        : _computeRelativeBadge(rawDate, rawState);

    final isUrgent = json['is_urgent'] == true ||
        rawState.toLowerCase() == 'overdue' ||
        badgeLabel.toLowerCase() == 'due today' ||
        badgeLabel.toLowerCase() == 'overdue';

    return UpcomingTask(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      dateLabel: dateLabel,
      badgeLabel: badgeLabel,
      isUrgent: isUrgent,
      type: isQuiz ? UpcomingTaskType.quiz : UpcomingTaskType.assignment,
    );
  }
}

class HomeDashboard {
  const HomeDashboard({
    required this.studentFirstName,
    required this.unreadNotificationsCount,
    required this.learningGapAlertCount,
    this.dueToday,
    required this.upcomingTasks,
    this.todayLecturesCount = 0,
    this.overallAttendanceRate,
    this.hasOpenAttendanceSession = false,
  });

  final String studentFirstName;
  final int unreadNotificationsCount;
  final int learningGapAlertCount;
  final DueTodayAssignment? dueToday;
  final List<UpcomingTask> upcomingTasks;
  final int todayLecturesCount;
  final double? overallAttendanceRate;
  final bool hasOpenAttendanceSession;

  /// Defensively parses `GET /api/v1/student/home` (`student`, `today_lectures`,
  /// `due_today`/`due_today_assignments`, `upcoming`/`upcoming_assignments`,
  /// `open_quizzes`, `pending_assignments`, `lessons_to_review`, `attendance`,
  /// `quick_access`, `unread_notifications_count`) as well as direct payloads.
  factory HomeDashboard.fromJson(Map<String, dynamic> json) {
    final studentObj = json['student'] is Map<String, dynamic>
        ? json['student'] as Map<String, dynamic>
        : null;
    final fullName =
        (studentObj?['full_name'] ?? json['student_first_name'] ?? '')
            .toString()
            .trim();
    final firstName =
        fullName.isNotEmpty ? fullName.split(RegExp(r'\s+')).first : '';

    final quickAccess = json['quick_access'] is Map<String, dynamic>
        ? json['quick_access'] as Map<String, dynamic>
        : null;
    final attendanceMap = json['attendance'] is Map<String, dynamic>
        ? json['attendance'] as Map<String, dynamic>
        : null;

    final todayLectures = (json['today_lectures'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final dueTodayAssignments =
        (json['due_today_assignments'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
    final upcomingAssignments =
        (json['upcoming_assignments'] as List<dynamic>? ??
                json['upcoming'] as List<dynamic>? ??
                [])
            .whereType<Map<String, dynamic>>()
            .toList();
    final pendingAssignments =
        (json['pending_assignments'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
    final openQuizzes = (json['open_quizzes'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final lessonsToReviewCount =
        (json['lessons_to_review'] as List<dynamic>? ?? []).length;

    DueTodayAssignment? dueToday;
    final rawDueToday = json['due_today'];
    if (rawDueToday is Map<String, dynamic>) {
      dueToday = DueTodayAssignment.fromJson(rawDueToday);
    } else if (rawDueToday is List && rawDueToday.isNotEmpty) {
      final first = rawDueToday.whereType<Map<String, dynamic>>().firstOrNull;
      if (first != null) dueToday = DueTodayAssignment.fromJson(first);
    } else if (dueTodayAssignments.isNotEmpty) {
      dueToday = DueTodayAssignment.fromJson(dueTodayAssignments.first);
    } else if (pendingAssignments.isNotEmpty) {
      final now = DateTime.now();
      for (final a in pendingAssignments) {
        final due = _parseApiDateTime(a['due_at']);
        if (due != null) {
          final local = due.toLocal();
          if (local.year == now.year &&
              local.month == now.month &&
              local.day == now.day) {
            dueToday = DueTodayAssignment.fromJson(a);
            break;
          }
        }
      }
    }

    final tasks = <UpcomingTask>[];
    final seenKeys = <String>{};
    void addTask(Map<String, dynamic> item, String fallbackType) {
      final type = (item['type'] ?? fallbackType).toString().toLowerCase();
      final normalizedType = type == 'quiz' ? 'quiz' : 'assignment';
      final key = '$normalizedType:${item['id']}';
      if (seenKeys.add(key)) {
        tasks.add(UpcomingTask.fromJson({...item, 'type': normalizedType}));
      }
    }

    if (json['upcoming_tasks'] is List) {
      for (final raw in (json['upcoming_tasks'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()) {
        addTask(raw, (raw['type'] ?? 'assignment').toString());
      }
    } else {
      for (final a in dueTodayAssignments.take(2)) {
        addTask(a, 'assignment');
      }
      for (final a in upcomingAssignments.take(3)) {
        addTask(a, 'assignment');
      }
      if (tasks.length < 2) {
        for (final a in pendingAssignments.take(2)) {
          addTask(a, 'assignment');
        }
      }
      for (final q in openQuizzes.take(3)) {
        addTask(q, 'quiz');
      }
    }

    final unreadCount =
        (json['unread_notifications_count'] as num?)?.toInt() ??
            (quickAccess?['unread_notifications_count'] as num?)?.toInt() ??
            0;
    final hasGapsFlag = quickAccess?['has_learning_gaps'] == true;
    final gapCount = (json['learning_gap_alert_count'] as num?)?.toInt() ??
        (lessonsToReviewCount > 0
            ? lessonsToReviewCount
            : (hasGapsFlag ? 1 : 0));

    final overallAtt =
        (attendanceMap?['overall'] ?? attendanceMap?['overall_rate'] as num?)
            ?.toDouble();

    return HomeDashboard(
      studentFirstName: firstName,
      unreadNotificationsCount: unreadCount,
      learningGapAlertCount: gapCount,
      dueToday: dueToday,
      upcomingTasks: tasks,
      todayLecturesCount: todayLectures.length,
      overallAttendanceRate: overallAtt,
      hasOpenAttendanceSession: quickAccess?['open_attendance_session'] != null,
    );
  }
}
