import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/schedule_class.dart';
import '../../domain/repositories/schedule_repository.dart';

class RemoteScheduleRepository implements ScheduleRepository {
  RemoteScheduleRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<ScheduleClass>> getScheduleForDate(
    String isoDate, {
    String? weekStart,
  }) async {
    try {
      final resolvedWeekStart = weekStart ?? _sundayOfWeek(isoDate);
      final response = await _dio.get<dynamic>(
        ApiEndpoints.schedule,
        queryParameters: {
          'date': isoDate,
          if (resolvedWeekStart != null) 'week_start': resolvedWeekStart,
        },
      );

      final body = unwrapApiMap(response.data);

      // Prefer exact `today_lectures` (which the backend scopes to `date`).
      final todayList = body['today_lectures'];
      if (todayList is List) {
        return todayList
            .whereType<Map<String, dynamic>>()
            .map(ScheduleClass.fromJson)
            .toList();
      }

      // Fallback: filter `weekly_schedule` / `lecture_instances` for `isoDate`.
      final weeklyRaw = body['weekly_schedule'] ?? body['lecture_instances'];
      if (weeklyRaw is List) {
        final maps = weeklyRaw.whereType<Map<String, dynamic>>().toList();
        final matchingDate = maps
            .where((m) => (m['date'] ?? '').toString().startsWith(isoDate))
            .toList();
        return (matchingDate.isNotEmpty ? matchingDate : maps)
            .map(ScheduleClass.fromJson)
            .toList();
      }

      return unwrapApiList(response.data, fallbackKey: 'today_lectures')
          .map(ScheduleClass.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Map<String, List<ScheduleClass>>> getCalendarMonth(
    String yearMonth,
  ) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.calendar,
        queryParameters: {'month': yearMonth},
      );

      final body = unwrapApiMap(response.data);
      final daysList = body['days'];
      final result = <String, List<ScheduleClass>>{};

      if (daysList is List) {
        for (final entry in daysList.whereType<Map<String, dynamic>>()) {
          final dateStr = (entry['date'] ?? '').toString().trim();
          if (dateStr.isEmpty) continue;
          final rawLectures = entry['lectures'];
          if (rawLectures is List) {
            result[dateStr] = rawLectures
                .whereType<Map<String, dynamic>>()
                .map(ScheduleClass.fromJson)
                .toList();
          } else {
            result[dateStr] = const [];
          }
        }
      }

      return result;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> markClassAttendedLocally(String classSessionId) async {
    // Live server state refreshes via provider invalidation after QR check-in.
  }

  static String? _sundayOfWeek(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return null;
    // DateTime.weekday: Mon=1 .. Sat=6, Sun=7 -> days since Sunday = weekday % 7
    final sunday = parsed.subtract(Duration(days: parsed.weekday % 7));
    return '${sunday.year.toString().padLeft(4, '0')}-'
        '${sunday.month.toString().padLeft(2, '0')}-'
        '${sunday.day.toString().padLeft(2, '0')}';
  }
}
