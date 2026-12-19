import 'package:intl/intl.dart';

import '../services/schedule_state_resolver.dart';

enum ClassAttendanceState { attended, scanOpen, notOpenYet }

enum ScheduleClassStatus { attended, inProgress, upcoming, notAvailable }

class ScheduleClass {
  const ScheduleClass({
    required this.id,
    required this.subject,
    required this.lessonTitle,
    required this.lessonDescription,
    required this.dateLabel,
    required this.timeRange,
    required this.teacherName,
    required this.room,
    required this.modeLabel,
    required this.status,
    required this.attendanceState,
    this.isoDate,
    this.subjectId,
    this.attendanceSessionId,
    this.attendanceOpen = false,
    this.lectureStatus = 'scheduled',
    this.lessonTopic,
    this.chapter,
    this.cancellationReason,
    this.substituteTeacherName,
    this.subjectAttendanceRate,
  });

  final String id;
  final String subject;
  final String lessonTitle;
  final String lessonDescription;
  final String dateLabel;
  final String timeRange;
  final String teacherName;
  final String room;
  final String modeLabel;
  final ScheduleClassStatus status;
  final ClassAttendanceState attendanceState;

  // Live API v1 lecture_instances metadata
  final String? isoDate;
  final int? subjectId;
  final String? attendanceSessionId;
  final bool attendanceOpen;
  final String lectureStatus; // scheduled | cancelled | holiday | rescheduled
  final String? lessonTopic;
  final String? chapter;
  final String? cancellationReason;
  final String? substituteTeacherName;
  final double? subjectAttendanceRate;

  bool get isCancelled => lectureStatus == 'cancelled';
  bool get isHoliday => lectureStatus == 'holiday';
  bool get isRescheduled => lectureStatus == 'rescheduled';

  ScheduleClass copyWith({
    ScheduleClassStatus? status,
    ClassAttendanceState? attendanceState,
    bool? attendanceOpen,
  }) {
    return ScheduleClass(
      id: id,
      subject: subject,
      lessonTitle: lessonTitle,
      lessonDescription: lessonDescription,
      dateLabel: dateLabel,
      timeRange: timeRange,
      teacherName: teacherName,
      room: room,
      modeLabel: modeLabel,
      status: status ?? this.status,
      attendanceState: attendanceState ?? this.attendanceState,
      isoDate: isoDate,
      subjectId: subjectId,
      attendanceSessionId: attendanceSessionId,
      attendanceOpen: attendanceOpen ?? this.attendanceOpen,
      lectureStatus: lectureStatus,
      lessonTopic: lessonTopic,
      chapter: chapter,
      cancellationReason: cancellationReason,
      substituteTeacherName: substituteTeacherName,
      subjectAttendanceRate: subjectAttendanceRate,
    );
  }

