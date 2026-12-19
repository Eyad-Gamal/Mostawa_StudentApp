import '../entities/attendance_models.dart';

abstract class AttendanceRepository {
  Future<AttendanceOverview> getAttendanceOverview();
  Future<List<AttendanceSessionRecord>> getAttendanceDetails({
    required String subject,
    required DateTime month,
    String? subjectId,
  });

  /// Fetches live per-subject attendance rates (`GET /student/attendance/by-subject`).
  Future<List<SubjectAttendanceRate>> getAttendanceBySubject();
}
