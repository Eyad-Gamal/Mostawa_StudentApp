import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/attendance_models.dart';
import '../../domain/repositories/attendance_repository.dart';

class RemoteAttendanceRepository implements AttendanceRepository {
  RemoteAttendanceRepository(this._dio);

  final Dio _dio;

  @override
  Future<AttendanceOverview> getAttendanceOverview() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.attendance);
      final overview = AttendanceOverview.fromJson(unwrapApiMap(response.data));

      // If `/student/attendance` returned no subject list, enrich from `/student/attendance/by-subject`.
      if (overview.subjects.isEmpty) {
        try {
          final bySubject = await getAttendanceBySubject();
          if (bySubject.isNotEmpty) {
            return AttendanceOverview(
              overallPercentage: overview.overallPercentage,
              presentCount: overview.presentCount,
              absentCount: overview.absentCount,
              lateCount: overview.lateCount,
              excusedCount: overview.excusedCount,
              totalCount: overview.totalCount,
              recentRecords: overview.recentRecords,
              subjects: bySubject,
              calendar: overview.calendar,
              perDayRecords: overview.perDayRecords,
            );
          }
        } catch (_) {
          // Return primary overview cleanly.
        }
      }

      return overview;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<SubjectAttendanceRate>> getAttendanceBySubject() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.attendanceBySubject,
      );
      final map = unwrapApiMap(response.data);
      final rawSubjects = map['subjects'];
      if (rawSubjects is List) {
        return rawSubjects
            .whereType<Map<String, dynamic>>()
            .map(SubjectAttendanceRate.fromJson)
            .toList();
      }
      return unwrapApiList(response.data, fallbackKey: 'subjects')
          .map(SubjectAttendanceRate.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<AttendanceSessionRecord>> getAttendanceDetails({
    required String subject,
    required DateTime month,
    String? subjectId,
  }) async {
    try {
      final monthStr =
          '${month.year}-${month.month.toString().padLeft(2, '0')}';

      final query = <String, dynamic>{
        'month': monthStr,
        if (subjectId != null && subjectId.isNotEmpty) 'subject_id': subjectId,
      };

      final response = await _dio.get<dynamic>(
        ApiEndpoints.attendance,
        queryParameters: query,
      );

      final overview = AttendanceOverview.fromJson(unwrapApiMap(response.data));

      // Prefer exact `per_day[].records` scoped to `month` by the backend.
      final flattened = <AttendanceSessionRecord>[];
      for (final dayList in overview.perDayRecords.values) {
        flattened.addAll(dayList);
      }

      final source = flattened.isNotEmpty
          ? flattened
          : overview.recentRecords
              .where(
                (r) => r.date.year == month.year && r.date.month == month.month,
              )
              .toList();

      // If filtering by subject name without a numeric subject_id, apply local filter.
      if ((subjectId == null || subjectId.isEmpty) && subject != 'All') {
        final needle = subject.toLowerCase();
        return source
            .where((r) => r.subject.toLowerCase().contains(needle))
            .toList();
      }

      return source;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