  factory ScheduleClass.fromJson(Map<String, dynamic> json) {
    final lessonDetails = json['lesson_details'] is Map
        ? Map<String, dynamic>.from(json['lesson_details'] as Map)
        : null;

    final subject =
        (json['subject'] ?? lessonDetails?['subject'] ?? '').toString().trim();
    final subjectId = (json['subject_id'] ?? lessonDetails?['subject_id'])
        is num
        ? ((json['subject_id'] ?? lessonDetails?['subject_id']) as num).toInt()
        : int.tryParse(
            (json['subject_id'] ?? lessonDetails?['subject_id'] ?? '')
                .toString(),
          );

    // Substitute teacher (either nested { id, full_name } or plain string)
    String? substituteName;
    final rawSub = json['substitute_teacher'];
    if (rawSub is Map) {
      final subMap = Map<String, dynamic>.from(rawSub);
      final name = (subMap['full_name'] ?? subMap['name'] ?? '').toString().trim();
      if (name.isNotEmpty) substituteName = name;
    } else if (rawSub is String && rawSub.trim().isNotEmpty) {
      substituteName = rawSub.trim();
    }

    final teacherName = (json['teacher'] ??
            json['teacher_name'] ??
            lessonDetails?['teacher'] ??
            substituteName ??
            '')
        .toString()
        .trim();

    final roomRaw = (json['room_name'] ?? json['room'] ?? '').toString().trim();
    final room = roomRaw.isNotEmpty ? roomRaw : 'Room TBD';

    // Lesson topic & chapter
    final chapterRaw =
        (json['chapter'] ?? lessonDetails?['chapter'])?.toString().trim();
    final topicRaw =
        (json['lesson_topic'] ?? lessonDetails?['lesson_topic'])
            ?.toString()
            .trim();
    final chapter = (chapterRaw != null && chapterRaw.isNotEmpty) ? chapterRaw : null;
    final lessonTopic = (topicRaw != null && topicRaw.isNotEmpty) ? topicRaw : null;

    final cancellationReasonRaw = json['cancellation_reason']?.toString().trim();
    final cancellationReason =
        (cancellationReasonRaw != null && cancellationReasonRaw.isNotEmpty)
            ? cancellationReasonRaw
            : null;

    // Lecture instance status: scheduled | cancelled | holiday | rescheduled
    final rawStatusLower = (json['status'] ?? '').toString().toLowerCase().trim();
    const instanceStatuses = {'scheduled', 'cancelled', 'holiday', 'rescheduled'};
    final lectureStatus = instanceStatuses.contains(rawStatusLower)
        ? rawStatusLower
        : 'scheduled';

    // Date & formatted dateLabel
    final isoDateRaw = json['date']?.toString().trim();
    final isoDate = (isoDateRaw != null && isoDateRaw.isNotEmpty) ? isoDateRaw : null;
    final parsedDate = isoDate != null ? DateTime.tryParse(isoDate) : null;
    final rawDateLabel = (json['date_label'] ?? '').toString().trim();
    final dateLabel = rawDateLabel.isNotEmpty
        ? rawDateLabel
        : (parsedDate != null
            ? DateFormat('EEE, MMM d').format(parsedDate)
            : (isoDate ?? ''));

    // Time range from starts_at / ends_at or preformatted time_range
    final startsAtRaw = json['starts_at']?.toString().trim();
    final endsAtRaw = json['ends_at']?.toString().trim();
    final rawTimeRange = (json['time_range'] ?? '').toString().trim();
    final timeRange = rawTimeRange.isNotEmpty
        ? rawTimeRange
        : _formatTimeRange(startsAtRaw, endsAtRaw);

    // Attendance flags from backend
    final attendanceOpen = json['attendance_open'] == true ||
        json['attendance_open'] == 1 ||
        json['attendance_open']?.toString().toLowerCase() == 'true';
    final attendanceSessionId = json['attendance_session_id']?.toString();
    final studentAttStatus =
        (json['student_attendance_status'] ?? '').toString().toLowerCase().trim();
    final hasAttendedRecord =
        studentAttStatus == 'present' ||
        studentAttStatus == 'late' ||
        studentAttStatus == 'excused';

    // Resolve 4 card states & 3 attendance states
    final rawStateNorm = (json['state'] ?? '')
        .toString()
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[\s-]+'), '_');

    ScheduleClassStatus cardStatus;
    ClassAttendanceState attendanceState;

    if (lectureStatus == 'cancelled' || lectureStatus == 'holiday') {
      cardStatus = ScheduleClassStatus.notAvailable;
      attendanceState = ClassAttendanceState.notOpenYet;
    } else if (rawStateNorm.isNotEmpty) {
      cardStatus = switch (rawStateNorm) {
        'attended' => ScheduleClassStatus.attended,
        'in_progress' => ScheduleClassStatus.inProgress,
        'not_available' => ScheduleClassStatus.notAvailable,
        _ => ScheduleClassStatus.upcoming,
      };
      if (hasAttendedRecord || cardStatus == ScheduleClassStatus.attended) {
        attendanceState = ClassAttendanceState.attended;
      } else if (attendanceOpen) {
        attendanceState = ClassAttendanceState.scanOpen;
      } else {
        attendanceState = ClassAttendanceState.notOpenYet;
      }
    } else if (!instanceStatuses.contains(rawStatusLower) &&
        rawStatusLower.isNotEmpty) {
      // Fallback payload shape where `status` carries card state directly.
      cardStatus = switch (rawStatusLower) {
        'attended' => ScheduleClassStatus.attended,
        'in_progress' => ScheduleClassStatus.inProgress,
        'not_available' => ScheduleClassStatus.notAvailable,
        _ => ScheduleClassStatus.upcoming,
      };
      final rawAttState =
          (json['attendance_state'] ?? '').toString().toLowerCase().trim();
      attendanceState = switch (rawAttState) {
        'attended' => ClassAttendanceState.attended,
        'scan_open' => ClassAttendanceState.scanOpen,
        'not_open_yet' => ClassAttendanceState.notOpenYet,
        _ => hasAttendedRecord || cardStatus == ScheduleClassStatus.attended
            ? ClassAttendanceState.attended
            : (attendanceOpen
                ? ClassAttendanceState.scanOpen
                : ClassAttendanceState.notOpenYet),
      };
    } else {
      // Fallback to ScheduleStateResolver when server state isn't provided.
      final startDt = _combineDateAndTime(parsedDate, startsAtRaw);
      final endDt = _combineDateAndTime(parsedDate, endsAtRaw);
      if (startDt != null && endDt != null) {
        final resolved = ScheduleStateResolver.resolve(
          startsAt: startDt,
          endsAt: endDt,
          hasAttendanceRecord: hasAttendedRecord,
        );
        cardStatus = resolved.$1;
        attendanceState = attendanceOpen && !hasAttendedRecord
            ? ClassAttendanceState.scanOpen
            : resolved.$2;
      } else {
        cardStatus = hasAttendedRecord
            ? ScheduleClassStatus.attended
            : (attendanceOpen
                ? ScheduleClassStatus.inProgress
                : ScheduleClassStatus.upcoming);
        attendanceState = hasAttendedRecord
            ? ClassAttendanceState.attended
            : (attendanceOpen
                ? ClassAttendanceState.scanOpen
                : ClassAttendanceState.notOpenYet);
      }
    }

    // Lesson title & description
    final rawTitle = (json['lesson_title'] ?? '').toString().trim();
    final lessonTitle = rawTitle.isNotEmpty
        ? rawTitle
        : _buildLessonTitle(chapter: chapter, topic: lessonTopic, fallback: subject);

    final rawDesc = (json['lesson_description'] ?? '').toString().trim();
    final lessonDescription = rawDesc.isNotEmpty
        ? rawDesc
        : _buildLessonDescription(
            lectureStatus: lectureStatus,
            cancellationReason: cancellationReason,
            chapter: chapter,
            topic: lessonTopic,
            substituteName: substituteName,
            subject: subject,
          );

    final modeLabelRaw = (json['mode_label'] ?? '').toString().trim();
    final modeLabel = modeLabelRaw.isNotEmpty
        ? modeLabelRaw
        : switch (lectureStatus) {
            'cancelled' => 'Cancelled',
            'holiday' => 'Holiday',
            'rescheduled' => 'Rescheduled',
            _ => 'In Class',
          };

    return ScheduleClass(
      id: (json['lecture_instance_id'] ??
              json['id'] ??
              json['lecture_schedule_id'] ??
              '')
          .toString(),
      subject: subject,
      lessonTitle: lessonTitle,
      lessonDescription: lessonDescription,
      dateLabel: dateLabel,
      timeRange: timeRange,
      teacherName: teacherName,
      room: room,
      modeLabel: modeLabel,
      status: cardStatus,
      attendanceState: attendanceState,
      isoDate: isoDate,
      subjectId: subjectId,
      attendanceSessionId: attendanceSessionId,
      attendanceOpen: attendanceOpen,
      lectureStatus: lectureStatus,
      lessonTopic: lessonTopic,
      chapter: chapter,
      cancellationReason: cancellationReason,
      substituteTeacherName: substituteName,
      subjectAttendanceRate:
          (json['subject_attendance_rate'] as num?)?.toDouble(),
    );
  }

