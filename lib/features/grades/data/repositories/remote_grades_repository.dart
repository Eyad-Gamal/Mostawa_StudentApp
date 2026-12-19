import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/grade_models.dart';
import '../../domain/repositories/grades_repository.dart';

class RemoteGradesRepository implements GradesRepository {
  RemoteGradesRepository(this._dio);

  final Dio _dio;

  /// Maps UI period chips (`'This Month'`, `'This Term'`, `'All'`) to
  /// Mostawa API v1 query parameter (`this_month` | `last_term` | `all`).
  static String mapPeriodToApi(String uiPeriod) {
    return switch (uiPeriod.trim().toLowerCase()) {
      'this month' || 'this_month' => 'this_month',
      'this term' || 'last term' || 'last_term' => 'last_term',
      _ => 'all',
    };
  }

  @override
  Future<GradesOverview> getGradesOverview({required String period}) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.grades,
        queryParameters: {'period': mapPeriodToApi(period)},
      );
      return GradesOverview.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<GradedActivity>> getTasksAndGrades() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.tasksAndGrades);
      return _parseTasksAndGrades(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<SubjectGradesDetail> getSubjectGrades({
    required String subjectId,
    required String period,
  }) async {
    try {
      final overview = await getGradesOverview(period: period);

      // Best-effort enrichment from `/student/tasks-and-grades` so subject detail
      // includes graded items beyond the top-10 recent_activity slice.
      var tasksActivities = const <GradedActivity>[];
      try {
        tasksActivities = await getTasksAndGrades();
      } catch (_) {
        // Keep `/student/grades` data even if secondary endpoint fails.
      }

      final normalizedId = subjectId.trim().toLowerCase();
      final subject = overview.subjects.firstWhere(
        (s) =>
            s.id.toLowerCase() == normalizedId ||
            s.name.toLowerCase() == normalizedId,
        orElse: () => overview.subjects.isNotEmpty
            ? overview.subjects.first
            : SubjectGradeSummary(
                id: subjectId,
                name: 'Subject',
                percentage: overview.overallPercentage,
                trendLabel: overview.trendLabel,
                letterGrade: overview.letterGrade,
              ),
      );

      final hasSubjectBreakdown = subject.assignmentsAvg != null ||
          subject.quizzesAvg != null ||
          subject.examsAvg != null;
      final breakdown = hasSubjectBreakdown
          ? GradeBreakdown(
              assignmentsPercent: (subject.assignmentsAvg ?? 0).round().clamp(0, 100),
              quizzesPercent: (subject.quizzesAvg ?? 0).round().clamp(0, 100),
              examsPercent: (subject.examsAvg ?? 0).round().clamp(0, 100),
            )
          : overview.breakdown;

      bool matchesSubject(GradedActivity item) {
        if (item.subjectId != null && item.subjectId!.isNotEmpty) {
          if (item.subjectId == subject.id) return true;
        }
        return item.subject.trim().toLowerCase() ==
            subject.name.trim().toLowerCase();
      }

      final seenKeys = <String>{};
      final merged = <GradedActivity>[];

      for (final item in [
        ...overview.recentActivities.where(matchesSubject),
        ...tasksActivities.where(matchesSubject),
      ]) {
        final key = '${item.type.name}:${item.id}:${item.title}';
        if (seenKeys.add(key)) {
          merged.add(item);
        }
      }

      return SubjectGradesDetail(
        subjectId: subject.id,
        subjectName: subject.name,
        percentage: subject.percentage,
        trendLabel: subject.trendLabel,
        breakdown: breakdown,
        activities: merged,
        letterGrade: subject.letterGrade,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  List<GradedActivity> _parseTasksAndGrades(dynamic raw) {
    final results = <GradedActivity>[];

    void addList(dynamic list, {GradeActivityType? defaultType}) {
      if (list is! List) return;
      for (final item in list.whereType<Map<String, dynamic>>()) {
        // Include items that have an actual grade/score.
        final hasScore = item['score'] != null ||
            item['total_score'] != null ||
            item['percentage'] != null;
        if (!hasScore) continue;
        results.add(GradedActivity.fromJson(item, defaultType: defaultType));
      }
    }

    if (raw is List) {
      addList(raw);
      return results;
    }

    final map = unwrapApiMap(raw);
    addList(map['quizzes'], defaultType: GradeActivityType.quiz);
    addList(map['assignments'], defaultType: GradeActivityType.assignment);
    addList(map['exams'], defaultType: GradeActivityType.exam);
    addList(map['items']);
    addList(map['tasks']);
    if (results.isEmpty && map['data'] is List) {
      addList(map['data']);
    }
    return results;
  }
}
