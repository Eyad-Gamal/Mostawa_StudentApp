import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/repositories/assignments_repository.dart';

class RemoteAssignmentsRepository implements AssignmentsRepository {
  RemoteAssignmentsRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<Assignment>> getAssignments({String? subject}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.assignments,
      );
      final items =
          unwrapApiList(response.data).map(Assignment.fromJson).toList();
      if (subject == null || subject == 'Recent') {
        return items;
      }
      final filterLower = subject.toLowerCase();
      return items.where((a) {
        final sLower = a.subject.toLowerCase();
        return sLower == filterLower ||
            sLower.startsWith(filterLower) ||
            filterLower.startsWith(sLower);
      }).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Assignment> getAssignmentDetails(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.assignmentDetail(id),
      );
      return Assignment.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Assignment> submitAssignment({
    required String assignmentId,
    required String filePath,
    required String fileName,
    required String fileSizeLabel,
    String? answerText,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        if (answerText != null && answerText.isNotEmpty) 'answer': answerText,
      });
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.assignmentSubmit(assignmentId),
        data: formData,
      );
      return await getAssignmentDetails(assignmentId);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Assignment> replaceSubmission({
    required String assignmentId,
    required String filePath,
    required String fileName,
    required String fileSizeLabel,
    String? answerText,
  }) async {
    try {
      // Uses Laravel method spoofing (_method=PUT) over multipart POST so PHP
      // populates $_FILES while dispatching to PUT /student/assignments/{id}/submission.
      final formData = FormData.fromMap({
        '_method': 'PUT',
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        if (answerText != null && answerText.isNotEmpty) 'answer': answerText,
      });
      await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.assignmentSubmission(assignmentId),
        data: formData,
      );
      return await getAssignmentDetails(assignmentId);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Assignment> withdrawSubmission(String assignmentId) async {
    try {
      await _dio.delete<void>(ApiEndpoints.assignmentSubmission(assignmentId));
      return await getAssignmentDetails(assignmentId);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<int>> downloadAttachment(String assignmentId) async {
    try {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.assignmentAttachment(assignmentId),
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const <int>[];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<int>> downloadSubmission(String assignmentId) async {
    try {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.assignmentSubmissionDownload(assignmentId),
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const <int>[];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
