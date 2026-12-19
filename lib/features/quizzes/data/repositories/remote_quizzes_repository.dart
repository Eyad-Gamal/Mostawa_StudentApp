import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/learning_gap.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/repositories/quizzes_repository.dart';

class RemoteQuizzesRepository implements QuizzesRepository {
  RemoteQuizzesRepository(this._dio);

  final Dio _dio;

  String? _mapStatusToApiFilter(String? status) {
    if (status == null || status == 'All') return null;
    return switch (status.toLowerCase()) {
      'available' || 'open' => 'open',
      'upcoming' => 'upcoming',
      'completed' => 'completed',
      'overdue' => 'overdue',
      _ => null,
    };
  }

  @override
  Future<List<Quiz>> getQuizzes({String? status}) async {
    try {
      final apiFilter = _mapStatusToApiFilter(status);
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.quizzes,
        queryParameters: {
          if (apiFilter != null) 'filter': apiFilter,
        },
      );
      return unwrapApiList(response.data).map(Quiz.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Quiz> getQuizDetails(String id) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.quizDetail(id));
      return Quiz.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<QuizAttemptSession> startQuiz({
    required String quizId,
    required String deviceFingerprint,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.quizStart(quizId),
        data: {'device_fingerprint': deviceFingerprint},
      );
      final data = unwrapApiMap(response.data);
      var quiz = Quiz.fromJson({...data, 'id': quizId});

      // Live Laravel `/start` omits title/subject to keep attempt payload lean;
      // enrich safely from quiz details so the active quiz AppBar displays cleanly.
      if (quiz.title.isEmpty) {
        try {
          final meta = await getQuizDetails(quizId);
          quiz = meta.copyWith(
            questions: quiz.questions,
            questionCount: quiz.questions.isNotEmpty
                ? quiz.questions.length
                : meta.questionCount,
            status: QuizStatus.inProgress,
          );
        } catch (_) {
          // Keep attempt session playable even if metadata lookup fails.
        }
      }

      final expiresRaw = (data['expires_at'] ?? '').toString().trim();
      final expiresAt = DateTime.tryParse(expiresRaw) ??
          DateTime.tryParse(expiresRaw.replaceFirst(' ', 'T'));
      final secondsLeft = (data['seconds_left'] as num?)?.toInt() ??
          (expiresAt != null
              ? expiresAt.difference(DateTime.now()).inSeconds.clamp(1, 7200)
              : quiz.durationMinutes * 60);

      return QuizAttemptSession(
        attemptId: (data['attempt_id'] ?? quizId).toString(),
        quiz: quiz,
        secondsLeft: secondsLeft,
        expiresAt: expiresAt,
        attemptNumber: (data['attempt_number'] as num?)?.toInt() ?? 1,
        screenCaptureBlocked: data['screen_capture_blocked'] != false,
        deviceLocked: data['device_locked'] != false,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> autosaveAnswers({
    required String quizId,
    required Map<String, String> answers,
  }) async {
    try {
      await _dio.patch<void>(
        ApiEndpoints.quizAutosave(quizId),
        data: {'answers': answers},
      );
    } on DioException {
      // Autosave failures are silent; full answers are sent on final submit.
    }
  }

  @override
  Future<bool> reportFocusLost({required String attemptId}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.quizFocusLost(attemptId),
      );
      final data = unwrapApiMap(response.data);
      return data['flagged'] == true ||
          data['status']?.toString().toLowerCase() == 'locked_cheating';
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        return true; // Anti-cheat locked the attempt.
      }
      return false;
    }
  }

  @override
  Future<QuizResult> submitQuiz({
    required String quizId,
    required Map<String, String> answers,
    required int elapsedSeconds,
    required int backgroundSwitchCount,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.quizSubmit(quizId),
        data: {'answers': answers},
      );
      final data = unwrapApiMap(response.data);
      return QuizResult.fromJson({
        'quiz_id': quizId,
        ...data,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<QuizResult> getQuizResult(String quizId, {String? attemptId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.quizResults(quizId),
        queryParameters: {
          if (attemptId != null && attemptId.isNotEmpty)
            'attempt_id': attemptId,
        },
      );
      final data = unwrapApiMap(response.data);
      return QuizResult.fromJson({
        'quiz_id': quizId,
        ...data,
      });
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<QuizReviewItem>> getQuizReview(
    String quizId, {
    String? attemptId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.quizReview(quizId),
        queryParameters: {
          if (attemptId != null && attemptId.isNotEmpty)
            'attempt_id': attemptId,
        },
      );
      final map = unwrapApiMap(response.data);
      final questions = map['questions'] ?? map['review_items'];
      if (questions is List) {
        final items = <QuizReviewItem>[];
        var idx = 1;
        for (final raw in questions) {
          if (raw is Map<String, dynamic>) {
            items.add(QuizReviewItem.fromJson(raw, fallbackNumber: idx));
            idx++;
          }
        }
        return items;
      }
      final flat = unwrapApiList(response.data);
      return [
        for (var i = 0; i < flat.length; i++)
          QuizReviewItem.fromJson(flat[i], fallbackNumber: i + 1),
      ];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<LearningGap>> getLearningGaps() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.learningGaps);
      return LearningGap.parseResponse(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<LearningGap>> getLearningGapsBySubject(String subjectId) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.learningGapsBySubject(subjectId),
      );
      return LearningGap.parseResponse(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
