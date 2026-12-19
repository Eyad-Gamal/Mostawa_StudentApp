import '../entities/schedule_class.dart';

abstract class ScheduleRepository {
  Future<List<ScheduleClass>> getScheduleForDate(
    String isoDate, {
    String? weekStart,
  });

  /// Fetches full month calendar (`GET /student/calendar?month=YYYY-MM`)
  /// mapped by ISO date (`YYYY-MM-DD`) to that day's lectures.
  Future<Map<String, List<ScheduleClass>>> getCalendarMonth(String yearMonth);

  Future<void> markClassAttendedLocally(String classSessionId);
}
