import '../entities/grade_models.dart';

abstract class GradesRepository {
  Future<GradesOverview> getGradesOverview({required String period});
  Future<SubjectGradesDetail> getSubjectGrades({
    required String subjectId,
    required String period,
  });

  /// Fetches unified quizzes & assignments list from `GET /student/tasks-and-grades`.
  Future<List<GradedActivity>> getTasksAndGrades();
}
