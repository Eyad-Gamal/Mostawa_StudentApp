import 'package:intl/intl.dart';

enum AttendanceRecordStatus {
  present,
  absent,
  late,
  excused;

  bool get isAttended =>
      this == AttendanceRecordStatus.present ||
      this == AttendanceRecordStatus.late ||
      this == AttendanceRecordStatus.excused;
}

class SubjectAttendanceRate {
  const SubjectAttendanceRate({
    required this.subjectId,
    required this.subject,
    required this.sessions,
    required this.attended,
    required this.rate,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.excusedCount = 0,
  });

  final String subjectId;
  final String subject;
  final int sessions;
  final int attended;
  final double rate;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;

  factory SubjectAttendanceRate.fromJson(Map<String, dynamic> json) {
    return SubjectAttendanceRate(
      subjectId: (json['subject_id'] ?? json['id'] ?? '').toString(),
      subject: (json['subject'] ?? json['subject_name'] ?? '').toString(),
      sessions: ((json['sessions'] ?? json['total']) as num?)?.toInt() ?? 0,
      attended: (json['attended'] as num?)?.toInt() ?? 0,
      rate: (json['rate'] as num?)?.toDouble() ?? 100.0,
      presentCount: (json['present'] as num?)?.toInt() ?? 0,
      absentCount: (json['absent'] as num?)?.toInt() ?? 0,
      lateCount: (json['late'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excused'] as num?)?.toInt() ?? 0,
    );
  }
}

class AttendanceCalendarDay {
  const AttendanceCalendarDay({
    required this.date,
    required this.recordsCount,
    this.status,
  });

  final DateTime date;
  final String? status; // present | absent | late | excused | mixed | null
  final int recordsCount;

  factory AttendanceCalendarDay.fromJson(Map<String, dynamic> json) {
    return AttendanceCalendarDay(
      date: DateTime.tryParse((json['date'] ?? '').toString()) ?? DateTime.now(),
      status: json['status']?.toString(),
      recordsCount: (json['records_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class AttendanceSessionRecord {
  const AttendanceSessionRecord({
    required this.id,
    required this.date,
    required this.subject,
    required this.classLabel,
    required this.timeRange,
    required this.status,
    this.sessionId,
    this.subjectId,
    this.recordedBy,
    this.scannedAt,
  });

  final String id;
  final DateTime date;
  final String subject;
  final String classLabel;
  final String timeRange;
  final AttendanceRecordStatus status;
  final String? sessionId;
  final String? subjectId;
  final String? recordedBy;
  final String? scannedAt;

  factory AttendanceSessionRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'present').toString().toLowerCase().trim();
    final status = switch (rawStatus) {
      'absent' => AttendanceRecordStatus.absent,
      'late' => AttendanceRecordStatus.late,
      'excused' => AttendanceRecordStatus.excused,
      _ => AttendanceRecordStatus.present,
    };

    final rawTimeRange = (json['time_range'] ?? '').toString().trim();
    final timeRange = rawTimeRange.isNotEmpty
        ? rawTimeRange
        : _formatTimeRange(
            json['scheduled_start']?.toString(),
            json['scheduled_end']?.toString(),
          );

    final rawClassLabel =
        (json['class_label'] ?? json['room_name'] ?? '').toString().trim();
    final recordedBy = json['recorded_by']?.toString().trim();
    final sessionId = json['session_id']?.toString();

    final classLabel = rawClassLabel.isNotEmpty
        ? rawClassLabel
        : _buildClassLabel(recordedBy: recordedBy, sessionId: sessionId);

    return AttendanceSessionRecord(
      id: (json['id'] ?? '').toString(),
      date: DateTime.tryParse((json['date'] ?? '').toString()) ?? DateTime.now(),
      subject: (json['subject'] ?? json['subject_name'] ?? '').toString(),
      classLabel: classLabel,
      timeRange: timeRange,
      status: status,
      sessionId: sessionId,
      subjectId: json['subject_id']?.toString(),
      recordedBy: recordedBy,
      scannedAt: json['scanned_at']?.toString(),
    );
  }

  static String _buildClassLabel({String? recordedBy, String? sessionId}) {
    final source = switch (recordedBy?.toLowerCase()) {
      'scan' || 'qr' => 'QR Check-in',
      'teacher' => 'Teacher Record',
      'system_close' => 'Auto-recorded',
      _ => null,
    };
    if (source != null) return source;
    if (sessionId != null && sessionId.isNotEmpty) return 'Session #$sessionId';
    return 'Class Session';
  }

  static String _formatTimeRange(String? startsAt, String? endsAt) {
    final s = _formatSingleTime(startsAt);
    final e = _formatSingleTime(endsAt);
    if (s != null && e != null) return '$s – $e';
    if (s != null) return s;
    return 'Scheduled Session';
  }

  static String? _formatSingleTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.trim().split(':');
    if (parts.length < 2) return raw.trim();
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return raw.trim();
    return DateFormat('hh:mm a').format(DateTime(2000, 1, 1, hour, minute));
  }
}

class AttendanceOverview {
  const AttendanceOverview({
    required this.overallPercentage,
    required this.presentCount,
    required this.absentCount,
    required this.recentRecords,
    this.lateCount = 0,
    this.excusedCount = 0,
    this.totalCount = 0,
    this.subjects = const [],
    this.calendar = const [],
    this.perDayRecords = const {},
  });

  final int overallPercentage;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;
  final int totalCount;
  final List<AttendanceSessionRecord> recentRecords;
  final List<SubjectAttendanceRate> subjects;
  final List<AttendanceCalendarDay> calendar;
  final Map<String, List<AttendanceSessionRecord>> perDayRecords;

  factory AttendanceOverview.fromJson(Map<String, dynamic> json) {
    final counts = json['counts'] is Map
        ? Map<String, dynamic>.from(json['counts'] as Map)
        : const <String, dynamic>{};

    final overallNum =
        (json['overall_rate'] ?? json['overall'] ?? json['overall_percentage'])
            as num?;

    final presentCount =
        ((counts['present'] ?? json['present_count']) as num?)?.toInt() ?? 0;
    final absentCount =
        ((counts['absent'] ?? json['absent_count']) as num?)?.toInt() ?? 0;
    final lateCount =
        ((counts['late'] ?? json['late_count']) as num?)?.toInt() ?? 0;
    final excusedCount =
        ((counts['excused'] ?? json['excused_count']) as num?)?.toInt() ?? 0;
    final totalCount =
        ((counts['total'] ?? json['total_count']) as num?)?.toInt() ??
            (presentCount + absentCount + lateCount + excusedCount);

    final rawRecent = json['recent_activity'] ?? json['recent_records'];
    final recentList = (rawRecent is List ? rawRecent : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(AttendanceSessionRecord.fromJson)
        .toList();

    final rawSubjects = json['subjects'];
    final subjectsList = (rawSubjects is List ? rawSubjects : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(SubjectAttendanceRate.fromJson)
        .toList();

    final rawCalendar = json['calendar'];
    final calendarList = (rawCalendar is List ? rawCalendar : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(AttendanceCalendarDay.fromJson)
        .toList();

    final perDayMap = <String, List<AttendanceSessionRecord>>{};
    final rawPerDay = json['per_day'];
    if (rawPerDay is List) {
      for (final dayEntry in rawPerDay.whereType<Map<String, dynamic>>()) {
        final dateStr = (dayEntry['date'] ?? '').toString().trim();
        if (dateStr.isEmpty) continue;
        final recs = (dayEntry['records'] is List
                ? dayEntry['records'] as List
                : const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(AttendanceSessionRecord.fromJson)
            .toList();
        perDayMap[dateStr] = recs;
      }
    }

    return AttendanceOverview(
      overallPercentage: overallNum?.round() ?? 0,
      presentCount: presentCount,
      absentCount: absentCount,
      lateCount: lateCount,
      excusedCount: excusedCount,
      totalCount: totalCount,
      recentRecords: recentList,
      subjects: subjectsList,
      calendar: calendarList,
      perDayRecords: perDayMap,
    );
  }
}
