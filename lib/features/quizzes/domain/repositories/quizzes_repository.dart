import '../entities/learning_gap.dart';
import '../entities/quiz.dart';

abstract class QuizzesRepository {
  Future<List<Quiz>> getQuizzes({String? status});
  Future<Quiz> getQuizDetails(String id);

  /// Calls `POST /api/v1/student/quizzes/{id}/start` with stable `device_fingerprint`.
  Future<QuizAttemptSession> startQuiz({
    required String quizId,
    required String deviceFingerprint,
  });

  /// Calls `PATCH /api/v1/student/quizzes/{id}/autosave` (debounced 2s on answer change).
  Future<void> autosaveAnswers({
    required String quizId,
    required Map<String, String> answers,
  });

  /// Calls `POST /api/v1/student/quiz-attempts/{attemptId}/focus-lost`.
  /// Returns `true` if the server locked the attempt for anti-cheat (`403`).
  Future<bool> reportFocusLost({required String attemptId});

  Future<QuizResult> submitQuiz({
    required String quizId,
    required Map<String, String> answers,
    required int elapsedSeconds,
    required int backgroundSwitchCount,
  });

  /// Calls `GET /api/v1/student/quizzes/{id}/results`.
  Future<QuizResult> getQuizResult(String quizId, {String? attemptId});

  /// Calls `GET /api/v1/student/quizzes/{id}/review`.
  Future<List<QuizReviewItem>> getQuizReview(
    String quizId, {
    String? attemptId,
  });

  /// Calls `GET /api/v1/student/learning-gaps`.
  Future<List<LearningGap>> getLearningGaps();

  /// Calls `GET /api/v1/student/learning-gaps/subjects/{subjectId}`.
  Future<List<LearningGap>> getLearningGapsBySubject(String subjectId);
}
