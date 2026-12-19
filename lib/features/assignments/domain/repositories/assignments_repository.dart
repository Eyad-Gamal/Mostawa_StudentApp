import '../entities/assignment.dart';

abstract class AssignmentsRepository {
  Future<List<Assignment>> getAssignments({String? subject});
  Future<Assignment> getAssignmentDetails(String id);

  /// Calls `POST /api/v1/student/assignments/{id}/submit`.
  Future<Assignment> submitAssignment({
    required String assignmentId,
    required String filePath,
    required String fileName,
    required String fileSizeLabel,
    String? answerText,
  });

  /// Calls `PUT /api/v1/student/assignments/{id}/submission` to replace an
  /// ungraded submission before `due_at`.
  Future<Assignment> replaceSubmission({
    required String assignmentId,
    required String filePath,
    required String fileName,
    required String fileSizeLabel,
    String? answerText,
  });

  /// Calls `DELETE /api/v1/student/assignments/{id}/submission` to retract an ungraded submission.
  Future<Assignment> withdrawSubmission(String assignmentId);

  /// Calls `GET /api/v1/student/assignments/{id}/attachment` (authenticated bytes).
  Future<List<int>> downloadAttachment(String assignmentId);

  /// Calls `GET /api/v1/student/assignments/{id}/submission/download` (authenticated bytes).
  Future<List<int>> downloadSubmission(String assignmentId);
}