  static String _buildLessonTitle({
    String? chapter,
    String? topic,
    required String fallback,
  }) {
    if (chapter != null && topic != null) return '$chapter – $topic';
    if (topic != null) return topic;
    if (chapter != null) return chapter;
    return fallback;
  }

  static String _buildLessonDescription({
    required String lectureStatus,
    String? cancellationReason,
    String? chapter,
    String? topic,
    String? substituteName,
    required String subject,
  }) {
    if (lectureStatus == 'cancelled') {
      return cancellationReason != null
          ? 'Cancelled: $cancellationReason'
          : 'This class session has been cancelled.';
    }
    if (lectureStatus == 'holiday') {
      return cancellationReason != null
          ? 'Holiday: $cancellationReason'
          : 'School holiday — no classes scheduled.';
    }

    final parts = <String>[];
    if (topic != null) parts.add('Topic: $topic');
    if (chapter != null) parts.add('Chapter: $chapter');
    if (lectureStatus == 'rescheduled') parts.add('Rescheduled session');
    if (substituteName != null) parts.add('Substitute: $substituteName');

    if (parts.isNotEmpty) return parts.join(' • ');
    return 'Scheduled $subject class session.';
  }

  static String _formatTimeRange(String? startsAt, String? endsAt) {
    final s = _formatSingleTime(startsAt);
    final e = _formatSingleTime(endsAt);
    if (s != null && e != null) return '$s – $e';
    if (s != null) return s;
    return '09:00 AM – 10:00 AM';
  }

  static String? _formatSingleTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return raw;
    final dt = DateTime(2000, 1, 1, hour, minute);
    return DateFormat('hh:mm a').format(dt);
  }

  static DateTime? _combineDateAndTime(DateTime? date, String? hhmm) {
    if (date == null || hhmm == null || hhmm.isEmpty) return null;
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}

class ScheduleDay {
  const ScheduleDay({
    required this.isoDate,
    required this.dayShort,
    required this.dayNumber,
    required this.fullDateLabel,
  });

  final String isoDate;
  final String dayShort;
  final String dayNumber;
  final String fullDateLabel;
}
