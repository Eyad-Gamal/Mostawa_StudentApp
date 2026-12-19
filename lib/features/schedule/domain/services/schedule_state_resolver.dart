import '../entities/schedule_class.dart';

/// Centralized resolver computing schedule session states from lecture windows & local time.
///
/// TODO(api): Backend Phase 9 — Remove client-side computation once `/student/schedule`
/// returns server-computed `status` and `attendance_state` fields directly.
class ScheduleStateResolver {
  ScheduleStateResolver._();

  static (ScheduleClassStatus, ClassAttendanceState) resolve({
    required DateTime startsAt,
    required DateTime endsAt,
    required bool hasAttendanceRecord,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();

    if (hasAttendanceRecord) {
      return (ScheduleClassStatus.attended, ClassAttendanceState.attended);
    }
    if (!current.isBefore(startsAt) && !current.isAfter(endsAt)) {
      return (ScheduleClassStatus.inProgress, ClassAttendanceState.scanOpen);
    }
    if (current.isBefore(startsAt)) {
      return (ScheduleClassStatus.upcoming, ClassAttendanceState.notOpenYet);
    }
    return (ScheduleClassStatus.notAvailable, ClassAttendanceState.notOpenYet);
  }
}
